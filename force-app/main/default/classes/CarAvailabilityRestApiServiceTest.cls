@isTest
public with sharing class CarAvailabilityRestApiServiceTest {
    
    @TestSetup
    static void makeData(){
        
        List<Contact> conList = TestDataFactory.createContacts(2);
        List<Car__c> carList = TestDataFactory.createCars(1);
        List<Booking__c> booking = TestDataFactory.createBookings(1, conList, carList);
    }

    @isTest
    static void testGetAvailableCars(){

            Test.StartTest();

            RestRequest req = new RestRequest();
            RestResponse res = new RestResponse();

            RestContext.request = req;
            RestContext.response = res;

            req.params.put('startDate',formatDate(date.today().addDays(10)));
            req.params.put('endDate',formatDate(date.today().addDays(30)));
            req.params.put('location','Pune');
            req.params.put('fuelType','Petrol');
            req.params.put('transmissionType','Automatic');

            CarAvailabilityRestApiService.responseWrapper response = CarAvailabilityRestApiService.getAvailableCars();

            
            System.Assert.areEqual(true, response.success);


            Test.StopTest();
        }

    private Static String formatDate(Date inputdate){

        return inputdate.year() + '-' + inputdate.month() + '-' + inputdate.day();

    }

}