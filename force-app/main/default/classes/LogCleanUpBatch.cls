public with sharing class LogCleanUpBatch implements Database.Batchable<SObject>, Database.Stateful {

    private Integer daysToKeep ;
    private Integer recordsProcessed = 0;
    private Integer recordsDeletedSuccessfully = 0;
    private Integer recordDeletionFailed = 0;
    private String notificationEmail;

    public LogCleanUpBatch() {
        loadConfiguration();
    }

    private void loadConfiguration() {
        System_Threshold__mdt logCleanUpMdt =
            System_Threshold__mdt.getInstance('Log_Clean_up_Notification');

        if (logCleanUpMdt != null && String.isNotBlank(logCleanUpMdt.Value__c)) {
            notificationEmail = logCleanUpMdt.Value__c;
        }

        System_Threshold__mdt daysToKeepMdt =
            System_Threshold__mdt.getInstance('Days_To_Keep_Logs');

        if (daysToKeepMdt != null && String.isNotBlank(daysToKeepMdt.Value__c)) {
            daysToKeep = Integer.valueOf(daysToKeepMdt.Value__c);
        }
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {

        DateTime cutOffDateTime = DateTime.now().addDays(-daysToKeep);

        return Database.getQueryLocator([
            SELECT Id
            FROM LogEvent__c
            WHERE CreatedDate < :cutOffDateTime
        ]);
    }

    public void execute(Database.BatchableContext bc, List<SObject> scope) {

        if (scope == null || scope.isEmpty()) {
            return;
        }

        recordsProcessed += scope.size();

        List<Database.DeleteResult> results = Database.delete(scope, false);

        Log logger = Log.get();

        for (Database.DeleteResult result : results) {

            if (result.isSuccess()) {
                recordsDeletedSuccessfully++;
            } else {
                recordDeletionFailed++;

                for (Database.Error err : result.getErrors()) {
                    logger.add('Record Deletion Failed: ' + err.getMessage());
                }
            }
        }

        logger.publish();
    }

    public void finish(Database.BatchableContext bc) {

        if (String.isBlank(notificationEmail)) {
            return;
        }

        String subject = 'LogClean Batch Completed - ' +
                         DateTime.now().format('MM dd, yyyy');

        String body = 'Log CleanUp Batch Job Completed\n\n' +
                      'Records Processed Successfully : ' + recordsProcessed + '\n' +
                      'Records Deleted Successfully : ' + recordsDeletedSuccessfully + '\n' +
                      'Records Deletion Failed : ' + recordDeletionFailed + '\n' +
                      'This is automated report from ZoomCar Rental Company...';

        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setToAddresses(new String[] { notificationEmail });
        mail.setSenderDisplayName('Zoom Car Rental Service');
        mail.setSubject(subject);
        mail.setPlainTextBody(body);

        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
    }
}