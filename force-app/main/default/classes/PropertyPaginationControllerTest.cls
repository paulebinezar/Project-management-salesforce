@isTest
public class PropertyPaginationControllerTest {

    @TestSetup
    static void setupData() {
        // Create test properties
        List<Property__c> props = new List<Property__c>();
        for (Integer i = 1; i <= 30; i++) {
            props.add(new Property__c(
                Property_Name__c = 'Test-P-00' + i,
                Address__c = 'Test Address',
                City__c = 'Chennai',
                State__c = 'Tamil Nadu',
                Rent__c = 20000 + (i * 1000),
                Status__c = (Math.mod(i, 2) == 0) ? 'Available' : 'Occupied',
                Furnishing_Status__c = 'Furnished',
                Postal_Code__c = '600001',
                Country__c = 'India',
                Type__c = 'Residential',
                Description__c = 'Test property ' + i
            ));
        }
        insert props;
    }

    @isTest
    static void testGetPropertiesFirstPage() {
        Test.startTest();
        Map<String, Object> result = PropertyPaginationController.getProperties(
            25, 1, null, null, '', ''
        );
        Test.stopTest();

        List<Property__c> records = (List<Property__c>) result.get('records');
        System.assertEquals(25, records.size(), 'Should return 25 records on first page');
        System.assertEquals(30, (Integer) result.get('totalRecords'), 'Total should be 30');
        System.assertEquals(2, (Integer) result.get('totalPages'), 'Should have 2 pages');
    }

    @isTest
    static void testGetPropertiesSecondPage() {
        Test.startTest();
        Map<String, Object> result = PropertyPaginationController.getProperties(
            25, 2, null, null, '', ''
        );
        Test.stopTest();

        List<Property__c> records = (List<Property__c>) result.get('records');
        System.assertEquals(5, records.size(), 'Second page should have 5 records');
    }

    @isTest
    static void testFilterByRent() {
        Test.startTest();
        Map<String, Object> result = PropertyPaginationController.getProperties(
            25, 1, 40000.0, 60000.0, '', ''
        );
        Test.stopTest();

        List<Property__c> records = (List<Property__c>) result.get('records');
        for (Property__c p : records) {
            System.assert(
                p.Rent__c >= 40000 && p.Rent__c <= 60000,
                'Rent should be in range'
            );
        }
    }

    @isTest
    static void testFilterByStatus() {
        Test.startTest();
        Map<String, Object> result = PropertyPaginationController.getProperties(
            25, 1, null, null, 'Available', ''
        );
        Test.stopTest();

        List<Property__c> records = (List<Property__c>) result.get('records');
        for (Property__c p : records) {
            System.assertEquals('Available', p.Status__c, 'Only available properties');
        }
    }

    @isTest
    static void testFilterByFurnishing() {
        Test.startTest();
        Map<String, Object> result = PropertyPaginationController.getProperties(
            25, 1, null, null, '', 'Furnished'
        );
        Test.stopTest();

        List<Property__c> records = (List<Property__c>) result.get('records');
        System.assert(records.size() > 0, 'Should find furnished properties');
    }

    @isTest
    static void testAutoAssignVendor() {
        // FIX: Use actual field names from schema — Name (standard), Phone_Number__c, Email__c
        Vendor__c v1 = new Vendor__c(
            Name__c = 'Vendor A',
            Phone_Number__c = '9999999991',
            Email__c = 'vendora@test.com'
        );
        Vendor__c v2 = new Vendor__c(
            Name__c = 'Vendor B',
            Phone_Number__c = '9999999992',
            Email__c = 'vendorb@test.com'
        );
        insert new List<Vendor__c>{ v1, v2 };

        Property__c prop = [SELECT Id FROM Property__c LIMIT 1];

        // Give v1 one existing open request so v2 has less workload
        Maintenance_Request__c existing = new Maintenance_Request__c(
            Property__c = prop.Id,
            Vendor__c = v1.Id,
            Status__c = 'Open',
            Description__c = 'Existing request'
        );
        insert existing;

        Test.startTest();
        // New request — trigger should assign to v2 (least workload)
        Maintenance_Request__c newReq = new Maintenance_Request__c(
            Property__c = prop.Id,
            Status__c = 'Open',
            Description__c = 'New request'
        );
        insert newReq;
        Test.stopTest();

        Maintenance_Request__c inserted = [
            SELECT Vendor__c
            FROM Maintenance_Request__c
            WHERE Id = :newReq.Id
        ];
        System.assertEquals(v2.Id, inserted.Vendor__c, 'Should assign to vendor with least workload');
    }

    @isTest
    static void testNoVendorsDoesNotCrash() {
        // Edge case: no vendors exist — trigger should not throw error
        Property__c prop = [SELECT Id FROM Property__c LIMIT 1];

        Test.startTest();
        Maintenance_Request__c newReq = new Maintenance_Request__c(
            Property__c = prop.Id,
            Status__c = 'Open',
            Description__c = 'Request with no vendors'
        );
        insert newReq; // Should not throw
        Test.stopTest();

        System.assert(true, 'No exception thrown when no vendors exist');
    }
}