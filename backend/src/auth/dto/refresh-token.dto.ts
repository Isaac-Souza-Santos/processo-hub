import { ApiProperty } from '@nestjs/swagger';
import { IsJWT, IsString } from 'class-validator';

export class RefreshTokenDto {
  @ApiProperty({
    description: 'Refresh token JWT válido recebido na autenticação',
  })
  @IsString()
  @IsJWT()
  refreshToken: string;
}
