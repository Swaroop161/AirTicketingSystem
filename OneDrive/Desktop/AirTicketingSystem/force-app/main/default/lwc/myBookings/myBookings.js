import { LightningElement, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getMyBookings from '@salesforce/apex/BookingController.getMyBookings';
import cancelBooking from '@salesforce/apex/BookingController.cancelBooking';

export default class MyBookings extends NavigationMixin(LightningElement) {
    @track bookings = [];
    @track isLoading = false;
    @track errorMessage = '';
    @track activeFilter = 'all'; // 'all' | 'upcoming' | 'past'

    @track showCancelModal = false;
    @track cancelBookingId = null;
    @track cancelBookingRef = '';
    @track isCancelling = false;

    connectedCallback() {
        this.loadBookings();
    }

    loadBookings() {
        this.isLoading = true;
        this.errorMessage = '';

        getMyBookings()
            .then(data => { this.bookings = data; })
            .catch(err => {
                this.errorMessage = err?.body?.message || 'Failed to load bookings.';
            })
            .finally(() => { this.isLoading = false; });
    }

    get filteredBookings() {
        if (this.activeFilter === 'upcoming') {
            const now = new Date();
            return this.bookings.filter(b =>
                b.Status__c !== 'Cancelled' &&
                new Date(b.Flight__r?.DepartureDateTime__c) > now
            );
        }
        if (this.activeFilter === 'past') {
            const now = new Date();
            return this.bookings.filter(b =>
                b.Status__c === 'Cancelled' ||
                new Date(b.Flight__r?.DepartureDateTime__c) <= now
            );
        }
        return this.bookings;
    }

    get hasBookings() { return !this.isLoading && !this.errorMessage && this.filteredBookings.length > 0; }
    get isEmpty()     { return !this.isLoading && !this.errorMessage && this.filteredBookings.length === 0; }
    get hasError()    { return !this.isLoading && !!this.errorMessage; }

    tabClass(filter) {
        return this.activeFilter === filter ? 'filter-tab filter-tab--active' : 'filter-tab';
    }
    get tabAllClass()      { return this.tabClass('all'); }
    get tabUpcomingClass() { return this.tabClass('upcoming'); }
    get tabPastClass()     { return this.tabClass('past'); }

    filterAll()      { this.activeFilter = 'all'; }
    filterUpcoming() { this.activeFilter = 'upcoming'; }
    filterPast()     { this.activeFilter = 'past'; }

    handleCancelBooking(event) {
        this.cancelBookingId = event.detail.bookingId;
        this.cancelBookingRef = event.detail.bookingRef;
        this.showCancelModal = true;
    }

    closeCancelModal() { this.showCancelModal = false; }

    stopPropagation(event) { event.stopPropagation(); }

    confirmCancel() {
        this.isCancelling = true;
        cancelBooking({ bookingId: this.cancelBookingId, reason: 'Customer requested cancellation' })
            .then(() => {
                this.showCancelModal = false;
                this.loadBookings(); // Refresh list
            })
            .catch(err => {
                this.errorMessage = err?.body?.message || 'Cancellation failed.';
                this.showCancelModal = false;
            })
            .finally(() => { this.isCancelling = false; });
    }

    handleNewBooking() {
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: { name: 'Home' }
        });
    }
}
