public without sharing class ETicketController {

    @AuraEnabled
    public static void sendETicket(Id bookingId) {
        Booking__c booking = [
            SELECT Id, Name, Status__c, PaymentStatus__c,
                   Flight__r.Name, Flight__r.Origin__c, Flight__r.Destination__c,
                   Flight__r.DepartureDateTime__c, Flight__r.ArrivalDateTime__c,
                   Flight__r.AirlineCode__c, Flight__r.FlightNumber__c
            FROM Booking__c
            WHERE Id = :bookingId
            LIMIT 1
        ];

        List<Passenger__c> passengers = [
            SELECT FirstName__c, LastName__c, SeatNumber__c, TicketType__c
            FROM Passenger__c
            WHERE Booking__c = :bookingId
        ];

        // Get email - use contact email or fallback
        String toEmail = 'hemaswarooptr@gmail.com';
        try {
            User u = [SELECT Email FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
            if (String.isNotBlank(u.Email)) toEmail = u.Email;
        } catch (Exception e) {}

        // Build HTML ticket content
        String passengerRows = '';
        for (Passenger__c p : passengers) {
            passengerRows += '<tr>' +
                '<td style="padding:8px;border:1px solid #ddd;">' + p.FirstName__c + ' ' + p.LastName__c + '</td>' +
                '<td style="padding:8px;border:1px solid #ddd;">' + (p.SeatNumber__c != null ? p.SeatNumber__c : 'TBD') + '</td>' +
                '<td style="padding:8px;border:1px solid #ddd;">' + (p.TicketType__c != null ? p.TicketType__c : 'Economy') + '</td>' +
                '</tr>';
        }

        String departureStr = booking.Flight__r.DepartureDateTime__c != null
            ? booking.Flight__r.DepartureDateTime__c.format('dd MMM yyyy HH:mm')
            : 'TBD';
        String arrivalStr = booking.Flight__r.ArrivalDateTime__c != null
            ? booking.Flight__r.ArrivalDateTime__c.format('dd MMM yyyy HH:mm')
            : 'TBD';

        String qrData = EncodingUtil.urlEncode(booking.Name + '|' + booking.Flight__r.Name + '|' + booking.Flight__r.Origin__c + '->' + booking.Flight__r.Destination__c, 'UTF-8');
        String qrUrl = 'https://chart.googleapis.com/chart?chs=150x150&cht=qr&chl=' + qrData + '&choe=UTF-8';

        String htmlBody = '<!DOCTYPE html><html><body style="font-family:Arial,sans-serif;max-width:700px;margin:auto;">' +
            '<div style="background:linear-gradient(135deg,#1e3a8a,#1d4ed8);color:#fff;padding:30px;text-align:center;border-radius:12px 12px 0 0;">' +
            '<h1 style="margin:0;font-size:28px;">&#9992; AirlinePortal</h1>' +
            '<p style="margin:5px 0;color:#bfdbfe;">Electronic Ticket / Boarding Pass</p>' +
            '</div>' +
            '<div style="background:#fff;border:1px solid #ddd;padding:30px;border-radius:0 0 12px 12px;">' +
            '<div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:20px;">' +
            '<div>' +
            '<h2 style="color:#1e3a8a;margin:0;">' + booking.Name + '</h2>' +
            '<p style="color:#64748b;margin:5px 0;">Booking Reference</p>' +
            '</div>' +
            '<div style="text-align:center;">' +
            '<img src="' + qrUrl + '" alt="QR Code" width="120" height="120" style="display:block;border:1px solid #e2e8f0;border-radius:8px;"/>' +
            '<div style="font-size:10px;color:#94a3b8;margin-top:4px;">Scan to verify</div>' +
            '</div>' +
            '</div>' +
            '<hr style="border:1px solid #e2e8f0;margin:20px 0;"/>' +
            '<table style="width:100%;border-collapse:collapse;margin-bottom:20px;">' +
            '<tr>' +
            '<td style="padding:10px;background:#f8fafc;border-radius:8px;text-align:center;">' +
            '<div style="font-size:24px;font-weight:bold;color:#1e3a8a;">' + booking.Flight__r.Origin__c + '</div>' +
            '<div style="color:#64748b;font-size:12px;">DEPARTURE</div>' +
            '<div style="color:#1e293b;font-size:13px;">' + departureStr + '</div>' +
            '</td>' +
            '<td style="text-align:center;padding:10px;">' +
            '<div style="font-size:24px;">&#9992;</div>' +
            '<div style="color:#64748b;font-size:11px;">' + booking.Flight__r.AirlineCode__c + ' ' + booking.Flight__r.FlightNumber__c + '</div>' +
            '</td>' +
            '<td style="padding:10px;background:#f8fafc;border-radius:8px;text-align:center;">' +
            '<div style="font-size:24px;font-weight:bold;color:#1e3a8a;">' + booking.Flight__r.Destination__c + '</div>' +
            '<div style="color:#64748b;font-size:12px;">ARRIVAL</div>' +
            '<div style="color:#1e293b;font-size:13px;">' + arrivalStr + '</div>' +
            '</td>' +
            '</tr>' +
            '</table>' +
            '<h3 style="color:#1e3a8a;">Passengers</h3>' +
            '<table style="width:100%;border-collapse:collapse;">' +
            '<tr style="background:#1e3a8a;color:#fff;">' +
            '<th style="padding:10px;text-align:left;">Name</th>' +
            '<th style="padding:10px;text-align:left;">Seat</th>' +
            '<th style="padding:10px;text-align:left;">Class</th>' +
            '</tr>' +
            passengerRows +
            '</table>' +
            '<div style="margin-top:20px;padding:15px;background:#f0fdf4;border-radius:8px;border-left:4px solid #22c55e;">' +
            '<strong style="color:#16a34a;">&#10003; Booking Confirmed</strong> &nbsp;|&nbsp; ' +
            '<strong>Payment: </strong>' + booking.PaymentStatus__c +
            '</div>' +
            '<p style="color:#64748b;font-size:12px;text-align:center;margin-top:20px;">Please present this e-ticket at the airport. Thank you for choosing AirlinePortal!</p>' +
            '</div>' +
            '</body></html>';

        // Send email with HTML body
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        email.setToAddresses(new List<String>{ toEmail });
        email.setSubject('Your E-Ticket: ' + booking.Name + ' - ' + booking.Flight__r.Origin__c + ' to ' + booking.Flight__r.Destination__c);
        email.setHtmlBody(htmlBody);
        email.setSaveAsActivity(false);

        Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ email });
    }
}
