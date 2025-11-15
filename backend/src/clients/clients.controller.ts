import { Controller, Get, Headers, NotFoundException } from '@nestjs/common';
import { ApiOperation, ApiTags } from '@nestjs/swagger';
import { ClientsService, ClientDescriptor } from './clients.service';

@ApiTags('Clients')
@Controller('clients')
export class ClientsController {
  constructor(private readonly clientsService: ClientsService) {}

  @Get()
  @ApiOperation({ summary: 'Listar todos os clientes configurados' })
  async listClients(): Promise<ClientDescriptor[]> {
    return this.clientsService.findAll();
  }

  @Get('current')
  @ApiOperation({
    summary:
      'Resolver o cliente com base no cabeçalho Host (domínio whitelabel)',
  })
  async getCurrentClient(
    @Headers('host') hostHeader?: string,
  ): Promise<ClientDescriptor> {
    if (!hostHeader) {
      throw new NotFoundException('Host header is required to resolve client');
    }

    const hostname = hostHeader.split(':')[0];
    const client = await this.clientsService.findByDomain(hostname);

    if (!client) {
      throw new NotFoundException(
        `No client configuration found for host ${hostname}`,
      );
    }

    return client;
  }
}
