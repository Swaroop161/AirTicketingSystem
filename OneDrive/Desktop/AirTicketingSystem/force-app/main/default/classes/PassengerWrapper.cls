public class PassengerWrapper {
    @AuraEnabled public String firstName { get; set; }
    @AuraEnabled public String lastName { get; set; }
    @AuraEnabled public String passportNumber { get; set; }
    @AuraEnabled public String dateOfBirth { get; set; }
    @AuraEnabled public String seatNumber { get; set; }
    @AuraEnabled public String ticketType { get; set; }
    @AuraEnabled public String nationality { get; set; }
    @AuraEnabled public String gender { get; set; }

    public PassengerWrapper() {}

    public PassengerWrapper(
        String firstName,
        String lastName,
        String ticketType
    ) {
        this.firstName = firstName;
        this.lastName = lastName;
        this.ticketType = ticketType;
    }
}
