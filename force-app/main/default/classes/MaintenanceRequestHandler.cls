public with sharing class MaintenanceRequestHandler {

    public static void assignVendor(List<Maintenance_Request__c> newRequests) {

        // Count how many active requests each vendor currently has
        List<AggregateResult> vendorWorkload = [
            SELECT Vendor__c, COUNT(Id) workloadCount
            FROM Maintenance_Request__c
            WHERE Status__c IN ('Open', 'In Progress')
            AND Vendor__c != null
            GROUP BY Vendor__c
        ];

        // Build a map: vendorId -> current workload count
        Map<Id, Integer> workloadMap = new Map<Id, Integer>();
        for (AggregateResult ar : vendorWorkload) {
            workloadMap.put((Id) ar.get('Vendor__c'), (Integer) ar.get('workloadCount'));
        }

        // Get all vendors
        List<Vendor__c> allVendors = [SELECT Id FROM Vendor__c];

        if (allVendors.isEmpty()) return;

        // For each new request, find the vendor with the least workload
        for (Maintenance_Request__c req : newRequests) {
            Id leastBusyVendor = null;
            Integer lowestCount = 999999; // FIX: Integer.MAX_VALUE does not exist in Apex

            for (Vendor__c v : allVendors) {
                Integer count = workloadMap.containsKey(v.Id) ? workloadMap.get(v.Id) : 0;
                if (count < lowestCount) {
                    lowestCount = count;
                    leastBusyVendor = v.Id;
                }
            }

            req.Vendor__c = leastBusyVendor;
            workloadMap.put(leastBusyVendor, lowestCount + 1);
        }
    }
}