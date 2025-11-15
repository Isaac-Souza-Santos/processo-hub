import { Test, TestingModule } from '@nestjs/testing';
import { UsersService } from './users.service';
import { PrismaService } from '../database/prisma.service';

const users = [
  {
    id: 'user-1',
    name: 'Paula Admin',
    email: 'paula.admin@example.com',
    passwordHash: 'hash-1',
    roles: ['admin'],
    clientIds: ['brazil-store', 'europe-store'],
  },
  {
    id: 'user-2',
    name: 'Carlos Manager',
    email: 'carlos.manager@example.com',
    passwordHash: 'hash-2',
    roles: ['manager'],
    clientIds: ['brazil-store'],
  },
];

describe('UsersService', () => {
  let service: UsersService;
  const prismaMock = {
    user: {
      findUnique: jest.fn(),
    },
  };

  beforeEach(async () => {
    prismaMock.user.findUnique.mockImplementation(({ where }) => {
      if (where.email) {
        return Promise.resolve(
          users.find(
            (user) => user.email.toLowerCase() === where.email.toLowerCase(),
          ) ?? null,
        );
      }

      if (where.id) {
        return Promise.resolve(
          users.find((user) => user.id === where.id) ?? null,
        );
      }

      return Promise.resolve(null);
    });

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        UsersService,
        { provide: PrismaService, useValue: prismaMock },
      ],
    }).compile();

    service = module.get<UsersService>(UsersService);
  });

  afterEach(() => {
    jest.clearAllMocks();
  });

  it('should find user by email case-insensitively', async () => {
    const user = await service.findByEmail('PAULA.ADMIN@example.com');

    expect(user).toBeDefined();
    expect(user?.id).toEqual('user-1');
  });

  it('should return undefined for unknown email', async () => {
    const user = await service.findByEmail('unknown@example.com');

    expect(user).toBeUndefined();
  });

  it('should find user by id', async () => {
    const user = await service.findById('user-2');

    expect(user).toBeDefined();
    expect(user?.email).toEqual('carlos.manager@example.com');
  });
});
