const { v4: uuidv4 } = require('uuid');
const { Payment, Booking, PaymentStatus, BookingStatus } = require('../models');
const ApiError = require('../utils/ApiError');

class PaymentService {
  async createSession(data) {
    const { bookingId, amount, paymentMethod, returnUrl } = data;

    const existingPayment = await Payment.findOne({
      where: { bookingId, status: PaymentStatus.SUCCESS },
    });

    if (existingPayment) {
      throw new ApiError(400, 'تم دفع هذا الحجز مسبقاً');
    }

    const payment = await Payment.create({
      bookingId,
      amount,
      paymentMethod: paymentMethod || 'card',
      gateway: 'mock',
      status: PaymentStatus.PENDING,
    });

    // Mock payment session
    return {
      sessionId: `mock_session_${uuidv4()}`,
      paymentId: payment.id,
      amount: payment.amount,
      currency: payment.currency,
      gateway: 'mock',
      redirectUrl: returnUrl ? `${returnUrl}?paymentId=${payment.id}` : null,
      expiresAt: new Date(Date.now() + 30 * 60 * 1000).toISOString(),
    };
  }

  async confirm(data) {
    const { paymentId, mockStatus = 'success' } = data;

    const payment = await Payment.findByPk(paymentId);
    if (!payment) {
      throw new ApiError(404, 'الدفعة غير موجودة');
    }

    if (payment.status !== PaymentStatus.PENDING) {
      throw new ApiError(400, 'لا يمكن تأكيد هذه الدفعة');
    }

    const success = mockStatus !== 'failed';

    payment.status = success ? PaymentStatus.SUCCESS : PaymentStatus.FAILED;
    payment.gatewayTransactionId = success ? `mock_txn_${uuidv4()}` : null;
    payment.paidAt = success ? new Date() : null;
    payment.gatewayResponse = { mock: true, status: mockStatus };

    await payment.save();

    // Update booking status if payment successful
    if (success) {
      await Booking.update(
        { status: BookingStatus.PAID },
        { where: { id: payment.bookingId } }
      );
    }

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

  async getStatus(bookingId) {
    const payment = await Payment.findOne({
      where: { bookingId },
      order: [['created_at', 'DESC']],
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

  async refund(paymentId) {
    const payment = await Payment.findByPk(paymentId);
    if (!payment) {
      throw new ApiError(404, 'الدفعة غير موجودة');
    }

    if (payment.status !== PaymentStatus.SUCCESS) {
      throw new ApiError(400, 'لا يمكن استرداد هذه الدفعة');
    }

    payment.status = PaymentStatus.REFUNDED;
    await payment.save();

    // Update booking status
    await Booking.update(
      { status: BookingStatus.CANCELLED },
      { where: { id: payment.bookingId } }
    );

    return {
      success: true,
      payment: {
        id: payment.id,
        status: payment.status,
      },
    };
  }

  async handleWebhook(data) {
    console.log('Webhook received:', data);
    return { received: true };
  }
}

module.exports = new PaymentService();
