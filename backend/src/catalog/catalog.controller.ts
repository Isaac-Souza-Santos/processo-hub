import {
  BadRequestException,
  Controller,
  Get,
  Param,
  Query,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { CatalogService } from './catalog.service';
import { ProductQueryDto, ProductResponseDto } from './dto/product.dto';
import { ClientContext } from '../clients/decorators/client-context.decorator';
import { ClientDescriptor } from '../clients/clients.service';

@ApiTags('Catalog')
@ApiBearerAuth()
@Controller('catalog')
export class CatalogController {
  constructor(private readonly catalogService: CatalogService) {}

  @Get('products')
  @ApiOperation({
    summary:
      'Listar produtos combinados dos fornecedores respeitando filtros e cliente',
  })
  async listProducts(
    @ClientContext() client: ClientDescriptor | undefined,
    @Query() query: ProductQueryDto,
  ): Promise<{ items: ProductResponseDto[]; total: number }> {
    const effectiveClientId = query.clientId ?? client?.id;

    if (!effectiveClientId) {
      throw new BadRequestException(
        'clientId é obrigatório (via parâmetro, domínio ou contexto)',
      );
    }

    const finalQuery: ProductQueryDto = {
      ...query,
      clientId: effectiveClientId,
    };

    return this.catalogService.getProducts(finalQuery);
  }

  @Get('products/:id')
  @ApiOperation({
    summary: 'Buscar um produto específico pelo ID (formato: supplier:id)',
    description:
      'Exemplo: /catalog/products/brazil:1 ou /catalog/products/europe:1',
  })
  async getProductById(
    @Param('id') productId: string,
    @ClientContext() client: ClientDescriptor | undefined,
    @Query('clientId') queryClientId?: string,
  ): Promise<ProductResponseDto> {
    const effectiveClientId = queryClientId ?? client?.id;

    if (!effectiveClientId) {
      throw new BadRequestException(
        'clientId é obrigatório (via parâmetro, domínio ou contexto)',
      );
    }

    return this.catalogService.getProductById(productId, effectiveClientId);
  }

  @Get('departments')
  @ApiOperation({
    summary: 'Listar contagem de produtos por departamento',
  })
  async getDepartmentsCount(
    @ClientContext() client: ClientDescriptor | undefined,
    @Query('clientId') queryClientId?: string,
  ): Promise<Array<{ department: string; count: number }>> {
    const effectiveClientId = queryClientId ?? client?.id;

    if (!effectiveClientId) {
      throw new BadRequestException(
        'clientId é obrigatório (via parâmetro, domínio ou contexto)',
      );
    }

    return this.catalogService.getDepartmentsCount(effectiveClientId);
  }
}
