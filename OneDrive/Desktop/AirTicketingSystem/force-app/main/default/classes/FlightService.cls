public without sharing class FlightService {

    public static List<Flight__c> searchFlights(
        String origin,
        String destination,
        Date travelDate,
        Integer passengers
    ) {
        String originLike = '%' + origin.trim() + '%';
        String destinationLike = '%' + destination.trim() + '%';

        return [
            SELECT
                Id, Name, Origin__c, Destination__c,
                AirlineCode__c, FlightNumber__c,
                DepartureDateTime__c, ArrivalDateTime__c,
                TotalSeats__c, AvailableSeats__c,
                Price__c, BusinessClassPrice__c, FirstClassPrice__c,
                Status__c, Aircraft__c
            FROM Flight__c
            WHERE Origin__c LIKE :originLike
              AND Destination__c LIKE :destinationLike
              AND AvailableSeats__c >= :passengers
              AND Status__c = 'Scheduled'
            ORDER BY DepartureDateTime__c ASC
            LIMIT 50
        ];
    }

    public static Flight__c getFlightById(Id flightId) {
        return [
            SELECT
                Id, Name, Origin__c, Destination__c,
                AirlineCode__c, FlightNumber__c,
                DepartureDateTime__c, ArrivalDateTime__c,
                TotalSeats__c, AvailableSeats__c,
                Price__c, BusinessClassPrice__c, FirstClassPrice__c,
                Status__c, Aircraft__c
            FROM Flight__c
            WHERE Id = :flightId
            LIMIT 1
        ];
    }

    public static void decrementSeats(Id flightId, Integer count) {
        Flight__c flight = [
            SELECT Id, AvailableSeats__c
            FROM Flight__c
            WHERE Id = :flightId
            FOR UPDATE
        ];
        if (flight.AvailableSeats__c < count) {
            throw new AuraHandledException('Not enough seats available for this flight.');
        }
        flight.AvailableSeats__c -= count;
        update flight;
    }

    public static void incrementSeats(Id flightId, Integer count) {
        Flight__c flight = [
            SELECT Id, AvailableSeats__c, TotalSeats__c
            FROM Flight__c
            WHERE Id = :flightId
            FOR UPDATE
        ];
        Decimal restored = flight.AvailableSeats__c + count;
        flight.AvailableSeats__c = Math.min(restored, flight.TotalSeats__c);
        update flight;
    }
}
