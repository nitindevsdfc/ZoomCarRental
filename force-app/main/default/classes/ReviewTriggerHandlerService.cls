public with sharing class ReviewTriggerHandlerService {

    public static void shareLowRatingAndCreateCase(List<Review__c> reviews){

        Group customerSupportGroup = [SELECT Id FROM group WHERE DeveloperName = :Constants.CUSTOMER_SUPPORT_PUBLIC_GROUP];

        Set<Id> bookingIdSet = new Set<Id>(); 

        for(Review__c reviewRec : reviews){
            bookingIdSet.add(reviewRec.Booking__c);
        }

        List<Booking__share> existingShare = [SELECT parentId FROM Booking__share WHERE parentId IN :bookingIdSet
        AND userOrGroupId = :customerSupportGroup.Id AND RowCause = :Schema.Booking__share.RowCause.Manual];


        Set<Id> alreadySharedBookingId = new Set<Id>();

        for(Booking__share shareRecord : existingShare){
            alreadySharedBookingId.add(shareRecord.parentId);
        }

        List<Booking__share> bookingShareList = new List<Booking__share>();

        for(Id bookingId : bookingIdSet){
            if(!alreadySharedBookingId.contains(bookingId)){
                Booking__share shareWithCustomerSupport = new Booking__share();
                shareWithCustomerSupport.ParentId = bookingId;
                shareWithCustomerSupport.UserOrGroupId = customerSupportGroup.Id;
                shareWithCustomerSupport.AccessLevel = 'Read';
                shareWithCustomerSupport.RowCause = Schema.Booking__share.RowCause.Manual;
                bookingShareList.add(shareWithCustomerSupport);
            }
        }


        if(!bookingShareList.isEmpty()){

            try{
                insert bookingShareList;
            }Catch(Exception e){

                Log logger = Log.get();
                logger.publish(e.getMessage());

            }

        }

        createCaseForLowRating(reviews);

    }



    private static void createCaseForLowRating(List<Review__c> reviews){

        Id reviewIssueRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName()
        .get(Constants.NEGATIVE_REVIEW_RECORD_TYPE).getRecordTypeId();

        Set<Id> reviewIdSet = new Set<Id>();

        for(Review__c review : reviews){

            reviewIdSet.add(review.Id);

        }

        List<Review__c> reviewList = [SELECT Id, Rating__c, Booking__c, Comments__c, Customer__c, Booking__r.Car__c FROM Review__c WHERE Id IN :reviewIdSet];

        List<Case> existingCaseList = [SELECT Id, Review_ID__c FROM Case
        WHERE recordTypeId = :reviewIssueRecordTypeId AND Type = :Constants.NEGATIVE_REVIEW_CASE_TYPE
        AND Review_ID__c IN :reviewIdSet];

        Set<Id> existingReviewId = new Set<Id>();

        for(Case caseRecord : existingCaseList){
            existingReviewId.add(caseRecord.Review_ID__c);
        }

        List<Case> caseListToCreated = new List<Case>();

        for(Review__c reviewRec : reviewList){

            if(!existingReviewId.contains(reviewRec.Id)){
                caseListToCreated.add(new Case(
                    recordTypeId = reviewIssueRecordTypeId,
                    Type = Constants.NEGATIVE_REVIEW_CASE_TYPE,
                    Priority = Constants.CASE_PRIORITY_MEDIUM,
                    Review_ID__c = reviewRec.Id,
                    Related_Booking__c = reviewRec.Booking__c,
                    Related_Car__c = reviewRec.Booking__r.Car__c,
                    ContactId = reviewRec.Customer__c,
                    Subject = 'Low Rating Review' + reviewRec.Rating__c + 'Stars',
                    Description = 'Review Comments' + reviewRec.Comments__c
                ));
            }

        }

        if(!caseListToCreated.isEmpty()){

            try{
                insert caseListToCreated;
            }Catch(Exception e){

                Log logger = Log.get();
                logger.publish(e.getMessage());

            }

        }

    }



    public static void updateCarAverageRating(List<Review__c> reviewlist){
        
        set<Id> bookingIdSet = new set<Id>();
        set<Id> carIdSet = new set<Id>();
        Map<Id, Id> carReviewIdMap = new Map<Id,Id>();
        Map<Id, Decimal> averageRatingCarMap = new Map<Id, Decimal>();
        List<Car__c> carListToUpdate = new List<Car__c>();

        for(Review__c reviewRec : reviewlist){
            if(reviewRec.Booking__c != null){
                bookingIdSet.add(reviewRec.Booking__c);
            }
        }

        // get all the booking records.

        Map<Id, Booking__c> bookings = new Map<Id, Booking__c>([Select Id, Car__c FROM Booking__c WHERE Id IN :bookingIdSet]);

        for(Review__c review : reviewlist){
            
            if(bookings.containsKey(review.Booking__c)){
                Id CarId = bookings.get(review.Booking__c).Car__c;
                carIdSet.add(CarId);
                carReviewIdMap.put(review.Id, carId);
            }
        }


        for(AggregateResult ar : [Select Booking__r.Car__c carId, AVG(Rating__c) totalAvgRating 
        From Review__c WHERE Booking__r.Car__c IN :carIdSet Group By Booking__r.Car__c]){

            Id carId = (Id)ar.get('carId');
            Decimal avgRating  = (Decimal)ar.get('totalAvgRating');
            averageRatingCarMap.put(carId, avgRating.round(System.RoundingMode.HALF_UP));
        }

        

        for(Id carId : carIdSet){

            carListToUpdate.add(new Car__c(
                Id = carId,
                Average_Rating__c = averageRatingCarMap.containsKey(carId) ? averageRatingCarMap.get(carId) : 0
            ));

        }


        if(!carListToUpdate.isEmpty()){
            try{
                update carListToUpdate;
            }catch(Exception e ){
                System.debug(e.getMessage());
                Log Logger = Log.get();
                logger.publish(e.getMessage());
            }
        }
    }

}