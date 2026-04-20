@IsTest
private class FlightServiceTest {

    @TestSetup
    static void setup() {
        AirlineTestDataFactory.createFlight(true);
    }

    @IsTest
    static void testSearchFlights_returnsResults() {
        Flight__c f = [SELECT DepartureDateTime__c FROM Flight__c LIMIT 1];
        Date travelDate = f.DepartureDateTime__c.date();

        Test.startTest();
        List<Flight__c> results = FlightService.searchFlights(
            'New York', 'London', travelDate, 1
        );
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should find 1 matching flight');
        System.assertEquals('AA100', results[0].FlightNumber__c);
    }

    @IsTest
    static void testSearchFlights_noMatchOnWrongRoute() {
        Flight__c f = [SELECT DepartureDateTime__c FROM Flight__c LIMIT 1];
        Date travelDate = f.DepartureDateTime__c.date();

        Test.startTest();
        List<Flight__c> results = FlightService.searchFlights(
            'Paris', 'Tokyo', travelDate, 1
        );
        Test.stopTest();

        System.assertEquals(0, results.size(), 'Should find no flights');
    }

    @IsTest
    static void testDecrementAndIncrementSeats() {
        Flight__c f = [SELECT Id, AvailableSeats__c FROM Flight__c LIMIT 1];
        Decimal originalSeats = f.AvailableSeats__c;

        Test.startTest();
        FlightService.decrementSeats(f.Id, 3);
        Flight__c afterDecrement = [SELECT AvailableSeats__c FROM Flight__c WHERE Id = :f.Id];
        System.assertEquals(originalSeats - 3, afterDecrement.AvailableSeats__c, 'Seats should decrease by 3');

        FlightService.incrementSeats(f.Id, 3);
        Flight__c afterIncrement = [SELECT AvailableSeats__c FROM Flight__c WHERE Id = :f.Id];
        System.assertEquals(originalSeats, afterIncrement.AvailableSeats__c, 'Seats should be restored');
        Test.stopTest();
    }

    @IsTest
    static void testDecrementSeats_insufficientSeats_throws() {
        Flight__c f = [SELECT Id FROM Flight__c LIMIT 1];
        Boolean thrown = false;

        Test.startTest();
        try {
            FlightService.decrementSeats(f.Id, 9999);
        } catch (AuraHandledException e) {
            thrown = true;
        }
        Test.stopTest();

        System.assert(thrown, 'Should throw when not enough seats');
    }

    @IsTest
    static void testGetFlightById() {
        Flight__c f = [SELECT Id FROM Flight__c LIMIT 1];

        Test.startTest();
        Flight__c result = FlightService.getFlightById(f.Id);
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals('AA100', result.FlightNumber__c);
    }
}
