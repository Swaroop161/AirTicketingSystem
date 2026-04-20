@IsTest
public class AirlineTestDataFactory {

    public static Flight__c createFlight(Boolean doInsert) {
        Flight__c flight = new Flight__c(
            Name = 'Test Flight',
            Origin__c = 'New York',
            Destination__c = 'London',
            AirlineCode__c = 'AA',
            FlightNumber__c = 'AA100',
            DepartureDateTime__c = DateTime.now().addDays(7),
            ArrivalDateTime__c = DateTime.now().addDays(7).addHours(8),
            TotalSeats__c = 200,
            AvailableSeats__c = 150,
            Price__c = 500.00,
            BusinessClassPrice__c = 1200.00,
            FirstClassPrice__c = 2500.00,
            Status__c = 'Scheduled'
        );
        if (doInsert) insert flight;
        return flight;
    }

    public static Account createAccount(Boolean doInsert) {
        Account acc = new Account(Name = 'Test Customer Account');
        if (doInsert) insert acc;
        return acc;
    }

    public static Contact createContact(Account acc, Boolean doInsert) {
        Contact c = new Contact(
            FirstName = 'John',
            LastName = 'Doe',
            Email = 'john.doe@test.com',
            Phone = '+1234567890',
            AccountId = acc.Id
        );
        if (doInsert) insert c;
        return c;
    }

    public static Booking__c createBooking(
        Id flightId,
        Id contactId,
        Boolean doInsert
    ) {
        Booking__c booking = new Booking__c(
            Flight__c = flightId,
            Customer__c = contactId,
            Status__c = 'Pending',
            PaymentStatus__c = 'Unpaid',
            TotalAmount__c = 500.00,
            BookingDate__c = DateTime.now(),
            PassengerCount__c = 1
        );
        if (doInsert) insert booking;
        return booking;
    }

    public static Passenger__c createPassenger(Id bookingId, Boolean doInsert) {
        Passenger__c p = new Passenger__c(
            Booking__c = bookingId,
            Name = 'John Doe',
            FirstName__c = 'John',
            LastName__c = 'Doe',
            TicketType__c = 'Economy',
            SeatNumber__c = '12A'
        );
        if (doInsert) insert p;
        return p;
    }

    public static List<PassengerWrapper> createPassengerWrappers(Integer count) {
        List<PassengerWrapper> wrappers = new List<PassengerWrapper>();
        for (Integer i = 1; i <= count; i++) {
            PassengerWrapper pw = new PassengerWrapper();
            pw.firstName = 'Passenger';
            pw.lastName = 'Test' + i;
            pw.ticketType = 'Economy';
            pw.seatNumber = String.valueOf(i) + 'A';
            wrappers.add(pw);
        }
        return wrappers;
    }
}
