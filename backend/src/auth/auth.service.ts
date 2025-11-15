import { randomUUID } from 'crypto';
import { Injectable, UnauthorizedException } from '@nestjs/common';
import { JwtService, JwtSignOptions } from '@nestjs/jwt';
import { ConfigService } from '@nestjs/config';
import * as bcrypt from 'bcrypt';
import { UsersService, UserEntity } from '../users/users.service';
import { LoginDto } from './dto/login.dto';
import { RefreshTokenDto } from './dto/refresh-token.dto';
import { AuthResponseDto } from './dto/auth-response.dto';
import { PrismaService } from '../database/prisma.service';

@Injectable()
export class AuthService {
  constructor(
    private readonly usersService: UsersService,
    private readonly jwtService: JwtService,
    private readonly configService: ConfigService,
    private readonly prisma: PrismaService,
  ) {}

  async validateCredentials(
    email: string,
    password: string,
  ): Promise<UserEntity> {
    const user = await this.usersService.findByEmail(email);

    if (!user) {
      throw new UnauthorizedException('Invalid credentials');
    }

    const isPasswordValid = await bcrypt.compare(password, user.passwordHash);

    if (!isPasswordValid) {
      throw new UnauthorizedException('Invalid credentials');
    }

    return user;
  }

  async login(loginDto: LoginDto): Promise<AuthResponseDto> {
    const user = await this.validateCredentials(
      loginDto.email,
      loginDto.password,
    );

    return this.generateTokens(user);
  }

  async refresh(dto: RefreshTokenDto): Promise<AuthResponseDto> {
    const refreshSecret = this.configService.get<string>(
      'JWT_REFRESH_SECRET',
      'change-me-refresh',
    );

    try {
      const payload = await this.jwtService.verifyAsync<{ sub: string }>(
        dto.refreshToken,
        { secret: refreshSecret },
      );

      const user = await this.usersService.findById(payload.sub);

      if (!user) {
        throw new UnauthorizedException('User no longer exists');
      }

      const storedTokens = await this.prisma.refreshToken.findMany({
        where: { userId: user.id },
      });

      const isValid = await this.isRefreshTokenValid(
        dto.refreshToken,
        storedTokens.map(({ token }) => token),
      );

      if (!isValid) {
        throw new UnauthorizedException('Invalid refresh token');
      }

      return this.generateTokens(user);
    } catch {
      throw new UnauthorizedException('Invalid refresh token');
    }
  }

  private async generateTokens(user: UserEntity): Promise<AuthResponseDto> {
    const accessPayload = {
      sub: user.id,
      name: user.name,
      email: user.email,
      roles: user.roles,
      clients: user.clientIds,
    };

    const accessSecret =
      this.configService.get<string>('JWT_ACCESS_SECRET') ?? 'change-me-access';
    const accessExpiresIn = (this.configService.get<string>(
      'JWT_ACCESS_EXPIRES_IN',
    ) ?? '15m') as JwtSignOptions['expiresIn'];
    const refreshSecret =
      this.configService.get<string>('JWT_REFRESH_SECRET') ??
      'change-me-refresh';
    const refreshExpiresIn = (this.configService.get<string>(
      'JWT_REFRESH_EXPIRES_IN',
    ) ?? '7d') as JwtSignOptions['expiresIn'];

    const accessOptions: JwtSignOptions = {
      secret: accessSecret,
      expiresIn: accessExpiresIn,
    };
    const refreshOptions: JwtSignOptions = {
      secret: refreshSecret,
      expiresIn: refreshExpiresIn,
      jwtid: randomUUID(),
    };

    const [accessToken, refreshToken] = await Promise.all([
      this.jwtService.signAsync(accessPayload, accessOptions),
      this.jwtService.signAsync({ sub: user.id }, refreshOptions),
    ]);

    await this.persistRefreshToken(user.id, refreshToken);

    return {
      accessToken,
      refreshToken,
      user: {
        id: user.id,
        name: user.name,
        email: user.email,
        roles: user.roles,
        clientIds: user.clientIds,
      },
    };
  }

  private async persistRefreshToken(
    userId: string,
    refreshToken: string,
  ): Promise<void> {
    await this.prisma.refreshToken.deleteMany({ where: { userId } });

    const saltRounds = this.configService.get<number>('BCRYPT_SALT_ROUNDS', 10);
    const hashedToken = await bcrypt.hash(refreshToken, saltRounds);

    await this.prisma.refreshToken.create({
      data: {
        id: randomUUID(),
        userId,
        token: hashedToken,
      },
    });
  }

  private async isRefreshTokenValid(
    candidate: string,
    hashedTokens: string[],
  ): Promise<boolean> {
    for (const hashed of hashedTokens) {
      if (await bcrypt.compare(candidate, hashed)) {
        return true;
      }
    }

    return false;
  }
}
