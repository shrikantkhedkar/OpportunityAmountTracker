/**
 * OpportunityAmountService
 * Service layer for Opportunity Amount operations.
 */
public with sharing class OpportunityAmountService {

    public static List<Opportunity> searchOpportunitiesByName(String searchName) {
        if (String.isBlank(searchName)) {
            return new List<Opportunity>();
        }
        String searchKey = '%' + String.escapeSingleQuotes(searchName.trim()) + '%';
        return [
            SELECT Id, Name, Amount_1__c, Amount_2__c, Amount_3__c
            FROM Opportunity
            WHERE Name LIKE :searchKey
            ORDER BY Name
            LIMIT 50
        ];
    }

    public static Opportunity updateOpportunityAmounts(Opportunity opp) {
        if (opp == null || opp.Id == null) {
            throw new OpportunityAmountException('Opportunity record or Id cannot be null.');
        }
        try {
            update opp;
        } catch (DmlException ex) {
            throw new OpportunityAmountException('Failed to update Opportunity: ' + ex.getMessage());
        }
        return getOpportunityById(opp.Id);
    }

    public static Opportunity getOpportunityById(Id oppId) {
        if (oppId == null) {
            throw new OpportunityAmountException('Opportunity Id cannot be null.');
        }
        List<Opportunity> opps = [
            SELECT Id, Name, Amount_1__c, Amount_2__c, Amount_3__c
            FROM Opportunity
            WHERE Id = :oppId
            LIMIT 1
        ];
        return opps.isEmpty() ? null : opps[0];
    }

    public class OpportunityAmountException extends Exception {}
}