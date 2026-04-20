import { LightningElement, api } from 'lwc';

export default class BookingCard extends LightningElement {
    @api booking;

    get cardClass() {
        const status = this.booking?.Status__c;
        let cls = 'booking-card';
        if (status === 'Cancelled') cls += ' booking-card--cancelled';
        if (status === 'Completed') cls += ' booking-card--completed';
        return cls;
    }

    get statusBadgeClass() {
        const s = this.booking?.Status__c;
        return `status-badge status-badge--${(s || '').toLowerCase()}`;
    }

    get paymentBadgeClass() {
        const p = this.booking?.PaymentStatus__c;
        return `payment-badge payment-badge--${(p || '').toLowerCase()}`;
    }

    get departureTime() {
        const dt = this.booking?.Flight__r?.DepartureDateTime__c;
        if (!dt) return '--';
        return new Date(dt).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
    }

    get departureDate() {
        const dt = this.booking?.Flight__r?.DepartureDateTime__c;
        if (!dt) return '';
        return new Date(dt).toLocaleDateString([], { weekday: 'short', month: 'short', day: 'numeric' });
    }

    get arrivalTime() {
        const dt = this.booking?.Flight__r?.ArrivalDateTime__c;
        if (!dt) return '--';
        return new Date(dt).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
    }

    get arrivalDate() {
        const dt = this.booking?.Flight__r?.ArrivalDateTime__c;
        if (!dt) return '';
        return new Date(dt).toLocaleDateString([], { weekday: 'short', month: 'short', day: 'numeric' });
    }

    get formattedAmount() {
        return '$' + parseFloat(this.booking?.TotalAmount__c || 0).toFixed(2);
    }

    get canCancel() {
        const status = this.booking?.Status__c;
        if (status === 'Cancelled' || status === 'Completed') return false;
        const dep = this.booking?.Flight__r?.DepartureDateTime__c;
        if (!dep) return false;
        return new Date(dep) > new Date();
    }

    handleCancel() {
        this.dispatchEvent(new CustomEvent('cancelbooking', {
            detail: { bookingId: this.booking.Id, bookingRef: this.booking.Name },
            bubbles: true,
            composed: true
        }));
    }
}
