import { Module } from '@nestjs/common';
import { PrismaService } from './prisma.service';
import { DatabaseSeeder } from './database.seeder';

@Module({
  providers: [PrismaService, DatabaseSeeder],
  exports: [PrismaService],
})
export class DatabaseModule {}


