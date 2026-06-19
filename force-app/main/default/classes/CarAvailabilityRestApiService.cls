@Restresource(urlMapping='/v1/cars/available/*')
global with sharing class CarAvailabilityRestApiService {

    @HttpGet
    global static responseWrapper getAvailableCars(){

        RestRequest req = RestContext.request;
        
        Date startDate = Date.valueOf(req.params.get('startDate'));

        Date endDate = Date.valueOf(req.params.get('endDate'));

        String fuelType = req.params.get('fuelType');

        String transMissionType = req.params.get('transMissionType');

        String location = req.params.get('location');

        if(startDate == null || endDate == null){
            return new responseWrapper(false, 'Start Date and End Date are required', null);
        }

        if(String.isBlank(location)){
            return new responseWrapper(false, 'location is required', null);
        }

        if(startDate > endDate){
            return new responseWrapper(false, 'start date must be less than end date', null);
        }

        Set<Id> bookedCarId = new Set<Id>();

        Datetime startDateTime  = Datetime.newInstance(startDate, Time.newInstance(0,0,0,0));

        Datetime endDateTime  = Datetime.newInstance(endDate, Time.newInstance(23,59,59,0));



        for(Booking__c booking : [SELECT Id, Car__c FROM Booking__c WHERE Start_Date_Time__c >= :startDateTime AND End_Date_Time__c <= :endDateTime]){

            bookedCarId.add(booking.Car__c);

        }


        String available = Constants.AVAILABLE_CARS;

        String query = 'SELECT Id, Name, Rental_Rate_Per_Day__c, Primary_Image_Url__c, Fuel_Type__c, Car_Family__c, Transmission_Type__c, Car_Description__c, PickupLocation__c FROM Car__c';

        query = query + ' WHERE Id NOT IN :bookedCarId AND PickupLocation__c =:location AND Availability_Status__c = :available';

        if(String.isNotBlank(fuelType)){
            query = query + ' AND Fuel_Type__c = :fuelType';
        }

        if(String.isNotBlank(transMissionType)){
            query = query + ' AND Transmission_Type__c =:transMissionType';
        }

        List<Car__c> cars = Database.query(query);

        if(cars.isEmpty()){
            return new responseWrapper(false, 'No Cars Available for the given range date', null);
        }

        List<carResponseWrapper> carResponseWrappers = new List<carResponseWrapper>();

        for(Car__c car : cars){

            carResponseWrapper carResponse = new carResponseWrapper(car);
            carResponseWrappers.add(carResponse);

        }


        return new responseWrapper(true, 'Available Cars', carResponseWrappers);

    }


    global class responseWrapper{

        public boolean success;
        public String message;
        public List<carResponseWrapper> cars;

        public responseWrapper(Boolean success, String message, List<carResponseWrapper> cars){
            this.success = success;
            this.message = message;
            this.cars = cars;
        }

    }


    global class carResponseWrapper{

        public String Id;
        public String Name;
        public Decimal rentalRate;
        public String imageUrl;
        public String fuelType;
        public String family;
        public String transmissionType;
        public String description;
        public String location;


        public carResponseWrapper(Car__c car){

            this.Id = car.Id;
            this.Name = car.Name;
            this.rentalRate = car.Rental_Rate_Per_Day__c;
            this.imageUrl = car.Primary_Image_Url__c;
            this.fuelType = car.Fuel_Type__c;
            this.family = car.Car_Family__c;
            this.transmissionType = car.Transmission_Type__c;
            this.description = car.Car_Description__c;
            this.location = car.PickupLocation__c;

        }

    }

}