import { Injectable, Logger } from '@nestjs/common';
import { HttpService } from '@nestjs/axios';
import { AxiosError } from 'axios';
import { firstValueFrom } from 'rxjs';
import {
  SupplierCode,
  SupplierProduct,
  SupplierProductWithSource,
} from './suppliers.types';

interface SupplierConfig {
  code: SupplierCode;
  url: string;
}

@Injectable()
export class SuppliersService {
  private readonly logger = new Logger(SuppliersService.name);
  private readonly suppliers: SupplierConfig[];

  constructor(private readonly httpService: HttpService) {
    this.suppliers = [
      {
        code: 'brazil',
        url: 'http://616d6bdb6dacbb001794ca17.mockapi.io/devnology/brazilian_provider',
      },
      {
        code: 'europe',
        url: 'http://616d6bdb6dacbb001794ca17.mockapi.io/devnology/european_provider',
      },
    ];
  }

  async fetchAllProducts(): Promise<SupplierProductWithSource[]> {
    const results = await Promise.all(
      this.suppliers.map((supplier) =>
        this.fetchSupplierProducts(supplier).catch((error: unknown) => {
          const stack =
            error instanceof Error
              ? error.stack
              : typeof error === 'string'
                ? error
                : undefined;
          this.logger.error(
            `Failed to fetch products from supplier ${supplier.code}`,
            stack,
          );
          return [];
        }),
      ),
    );

    return results.flat();
  }

  async fetchProductsBySupplier(
    code: SupplierCode,
  ): Promise<SupplierProductWithSource[]> {
    const supplier = this.suppliers.find((item) => item.code === code);

    if (!supplier) {
      return [];
    }

    try {
      return await this.fetchSupplierProducts(supplier);
    } catch (error) {
      this.logger.error(
        `Failed to fetch products from supplier ${supplier.code}`,
        // eslint-disable-next-line @typescript-eslint/no-unsafe-member-access
        error.stack,
      );
      return [];
    }
  }

  async fetchProductById(
    code: SupplierCode,
    productId: string,
  ): Promise<SupplierProductWithSource | null> {
    const supplier = this.suppliers.find((item) => item.code === code);

    if (!supplier) {
      return null;
    }

    try {
      const response = await firstValueFrom(
        this.httpService.get<SupplierProduct>(`${supplier.url}/${productId}`),
      );

      const product = response.data;

      if (!product) {
        return null;
      }

      const productData = product as unknown as {
        name?: string;
        nome?: string;
        description?: string;
        descricao?: string;
        price?: unknown;
        preco?: unknown;
        image?: string;
        imagem?: string;
        gallery?: string[];
        id?: string;
        hasDiscount?: boolean;
        discountValue?: string | number;
        department?: string;
        departamento?: string;
        details?: {
          adjective?: string;
          material?: string;
          department?: string;
          departamento?: string;
          [key: string]: unknown;
        };
        [key: string]: unknown;
      };

      const name = productData.name || productData.nome || '';
      const description =
        productData.description || productData.descricao || '';
      const rawPrice = productData.price || productData.preco || 0;
      const normalizedPrice = this.normalizePrice(rawPrice);
      const price =
        normalizedPrice > 0
          ? normalizedPrice
          : this.generateFallbackPrice(product, 0);

      const image =
        productData.image ||
        productData.imagem ||
        (Array.isArray(productData.gallery) && productData.gallery.length > 0
          ? productData.gallery[0]
          : '');

      const id = productData.id?.toString() || '';

      // Mapeia departamento: department -> departamento -> details.department
      const details = productData.details as
        | {
            department?: string;
            departamento?: string;
            [key: string]: unknown;
          }
        | undefined;
      const department =
        productData.department ||
        productData.departamento ||
        details?.department ||
        details?.departamento ||
        undefined;

      // Processa desconto para Europe Provider
      const hasDiscount = productData.hasDiscount === true;
      let discountValue = 0;
      if (hasDiscount && productData.discountValue !== undefined) {
        const rawDiscountValue =
          typeof productData.discountValue === 'string'
            ? Number.parseFloat(productData.discountValue)
            : Number(productData.discountValue);
        discountValue = Number.isFinite(rawDiscountValue)
          ? rawDiscountValue
          : 0.05; // Default 5% se não conseguir parsear
      }

      return {
        ...product,
        name,
        description,
        price,
        image,
        supplier: code,
        id,
        hasDiscount,
        discountValue: hasDiscount ? discountValue : undefined,
        department,
        departamento: department,
      } as SupplierProductWithSource;
    } catch (error: unknown) {
      const axiosError = error as AxiosError;
      const message =
        axiosError instanceof Error
          ? axiosError.message
          : typeof axiosError === 'string'
            ? axiosError
            : 'Unknown error';
      this.logger.error(
        `Http error fetching product ${productId} from supplier ${code}: ${message}`,
      );
      return null;
    }
  }

  private async fetchSupplierProducts({
    code,
    url,
  }: SupplierConfig): Promise<SupplierProductWithSource[]> {
    try {
      const response = await firstValueFrom(
        this.httpService.get<SupplierProduct[]>(url),
      );

      const products = Array.isArray(response.data) ? response.data : [];

      return products.map((product, index) => {
        const productData = product as unknown as {
          name?: string;
          nome?: string;
          description?: string;
          descricao?: string;
          price?: unknown;
          preco?: unknown;
          image?: string;
          imagem?: string;
          gallery?: string[];
          id?: string;
          hasDiscount?: boolean;
          discountValue?: string | number;
          department?: string;
          departamento?: string;
          details?: {
            adjective?: string;
            material?: string;
            department?: string;
            departamento?: string;
            [key: string]: unknown;
          };
          [key: string]: unknown;
        };

        // Mapeia campos em português para inglês
        const name = productData.name || productData.nome || '';
        const description =
          productData.description || productData.descricao || '';

        // Normaliza o preço (string ou number)
        const priceField = productData.price ?? productData.preco;
        const normalizedPrice = this.normalizePrice(priceField);
        const price =
          normalizedPrice > 0
            ? normalizedPrice
            : this.generateFallbackPrice(product, index);

        // Mapeia imagem: image -> imagem -> gallery[0]
        const image =
          productData.image ||
          productData.imagem ||
          (Array.isArray(productData.gallery) && productData.gallery.length > 0
            ? productData.gallery[0]
            : '');

        const id = productData.id?.toString() || String(index + 1);

        // Mapeia departamento: department -> departamento -> details.department
        const details = productData.details as
          | {
              department?: string;
              departamento?: string;
              [key: string]: unknown;
            }
          | undefined;
        const department =
          productData.department ||
          productData.departamento ||
          details?.department ||
          details?.departamento ||
          undefined;

        // Processa desconto para Europe Provider
        const hasDiscount = productData.hasDiscount === true;
        let discountValue = 0;
        if (hasDiscount && productData.discountValue !== undefined) {
          const rawDiscountValue =
            typeof productData.discountValue === 'string'
              ? Number.parseFloat(productData.discountValue)
              : Number(productData.discountValue);
          discountValue = Number.isFinite(rawDiscountValue)
            ? rawDiscountValue
            : 0.05; // Default 5% se não conseguir parsear
        }

        return {
          id,
          name,
          description,
          price,
          image,
          supplier: code,
          hasDiscount,
          discountValue: hasDiscount ? discountValue : undefined,
          department,
          departamento: department,
        } as SupplierProductWithSource;
      });
    } catch (error: unknown) {
      const axiosError = error as AxiosError;
      const message =
        axiosError instanceof Error
          ? axiosError.message
          : typeof axiosError === 'string'
            ? axiosError
            : 'Unknown error';
      const stack =
        axiosError instanceof Error
          ? axiosError.stack
          : typeof axiosError === 'string'
            ? axiosError
            : undefined;
      this.logger.error(
        `Http error fetching supplier ${code}: ${message}`,
        stack,
      );
      throw error;
    }
  }

  private normalizePrice(value: unknown): number {
    if (typeof value === 'number' && Number.isFinite(value)) {
      return value;
    }

    if (typeof value === 'string') {
      const sanitized = value
        .replace(/[^\d,.-]/g, '')
        .replace('.', '')
        .replace(',', '.');
      const parsed = Number.parseFloat(sanitized);
      if (Number.isFinite(parsed)) {
        return parsed;
      }
    }

    return 0;
  }

  private generateFallbackPrice(
    product: SupplierProduct,
    index: number,
  ): number {
    const rawId = (product as { id?: unknown }).id;
    let idString = '';
    if (typeof rawId === 'string') {
      idString = rawId.replace(/[^\d.-]/g, '');
    } else if (typeof rawId === 'number') {
      idString = String(rawId);
    } else if (
      rawId != null &&
      typeof rawId !== 'object' &&
      (typeof rawId === 'boolean' ||
        typeof rawId === 'bigint' ||
        typeof rawId === 'symbol')
    ) {
      idString = String(rawId).replace(/[^\d.-]/g, '');
    }
    const numericId = Number.parseFloat(idString);

    const base =
      Number.isFinite(numericId) && numericId > 0
        ? numericId * 7.5
        : (index + 1) * 12.5;

    return Math.max(5, Math.round(base * 100) / 100);
  }
}
