import { Request } from 'express';
import { ClientDescriptor } from './clients.service';

export interface RequestWithClient extends Request {
  client?: ClientDescriptor;
}


