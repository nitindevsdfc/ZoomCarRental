public with sharing class PaymentTransactionTriggerHandlerService {

    public static void handlePaymentTransaction(List<Payment_Transaction__c> paymentTransactions){

        Set<Id> bookingIds = new Set<Id>();

        for(Payment_Transaction__c paymentTransaction : paymentTransactions){

            bookingIds.add(paymentTransaction.Booking__c);

        }

        Set<String> paymentTypeSet = new Set<String>{Constants.TYPE_INITIAL_PAYMENT, Constants.TYPE_SECURITY_DEPOSIT, Constants.TYPE_PARTIAL_PAYMENT};

        List<Booking__c> updateBookingRecords = new List<Booking__c>();

        List<Booking__c> bookingList = [SELECT Id, Status__c, Payment_Status__c, Final_Booking_Price__c, Security_Deposit__c
        , (SELECT Id, Amount__c, Type__c, Status__c FROM Payment_Transactions__r WHERE Status__c = :Constants.SUCCESS AND Type__c IN :paymentTypeSet)
        FROM Booking__c WHERE Id IN :bookingIds];


        for(Booking__c booking : bookingList){
            Decimal initialPayment = 0;
            Decimal partialPayment = 0;
            Decimal securityPayment = 0;

            for(Payment_Transaction__c paymentTransaction : booking.Payment_Transactions__r){
                if(paymentTransaction.Type__c == Constants.TYPE_INITIAL_PAYMENT){
                    initialPayment += paymentTransaction.Amount__c;
                }else if(paymentTransaction.Type__c == Constants.TYPE_PARTIAL_PAYMENT){
                    partialPayment += paymentTransaction.Amount__c;
                }else if(paymentTransaction.Type__c == Constants.TYPE_SECURITY_DEPOSIT){
                    securityPayment += paymentTransaction.Amount__c;
                } 
            }

            booking.Payment_Status__c = calculatePaymentStatus(initialPayment, partialPayment, securityPayment, booking.Final_Booking_Price__c, booking.Security_Deposit__c);
            booking.Status__c = calculateBookingStatus(initialPayment, partialPayment, securityPayment, booking.Status__c);
            updateBookingRecords.add(booking);
        }

        if(!updateBookingRecords.isEmpty()){

            try{
                update updateBookingRecords;
            }catch(Exception e){
                Log logger = Log.get();
                logger.publish(e.getMessage());
            }

        }

    }



    public static String calculatePaymentStatus(Decimal initialPayment, Decimal partialPayment, 
    Decimal securityPayment, Decimal finalBookingPrice, Decimal securityDeposit){

        if(initialPayment ==0 && partialPayment == 0 && securityPayment == 0){
            return Constants.BOOKING_PAYMENT_PENDING;
        }

        Decimal totalRentalPayment = initialPayment + partialPayment;
        Boolean isTotalRentalPaymentCompleted = finalBookingPrice <= totalRentalPayment;
        Boolean isSecurityDepositCompleted = securityDeposit <= securityPayment;

        if(isTotalRentalPaymentCompleted && isSecurityDepositCompleted){
            return Constants.BOOKING_PAID;
        }else{
            return Constants.BOOKING_PARTIAL_PAID;
        }


    }



    public static String calculateBookingStatus(Decimal initialPayment, Decimal partialPayment, Decimal securityPayment, String currentBookingStatus){
        
        if(currentBookingStatus == Constants.BOOKING_PAYMENT_PENDING && (initialPayment > 0 || partialPayment > 0 || securityPayment > 0)){
            return Constants.BOOKING_CONFIRM_STATUS;
        }else{
            return currentBookingStatus;
        }



    }

}