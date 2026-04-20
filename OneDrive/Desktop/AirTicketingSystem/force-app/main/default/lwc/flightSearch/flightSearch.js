import { LightningElement, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

export default class FlightSearch extends NavigationMixin(LightningElement) {
    @track origin = '';
    @track destination = '';
    @track travelDate = '';
    @track passengers = 1;
    @track cabinClass = 'Economy';
    @track tripType = 'oneWay';
    @track errorMessage = '';
    @track isSearching = false;

    get todayDate() {
        return new Date().toISOString().split('T')[0];
    }

    handleOriginChange(event) {
        this.origin = event.target.value;
    }

    handleDestinationChange(event) {
        this.destination = event.target.value;
    }

    handleDateChange(event) {
        this.travelDate = event.target.value;
    }

    handlePassengersChange(event) {
        this.passengers = parseInt(event.target.value, 10) || 1;
    }

    handleCabinClassChange(event) {
        this.cabinClass = event.target.value;
    }

    handleTripTypeChange(event) {
        this.tripType = event.target.value;
    }

    swapLocations() {
        const temp = this.origin;
        this.origin = this.destination;
        this.destination = temp;
        // Sync the input fields
        this.template.querySelector('#origin').value = this.origin;
        this.template.querySelector('#destination').value = this.destination;
    }

    handleSearch() {
        this.errorMessage = '';

        if (!this.origin.trim()) {
            this.errorMessage = 'Please enter a departure city.';
            return;
        }
        if (!this.destination.trim()) {
            this.errorMessage = 'Please enter a destination city.';
            return;
        }


        // Fire event to parent page or navigate to results page
        const searchParams = {
            origin: this.origin.trim(),
            destination: this.destination.trim(),
            travelDate: this.travelDate,
            passengers: this.passengers,
            cabinClass: this.cabinClass
        };

        // Dispatch event for parent container (Experience Cloud page)
        this.dispatchEvent(new CustomEvent('search', { detail: searchParams }));

        // Also navigate to search results page via URL params
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: { name: 'Search_Results__c' },
            state: {
                origin: searchParams.origin,
                destination: searchParams.destination,
                travelDate: searchParams.travelDate,
                passengers: String(searchParams.passengers),
                cabinClass: searchParams.cabinClass
            }
        });
    }
}
