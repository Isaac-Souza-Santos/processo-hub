import { INestApplication, ValidationPipe } from '@nestjs/common';
import { Test, TestingModule } from '@nestjs/testing';
import request from 'supertest';
import nock from 'nock';
import { App } from 'supertest/types';
import { AppModule } from './../src/app.module';
import { PrismaService } from '../src/database/prisma.service';

interface ClientResponse {
  id: string;
  name: string;
  domain: string;
  theme: string;
  allowedSuppliers: string[];
}

interface AuthUserResponse {
  id: string;
  name: string;
  email: string;
  roles: string[];
  clientIds: string[];
}

interface AuthResponse {
  accessToken: string;
  refreshToken: string;
  user: AuthUserResponse;
}

interface CatalogItemResponse {
  id: string;
  name: string;
  description: string;
  price: number;
  supplier: string;
  image: string;
}

interface CatalogResponse {
  items: CatalogItemResponse[];
  total: number;
}

describe('E2E API', () => {
  let app: INestApplication<App>;
  let prisma: PrismaService;

  beforeAll(async () => {
    nock.disableNetConnect();
    nock.enableNetConnect('127.0.0.1');

    const baseUrl = 'http://616d6bdb6dacbb001794ca17.mockapi.io';

    nock(baseUrl)
      .persist()
      .get('/devnology/brazilian_provider')
      .reply(200, [
        {
          id: '1',
          name: 'Café Brasil',
          description: 'Coffee beans',
          price: 10.5,
          image: 'brazil.jpg',
        },
        {
          id: '2',
          name: 'Açaí Bowl',
          description: 'Frozen acai',
          price: 15.75,
          image: 'acai.jpg',
        },
      ]);

    nock(baseUrl)
      .persist()
      .get('/devnology/european_provider')
      .reply(200, [
        {
          id: '10',
          name: 'Cheese Europe',
          description: 'Cheese',
          price: 25.35,
          image: 'cheese.jpg',
        },
        {
          id: '20',
          name: 'Wine Europe',
          description: 'Wine',
          price: 56.78,
          image: 'wine.jpg',
        },
      ]);

    const moduleFixture: TestingModule = await Test.createTestingModule({
      imports: [AppModule],
    }).compile();

    app = moduleFixture.createNestApplication();
    prisma = moduleFixture.get(PrismaService);
    app.useGlobalPipes(
      new ValidationPipe({
        whitelist: true,
        transform: true,
        forbidNonWhitelisted: true,
        transformOptions: { enableImplicitConversion: true },
      }),
    );
    await app.init();

    await prisma.clearRefreshTokens();
  });

  afterAll(async () => {
    await app.close();
    nock.cleanAll();
    nock.enableNetConnect();
  });

  it('GET /clients should list all clients', async () => {
    const response = await request(app.getHttpServer()).get('/clients');
    const clients = response.body as ClientResponse[];

    expect(response.status).toBe(200);
    expect(clients).toHaveLength(2);
    expect(clients[0]?.id).toBe('brazil-store');
  });

  it('GET /clients/current should resolve client from host header', async () => {
    const response = await request(app.getHttpServer())
      .get('/clients/current')
      .set('host', 'europe.localhost');

    const client = response.body as ClientResponse;

    expect(response.status).toBe(200);
    expect(client).toMatchObject({
      id: 'europe-store',
      domain: 'europe.localhost',
    });
  });

  it('GET /clients/current should return 404 for unknown host', async () => {
    const response = await request(app.getHttpServer())
      .get('/clients/current')
      .set('host', 'unknown.localhost');

    expect(response.status).toBe(404);
    const body = response.body as { message?: string };
    expect(body.message).toBe(
      'No client configuration found for host unknown.localhost',
    );
  });
  it('POST /auth/login should authenticate valid users', async () => {
    const response = await request(app.getHttpServer())
      .post('/auth/login')
      .send({
        email: 'paula.admin@example.com',
        password: 'Admin#123',
      });

    const body = response.body as AuthResponse;

    expect(response.status).toBe(200);
    expect(body).toMatchObject({
      user: {
        email: 'paula.admin@example.com',
        roles: ['admin'],
      },
    });
    expect(body.accessToken).toBeDefined();
    expect(body.refreshToken).toBeDefined();
  });

  it('POST /auth/login should reject invalid credentials', async () => {
    const response = await request(app.getHttpServer())
      .post('/auth/login')
      .send({
        email: 'paula.admin@example.com',
        password: 'wrong-password',
      });

    expect(response.status).toBe(401);
  });

  it('POST /auth/refresh should issue new tokens', async () => {
    const loginResponse = await request(app.getHttpServer())
      .post('/auth/login')
      .send({
        email: 'carlos.manager@example.com',
        password: 'Manager#123',
      });
    const loginBody = loginResponse.body as AuthResponse;

    const refreshResponse = await request(app.getHttpServer())
      .post('/auth/refresh')
      .send({ refreshToken: loginBody.refreshToken });

    const refreshBody = refreshResponse.body as AuthResponse;

    expect(refreshResponse.status).toBe(200);
    expect(refreshBody.user.email).toBe('carlos.manager@example.com');
    expect(refreshBody.accessToken).toBeDefined();
    expect(refreshBody.refreshToken).toBeDefined();
    expect(refreshBody.refreshToken).not.toEqual(loginBody.refreshToken);
  });

  it('GET /auth/me should return current user when authenticated', async () => {
    const loginResponse = await request(app.getHttpServer())
      .post('/auth/login')
      .send({
        email: 'paula.admin@example.com',
        password: 'Admin#123',
      });
    const loginBody = loginResponse.body as AuthResponse;

    const meResponse = await request(app.getHttpServer())
      .get('/auth/me')
      .set('Authorization', `Bearer ${loginBody.accessToken}`);

    const meBody = meResponse.body as AuthUserResponse;

    expect(meResponse.status).toBe(200);
    expect(meBody).toMatchObject({
      email: 'paula.admin@example.com',
      roles: ['admin'],
    });
  });

  it('GET /catalog/products should merge supplier data respecting client scope', async () => {
    const response = await request(app.getHttpServer())
      .get('/catalog/products')
      .query({ clientId: 'europe-store' });

    const body = response.body as CatalogResponse;

    expect(response.status).toBe(200);
    expect(body.total).toBe(4);
    expect(body.items[0]).toHaveProperty('supplier');
    expect(
      body.items.every((item) => ['brazil', 'europe'].includes(item.supplier)),
    ).toBe(true);
  });

  it('GET /catalog/products should filter by supplier and search', async () => {
    const response = await request(app.getHttpServer())
      .get('/catalog/products')
      .query({
        clientId: 'europe-store',
        supplier: 'brazil',
        search: 'açaí',
      });

    const body = response.body as CatalogResponse;

    expect(response.status).toBe(200);
    expect(body.total).toBe(1);
    expect(body.items[0]).toMatchObject({
      name: 'Açaí Bowl',
      supplier: 'brazil',
    });
  });

  it('GET /catalog/products should paginate results', async () => {
    const response = await request(app.getHttpServer())
      .get('/catalog/products')
      .query({
        clientId: 'europe-store',
        page: 2,
        pageSize: 2,
      });

    const body = response.body as CatalogResponse;

    expect(response.status).toBe(200);
    expect(body.items).toHaveLength(2);
    expect(body.items[0]?.id).toMatch(/europe:/);
  });
});
