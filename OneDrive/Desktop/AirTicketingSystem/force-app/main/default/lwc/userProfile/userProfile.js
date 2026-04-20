import { LightningElement, track, wire } from 'lwc';
import getUserProfile from '@salesforce/apex/UserController.getUserProfile';
import updateUserProfile from '@salesforce/apex/UserController.updateUserProfile';

export default class UserProfile extends LightningElement {
    @track contact = {};
    @track isLoading = true;
    @track isEditing = false;
    @track isSaving = false;
    @track successMessage = '';
    @track errorMessage = '';

    // Editable fields
    @track firstName = '';
    @track lastName = '';
    @track phone = '';
    @track mailingStreet = '';
    @track mailingCity = '';
    @track mailingCountry = '';

    @wire(getUserProfile)
    wiredProfile({ data, error }) {
        this.isLoading = false;
        if (data) {
            this.contact = data;
            this.populateFields(data);
        } else if (error) {
            this.errorMessage = error?.body?.message || 'Failed to load profile.';
        }
    }

    populateFields(c) {
        this.firstName = c.FirstName || '';
        this.lastName = c.LastName || '';
        this.phone = c.Phone || '';
        this.mailingStreet = c.MailingStreet || '';
        this.mailingCity = c.MailingCity || '';
        this.mailingCountry = c.MailingCountry || '';
    }

    get fullName() {
        return [this.contact.FirstName, this.contact.LastName].filter(Boolean).join(' ') || 'User';
    }

    get isNotEditing() { return !this.isEditing; }

    get initials() {
        const f = (this.contact.FirstName || '')[0] || '';
        const l = (this.contact.LastName || '')[0] || '';
        return (f + l).toUpperCase() || '?';
    }

    handleFirstName(e)  { this.firstName = e.target.value; }
    handleLastName(e)   { this.lastName = e.target.value; }
    handlePhone(e)      { this.phone = e.target.value; }
    handleStreet(e)     { this.mailingStreet = e.target.value; }
    handleCity(e)       { this.mailingCity = e.target.value; }
    handleCountry(e)    { this.mailingCountry = e.target.value; }

    enableEditing() {
        this.isEditing = true;
        this.successMessage = '';
        this.errorMessage = '';
    }

    cancelEditing() {
        this.isEditing = false;
        this.populateFields(this.contact);
    }

    saveProfile() {
        if (!this.firstName.trim() || !this.lastName.trim()) {
            this.errorMessage = 'First and last name are required.';
            return;
        }
        this.isSaving = true;
        this.errorMessage = '';
        this.successMessage = '';

        updateUserProfile({
            firstName: this.firstName,
            lastName: this.lastName,
            phone: this.phone,
            mailingStreet: this.mailingStreet,
            mailingCity: this.mailingCity,
            mailingCountry: this.mailingCountry
        })
        .then(() => {
            this.successMessage = 'Profile updated successfully.';
            this.isEditing = false;
            // Refresh the local contact copy
            this.contact = {
                ...this.contact,
                FirstName: this.firstName,
                LastName: this.lastName,
                Phone: this.phone,
                MailingStreet: this.mailingStreet,
                MailingCity: this.mailingCity,
                MailingCountry: this.mailingCountry
            };
        })
        .catch(err => {
            this.errorMessage = err?.body?.message || 'Failed to save profile.';
        })
        .finally(() => { this.isSaving = false; });
    }
}
