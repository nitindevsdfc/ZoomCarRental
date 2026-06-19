@isTest
public with sharing class ReviewTriggerTest {

    @TestSetup
    static void makeData(){
        
        List<Contact> conlist = TestDataFactory.createContacts(1);
        List<Car__c> carlist = TestDataFactory.createCars(1);
        List<Booking__c> bookinglist = TestDataFactory.createBookings(1,conlist,carlist);

    }

    @isTest
    public static void testReviewTriggerHandlerForNegativeRating(){
        List<Contact> conList = [Select Id From Contact];
        List<Booking__c> bookingList = [Select Id From Booking__c];

        System.assert(bookingList.size() > 0, 'No Booking__c created in @TestSetup');

        List<Review__c> reviewList = TestDataFactory.createReviews(1,conList, bookingList,2);

        // validating sharing record is created or not 

        List<Booking__share> bookingShareRecord = [Select parentId From Booking__share 
        WHERE parentId = :bookingList[0].Id];

        System.assert(bookingShareRecord.size() > 0, 'Negative Rating Record is not shared successfully!!');

        List<Case> caselist = [Select Id From case where Review_ID__c = :reviewList[0].Id];

        System.assert(caselist.size() > 0, 'Negative Rating Case Record is not created successfully!!');




    }


    @isTest
    public static void testUpdateReviewTriggerForPositiveRating(){
        
        List<Contact> conlist = [Select Id From Contact];
        List<Booking__c> bookingList = [Select Id From Booking__c];

        List<Review__c> reviewlist = TestDataFactory.createReviews(1, conlist, bookingList, 5);

        Review__c reviewRec = reviewlist[0];

        reviewRec.Rating__c = 2;

        update reviewRec;


        // validating sharing record is created or not 

        List<Booking__share> bookingShareRecord = [Select parentId From Booking__share 
        WHERE parentId = :bookingList[0].Id];

        System.assert(bookingShareRecord.size() > 0, 'Negative Rating Record is not shared successfully!!');

        List<Case> caselist = [Select Id From case where Review_ID__c = :reviewRec.Id];

        System.assert(caselist.size() > 0, 'Negative Rating Case Record is not created successfully!!');
    }


    @isTest
    public static void testInsertforAverageCarRating(){

        List<Contact> conlist = [Select Id, Name From Contact];
        List<Booking__c> bookinglist = [Select Id, Name From Booking__c];
        List<Review__c> firstreviewlist = TestDataFactory.createReviews(1,conlist, bookinglist, 5);
        List<Review__c> secondreviewlist = TestDataFactory.createReviews(1,conlist, bookinglist, 5);

        List<Car__c> carlist = [Select Id, Average_Rating__c From Car__c];


        Integer expectedAverageRating = 5;

        Integer actualAverageRating = Integer.valueOf(carlist[0].Average_Rating__c);

        System.assertEquals(expectedAverageRating, actualAverageRating, 'Car Average Rating is not calculated!');


    }



    @isTest
    public static void testupdateforAverageCarRating(){

        List<Contact> conlist = [Select Id, Name From Contact];
        List<Booking__c> bookinglist = [Select Id, Name From Booking__c];
        List<Review__c> firstreviewlist = TestDataFactory.createReviews(1,conlist, bookinglist, 5);
        List<Review__c> secondreviewlist = TestDataFactory.createReviews(1,conlist, bookinglist, 5);


        firstreviewlist[0].Rating__c = 3;
        update firstreviewlist;

        List<Car__c> carlist = [Select Id, Average_Rating__c From Car__c];


        Integer expectedAverageRating = 4;

        Integer actualAverageRating = Integer.valueOf(carlist[0].Average_Rating__c);

        System.assertEquals(expectedAverageRating, actualAverageRating, 'Car Average Rating is not calculated!');


    }




    @isTest
    public static void testdeleteforAverageCarRating(){

        List<Contact> conlist = [Select Id, Name From Contact];
        List<Booking__c> bookinglist = [Select Id, Name From Booking__c];
        List<Review__c> firstreviewlist = TestDataFactory.createReviews(1,conlist, bookinglist, 5);
        List<Review__c> secondreviewlist = TestDataFactory.createReviews(1,conlist, bookinglist, 5);
        List<Review__c> thirdreviewlist = TestDataFactory.createReviews(1,conlist, bookinglist, 4);
        List<Review__c> fourthreviewlist = TestDataFactory.createReviews(1,conlist, bookinglist, 4);
        List<Review__c> fifthreviewlist = TestDataFactory.createReviews(1,conlist, bookinglist, 3);
        List<Review__c> sixthreviewlist = TestDataFactory.createReviews(1,conlist, bookinglist, 3);

        delete firstreviewlist;
        delete sixthreviewlist;



        List<Car__c> carlist = [Select Id, Average_Rating__c From Car__c];


        Integer expectedAverageRating = 4;

        Integer actualAverageRating = Integer.valueOf(carlist[0].Average_Rating__c);

        System.assertEquals(expectedAverageRating, actualAverageRating, 'Car Average Rating is not calculated!');


    }
}