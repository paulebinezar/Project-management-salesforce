trigger MaintenanceRequestTrigger on Maintenance_Request__c (before insert) {
    // FIX: pass Trigger.new directly — matches the method signature
    MaintenanceRequestHandler.assignVendor(Trigger.new);
}