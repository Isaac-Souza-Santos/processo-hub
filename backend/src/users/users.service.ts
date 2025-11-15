import { Injectable } from '@nestjs/common';
import { Prisma, User as UserModel } from '@prisma/client';
import { PrismaService } from '../database/prisma.service';

export type UserRole = 'admin' | 'manager';

export interface UserEntity {
  id: string;
  name: string;
  email: string;
  passwordHash: string;
  roles: UserRole[];
  clientIds: string[];
}

@Injectable()
export class UsersService {
  constructor(private readonly prisma: PrismaService) {}

  async findByEmail(email: string): Promise<UserEntity | undefined> {
    const user = await this.prisma.user.findUnique({
      where: { email: email.toLowerCase() },
    });

    return user ? this.toEntity(user) : undefined;
  }

  async findById(id: string): Promise<UserEntity | undefined> {
    const user = await this.prisma.user.findUnique({
      where: { id },
    });

    return user ? this.toEntity(user) : undefined;
  }

  private toEntity(user: UserModel): UserEntity {
    const roles = Array.isArray(user.roles)
      ? (user.roles as Prisma.JsonArray)
          .filter((role): role is string => typeof role === 'string')
          .map((role) => role as UserRole)
      : [];

    const clientIds = Array.isArray(user.clientIds)
      ? (user.clientIds as Prisma.JsonArray).filter(
          (id): id is string => typeof id === 'string',
        )
      : [];

    return {
      id: user.id,
      name: user.name,
      email: user.email,
      passwordHash: user.passwordHash,
      roles,
      clientIds,
    };
  }
}
