import { LightningElement, api, track } from 'lwc';

export default class PassengerDetails extends LightningElement {
    @api passengerCount = 1;
    @api defaultCabinClass = 'Economy';

    @track passengers = [];
    @track validationError = '';

    connectedCallback() {
        this.initializePassengers();
    }

    initializePassengers() {
        const count = parseInt(this.passengerCount, 10) || 1;
        this.passengers = Array.from({ length: count }, (_, i) => ({
            index: i,
            displayIndex: i + 1,
            firstName: '',
            lastName: '',
            dateOfBirth: '',
            gender: '',
            passportNumber: '',
            nationality: '',
            ticketType: this.defaultCabinClass || 'Economy',
            seatNumber: ''
        }));
    }

    get passengerForms() {
        return this.passengers.map(p => ({
            ...p,
            isEconomy: p.ticketType === 'Economy',
            isBusiness: p.ticketType === 'Business',
            isFirstClass: p.ticketType === 'First Class'
        }));
    }

    handleFieldChange(event) {
        const idx = parseInt(event.target.dataset.index, 10);
        const field = event.target.dataset.field;
        const value = event.target.value;

        this.passengers = this.passengers.map(p =>
            p.index === idx ? { ...p, [field]: value } : p
        );
    }

    handleContinue() {
        this.validationError = '';

        for (const p of this.passengers) {
            if (!p.firstName.trim() || !p.lastName.trim()) {
                this.validationError = `Please fill in first and last name for Passenger ${p.displayIndex}.`;
                return;
            }
            if (!p.ticketType) {
                this.validationError = `Please select a ticket class for Passenger ${p.displayIndex}.`;
                return;
            }
        }

        this.dispatchEvent(new CustomEvent('passengerscomplete', {
            detail: { passengers: [...this.passengers] },
            bubbles: true,
            composed: true
        }));
    }
}
