import { LightningElement, track, wire } from 'lwc';
import { CurrentPageReference, NavigationMixin } from 'lightning/navigation';
import searchFlights from '@salesforce/apex/FlightSearchController.searchFlights';

export default class FlightResults extends NavigationMixin(LightningElement) {
    @track flights = [];
    @track isLoading = false;
    @track errorMessage = '';
    @track sortMode = 'price'; // 'price' | 'time'

    // URL params
    origin = '';
    destination = '';
    travelDate = '';
    passengers = 1;
    cabinClass = 'Economy';

    @wire(CurrentPageReference)
    pageRefHandler(pageRef) {
        if (pageRef?.state) {
            this.origin = pageRef.state.origin || '';
            this.destination = pageRef.state.destination || '';
            this.travelDate = pageRef.state.travelDate || '';
            this.passengers = parseInt(pageRef.state.passengers, 10) || 1;
            this.cabinClass = pageRef.state.cabinClass || 'Economy';
            if (this.origin && this.destination && this.travelDate) {
                this.handleSearch();
            }
        }
    }

    get hasResults() {
        return !this.isLoading && !this.errorMessage && this.flights.length > 0;
    }

    get noResults() {
        return !this.isLoading && !this.errorMessage && this.flights.length === 0;
    }

    get hasError() {
        return !this.isLoading && !!this.errorMessage;
    }

    get sortPriceClass() {
        return this.sortMode === 'price' ? 'sort-btn sort-btn--active' : 'sort-btn';
    }

    get sortTimeClass() {
        return this.sortMode === 'time' ? 'sort-btn sort-btn--active' : 'sort-btn';
    }

    handleSearch() {
        this.isLoading = true;
        this.errorMessage = '';
        this.flights = [];

        searchFlights({
            origin: this.origin,
            destination: this.destination,
            travelDate: this.travelDate,
            passengers: this.passengers
        })
        .then(data => {
            this.flights = [...data];
            this.applySortByPrice();
        })
        .catch(error => {
            this.errorMessage = error?.body?.message || 'An error occurred while searching for flights.';
        })
        .finally(() => {
            this.isLoading = false;
        });
    }

    sortByPrice() {
        this.sortMode = 'price';
        this.applySortByPrice();
    }

    sortByTime() {
        this.sortMode = 'time';
        this.flights = [...this.flights].sort((a, b) =>
            new Date(a.DepartureDateTime__c) - new Date(b.DepartureDateTime__c)
        );
    }

    applySortByPrice() {
        const priceField = this.cabinClass === 'Business' ? 'BusinessClassPrice__c'
            : this.cabinClass === 'First Class' ? 'FirstClassPrice__c'
            : 'Price__c';
        this.flights = [...this.flights].sort((a, b) =>
            (a[priceField] || a.Price__c) - (b[priceField] || b.Price__c)
        );
    }

    handleBookFlight(event) {
        const { flightId } = event.detail;
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: { name: 'Booking_Flow__c' },
            state: {
                flightId,
                passengers: String(this.passengers),
                cabinClass: this.cabinClass
            }
        });
    }

    handleModifySearch() {
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: { name: 'Home' }
        });
    }
}
