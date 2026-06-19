public with sharing class BookingTriggerHandlerService {

    public static void updateTotalBookingValueForCar(List<Booking__c> bookings, Map<Id, Booking__c> oldBookingMap){

        Set<Id> carIdSet = new Set<Id>();

        for(Booking__c booking : bookings){

            String newBookingStatus = booking.Status__c;
            String oldBookingStatus = oldBookingMap.get(booking.Id).Status__c;

            if(newBookingStatus != oldBookingStatus && newBookingStatus == Constants.BOOKING_CLOSED_STATUS){
                carIdSet.add(booking.Car__c);
            }

        }

        if(carIdSet.isEmpty()){
            return;
        }

        System.enqueueJob(new QueueableTotalCarValue(carIdSet));

    }

    public static void validateBookingOverlap(List<Booking__c> bookings){

        Set<Id> carIds = new Set<Id>();

        Set<Id> existingBookingIds = new Set<Id>();


        for(Booking__c booking : bookings){
           
            carIds.add(booking.Car__c);

            if(String.isNotBlank(booking.Id)){
                existingBookingIds.add(booking.Id);
            }

        }

        Set<String> activeBookingStatus = new Set<String>();
        activeBookingStatus.add(Constants.BOOKING_PENDING_STATUS);
        activeBookingStatus.add(Constants.BOOKING_CONFIRM_STATUS);
        activeBookingStatus.add(Constants.BOOKING_STARTED_STATUS);
        activeBookingStatus.add(Constants.BOOKING_COMPLETED_STATUS);
        

        String query = 'SELECT Id, Car__c, Start_Date_Time__c, End_Date_Time__c FROM Booking__c WHERE Car__c IN :carIds AND Status__c IN :activeBookingStatus';


        // for update we have to exclude current booking...
        if(!existingBookingIds.isEmpty()){
            query += 'AND ID NOT IN :existingBookingIds';
        }


        List<Booking__c> existingActiveBookings = Database.query(query);

        Map<Id, List<Booking__c>> carToExistingBookingMap = new Map<Id, List<Booking__c>>();

        for(Booking__c existingbooking : existingActiveBookings){

            if(!carToExistingBookingMap.containsKey(existingbooking.Car__c)){
                carToExistingBookingMap.put(existingbooking.Car__c, new List<Booking__c>());
            }

            carToExistingBookingMap.get(existingbooking.Car__c).add(existingbooking);  

        }


        for(Booking__c newbooking : bookings){

            List<Booking__c> existingBookingList = carToExistingBookingMap.get(newbooking.Car__c);

            if(existingBookingList != null && existingBookingList.size() > 0){

                for(Booking__c existingBooking : existingBookingList){
                    Boolean isOverlap = hasOverlap(newbooking, existingBooking);

                    if(isOverlap){
                        newbooking.addError(System.Label.Booking_Overlap_Message);
                        break;
                    }
                }

            }

            
        }

    }



    public static Boolean hasOverlap(Booking__c newBooking, Booking__c existingBooking){

        return (newBooking.Start_Date_Time__c  <= existingBooking.End_Date_Time__c 
        && newBooking.End_Date_Time__c <= existingBooking.Start_Date_Time__c);

    }

}