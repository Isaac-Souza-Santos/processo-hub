import {
  IsIn,
  IsInt,
  IsNumber,
  IsOptional,
  IsPositive,
  IsString,
  Max,
  Min,
} from 'class-validator';
import { Type } from 'class-transformer';
import { SupplierCode } from '../../suppliers/suppliers.types';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

export class ProductQueryDto {
  @ApiPropertyOptional({
    description:
      'ID do cliente/loja (respeita o contexto whitelabel); se omitido, usa domínio',
    example: 'europe-store',
  })
  @IsOptional()
  @IsString()
  clientId?: string;

  @ApiPropertyOptional({
    description: 'Termo de busca aplicado em nome e descrição',
    example: 'coffee',
  })
  @IsOptional()
  @IsString()
  search?: string;

  @ApiPropertyOptional({
    enum: ['brazil', 'europe'],
    description: 'Filtrar por fornecedor específico (precisa ser permitido)',
  })
  @IsOptional()
  @IsIn(['brazil', 'europe'])
  supplier?: SupplierCode;

  @ApiPropertyOptional({ description: 'Preço mínimo para filtrar' })
  @IsOptional()
  @Type(() => Number)
  @IsNumber()
  @IsPositive()
  @Min(0)
  minPrice?: number;

  @ApiPropertyOptional({ description: 'Preço máximo para filtrar' })
  @IsOptional()
  @Type(() => Number)
  @IsNumber()
  @IsPositive()
  maxPrice?: number;

  @ApiPropertyOptional({
    description: 'Quantidade de itens por página',
    default: 100,
  })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(1000)
  pageSize: number = 100;

  @ApiPropertyOptional({ description: 'Página atual da paginação', default: 1 })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  page: number = 1;
}

export class ProductResponseDto {
  @ApiProperty({ example: 'brazil:1' })
  id: string;
  @ApiProperty({ example: 'Café Brasil' })
  name: string;
  @ApiProperty({ example: 'Coffee beans' })
  description: string;
  @ApiProperty({ example: 10.5 })
  price: number;
  @ApiProperty({ example: 'https://...' })
  image: string;
  @ApiProperty({ enum: ['brazil', 'europe'] })
  supplier: SupplierCode;
  @ApiPropertyOptional({
    example: 572.0,
    description: 'Preço original (antes do desconto)',
  })
  originalPrice?: number;
  @ApiPropertyOptional({
    example: 28.6,
    description: 'Valor do desconto em reais',
  })
  discount?: number;
  @ApiPropertyOptional({
    example: 543.4,
    description: 'Preço final após desconto',
  })
  finalPrice?: number;
  @ApiPropertyOptional({
    example: true,
    description: 'Indica se o produto tem desconto',
  })
  hasDiscount?: boolean;
}
