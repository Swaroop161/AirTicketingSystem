import { LightningElement, api, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import createPaymentIntent from '@salesforce/apex/PaymentController.createPaymentIntent';
import confirmPayment from '@salesforce/apex/PaymentController.confirmPayment';

export default class PaymentForm extends NavigationMixin(LightningElement) {
    @api bookingId;
    @api totalAmount = 0;
    @api passengerCount = 1;
    @api flightSummary = '';

    @track cardholderName = '';
    @track cardNumber = '';
    @track expiryDate = '';
    @track cvv = '';
    @track errorMessage = '';
    @track isProcessing = false;

    get formattedTotal() {
        return '$' + parseFloat(this.totalAmount || 0).toFixed(2);
    }

    handleCardholderName(event) { this.cardholderName = event.target.value; }
    handleCardNumber(event) { this.cardNumber = event.target.value; }
    handleExpiry(event) { this.expiryDate = event.target.value; }
    handleCvv(event) { this.cvv = event.target.value; }

    formatCardNumber(event) {
        let value = event.target.value.replace(/\D/g, '').slice(0, 16);
        value = value.match(/.{1,4}/g)?.join(' ') || value;
        event.target.value = value;
        this.cardNumber = value;
    }

    handlePay() {
        this.errorMessage = '';

        if (!this.cardholderName.trim()) {
            this.errorMessage = 'Please enter the cardholder name.';
            return;
        }
        const rawCard = this.cardNumber.replace(/\s/g, '');
        if (rawCard.length < 16) {
            this.errorMessage = 'Please enter a valid 16-digit card number.';
            return;
        }
        if (!this.expiryDate.match(/^\d{2}\/\d{2}$/)) {
            this.errorMessage = 'Please enter expiry in MM/YY format.';
            return;
        }
        if (!this.cvv.match(/^\d{3,4}$/)) {
            this.errorMessage = 'Please enter a valid CVV.';
            return;
        }

        this.isProcessing = true;

        // Step 1: Create payment intent (mock returns a fake client secret)
        createPaymentIntent({
            amount: this.totalAmount,
            bookingId: this.bookingId
        })
        .then(clientSecret => {
            // Step 2: Confirm payment — extract mock intent ID from secret
            const paymentIntentId = clientSecret.replace('_secret_mock', '');
            return confirmPayment({
                paymentIntentId,
                bookingId: this.bookingId
            });
        })
        .then(result => {
            this.dispatchEvent(new CustomEvent('paymentcomplete', {
                detail: {
                    bookingRef: result.bookingRef,
                    totalAmount: result.totalAmount,
                    bookingId: this.bookingId
                },
                bubbles: true,
                composed: true
            }));
        })
        .catch(error => {
            this.errorMessage = error?.body?.message || 'Payment failed. Please try again.';
        })
        .finally(() => {
            this.isProcessing = false;
        });
    }
}
