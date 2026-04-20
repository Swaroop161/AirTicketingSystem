public without sharing class PaymentController {

    @AuraEnabled
    public static String createPaymentIntent(Decimal amount, Id bookingId) {
        try {
            if (amount == null || amount <= 0) {
                throw new AuraHandledException('Invalid payment amount.');
            }
            // Returns a mock client secret for the frontend payment form
            return PaymentService.createPaymentIntent(amount, 'USD', bookingId);
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw new AuraHandledException('Payment initialization failed: ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static Map<String, Object> confirmPayment(
        String paymentIntentId,
        Id bookingId
    ) {
        try {
            Id paymentId = PaymentService.confirmPayment(paymentIntentId, bookingId);
            Booking__c booking = [
                SELECT Id, Name, Status__c, TotalAmount__c
                FROM Booking__c WHERE Id = :bookingId LIMIT 1
            ];
            return new Map<String, Object>{
                'paymentId'  => paymentId,
                'bookingRef' => booking.Name,
                'status'     => booking.Status__c,
                'totalAmount' => booking.TotalAmount__c
            };
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw new AuraHandledException('Payment confirmation failed: ' + e.getMessage());
        }
    }
}
