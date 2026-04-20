@IsTest
private class FlightSearchControllerTest {

    @TestSetup
    static void setup() {
        AirlineTestDataFactory.createFlight(true);
    }

    @IsTest
    static void testSearchFlights_success() {
        Flight__c f = [SELECT DepartureDateTime__c FROM Flight__c LIMIT 1];
        String travelDate = String.valueOf(f.DepartureDateTime__c.date());

        Test.startTest();
        List<Flight__c> results = FlightSearchController.searchFlights(
            'New York', 'London', travelDate, 1
        );
        Test.stopTest();

        System.assertEquals(1, results.size());
    }

    @IsTest
    static void testSearchFlights_blankOrigin_throws() {
        Boolean thrown = false;
        Test.startTest();
        try {
            FlightSearchController.searchFlights('', 'London', '2025-12-01', 1);
        } catch (AuraHandledException e) {
            thrown = true;
        }
        Test.stopTest();
        System.assert(thrown, 'Should throw for blank origin');
    }

    @IsTest
    static void testGetFlightDetails() {
        Flight__c f = [SELECT Id FROM Flight__c LIMIT 1];

        Test.startTest();
        Flight__c result = FlightSearchController.getFlightDetails(f.Id);
        Test.stopTest();

        System.assertNotEquals(null, result);
    }
}
