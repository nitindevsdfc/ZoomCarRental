public with sharing class QueueableTotalCarValue implements Queueable{

    private Set<Id> carIds;

    public QueueableTotalCarValue(Set<Id> carIds){
        this.carIds = carIds;
    }

    public void execute(QueueableContext qc){

        Map<Id, Decimal> carTotalValuesMap = new Map<Id, Decimal>();

        for(AggregateResult ar : [SELECT Car__c carId, SUM(Total_Paid_Amount__c) total FROM Booking__c 
        WHERE Car__c IN :carIds AND Status__c = :Constants.BOOKING_CLOSED_STATUS GROUP BY Car__c]){

            carTotalValuesMap.put((Id)ar.get('carId'), (Decimal)ar.get('total'));

        }

        List<Car__c> carListToUpdate = new List<Car__c>();

        for(Id CarId : carIds){
            carListToUpdate.add(new Car__c(
                Id = CarId,
                Total_Bookings_Value__c  = carTotalValuesMap.get(CarId)
            ));
        }

        try{
            if(!carListToUpdate.isEmpty()){
                update carListToUpdate;
            }

        }catch(Exception e){
            Log logger = Log.get();
            logger.publish(e.getMessage());
        }
    }

}