@isTest
public with sharing class BookingTriggerTest {
    
    @TestSetup
    static void makeData(){
        
        List<Contact> conlist = TestDataFactory.createContacts(2);
        List<Car__c> carlist = TestDataFactory.createCars(2);

        List<Booking__c> bookinglist = TestDataFactory.createBookings(2, conlist, carlist);
    }
 
    @isTest
    static void testAfterBookingClosed(){

        Car__c car = [SELECT Id, Total_Bookings_Value__c FROM Car__c LIMIT 1];
        Contact con = [SELECT Id FROM Contact LIMIT 1];

        Booking__c bookingRec =  new Booking__c(
            Car__c = car.Id,
            Customer__c  = con.Id,
            Start_Date_Time__c = DateTime.now().addDays(1),
            End_Date_Time__c = DateTime.now().addDays(3),
            Status__c = Constants.BOOKING_PENDING_STATUS,
            payment_Status__c = Constants.BOOKING_PAYMENT_PENDING,
            Final_Booking_Price__c = 200
        );

        insert bookingRec;

        System_Threshold__mdt securityDepositThreshold = System_Threshold__mdt.getInstance(Constants.SECURITY_DEPOSIT_THRESHOLD);

        Decimal securityDepositPercent = Decimal.valueOf(securityDepositThreshold.value__c) / 100;

        Decimal securityDepositAmount = securityDepositPercent * bookingRec.Final_Booking_Price__c;

        Payment_Transaction__c paymentTransaction = new Payment_Transaction__c(
            Booking__c = bookingRec.Id,
            Amount__c = securityDepositAmount,
            Type__c = Constants.TYPE_SECURITY_DEPOSIT,
            Status__c = Constants.SUCCESS,
            Transaction_Date__c = dateTime.now()
        );

        Payment_Transaction__c rentalTransaction = new Payment_Transaction__c(
            Booking__c = bookingRec.Id,
            Amount__c = bookingRec.Final_Booking_Price__c,
            Type__c = Constants.TYPE_INITIAL_PAYMENT,
            Status__c = Constants.SUCCESS,
            Transaction_Date__c = dateTime.now()
        );


        List<Payment_Transaction__c> paymentTransactionList = new List<Payment_Transaction__c>{paymentTransaction, rentalTransaction};

        insert paymentTransactionList;

        Test.StartTest();

        bookingRec.Status__c = Constants.BOOKING_CLOSED_STATUS;
        update bookingRec;

        Test.StopTest();



        Car__c UpdatedCar = [SELECT Total_Bookings_Value__c FROM Car__c WHERE Id = :car.Id];

        Decimal expectedBookingValue = bookingRec.Final_Booking_Price__c;
        Decimal actualBookingValue = UpdatedCar.Total_Bookings_Value__c;

        Assert.areEqual(expectedBookingValue, actualBookingValue, 'Car Booking value is not updated');
    }

    @isTest
    static void testValidateBookingOverlap(){

        Car__c car = [SELECT Id FROM Car__c LIMIT 1];
        Contact con = [SELECT Id FROM Contact LIMIT 1];

        Booking__c firstbooking = new Booking__c(
                Customer__c = con.Id,
                Car__c = car.Id,
                Start_Date_Time__c = Datetime.now().addDays(1),
                End_Date_Time__c = DateTime.now().addDays(3),
                Status__c = CONSTANTS.BOOKING_PENDING_STATUS,
                payment_status__c = Constants.BOOKING_PAYMENT_PENDING,
                Final_Booking_Price__c = 200
        );


        insert firstbooking;

        Booking__c secondbooking = new Booking__c(
                Customer__c = con.Id,
                Car__c = car.Id,
                Start_Date_Time__c = Datetime.now().addDays(4),
                End_Date_Time__c = DateTime.now().addDays(6),
                Status__c = CONSTANTS.BOOKING_PENDING_STATUS,
                payment_status__c = Constants.BOOKING_PAYMENT_PENDING,
                Final_Booking_Price__c = 200
        );


        insert secondbooking;

        Booking__c overlapbooking = new Booking__c(
                Customer__c = con.Id,
                Car__c = car.Id,
                Start_Date_Time__c = Datetime.now().addDays(2),
                End_Date_Time__c = DateTime.now().addDays(6),
                Status__c = CONSTANTS.BOOKING_PENDING_STATUS,
                payment_status__c = Constants.BOOKING_PAYMENT_PENDING,
                Final_Booking_Price__c = 200
        );

        try{
            insert overlapbooking;
        }catch(DMLException ex){
            String actualErrorMessage = ex.getMessage();
            String expectedErrorMessage = System.Label.Booking_Overlap_Message;
            System.Assert(actualErrorMessage.contains(expectedErrorMessage), 'Booking dates overlap is not working');
        }


    }

        @isTest
    static void testValidateBookingOverlapForUpdate(){

        Car__c car = [SELECT Id FROM Car__c LIMIT 1];
        Contact con = [SELECT Id FROM Contact LIMIT 1];

        Booking__c firstbooking = new Booking__c(
                Customer__c = con.Id,
                Car__c = car.Id,
                Start_Date_Time__c = Datetime.now().addDays(1),
                End_Date_Time__c = DateTime.now().addDays(3),
                Status__c = CONSTANTS.BOOKING_PENDING_STATUS,
                payment_status__c = Constants.BOOKING_PAYMENT_PENDING,
                Final_Booking_Price__c = 200
        );


        insert firstbooking;

        Booking__c secondbooking = new Booking__c(
                Customer__c = con.Id,
                Car__c = car.Id,
                Start_Date_Time__c = Datetime.now().addDays(4),
                End_Date_Time__c = DateTime.now().addDays(6),
                Status__c = CONSTANTS.BOOKING_PENDING_STATUS,
                payment_status__c = Constants.BOOKING_PAYMENT_PENDING,
                Final_Booking_Price__c = 200
        );


        insert secondbooking;

        secondbooking.Start_Date_Time__c = Datetime.now().addDays(2);
        

        try{
            update secondbooking;
        }catch(DMLException ex){
            String actualErrorMessage = ex.getMessage();
            String expectedErrorMessage = System.Label.Booking_Overlap_Message;
            System.Assert(actualErrorMessage.contains(expectedErrorMessage), 'Booking dates overlap is not working');
        }

    }



 
}