@isTest
public with sharing class PaymentTransactionTriggerHandlerTest {
    
    @TestSetup
    static void makeData(){
        List<Contact> conList = TestDataFactory.createContacts(2);
        List<Car__c> carList = TestDataFactory.createCars(2);
        List<Booking__c> bookingList = TestDataFactory.createBookings(2, conList, carList);
    }

    @isTest
    static void testBookingAndPaymentStatus(){

        Booking__c bookingRec = [SELECT Id, Status__c, Payment_Status__c FROM Booking__c LIMIT 1];

        Payment_Transaction__c payment = new Payment_Transaction__c();
        payment.Booking__c = bookingRec.Id;
        payment.Amount__c = 100;
        payment.Status__c = Constants.SUCCESS;
        payment.Type__c = Constants.TYPE_INITIAL_PAYMENT;
        payment.Transaction_Date__c = Datetime.now();
        insert payment;

        String expectedPaymentStatus = Constants.BOOKING_PARTIAL_PAID;
        String expectedBookingStatus = Constants.BOOKING_CONFIRM_STATUS;

        Booking__c updatedBookingRec = [SELECT Id, Status__c, Payment_Status__c FROM Booking__c WHERE Id = :bookingRec.Id LIMIT 1];

        Assert.areEqual(expectedPaymentStatus, updatedBookingRec.Payment_Status__c, 'Payment Status is not updated correctly');

        Assert.areEqual(expectedBookingStatus, updatedBookingRec.Status__c, 'Booking Status is not updated correctly');

        Payment_Transaction__c partialPayment = new Payment_Transaction__c();
        partialPayment.Booking__c = bookingRec.Id;
        partialPayment.Amount__c = 100;
        partialPayment.Status__c = Constants.SUCCESS;
        partialPayment.Type__c = Constants.TYPE_PARTIAL_PAYMENT;
        partialPayment.Transaction_Date__c = Datetime.now();

        Payment_Transaction__c SecurityPayment = new Payment_Transaction__c();
        SecurityPayment.Booking__c = bookingRec.Id;
        SecurityPayment.Amount__c = 40;
        SecurityPayment.Status__c = Constants.SUCCESS;
        SecurityPayment.Type__c = Constants.TYPE_SECURITY_DEPOSIT;
        SecurityPayment.Transaction_Date__c = Datetime.now();

        List<Payment_Transaction__c> transactionCollection = new List<Payment_Transaction__c>{partialPayment, SecurityPayment};

        insert transactionCollection;

        Booking__c updatedBookingAfterFullPayment = [SELECT Id, Status__c, Payment_Status__c FROM Booking__c WHERE Id = :bookingRec.Id LIMIT 1];

        String expectedPaymentStatusFull = Constants.BOOKING_PAID;
        String expectedBookingStatusFull = Constants.BOOKING_CONFIRM_STATUS;

        Assert.areEqual(expectedPaymentStatusFull, updatedBookingAfterFullPayment.Payment_Status__c, 'Payment Status is not updated correctly');

        Assert.areEqual(expectedBookingStatusFull, updatedBookingAfterFullPayment.Status__c, 'Booking Status is not updated correctly');

        List<Payment_Transaction__c> paymentSecurityTransaction = [SELECT Id FROM Payment_Transaction__c WHERE Type__c = :Constants.TYPE_SECURITY_DEPOSIT ];

        delete paymentSecurityTransaction;

        Booking__c updatedBookingAfterDeletion = [SELECT Id, Status__c, Payment_Status__c FROM Booking__c WHERE Id  = :bookingRec.Id LIMIT 1];

        String expectedAfterPartialDeletionPaymentStatus = Constants.BOOKING_PARTIAL_PAID;

        Assert.areEqual(expectedAfterPartialDeletionPaymentStatus, updatedBookingAfterDeletion.Payment_Status__c, 'Payment Status is not updated correctly');




    }

}