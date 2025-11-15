import {
  BadRequestException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { plainToInstance } from 'class-transformer';
import { SuppliersService } from '../suppliers/suppliers.service';
import {
  SupplierCode,
  SupplierProductWithSource,
} from '../suppliers/suppliers.types';
import { ClientsService } from '../clients/clients.service';
import { ProductQueryDto, ProductResponseDto } from './dto/product.dto';

@Injectable()
export class CatalogService {
  constructor(
    private readonly suppliersService: SuppliersService,
    private readonly clientsService: ClientsService,
  ) {}

  async getProducts(
    query: ProductQueryDto,
  ): Promise<{ items: ProductResponseDto[]; total: number }> {
    if (!query.clientId) {
      throw new NotFoundException('Client id is required to fetch products');
    }

    const client = await this.clientsService.findById(query.clientId);

    if (!client) {
      throw new NotFoundException(`Client ${query.clientId} not found`);
    }

    const allowedSuppliers = new Set<SupplierCode>(client.allowedSuppliers);
    const supplierFilter =
      query.supplier && client.allowedSuppliers.includes(query.supplier)
        ? query.supplier
        : undefined;

    const products = supplierFilter
      ? await this.suppliersService.fetchProductsBySupplier(supplierFilter)
      : await this.suppliersService.fetchAllProducts();

    const filtered = this.applyFilters(products, query, allowedSuppliers);
    const paginated = this.applyPagination(
      filtered,
      query.page,
      query.pageSize,
    );

    return {
      items: paginated.map((product) => {
        const normalizedPrice = this.normalizePrice(product.price);
        const hasDiscount = product.hasDiscount === true;
        const discountValue = product.discountValue ?? 0;

        let originalPrice: number | undefined;
        let discount: number | undefined;
        let finalPrice: number | undefined;

        if (hasDiscount && discountValue > 0) {
          originalPrice = normalizedPrice;
          discount = Number((originalPrice * discountValue).toFixed(2));
          finalPrice = Number((originalPrice - discount).toFixed(2));
        }

        return plainToInstance(ProductResponseDto, {
          id: `${product.supplier}:${product.id}`,
          name: product.name,
          description: product.description,
          price: finalPrice ?? normalizedPrice,
          image: product.image,
          supplier: product.supplier,
          originalPrice,
          discount,
          finalPrice,
          hasDiscount,
        });
      }),
      total: filtered.length,
    };
  }

  async getDepartmentsCount(
    clientId: string,
  ): Promise<Array<{ department: string; count: number }>> {
    if (!clientId) {
      throw new NotFoundException('Client id is required');
    }

    const client = await this.clientsService.findById(clientId);

    if (!client) {
      throw new NotFoundException(`Client ${clientId} not found`);
    }

    const allowedSuppliers = new Set<SupplierCode>(client.allowedSuppliers);
    const products = await this.suppliersService.fetchAllProducts();

    const filtered = products.filter((product) =>
      allowedSuppliers.has(product.supplier),
    );

    const departmentCount = new Map<string, number>();

    filtered.forEach((product) => {
      const dept = product.department || product.departamento;
      if (dept && typeof dept === 'string' && dept.trim()) {
        const normalizedDept = dept.trim();
        departmentCount.set(
          normalizedDept,
          (departmentCount.get(normalizedDept) || 0) + 1,
        );
      }
    });

    return Array.from(departmentCount.entries())
      .map(([department, count]) => ({ department, count }))
      .sort((a, b) => b.count - a.count);
  }

  async getProductById(
    productId: string,
    clientId: string,
  ): Promise<ProductResponseDto> {
    if (!clientId) {
      throw new NotFoundException('Client id is required to fetch products');
    }

    const client = await this.clientsService.findById(clientId);

    if (!client) {
      throw new NotFoundException(`Client ${clientId} not found`);
    }

    const parts = productId.split(':');
    if (parts.length !== 2) {
      throw new BadRequestException(
        'Invalid product ID format. Expected format: supplier:id',
      );
    }

    const [supplierCode, id] = parts as [SupplierCode, string];

    if (!client.allowedSuppliers.includes(supplierCode)) {
      throw new NotFoundException(
        `Product not found or not available for client ${clientId}`,
      );
    }

    const product = await this.suppliersService.fetchProductById(
      supplierCode,
      id,
    );

    if (!product) {
      throw new NotFoundException(`Product ${productId} not found`);
    }

    const normalizedPrice = this.normalizePrice(product.price);
    const hasDiscount = product.hasDiscount === true;
    const discountValue = product.discountValue ?? 0;

    let originalPrice: number | undefined;
    let discount: number | undefined;
    let finalPrice: number | undefined;

    if (hasDiscount && discountValue > 0) {
      originalPrice = normalizedPrice;
      discount = Number((originalPrice * discountValue).toFixed(2));
      finalPrice = Number((originalPrice - discount).toFixed(2));
    }

    return plainToInstance(ProductResponseDto, {
      id: `${product.supplier}:${product.id}`,
      name: product.name,
      description: product.description,
      price: finalPrice ?? normalizedPrice,
      image: product.image,
      supplier: product.supplier,
      originalPrice,
      discount,
      finalPrice,
      hasDiscount,
    });
  }

  private applyFilters(
    products: SupplierProductWithSource[],
    query: ProductQueryDto,
    allowedSuppliers: Set<SupplierCode>,
  ): SupplierProductWithSource[] {
    return products.filter((product) => {
      if (!allowedSuppliers.has(product.supplier)) {
        return false;
      }

      if (
        query.search &&
        !`${product.name} ${product.description}`
          .toLowerCase()
          .includes(query.search.toLowerCase())
      ) {
        return false;
      }

      if (
        query.minPrice !== undefined &&
        Number(product.price) < query.minPrice
      ) {
        return false;
      }

      if (
        query.maxPrice !== undefined &&
        Number(product.price) > query.maxPrice
      ) {
        return false;
      }

      return true;
    });
  }

  private applyPagination<T>(items: T[], page: number, pageSize: number): T[] {
    const offset = (page - 1) * pageSize;
    return items.slice(offset, offset + pageSize);
  }

  private normalizePrice(price: unknown): number {
    if (typeof price === 'number' && Number.isFinite(price)) {
      return price;
    }

    if (typeof price === 'string') {
      const sanitized = price.replace(/[^\d.,-]/g, '').replace(',', '.');
      const parsed = Number.parseFloat(sanitized);
      if (Number.isFinite(parsed)) {
        return parsed;
      }
    }

    return 0;
  }
}
