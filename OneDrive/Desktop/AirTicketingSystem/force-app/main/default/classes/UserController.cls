public with sharing class UserController {

    @AuraEnabled(cacheable=true)
    public static Contact getUserProfile() {
        try {
            return UserProfileService.getProfile();
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw new AuraHandledException('Error loading profile: ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static String updateUserProfile(
        String firstName,
        String lastName,
        String phone,
        String mailingStreet,
        String mailingCity,
        String mailingCountry
    ) {
        try {
            UserProfileService.updateProfile(
                firstName, lastName, phone,
                mailingStreet, mailingCity, mailingCountry
            );
            return 'Profile updated successfully.';
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw new AuraHandledException('Profile update failed: ' + e.getMessage());
        }
    }
}
