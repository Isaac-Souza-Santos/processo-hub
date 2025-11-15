import { Test, TestingModule } from '@nestjs/testing';
import { CatalogService } from './catalog.service';
import { SuppliersService } from '../suppliers/suppliers.service';
import { ClientsService } from '../clients/clients.service';
import { ProductQueryDto } from './dto/product.dto';

const suppliersServiceMock = {
  fetchAllProducts: jest.fn(),
  fetchProductsBySupplier: jest.fn(),
};

const clientsServiceMock = {
  findById: jest.fn(),
};

describe('CatalogService', () => {
  let service: CatalogService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        CatalogService,
        { provide: SuppliersService, useValue: suppliersServiceMock },
        { provide: ClientsService, useValue: clientsServiceMock },
      ],
    }).compile();

    service = module.get<CatalogService>(CatalogService);
    jest.clearAllMocks();
  });

  it('should list products applying client scope and filters', async () => {
    clientsServiceMock.findById.mockResolvedValue({
      id: 'client-1',
      allowedSuppliers: ['brazil', 'europe'],
    });
    suppliersServiceMock.fetchAllProducts.mockResolvedValue([
      {
        id: '1',
        name: 'Coffee',
        description: 'Brazilian coffee',
        price: 12,
        image: 'coffee.jpg',
        supplier: 'brazil',
      },
      {
        id: '2',
        name: 'Cheese',
        description: 'French cheese',
        price: 25,
        image: 'cheese.jpg',
        supplier: 'europe',
      },
    ]);

    const query: ProductQueryDto = {
      clientId: 'client-1',
      search: 'coffee',
      page: 1,
      pageSize: 10,
    };

    const result = await service.getProducts(query);

    expect(result.total).toBe(1);
    expect(result.items[0]).toMatchObject({
      id: 'brazil:1',
      name: 'Coffee',
      supplier: 'brazil',
    });
    expect(suppliersServiceMock.fetchAllProducts).toHaveBeenCalled();
  });

  it('should honor supplier filter when allowed by client', async () => {
    clientsServiceMock.findById.mockResolvedValue({
      id: 'client-2',
      allowedSuppliers: ['europe'],
    });
    suppliersServiceMock.fetchProductsBySupplier.mockResolvedValue([
      {
        id: '10',
        name: 'Wine',
        description: 'European wine',
        price: 50,
        image: 'wine.jpg',
        supplier: 'europe',
      },
    ]);

    const result = await service.getProducts({
      clientId: 'client-2',
      supplier: 'europe',
      page: 1,
      pageSize: 10,
    });

    expect(result.total).toBe(1);
    expect(result.items[0].id).toBe('europe:10');
    expect(suppliersServiceMock.fetchProductsBySupplier).toHaveBeenCalledWith(
      'europe',
    );
  });

  it('should paginate the results', async () => {
    clientsServiceMock.findById.mockResolvedValue({
      id: 'client-3',
      allowedSuppliers: ['brazil'],
    });
    suppliersServiceMock.fetchAllProducts.mockResolvedValue(
      Array.from({ length: 30 }).map((_, index) => ({
        id: `${index + 1}`,
        name: `Item ${index + 1}`,
        description: 'Generic',
        price: index,
        image: 'item.jpg',
        supplier: 'brazil',
      })),
    );

    const result = await service.getProducts({
      clientId: 'client-3',
      page: 2,
      pageSize: 10,
    });

    expect(result.items).toHaveLength(10);
    expect(result.items[0].id).toBe('brazil:11');
  });
});
