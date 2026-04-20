public with sharing class FlightSearchController {

    @AuraEnabled(cacheable=true)
    public static List<Flight__c> searchFlights(
        String origin,
        String destination,
        String travelDate,
        Integer passengers
    ) {
        try {
            if (String.isBlank(origin) || String.isBlank(destination) || String.isBlank(travelDate)) {
                throw new AuraHandledException('Origin, destination, and travel date are required.');
            }
            if (passengers == null || passengers < 1) {
                passengers = 1;
            }
            Date d = Date.valueOf(travelDate);
            return FlightService.searchFlights(origin, destination, d, passengers);
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw new AuraHandledException('Error searching flights: ' + e.getMessage());
        }
    }

    @AuraEnabled(cacheable=true)
    public static Flight__c getFlightDetails(Id flightId) {
        try {
            return FlightService.getFlightById(flightId);
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving flight: ' + e.getMessage());
        }
    }
}
