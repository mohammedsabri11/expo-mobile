import { Controller } from '@nestjs/common';
import { MessagePattern, Payload } from '@nestjs/microservices';
import { PaymentsService } from './payments.service';

@Controller()
export class PaymentsController {
  constructor(private readonly paymentsService: PaymentsService) {}

  @MessagePattern('payment.create_session')
  async createSession(@Payload() dto: any) {
    return this.paymentsService.createSession(dto);
  }

  @MessagePattern('payment.confirm')
  async confirm(@Payload() dto: any) {
    return this.paymentsService.confirm(dto);
  }

  @MessagePattern('payment.get_status')
  async getStatus(@Payload() data: { bookingId: string }) {
    return this.paymentsService.getStatus(data.bookingId);
  }

  @MessagePattern('payment.webhook')
  async handleWebhook(@Payload() dto: any) {
    return this.paymentsService.handleWebhook(dto);
  }
}
