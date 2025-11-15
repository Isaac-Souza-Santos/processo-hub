import { IsEmail, IsString, MaxLength, MinLength } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class LoginDto {
  @ApiProperty({ example: 'paula.admin@example.com' })
  @IsEmail()
  email: string;

  @ApiProperty({ minLength: 6, maxLength: 64, example: 'Admin#123' })
  @IsString()
  @MinLength(6)
  @MaxLength(64)
  password: string;
}
