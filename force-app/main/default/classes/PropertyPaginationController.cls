public with sharing class PropertyPaginationController {

    @AuraEnabled
    public static Map<String, Object> getProperties(
        Integer pageSize,
        Integer pageNumber,
        Decimal minRent,
        Decimal maxRent,
        String status,
        String furnishingStatus
    ) {
        String baseCondition = ' WHERE Id != null';

        if (minRent != null) {
            baseCondition += ' AND Rent__c >= ' + minRent;
        }
        if (maxRent != null) {
            baseCondition += ' AND Rent__c <= ' + maxRent;
        }
        if (String.isNotBlank(status)) {
            baseCondition += ' AND Status__c = \'' + String.escapeSingleQuotes(status) + '\'';
        }
        if (String.isNotBlank(furnishingStatus)) {
            baseCondition += ' AND Furnishing_Status__c = \'' + String.escapeSingleQuotes(furnishingStatus) + '\'';
        }

        Integer totalRecords = Database.countQuery(
            'SELECT COUNT() FROM Property__c' + baseCondition
        );

        Integer offsetValue = (pageNumber - 1) * pageSize;

        List<Property__c> records = Database.query(
            'SELECT Id, Name, City__c, State__c, Rent__c, Status__c, Furnishing_Status__c ' +
            'FROM Property__c' + baseCondition +
            ' ORDER BY Name LIMIT :pageSize OFFSET :offsetValue'
        );

        Integer totalPages = (Integer) Math.ceil((Double) totalRecords / pageSize);
        if (totalPages == 0) totalPages = 1;

        return new Map<String, Object>{
            'records'      => records,
            'totalRecords' => totalRecords,
            'totalPages'   => totalPages
        };
    }
}