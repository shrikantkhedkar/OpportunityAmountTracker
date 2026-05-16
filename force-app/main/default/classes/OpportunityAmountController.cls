/**
 * OpportunityAmountController
 * Apex controller for OpportunityAmountTracker Lightning Component.
 */
public with sharing class OpportunityAmountController {

    @AuraEnabled(cacheable=true)
    public static List<Opportunity> searchOpportunities(String searchName) {
        try {
            return OpportunityAmountService.searchOpportunitiesByName(searchName);
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
    }

    @AuraEnabled
    public static Opportunity saveOpportunityAmounts(Id oppId, Decimal amt1, Decimal amt2, Decimal amt3) {
        try {
            Opportunity opp = new Opportunity(
                Id = oppId,
                Amount_1__c = amt1,
                Amount_2__c = amt2,
                Amount_3__c = amt3
            );
            return OpportunityAmountService.updateOpportunityAmounts(opp);
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
    }

    @AuraEnabled
    public static Opportunity refreshOpportunity(Id oppId) {
        try {
            return OpportunityAmountService.getOpportunityById(oppId);
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
    }
}