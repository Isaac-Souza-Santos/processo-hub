import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import * as Joi from 'joi';

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
      envFilePath: ['.env.local', '.env'],
      expandVariables: true,
      validationSchema: Joi.object({
        NODE_ENV: Joi.string()
          .valid('development', 'test', 'production')
          .default('development'),
        PORT: Joi.number().default(3000),
        SUPPLIERS_BRAZIL_URL: Joi.string()
          .uri()
          .default(
            'http://616d6bdb6dacbb001794ca17.mockapi.io/devnology/brazilian_provider',
          ),
        SUPPLIERS_EUROPE_URL: Joi.string()
          .uri()
          .default(
            'http://616d6bdb6dacbb001794ca17.mockapi.io/devnology/european_provider',
          ),
        JWT_ACCESS_SECRET: Joi.string().min(10).default('change-me-access'),
        JWT_ACCESS_EXPIRES_IN: Joi.string().default('15m'),
        JWT_REFRESH_SECRET: Joi.string().min(10).default('change-me-refresh'),
        JWT_REFRESH_EXPIRES_IN: Joi.string().default('7d'),
        BCRYPT_SALT_ROUNDS: Joi.number().integer().min(4).max(15).default(10),
        DATABASE_URL: Joi.string().default('file:./dev.db'),
      }),
    }),
  ],
})
export class CoreModule {}
