public with sharing class UserProfileService {

    public static Contact getProfile() {
        Id contactId = getContactIdForCurrentUser();
        return [
            SELECT
                Id, FirstName, LastName, Email, Phone,
                MailingStreet, MailingCity, MailingState,
                MailingPostalCode, MailingCountry,
                Birthdate, Title
            FROM Contact
            WHERE Id = :contactId
            LIMIT 1
        ];
    }

    public static void updateProfile(
        String firstName,
        String lastName,
        String phone,
        String mailingStreet,
        String mailingCity,
        String mailingCountry
    ) {
        Id contactId = getContactIdForCurrentUser();
        Contact c = new Contact(
            Id = contactId,
            FirstName = firstName,
            LastName = lastName,
            Phone = phone,
            MailingStreet = mailingStreet,
            MailingCity = mailingCity,
            MailingCountry = mailingCountry
        );
        update c;
    }

    private static Id getContactIdForCurrentUser() {
        List<User> users = [
            SELECT ContactId FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1
        ];
        if (users.isEmpty() || users[0].ContactId == null) {
            throw new AuraHandledException('No contact record associated with this user.');
        }
        return users[0].ContactId;
    }
}
