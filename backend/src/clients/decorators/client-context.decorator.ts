import { createParamDecorator, ExecutionContext } from '@nestjs/common';
import { RequestWithClient } from '../client-request.type';

export const ClientContext = createParamDecorator(
  (_data: unknown, ctx: ExecutionContext) => {
    const request = ctx.switchToHttp().getRequest<RequestWithClient>();
    return request.client;
  },
);
