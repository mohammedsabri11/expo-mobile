import {
  Controller,
  Post,
  Get,
  Put,
  Body,
  Param,
  Query,
  Headers,
  Inject,
  HttpCode,
  HttpStatus,
  UnauthorizedException,
} from '@nestjs/common';
import { ClientProxy } from '@nestjs/microservices';
import { firstValueFrom, timeout } from 'rxjs';

@Controller('auth')
export class AuthGatewayController {
  constructor(
    @Inject('AUTH_SERVICE') private readonly authClient: ClientProxy,
  ) {}

  @Post('register')
  async register(@Body() dto: any) {
    return firstValueFrom(
      this.authClient.send('auth.register', dto).pipe(timeout(10000)),
    );
  }

  @Post('login')
  @HttpCode(HttpStatus.OK)
  async login(@Body() dto: any) {
    return firstValueFrom(
      this.authClient.send('auth.login', dto).pipe(timeout(10000)),
    );
  }

  @Post('refresh')
  @HttpCode(HttpStatus.OK)
  async refresh(@Body() dto: { refreshToken: string }) {
    return firstValueFrom(
      this.authClient.send('auth.refresh', dto).pipe(timeout(10000)),
    );
  }

  @Get('profile')
  async getProfile(@Headers('authorization') authHeader: string) {
    const token = this.extractToken(authHeader);
    const validation = await this.validateToken(token);

    if (!validation.valid) {
      throw new UnauthorizedException('غير مصرح لك بالوصول');
    }

    return firstValueFrom(
      this.authClient
        .send('auth.get_user', { userId: validation.user.id })
        .pipe(timeout(10000)),
    );
  }

  @Put('profile')
  async updateProfile(
    @Headers('authorization') authHeader: string,
    @Body() dto: any,
  ) {
    const token = this.extractToken(authHeader);
    const validation = await this.validateToken(token);

    if (!validation.valid) {
      throw new UnauthorizedException('غير مصرح لك بالوصول');
    }

    return firstValueFrom(
      this.authClient
        .send('auth.update_profile', { userId: validation.user.id, dto })
        .pipe(timeout(10000)),
    );
  }

  @Post('kyb')
  async submitKyb(
    @Headers('authorization') authHeader: string,
    @Body() dto: any,
  ) {
    const token = this.extractToken(authHeader);
    const validation = await this.validateToken(token);

    if (!validation.valid) {
      throw new UnauthorizedException('غير مصرح لك بالوصول');
    }

    return firstValueFrom(
      this.authClient
        .send('auth.submit_kyb', { userId: validation.user.id, dto })
        .pipe(timeout(10000)),
    );
  }

  private extractToken(authHeader: string): string {
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      throw new UnauthorizedException('رمز الوصول مطلوب');
    }
    return authHeader.substring(7);
  }

  private async validateToken(token: string): Promise<any> {
    return firstValueFrom(
      this.authClient
        .send('auth.validate_token', { token })
        .pipe(timeout(5000)),
    );
  }
}
