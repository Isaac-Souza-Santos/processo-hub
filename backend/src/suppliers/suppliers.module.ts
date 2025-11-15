import { Module } from '@nestjs/common';
import { HttpModule } from '@nestjs/axios';
import { SuppliersService } from './suppliers.service';

@Module({
  imports: [HttpModule],
  providers: [SuppliersService],
  exports: [SuppliersService],
})
export class SuppliersModule {}
