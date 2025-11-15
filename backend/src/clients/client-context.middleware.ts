import { Injectable, NestMiddleware } from '@nestjs/common';
import { NextFunction, Response } from 'express';
import { ClientsService } from './clients.service';
import { RequestWithClient } from './client-request.type';

@Injectable()
export class ClientContextMiddleware implements NestMiddleware {
  constructor(private readonly clientsService: ClientsService) {}

  async use(
    req: RequestWithClient,
    _res: Response,
    next: NextFunction,
  ): Promise<void> {
    const hostHeader = req.headers.host;
    const host = hostHeader?.split(':')[0];

    if (host) {
      const client = await this.clientsService.findByDomain(host);
      if (client) {
        req.client = client;
      }
    }

    const clientIdQuery = req.query['clientId'];
    if (!req.client && typeof clientIdQuery === 'string') {
      const client = await this.clientsService.findById(clientIdQuery);
      if (client) {
        req.client = client;
      }
    }

    next();
  }
}
