import { IsString, IsUUID, IsOptional, IsEnum, IsNumber } from 'class-validator';
import { PaymentStatus, PaymentGateway } from '../enums';

export class CreatePaymentSessionDto {
  @IsUUID()
  bookingId: string;

  @IsEnum(PaymentGateway)
  @IsOptional()
  gateway?: PaymentGateway = PaymentGateway.MOCK;

  @IsString()
  @IsOptional()
  paymentMethod?: string; // 'card', 'mada', 'apple_pay'

  @IsString()
  @IsOptional()
  returnUrl?: string;
}

export class ConfirmPaymentDto {
  @IsUUID()
  paymentId: string;

  @IsString()
  @IsOptional()
  gatewayTransactionId?: string;

  // For mock payments
  @IsEnum(['success', 'failed'])
  @IsOptional()
  mockStatus?: 'success' | 'failed';
}

export class PaymentWebhookDto {
  @IsString()
  gateway: string;

  @IsString()
  transactionId: string;

  @IsEnum(['success', 'failed', 'refunded'])
  status: 'success' | 'failed' | 'refunded';

  @IsNumber()
  @IsOptional()
  amount?: number;

  @IsString()
  @IsOptional()
  currency?: string;

  metadata?: Record<string, unknown>;
}

export class PaymentResponseDto {
  id: string;
  bookingId: string;
  amount: number;
  currency: string;
  status: PaymentStatus;
  gateway: PaymentGateway;
  paymentMethod?: string;
  gatewayTransactionId?: string;
  paidAt?: string;
  createdAt: string;
}

export class PaymentSessionResponseDto {
  sessionId: string;
  paymentId: string;
  amount: number;
  currency: string;
  gateway: PaymentGateway;
  redirectUrl?: string; // For redirect-based payments
  clientSecret?: string; // For Stripe Elements
  expiresAt: string;
}

export class InvoiceResponseDto {
  id: string;
  bookingId: string;
  invoiceNumber: string;
  subtotal: number;
  vatAmount: number;
  total: number;
  pdfUrl?: string;
  issuedAt: string;
}
