@IsTest
private class PaymentServiceTest {

    @TestSetup
    static void setup() {
        Account acc = AirlineTestDataFactory.createAccount(true);
        Contact con = AirlineTestDataFactory.createContact(acc, true);
        Flight__c flight = AirlineTestDataFactory.createFlight(true);
        AirlineTestDataFactory.createBooking(flight.Id, con.Id, true);
    }

    @IsTest
    static void testCreatePaymentIntent_createsPendingPayment() {
        Booking__c booking = [SELECT Id, TotalAmount__c FROM Booking__c LIMIT 1];

        Test.startTest();
        String clientSecret = PaymentService.createPaymentIntent(
            booking.TotalAmount__c, 'USD', booking.Id
        );
        Test.stopTest();

        System.assertNotEquals(null, clientSecret, 'Client secret should not be null');
        System.assert(clientSecret.contains('_secret_mock'), 'Should be a mock secret');

        List<Payment__c> payments = [
            SELECT Id, Status__c, Amount__c FROM Payment__c WHERE Booking__c = :booking.Id
        ];
        System.assertEquals(1, payments.size(), 'Should create one payment record');
        System.assertEquals('Pending', payments[0].Status__c);
        System.assertEquals(booking.TotalAmount__c, payments[0].Amount__c);
    }

    @IsTest
    static void testConfirmPayment_updatesBookingAndPayment() {
        Booking__c booking = [SELECT Id, TotalAmount__c FROM Booking__c LIMIT 1];

        Test.startTest();
        String clientSecret = PaymentService.createPaymentIntent(
            booking.TotalAmount__c, 'USD', booking.Id
        );
        Payment__c payment = [
            SELECT StripePaymentIntentId__c FROM Payment__c WHERE Booking__c = :booking.Id LIMIT 1
        ];
        Id paymentId = PaymentService.confirmPayment(payment.StripePaymentIntentId__c, booking.Id);
        Test.stopTest();

        Payment__c confirmedPayment = [SELECT Status__c FROM Payment__c WHERE Id = :paymentId];
        System.assertEquals('Succeeded', confirmedPayment.Status__c);

        Booking__c confirmedBooking = [SELECT Status__c, PaymentStatus__c FROM Booking__c WHERE Id = :booking.Id];
        System.assertEquals('Confirmed', confirmedBooking.Status__c);
        System.assertEquals('Paid', confirmedBooking.PaymentStatus__c);
    }

    @IsTest
    static void testRefundPayment_updatesStatuses() {
        Booking__c booking = [SELECT Id, TotalAmount__c FROM Booking__c LIMIT 1];
        String clientSecret = PaymentService.createPaymentIntent(
            booking.TotalAmount__c, 'USD', booking.Id
        );
        Payment__c payment = [
            SELECT StripePaymentIntentId__c FROM Payment__c WHERE Booking__c = :booking.Id LIMIT 1
        ];
        PaymentService.confirmPayment(payment.StripePaymentIntentId__c, booking.Id);

        Test.startTest();
        PaymentService.refundPayment(booking.Id);
        Test.stopTest();

        Payment__c refundedPayment = [SELECT Status__c FROM Payment__c WHERE Booking__c = :booking.Id];
        System.assertEquals('Refunded', refundedPayment.Status__c);

        Booking__c refundedBooking = [SELECT PaymentStatus__c FROM Booking__c WHERE Id = :booking.Id];
        System.assertEquals('Refunded', refundedBooking.PaymentStatus__c);
    }
}
