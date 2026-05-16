/**
 * Test class for OpportunityAmountService.
 * Covers all service layer methods including positive,
 * negative, and edge case scenarios.
 */
@isTest
private class OpportunityAmountServiceTest {

    // ---------- Test Data Setup ----------
    @testSetup
    static void setupTestData() {
        List<Opportunity> testOpps = new List<Opportunity>();

        testOpps.add(new Opportunity(
            Name = 'Test Positive Opp',
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30),
            Amount_1__c = 1000,
            Amount_2__c = 500,
            Amount_3__c = 250
        ));

        testOpps.add(new Opportunity(
            Name = 'Test Negative Opp',
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30),
            Amount_1__c = -100,
            Amount_2__c = -200,
            Amount_3__c = -50
        ));

        testOpps.add(new Opportunity(
            Name = 'Test Mixed Opp',
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30),
            Amount_1__c = 0,
            Amount_2__c = -75,
            Amount_3__c = 100
        ));

        insert testOpps;
    }

    // ---------- Search Tests ----------

    @isTest
    static void testSearchOpportunitiesByName_MultipleMatches() {
        Test.startTest();
        List<Opportunity> results = OpportunityAmountService.searchOpportunitiesByName('Test');
        Test.stopTest();

        System.assertEquals(3, results.size(), 'Should return 3 matching opportunities.');
    }

    @isTest
    static void testSearchOpportunitiesByName_SingleMatch() {
        Test.startTest();
        List<Opportunity> results = OpportunityAmountService.searchOpportunitiesByName('Positive');
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should return 1 matching opportunity.');
        System.assertEquals('Test Positive Opp', results[0].Name, 'Name should match.');
    }

    @isTest
    static void testSearchOpportunitiesByName_BlankInput() {
        Test.startTest();
        List<Opportunity> results = OpportunityAmountService.searchOpportunitiesByName('');
        Test.stopTest();

        System.assertEquals(0, results.size(), 'Should return empty list for blank input.');
    }

    @isTest
    static void testSearchOpportunitiesByName_NullInput() {
        Test.startTest();
        List<Opportunity> results = OpportunityAmountService.searchOpportunitiesByName(null);
        Test.stopTest();

        System.assertEquals(0, results.size(), 'Should return empty list for null input.');
    }

    @isTest
    static void testSearchOpportunitiesByName_NoMatch() {
        Test.startTest();
        List<Opportunity> results = OpportunityAmountService.searchOpportunitiesByName('NonExistentXYZ');
        Test.stopTest();

        System.assertEquals(0, results.size(), 'Should return empty list when no match found.');
    }

    @isTest
    static void testSearchOpportunitiesByName_WithSpaces() {
        Test.startTest();
        List<Opportunity> results = OpportunityAmountService.searchOpportunitiesByName('  Positive  ');
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should trim spaces and find match.');
    }

    // ---------- Update Tests ----------

    @isTest
    static void testUpdateOpportunityAmounts_Success() {
        Opportunity opp = [SELECT Id FROM Opportunity WHERE Name = 'Test Positive Opp' LIMIT 1];
        opp.Amount_1__c = 9999;
        opp.Amount_2__c = -555;
        opp.Amount_3__c = 0;

        Test.startTest();
        Opportunity updated = OpportunityAmountService.updateOpportunityAmounts(opp);
        Test.stopTest();

        System.assertNotEquals(null, updated, 'Updated record should not be null.');
        System.assertEquals(9999, updated.Amount_1__c, 'Amount 1 should be updated.');
        System.assertEquals(-555, updated.Amount_2__c, 'Amount 2 should be updated.');
        System.assertEquals(0, updated.Amount_3__c, 'Amount 3 should be updated.');
    }

    @isTest
    static void testUpdateOpportunityAmounts_NullRecord() {
        Test.startTest();
        try {
            OpportunityAmountService.updateOpportunityAmounts(null);
            System.assert(false, 'Should have thrown an exception for null record.');
        } catch (OpportunityAmountService.OpportunityAmountException ex) {
            System.assert(
                ex.getMessage().contains('cannot be null'),
                'Expected null check exception message.'
            );
        }
        Test.stopTest();
    }

    @isTest
    static void testUpdateOpportunityAmounts_NullId() {
        Opportunity opp = new Opportunity(Name = 'No Id Opp');

        Test.startTest();
        try {
            OpportunityAmountService.updateOpportunityAmounts(opp);
            System.assert(false, 'Should have thrown an exception for null Id.');
        } catch (OpportunityAmountService.OpportunityAmountException ex) {
            System.assert(true, 'Expected exception caught.');
        }
        Test.stopTest();
    }

    @isTest
    static void testUpdateOpportunityAmounts_DmlException() {
        // Fake Id (correct format but doesn't exist) → DML exception throw karel
        Opportunity opp = new Opportunity(
            Id = '0065j00000XXXXXAAA',
            Amount_1__c = 100
        );

        Test.startTest();
        try {
            OpportunityAmountService.updateOpportunityAmounts(opp);
            System.assert(false, 'Should have thrown DML exception.');
        } catch (OpportunityAmountService.OpportunityAmountException ex) {
            System.assert(
                ex.getMessage().contains('Failed to update'),
                'Expected DML exception message.'
            );
        }
        Test.stopTest();
    }

    // ---------- Get By Id Tests ----------

    @isTest
    static void testGetOpportunityById_Success() {
        Opportunity opp = [SELECT Id FROM Opportunity WHERE Name = 'Test Positive Opp' LIMIT 1];

        Test.startTest();
        Opportunity result = OpportunityAmountService.getOpportunityById(opp.Id);
        Test.stopTest();

        System.assertNotEquals(null, result, 'Should return the opportunity.');
        System.assertEquals('Test Positive Opp', result.Name, 'Name should match.');
        System.assertEquals(1000, result.Amount_1__c, 'Amount 1 should match.');
    }

    @isTest
    static void testGetOpportunityById_NullId() {
        Test.startTest();
        try {
            OpportunityAmountService.getOpportunityById(null);
            System.assert(false, 'Should have thrown exception for null Id.');
        } catch (OpportunityAmountService.OpportunityAmountException ex) {
            System.assert(
                ex.getMessage().contains('cannot be null'),
                'Expected null check exception.'
            );
        }
        Test.stopTest();
    }

    @isTest
    static void testGetOpportunityById_NotFound() {
        // Valid Id format pan record exist nahi
        Id fakeId = '0065j00000XXXXXAAA';

        Test.startTest();
        Opportunity result = OpportunityAmountService.getOpportunityById(fakeId);
        Test.stopTest();

        System.assertEquals(null, result, 'Should return null for non-existent Id.');
    }
}