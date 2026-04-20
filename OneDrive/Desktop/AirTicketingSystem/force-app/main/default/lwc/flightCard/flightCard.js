import { LightningElement, api } from 'lwc';

export default class FlightCard extends LightningElement {
    @api flight;
    @api cabinClass = 'Economy';

    get departureTime() {
        if (!this.flight?.DepartureDateTime__c) return '--';
        return new Date(this.flight.DepartureDateTime__c).toLocaleTimeString([], {
            hour: '2-digit', minute: '2-digit'
        });
    }

    get arrivalTime() {
        if (!this.flight?.ArrivalDateTime__c) return '--';
        return new Date(this.flight.ArrivalDateTime__c).toLocaleTimeString([], {
            hour: '2-digit', minute: '2-digit'
        });
    }

    get flightDuration() {
        if (!this.flight?.DepartureDateTime__c || !this.flight?.ArrivalDateTime__c) return '';
        const dep = new Date(this.flight.DepartureDateTime__c);
        const arr = new Date(this.flight.ArrivalDateTime__c);
        const diffMs = arr - dep;
        const hours = Math.floor(diffMs / 3600000);
        const minutes = Math.floor((diffMs % 3600000) / 60000);
        return `${hours}h ${minutes}m`;
    }

    get displayPrice() {
        if (!this.flight) return '$0';
        let price = this.flight.Price__c || 0;
        if (this.cabinClass === 'Business' && this.flight.BusinessClassPrice__c) {
            price = this.flight.BusinessClassPrice__c;
        } else if (this.cabinClass === 'First Class' && this.flight.FirstClassPrice__c) {
            price = this.flight.FirstClassPrice__c;
        }
        return '$' + price.toFixed(2);
    }

    handleBookNow() {
        this.dispatchEvent(new CustomEvent('book', {
            detail: { flightId: this.flight.Id, flight: this.flight },
            bubbles: true,
            composed: true
        }));
    }
}
