import { UserRole } from '../../users/users.service';

export class AuthUserDto {
  id: string;
  name: string;
  email: string;
  roles: UserRole[];
  clientIds: string[];
}

export class AuthResponseDto {
  accessToken: string;
  refreshToken: string;
  user: AuthUserDto;
}


