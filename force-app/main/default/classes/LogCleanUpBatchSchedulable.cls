public with sharing class LogCleanUpBatchSchedulable implements Schedulable {


    public void execute(SchedulableContext sc){

        Database.executeBatch(new LogCleanUpBatch(),200);

    }
}