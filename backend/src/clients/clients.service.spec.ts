import { Test, TestingModule } from '@nestjs/testing';
import { ClientsService } from './clients.service';
import { PrismaService } from '../database/prisma.service';

const clientEntities = [
  {
    id: 'brazil-store',
    name: 'Brazil Store',
    domain: 'brazil.localhost',
    theme: 'tropical',
    allowedSuppliers: ['brazil'],
  },
  {
    id: 'europe-store',
    name: 'Europe Store',
    domain: 'europe.localhost',
    theme: 'modern',
    allowedSuppliers: ['europe', 'brazil'],
  },
];

describe('ClientsService', () => {
  let service: ClientsService;
  const prismaMock = {
    client: {
      findMany: jest.fn(),
      findUnique: jest.fn(),
    },
  };

  beforeEach(async () => {
    prismaMock.client.findMany.mockResolvedValue(clientEntities);
    prismaMock.client.findUnique.mockImplementation(
      ({ where }: { where: { id?: string; domain?: string } }) => {
        if (where.id) {
          return Promise.resolve(
            clientEntities.find((item) => item.id === where.id) ?? null,
          );
        }

        if (where.domain) {
          return Promise.resolve(
            clientEntities.find(
              (item) =>
                item.domain.toLowerCase() === where.domain?.toLowerCase(),
            ) ?? null,
          );
        }

        return Promise.resolve(null);
      },
    );

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        ClientsService,
        { provide: PrismaService, useValue: prismaMock },
      ],
    }).compile();

    service = module.get<ClientsService>(ClientsService);
  });

  afterEach(() => {
    jest.clearAllMocks();
  });

  it('should return all clients', async () => {
    const clients = await service.findAll();

    expect(clients).toHaveLength(2);
    expect(clients.map((client) => client.id)).toEqual([
      'brazil-store',
      'europe-store',
    ]);
    expect(clients[0].allowedSuppliers).toEqual(['brazil']);
  });

  it('should resolve client by domain', async () => {
    const client = await service.findByDomain('brazil.localhost');

    expect(client).toMatchObject({
      id: 'brazil-store',
      domain: 'brazil.localhost',
    });
  });

  it('should ignore case when resolving client by domain', async () => {
    const client = await service.findByDomain('EUROPE.LOCALHOST');

    expect(client).toMatchObject({
      id: 'europe-store',
      domain: 'europe.localhost',
      allowedSuppliers: ['europe', 'brazil'],
    });
  });

  it('should find client by id', async () => {
    const client = await service.findById('brazil-store');

    expect(client?.domain).toBe('brazil.localhost');
  });

  it('should return undefined when host is unknown', async () => {
    await expect(
      service.findByDomain('unknown.localhost'),
    ).resolves.toBeUndefined();
    await expect(service.findById('unknown')).resolves.toBeUndefined();
  });
});
