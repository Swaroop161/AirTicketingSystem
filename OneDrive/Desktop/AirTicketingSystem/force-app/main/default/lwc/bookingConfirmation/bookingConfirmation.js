import { LightningElement, track, wire } from 'lwc';
import { CurrentPageReference, NavigationMixin } from 'lightning/navigation';
import getBookingDetails from '@salesforce/apex/BookingController.getBookingDetails';
import sendETicket from '@salesforce/apex/ETicketController.sendETicket';

export default class BookingConfirmation extends NavigationMixin(LightningElement) {
    @track booking = null;
    @track isLoading = false;
    @track isSendingTicket = false;
    @track ticketMessage = '';

    bookingId = null;
    bookingRef = '';
    totalAmount = 0;

    @wire(CurrentPageReference)
    pageRefHandler(pageRef) {
        if (pageRef?.state) {
            this.bookingId = pageRef.state.bookingId;
            this.bookingRef = pageRef.state.bookingRef || '';
            this.totalAmount = parseFloat(pageRef.state.totalAmount || 0);
            if (this.bookingId) this.loadBooking();
        }
    }

    loadBooking() {
        this.isLoading = true;
        getBookingDetails({ bookingId: this.bookingId })
            .then(data => { this.booking = data; })
            .catch(() => {})
            .finally(() => { this.isLoading = false; });
    }

    get hasBooking() { return !this.isLoading && this.booking != null; }

    get formattedTotal() {
        return '$' + this.totalAmount.toFixed(2);
    }

    get departureFormatted() {
        if (!this.booking?.Flight__r?.DepartureDateTime__c) return '';
        return new Date(this.booking.Flight__r.DepartureDateTime__c).toLocaleString([], {
            weekday: 'long', year: 'numeric', month: 'long', day: 'numeric',
            hour: '2-digit', minute: '2-digit'
        });
    }

    get arrivalFormatted() {
        if (!this.booking?.Flight__r?.ArrivalDateTime__c) return '';
        return new Date(this.booking.Flight__r.ArrivalDateTime__c).toLocaleString([], {
            weekday: 'long', year: 'numeric', month: 'long', day: 'numeric',
            hour: '2-digit', minute: '2-digit'
        });
    }

    handleViewBookings() {
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: { name: 'My_Bookings__c' }
        });
    }

    handleBookAnother() {
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: { name: 'Home' }
        });
    }

    handleSendETicket() {
        if (!this.bookingId) return;
        this.isSendingTicket = true;
        this.ticketMessage = '';
        sendETicket({ bookingId: this.bookingId })
            .then(() => {
                this.ticketMessage = 'E-Ticket sent to your email successfully!';
            })
            .catch(error => {
                this.ticketMessage = 'Failed to send e-ticket: ' + (error?.body?.message || 'Unknown error');
            })
            .finally(() => {
                this.isSendingTicket = false;
            });
    }
}
