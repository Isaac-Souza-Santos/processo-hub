import { Module } from '@nestjs/common';
import { CatalogService } from './catalog.service';
import { CatalogController } from './catalog.controller';
import { SuppliersModule } from '../suppliers/suppliers.module';
import { ClientsModule } from '../clients/clients.module';

@Module({
  imports: [SuppliersModule, ClientsModule],
  controllers: [CatalogController],
  providers: [CatalogService],
})
export class CatalogModule {}
