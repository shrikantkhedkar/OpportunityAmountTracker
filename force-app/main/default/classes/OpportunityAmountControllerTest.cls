/**
 * Test class for OpportunityAmountController.
 * Covers all AuraEnabled methods including success and error scenarios.
 */
@isTest
private class OpportunityAmountControllerTest {

    @testSetup
    static void setupTestData() {
        List<Opportunity> testOpps = new List<Opportunity>();

        testOpps.add(new Opportunity(
            Name = 'Controller Test Opp 1',
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30),
            Amount_1__c = 500,
            Amount_2__c = -100,
            Amount_3__c = 0
        ));

        testOpps.add(new Opportunity(
            Name = 'Controller Test Opp 2',
            StageName = 'Qualification',
            CloseDate = Date.today().addDays(60),
            Amount_1__c = 2000,
            Amount_2__c = 1500,
            Amount_3__c = 750
        ));

        insert testOpps;
    }

    // ---------- Search Tests ----------

    @isTest
    static void testSearchOpportunities_Success() {
        Test.startTest();
        List<Opportunity> results = OpportunityAmountController.searchOpportunities('Controller Test');
        Test.stopTest();

        System.assertEquals(2, results.size(), 'Should find 2 opportunities.');
    }

    @isTest
    static void testSearchOpportunities_BlankInput() {
        Test.startTest();
        List<Opportunity> results = OpportunityAmountController.searchOpportunities('');
        Test.stopTest();

        System.assertEquals(0, results.size(), 'Should return empty list for blank input.');
    }

    @isTest
    static void testSearchOpportunities_NoMatch() {
        Test.startTest();
        List<Opportunity> results = OpportunityAmountController.searchOpportunities('XYZNotFound');
        Test.stopTest();

        System.assertEquals(0, results.size(), 'Should return empty list when no match.');
    }

    // ---------- Save Tests ----------

    @isTest
    static void testSaveOpportunityAmounts_Success() {
        Opportunity opp = [SELECT Id FROM Opportunity WHERE Name = 'Controller Test Opp 1' LIMIT 1];

        Test.startTest();
        Opportunity updated = OpportunityAmountController.saveOpportunityAmounts(
            opp.Id, 1234, -567, 0
        );
        Test.stopTest();

        System.assertNotEquals(null, updated, 'Updated record should not be null.');
        System.assertEquals(1234, updated.Amount_1__c, 'Amount 1 should be updated.');
        System.assertEquals(-567, updated.Amount_2__c, 'Amount 2 should be updated.');
        System.assertEquals(0, updated.Amount_3__c, 'Amount 3 should be updated.');
    }

    @isTest
    static void testSaveOpportunityAmounts_NullId() {
        Test.startTest();
        try {
            OpportunityAmountController.saveOpportunityAmounts(null, 100, 200, 300);
            System.assert(false, 'Should have thrown AuraHandledException.');
        } catch (AuraHandledException ex) {
            System.assert(true, 'Expected AuraHandledException caught.');
        }
        Test.stopTest();
    }

    @isTest
    static void testSaveOpportunityAmounts_NullAmounts() {
        Opportunity opp = [SELECT Id FROM Opportunity WHERE Name = 'Controller Test Opp 1' LIMIT 1];

        Test.startTest();
        Opportunity updated = OpportunityAmountController.saveOpportunityAmounts(
            opp.Id, null, null, null
        );
        Test.stopTest();

        System.assertNotEquals(null, updated, 'Updated record should not be null.');
        System.assertEquals(null, updated.Amount_1__c, 'Amount 1 should be null.');
        System.assertEquals(null, updated.Amount_2__c, 'Amount 2 should be null.');
        System.assertEquals(null, updated.Amount_3__c, 'Amount 3 should be null.');
    }

    // ---------- Refresh Tests ----------

    @isTest
    static void testRefreshOpportunity_Success() {
        Opportunity opp = [SELECT Id FROM Opportunity WHERE Name = 'Controller Test Opp 2' LIMIT 1];

        Test.startTest();
        Opportunity refreshed = OpportunityAmountController.refreshOpportunity(opp.Id);
        Test.stopTest();

        System.assertNotEquals(null, refreshed, 'Refreshed record should not be null.');
        System.assertEquals('Controller Test Opp 2', refreshed.Name, 'Name should match.');
        System.assertEquals(2000, refreshed.Amount_1__c, 'Amount 1 should match.');
    }

    @isTest
    static void testRefreshOpportunity_NullId() {
        Test.startTest();
        try {
            OpportunityAmountController.refreshOpportunity(null);
            System.assert(false, 'Should have thrown AuraHandledException.');
        } catch (AuraHandledException ex) {
            System.assert(true, 'Expected AuraHandledException caught.');
        }
        Test.stopTest();
    }
}