/**
 * PaymentService — Mock payment processor for development/testing.
 *
 * In production, replace generateMockPaymentIntentId() and the confirm
 * logic with real Stripe REST API callouts via Named Credential 'Stripe_API'.
 *
 * Mock behavior:
 *   - createPaymentIntent  → returns a fake pi_XXXX client secret instantly
 *   - confirmPayment       → always succeeds, marks booking Confirmed + Paid
 */
public without sharing class PaymentService {

    // ─── Public API ──────────────────────────────────────────────────────────

    /**
     * Create a payment intent for the given booking.
     * Returns a client secret string the LWC passes to the payment form.
     */
    public static String createPaymentIntent(
        Decimal amount,
        String currencyCode,
        Id bookingId
    ) {
        String mockIntentId = generateMockPaymentIntentId();
        String mockClientSecret = mockIntentId + '_secret_mock';

        Payment__c payment = new Payment__c(
            Booking__c = bookingId,
            StripePaymentIntentId__c = mockIntentId,
            StripeClientSecret__c = mockClientSecret,
            Amount__c = amount,
            Currency__c = currencyCode.toUpperCase(),
            Status__c = 'Pending'
        );
        insert payment;

        return mockClientSecret;
    }

    /**
     * Confirm a payment after the customer submits card details.
     * In mock mode, any non-blank paymentIntentId is accepted as success.
     * Returns the Payment__c Id on success.
     */
    public static Id confirmPayment(String paymentIntentId, Id bookingId) {
        if (String.isBlank(paymentIntentId)) {
            throw new AuraHandledException('Invalid payment intent.');
        }

        // Find the pending payment record
        List<Payment__c> payments = [
            SELECT Id, Status__c, Amount__c
            FROM Payment__c
            WHERE StripePaymentIntentId__c = :paymentIntentId
              AND Booking__c = :bookingId
            LIMIT 1
        ];

        if (payments.isEmpty()) {
            throw new AuraHandledException('Payment record not found.');
        }

        Payment__c payment = payments[0];
        payment.Status__c = 'Succeeded';
        payment.PaymentDate__c = DateTime.now();
        update payment;

        // Promote booking to Confirmed + Paid
        Booking__c booking = new Booking__c(
            Id = bookingId,
            Status__c = 'Confirmed',
            PaymentStatus__c = 'Paid'
        );
        update booking;

        return payment.Id;
    }

    /**
     * Refund a payment — sets status to Refunded on both Payment and Booking.
     */
    public static void refundPayment(Id bookingId) {
        List<Payment__c> payments = [
            SELECT Id, Status__c
            FROM Payment__c
            WHERE Booking__c = :bookingId
              AND Status__c = 'Succeeded'
            LIMIT 1
        ];
        if (!payments.isEmpty()) {
            payments[0].Status__c = 'Refunded';
            update payments[0];
        }

        Booking__c booking = new Booking__c(
            Id = bookingId,
            PaymentStatus__c = 'Refunded'
        );
        update booking;
    }

    // ─── Private Helpers ─────────────────────────────────────────────────────

    /**
     * Generates a mock Stripe-style Payment Intent ID.
     * Format: pi_ followed by 24 random alphanumeric chars.
     */
    private static String generateMockPaymentIntentId() {
        String chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
        String result = 'pi_mock_';
        Integer len = chars.length();
        for (Integer i = 0; i < 16; i++) {
            Integer idx = Math.mod(Math.abs(Crypto.getRandomInteger()), len);
            result += chars.substring(idx, idx + 1);
        }
        return result;
    }
}
