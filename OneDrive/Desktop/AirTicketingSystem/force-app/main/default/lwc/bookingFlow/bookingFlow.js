import { LightningElement, track, wire } from 'lwc';
import { CurrentPageReference, NavigationMixin } from 'lightning/navigation';
import getFlightDetails from '@salesforce/apex/FlightSearchController.getFlightDetails';
import initiateBooking from '@salesforce/apex/BookingController.initiateBooking';

const STEP = { PASSENGERS: 1, SEATS: 2, PAYMENT: 3 };

export default class BookingFlow extends NavigationMixin(LightningElement) {
    @track currentStep = STEP.PASSENGERS;
    @track flight = {};
    @track passengers = [];
    @track bookingId = null;
    @track totalAmount = 0;
    @track isLoading = false;
    @track isCreatingBooking = false;
    @track bookingError = '';

    flightId = null;
    passengerCount = 1;
    cabinClass = 'Economy';

    @wire(CurrentPageReference)
    pageRefHandler(pageRef) {
        if (pageRef?.state) {
            this.flightId = pageRef.state.flightId;
            this.passengerCount = parseInt(pageRef.state.passengers, 10) || 1;
            this.cabinClass = pageRef.state.cabinClass || 'Economy';
            if (this.flightId) this.loadFlight();
        }
    }

    loadFlight() {
        this.isLoading = true;
        getFlightDetails({ flightId: this.flightId })
            .then(data => { this.flight = data; })
            .catch(() => {})
            .finally(() => { this.isLoading = false; });
    }

    get departureFormatted() {
        if (!this.flight?.DepartureDateTime__c) return '';
        return new Date(this.flight.DepartureDateTime__c).toLocaleString([], {
            weekday: 'short', month: 'short', day: 'numeric',
            hour: '2-digit', minute: '2-digit'
        });
    }

    get flightSummary() {
        if (!this.flight) return '';
        return `${this.flight.AirlineCode__c} ${this.flight.FlightNumber__c} — ${this.flight.Origin__c} to ${this.flight.Destination__c}`;
    }

    get showPassengers() { return !this.isLoading && this.currentStep === STEP.PASSENGERS; }
    get showSeats()      { return !this.isLoading && this.currentStep === STEP.SEATS; }
    get showPayment()    { return !this.isLoading && this.currentStep === STEP.PAYMENT; }

    stepClass(stepNum) {
        if (this.currentStep > stepNum) return 'step step--done';
        if (this.currentStep === stepNum) return 'step step--active';
        return 'step';
    }
    get step1Class() { return this.stepClass(1); }
    get step2Class() { return this.stepClass(2); }
    get step3Class() { return this.stepClass(3); }

    handlePassengersComplete(event) {
        this.passengers = event.detail.passengers;
        this.currentStep = STEP.SEATS;
    }

    handleSeatsComplete(event) {
        this.passengers = event.detail.passengers;
        this.isCreatingBooking = true;

        // Create the booking in Salesforce before going to payment
        initiateBooking({
            flightId: this.flightId,
            passengersJson: JSON.stringify(this.passengers)
        })
        .then(result => {
            this.bookingId = result.bookingId;
            this.totalAmount = result.totalAmount;
            this.currentStep = STEP.PAYMENT;
        })
        .catch(error => {
            this.bookingError = error?.body?.message || 'Booking failed. Please make sure you are logged in.';
        })
        .finally(() => {
            this.isCreatingBooking = false;
        });
    }

    handlePaymentComplete(event) {
        const { bookingRef, totalAmount, bookingId } = event.detail;
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: { name: 'Confirmation__c' },
            state: { bookingId, bookingRef, totalAmount: String(totalAmount) }
        });
    }
}
