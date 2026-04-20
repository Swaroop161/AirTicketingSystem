import { LightningElement, api, track } from 'lwc';

// Mock taken seats — in production, query Passenger__c for the flight
const TAKEN_SEATS = new Set([
    '1A','1C','2B','3D','4A','5F','6C','7B','8E','9A',
    '10B','11C','12F','13A','14D','15B'
]);

const COLUMNS = ['A','B','C','D','E','F'];

export default class SeatSelector extends LightningElement {
    @api passengers = [];

    @track selectedSeats = {}; // { seatId: passengerIndex }
    @track passengerAssignments = []; // copy of passengers with seatNumber
    @track validationError = '';

    // Tracks which passenger is currently picking a seat (round-robin)
    currentPaxIndex = 0;

    connectedCallback() {
        this.passengerAssignments = this.passengers.map(p => ({ ...p, seatNumber: '' }));
    }

    get cabinSections() {
        return [
            { label: 'First Class (Rows 1-3)', seats: this.buildSeats(1, 3) },
            { label: 'Business Class (Rows 4-10)', seats: this.buildSeats(4, 10) },
            { label: 'Economy (Rows 11-35)', seats: this.buildSeats(11, 35) }
        ];
    }

    buildSeats(startRow, endRow) {
        const seats = [];
        for (let row = startRow; row <= endRow; row++) {
            for (const col of COLUMNS) {
                const seatId = `${row}${col}`;
                const isTaken = TAKEN_SEATS.has(seatId);
                const ownerIdx = this.selectedSeats[seatId];
                const isSelected = ownerIdx !== undefined;
                let cssClass = 'seat';
                if (isTaken) cssClass += ' seat--taken';
                else if (isSelected) cssClass += ' seat--selected';
                else cssClass += ' seat--available';
                seats.push({ id: seatId, isTaken, isSelected, cssClass });
            }
        }
        return seats;
    }

    handleSeatClick(event) {
        const seatId = event.target.dataset.seat;
        if (!seatId) return;

        // If already selected by a passenger, deselect it
        if (this.selectedSeats[seatId] !== undefined) {
            const paxIdx = this.selectedSeats[seatId];
            const newSelected = { ...this.selectedSeats };
            delete newSelected[seatId];
            this.selectedSeats = newSelected;
            this.passengerAssignments = this.passengerAssignments.map((p, i) =>
                i === paxIdx ? { ...p, seatNumber: '' } : p
            );
            return;
        }

        // Find the next passenger without a seat
        const nextPax = this.passengerAssignments.findIndex(p => !p.seatNumber);
        if (nextPax === -1) {
            this.validationError = 'All passengers already have seats assigned. Deselect a seat to change it.';
            return;
        }

        this.validationError = '';
        this.selectedSeats = { ...this.selectedSeats, [seatId]: nextPax };
        this.passengerAssignments = this.passengerAssignments.map((p, i) =>
            i === nextPax ? { ...p, seatNumber: seatId } : p
        );
    }

    handleContinue() {
        this.validationError = '';
        const unassigned = this.passengerAssignments.filter(p => !p.seatNumber);
        if (unassigned.length > 0) {
            this.validationError = `Please select seats for all ${this.passengers.length} passenger(s).`;
            return;
        }

        this.dispatchEvent(new CustomEvent('seatscomplete', {
            detail: { passengers: [...this.passengerAssignments] },
            bubbles: true,
            composed: true
        }));
    }
}
