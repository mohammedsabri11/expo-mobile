import { Injectable, NotFoundException, BadRequestException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { v4 as uuidv4 } from 'uuid';
import { Payment, PaymentStatus } from './entities/payment.entity';

@Injectable()
export class PaymentsService {
  constructor(
    @InjectRepository(Payment)
    private readonly paymentRepository: Repository<Payment>,
  ) {}

  async createSession(dto: { bookingId: string; amount: number; paymentMethod?: string; returnUrl?: string }) {
    const existingPayment = await this.paymentRepository.findOne({
      where: { bookingId: dto.bookingId, status: PaymentStatus.SUCCESS },
    });

    if (existingPayment) {
      throw new BadRequestException('تم دفع هذا الحجز مسبقاً');
    }

    const payment = this.paymentRepository.create({
      bookingId: dto.bookingId,
      amount: dto.amount,
      paymentMethod: dto.paymentMethod || 'card',
      gateway: 'mock',
      status: PaymentStatus.PENDING,
    });

    await this.paymentRepository.save(payment);

    // Mock payment session
    return {
      sessionId: `mock_session_${uuidv4()}`,
      paymentId: payment.id,
      amount: payment.amount,
      currency: payment.currency,
      gateway: 'mock',
      redirectUrl: dto.returnUrl ? `${dto.returnUrl}?paymentId=${payment.id}` : null,
      expiresAt: new Date(Date.now() + 30 * 60 * 1000).toISOString(), // 30 minutes
    };
  }

  async confirm(dto: { paymentId: string; mockStatus?: 'success' | 'failed' }) {
    const payment = await this.paymentRepository.findOne({ where: { id: dto.paymentId } });

    if (!payment) {
      throw new NotFoundException('الدفعة غير موجودة');
    }

    if (payment.status !== PaymentStatus.PENDING) {
      throw new BadRequestException('لا يمكن تأكيد هذه الدفعة');
    }

    // Mock payment confirmation
    const success = dto.mockStatus !== 'failed';

    payment.status = success ? PaymentStatus.SUCCESS : PaymentStatus.FAILED;
    payment.gatewayTransactionId = success ? `mock_txn_${uuidv4()}` : null;
    payment.paidAt = success ? new Date() : null;
    payment.gatewayResponse = { mock: true, status: dto.mockStatus || 'success' };

    await this.paymentRepository.save(payment);

    return {
      success,
      payment: {
        id: payment.id,
        bookingId: payment.bookingId,
        amount: payment.amount,
        status: payment.status,
        paidAt: payment.paidAt,
      },
    };
  }

  async getStatus(bookingId: string) {
    const payment = await this.paymentRepository.findOne({
      where: { bookingId },
      order: { createdAt: 'DESC' },
    });

    if (!payment) {
      return { paid: false, payment: null };
    }

    return {
      paid: payment.status === PaymentStatus.SUCCESS,
      payment: {
        id: payment.id,
        amount: payment.amount,
        status: payment.status,
        paidAt: payment.paidAt,
        transactionId: payment.gatewayTransactionId,
      },
    };
  }

  async handleWebhook(dto: { gateway: string; transactionId: string; status: string }) {
    // Mock webhook handler - in real implementation, verify signature and update payment
    console.log('Webhook received:', dto);
    return { received: true };
  }
}
