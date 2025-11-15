import { Module } from '@nestjs/common';
import { ClientsService } from './clients.service';
import { ClientsController } from './clients.controller';
import { DatabaseModule } from '../database/database.module';
import { ClientContextMiddleware } from './client-context.middleware';

@Module({
  imports: [DatabaseModule],
  controllers: [ClientsController],
  providers: [ClientsService, ClientContextMiddleware],
  exports: [ClientsService, ClientContextMiddleware],
})
export class ClientsModule {}
