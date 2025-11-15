import { Injectable } from '@nestjs/common';
import { Client as ClientModel } from '@prisma/client';
import { PrismaService } from '../database/prisma.service';
import { SupplierCode } from '../suppliers/suppliers.types';
import { ApiProperty } from '@nestjs/swagger';

export class ClientDescriptor {
  @ApiProperty({ example: 'brazil-store' })
  id: string;
  @ApiProperty({ example: 'Brazil Store' })
  name: string;
  @ApiProperty({ example: 'brazil.localhost' })
  domain: string;
  @ApiProperty({ example: 'tropical' })
  theme: string;
  @ApiProperty({ type: [String], enum: ['brazil', 'europe'] })
  allowedSuppliers: SupplierCode[];
}

@Injectable()
export class ClientsService {
  constructor(private readonly prisma: PrismaService) {}

  async findAll(): Promise<ClientDescriptor[]> {
    const clients = await this.prisma.client.findMany({
      orderBy: { name: 'asc' },
    });

    return clients.map((client: ClientModel) => this.toDescriptor(client));
  }

  async findById(id: string): Promise<ClientDescriptor | undefined> {
    const client = await this.prisma.client.findUnique({
      where: { id },
    });

    return client ? this.toDescriptor(client) : undefined;
  }

  async findByDomain(domain: string): Promise<ClientDescriptor | undefined> {
    const client = await this.prisma.client.findUnique({
      where: { domain: domain.toLowerCase() },
    });

    return client ? this.toDescriptor(client) : undefined;
  }

  private toDescriptor(client: ClientModel): ClientDescriptor {
    const allowedSuppliers = Array.isArray(client.allowedSuppliers)
      ? (client.allowedSuppliers as SupplierCode[])
      : [];

    return {
      id: client.id,
      name: client.name,
      domain: client.domain,
      theme: client.theme,
      allowedSuppliers,
    };
  }
}
