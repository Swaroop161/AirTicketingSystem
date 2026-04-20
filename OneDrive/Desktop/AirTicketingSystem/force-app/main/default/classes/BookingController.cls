public without sharing class BookingController {

    @AuraEnabled
    public static Map<String, Object> initiateBooking(
        Id flightId,
        String passengersJson
    ) {
        try {
            List<PassengerWrapper> passengers = (List<PassengerWrapper>)
                JSON.deserialize(passengersJson, List<PassengerWrapper>.class);

            if (passengers == null || passengers.isEmpty()) {
                throw new AuraHandledException('At least one passenger is required.');
            }

            Booking__c booking = BookingService.createBooking(flightId, passengers);

            return new Map<String, Object>{
                'bookingId'  => booking.Id,
                'bookingRef' => booking.Name,
                'totalAmount' => booking.TotalAmount__c
            };
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw new AuraHandledException('Booking failed: ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static List<Booking__c> getMyBookings() {
        try {
            List<User> users = [
                SELECT ContactId FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1
            ];
            if (users.isEmpty() || users[0].ContactId == null) {
                return new List<Booking__c>();
            }
            return BookingService.getBookingsByContact(users[0].ContactId);
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving bookings: ' + e.getMessage());
        }
    }

    @AuraEnabled(cacheable=true)
    public static Booking__c getBookingDetails(Id bookingId) {
        try {
            return BookingService.getBookingDetails(bookingId);
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving booking: ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static String cancelBooking(Id bookingId, String reason) {
        try {
            BookingService.cancelBooking(bookingId, reason);
            return 'Booking cancelled successfully.';
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw new AuraHandledException('Cancellation failed: ' + e.getMessage());
        }
    }
}
