import {
  Controller,
  Get,
  Post,
  Body,
  Param,
  Headers,
  Inject,
  UnauthorizedException,
} from '@nestjs/common';
import { ClientProxy } from '@nestjs/microservices';
import { firstValueFrom, timeout } from 'rxjs';

@Controller('payments')
export class PaymentGatewayController {
  constructor(
    @Inject('PAYMENT_SERVICE') private readonly paymentClient: ClientProxy,
    @Inject('AUTH_SERVICE') private readonly authClient: ClientProxy,
  ) {}

  @Post('create-session')
  async createPaymentSession(
    @Headers('authorization') authHeader: string,
    @Body() dto: any,
  ) {
    const user = await this.validateAndGetUser(authHeader);
    return firstValueFrom(
      this.paymentClient
        .send('payment.create_session', { ...dto, userId: user.id })
        .pipe(timeout(10000)),
    );
  }

  @Post('confirm')
  async confirmPayment(
    @Headers('authorization') authHeader: string,
    @Body() dto: any,
  ) {
    const user = await this.validateAndGetUser(authHeader);
    return firstValueFrom(
      this.paymentClient
        .send('payment.confirm', { ...dto, userId: user.id })
        .pipe(timeout(10000)),
    );
  }

  @Get(':bookingId')
  async getPaymentStatus(
    @Headers('authorization') authHeader: string,
    @Param('bookingId') bookingId: string,
  ) {
    const user = await this.validateAndGetUser(authHeader);
    return firstValueFrom(
      this.paymentClient
        .send('payment.get_status', { bookingId, userId: user.id })
        .pipe(timeout(10000)),
    );
  }

  @Post('webhook')
  async handleWebhook(@Body() dto: any) {
    return firstValueFrom(
      this.paymentClient.send('payment.webhook', dto).pipe(timeout(10000)),
    );
  }

  private async validateAndGetUser(authHeader: string): Promise<any> {
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      throw new UnauthorizedException('رمز الوصول مطلوب');
    }

    const token = authHeader.substring(7);
    const validation = await firstValueFrom(
      this.authClient
        .send('auth.validate_token', { token })
        .pipe(timeout(5000)),
    );

    if (!validation.valid) {
      throw new UnauthorizedException('غير مصرح لك بالوصول');
    }

    return validation.user;
  }
}
