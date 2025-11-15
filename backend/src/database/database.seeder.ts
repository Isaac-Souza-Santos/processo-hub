import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import { PrismaService } from './prisma.service';

@Injectable()
export class DatabaseSeeder implements OnModuleInit {
  private readonly logger = new Logger(DatabaseSeeder.name);
  private seeded = false;

  constructor(private readonly prisma: PrismaService) {}

  async onModuleInit(): Promise<void> {
    if (this.seeded) {
      return;
    }

    await this.seed();
    this.seeded = true;
  }

  private async seed(): Promise<void> {
    const clients = [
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
        allowedSuppliers: ['europe'],
      },
    ];

    for (const client of clients) {
      const normalizedDomain = client.domain.toLowerCase();

      await this.prisma.client.upsert({
        where: { id: client.id },
        update: {
          name: client.name,
          domain: normalizedDomain,
          theme: client.theme,
          allowedSuppliers: client.allowedSuppliers,
        },
        create: {
          ...client,
          domain: normalizedDomain,
        },
      });
    }

    const users = [
      {
        id: 'user-1',
        name: 'Paula Admin',
        email: 'paula.admin@example.com',
        passwordHash:
          '$2b$10$0HignTVqRGWjI5ADZdxsP.H23s56nYRgIIE/1l9QwsXiqBqCgPeDC',
        roles: ['admin'],
        clientIds: ['brazil-store'],
      },
      {
        id: 'user-2',
        name: 'Carlos Manager',
        email: 'carlos.manager@example.com',
        passwordHash:
          '$2b$10$bup1tMZD7KzGXCsiJ5eSjeDVpTReOqbDSHucPHq7DwcUD4INUo132',
        roles: ['manager'],
        clientIds: ['brazil-store'],
      },
      {
        id: 'user-3',
        name: 'Helena Admin',
        email: 'helena.admin@example.com',
        passwordHash:
          '$2b$10$0HignTVqRGWjI5ADZdxsP.H23s56nYRgIIE/1l9QwsXiqBqCgPeDC',
        roles: ['admin'],
        clientIds: ['europe-store'],
      },
    ];

    for (const user of users) {
      const normalizedEmail = user.email.toLowerCase();

      await this.prisma.user.upsert({
        where: { id: user.id },
        update: {
          name: user.name,
          email: normalizedEmail,
          passwordHash: user.passwordHash,
          roles: user.roles,
          clientIds: user.clientIds,
        },
        create: {
          ...user,
          email: normalizedEmail,
        },
      });
    }

    this.logger.log('Database seeded successfully');
  }
}
