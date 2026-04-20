public without sharing class BookingService {

    public static Booking__c createBooking(
        Id flightId,
        List<PassengerWrapper> passengers
    ) {
        // Get the current community user's contact
        Id contactId = getContactIdForCurrentUser();

        // Decrement seats first to hold them
        FlightService.decrementSeats(flightId, passengers.size());

        // Get flight to compute total amount
        Flight__c flight = FlightService.getFlightById(flightId);
        Decimal totalAmount = calculateTotal(flight, passengers);

        // Create the booking record
        Booking__c booking = new Booking__c(
            Flight__c = flightId,
            Customer__c = contactId,
            Status__c = 'Pending',
            PaymentStatus__c = 'Unpaid',
            TotalAmount__c = totalAmount,
            BookingDate__c = DateTime.now(),
            PassengerCount__c = passengers.size()
        );
        insert booking;

        // Create passenger records
        List<Passenger__c> passengerRecords = buildPassengerRecords(booking.Id, passengers);
        insert passengerRecords;

        return booking;
    }

    public static void cancelBooking(Id bookingId, String reason) {
        Booking__c booking = [
            SELECT Id, Status__c, Flight__c, PassengerCount__c, PaymentStatus__c
            FROM Booking__c
            WHERE Id = :bookingId
            LIMIT 1
        ];

        if (booking.Status__c == 'Cancelled') {
            throw new AuraHandledException('Booking is already cancelled.');
        }
        if (booking.Status__c == 'Completed') {
            throw new AuraHandledException('Completed bookings cannot be cancelled.');
        }

        booking.Status__c = 'Cancelled';
        booking.CancellationReason__c = reason;
        update booking;

        // Restore seats on the flight
        Integer seatCount = booking.PassengerCount__c != null
            ? Integer.valueOf(booking.PassengerCount__c)
            : 1;
        FlightService.incrementSeats(booking.Flight__c, seatCount);
    }

    public static List<Booking__c> getBookingsByContact(Id contactId) {
        return [
            SELECT
                Id, Name, Status__c, PaymentStatus__c,
                TotalAmount__c, BookingDate__c, PassengerCount__c,
                CancellationReason__c,
                Flight__r.FlightNumber__c, Flight__r.AirlineCode__c,
                Flight__r.Origin__c, Flight__r.Destination__c,
                Flight__r.DepartureDateTime__c, Flight__r.ArrivalDateTime__c,
                Flight__r.Status__c
            FROM Booking__c
            WHERE Customer__c = :contactId
            ORDER BY BookingDate__c DESC
            LIMIT 50
        ];
    }

    public static Booking__c getBookingDetails(Id bookingId) {
        return [
            SELECT
                Id, Name, Status__c, PaymentStatus__c,
                TotalAmount__c, BookingDate__c, PassengerCount__c,
                CancellationReason__c,
                Flight__r.FlightNumber__c, Flight__r.AirlineCode__c,
                Flight__r.Origin__c, Flight__r.Destination__c,
                Flight__r.DepartureDateTime__c, Flight__r.ArrivalDateTime__c,
                Flight__r.Price__c, Flight__r.Aircraft__c,
                (SELECT Id, FirstName__c, LastName__c, SeatNumber__c,
                        TicketType__c, PassportNumber__c
                 FROM Passengers__r)
            FROM Booking__c
            WHERE Id = :bookingId
            LIMIT 1
        ];
    }

    // ─── Private Helpers ────────────────────────────────────────────────────

    private static Id getContactIdForCurrentUser() {
        List<User> users = [
            SELECT ContactId FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1
        ];
        if (users.isEmpty() || users[0].ContactId == null) {
            throw new AuraHandledException('You must be logged in as a community user to book flights.');
        }
        return users[0].ContactId;
    }

    private static Decimal calculateTotal(
        Flight__c flight,
        List<PassengerWrapper> passengers
    ) {
        Decimal total = 0;
        for (PassengerWrapper p : passengers) {
            if (p.ticketType == 'Business' && flight.BusinessClassPrice__c != null) {
                total += flight.BusinessClassPrice__c;
            } else if (p.ticketType == 'First Class' && flight.FirstClassPrice__c != null) {
                total += flight.FirstClassPrice__c;
            } else {
                total += flight.Price__c;
            }
        }
        return total;
    }

    private static List<Passenger__c> buildPassengerRecords(
        Id bookingId,
        List<PassengerWrapper> passengers
    ) {
        List<Passenger__c> records = new List<Passenger__c>();
        for (PassengerWrapper p : passengers) {
            Date dob = null;
            if (String.isNotBlank(p.dateOfBirth)) {
                dob = Date.valueOf(p.dateOfBirth);
            }
            records.add(new Passenger__c(
                Booking__c = bookingId,
                Name = p.firstName + ' ' + p.lastName,
                FirstName__c = p.firstName,
                LastName__c = p.lastName,
                PassportNumber__c = p.passportNumber,
                DateOfBirth__c = dob,
                SeatNumber__c = p.seatNumber,
                TicketType__c = p.ticketType,
                Nationality__c = p.nationality,
                Gender__c = p.gender
            ));
        }
        return records;
    }
}
