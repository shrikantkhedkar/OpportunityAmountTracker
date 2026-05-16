import { LightningElement, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import searchOpportunities from '@salesforce/apex/OpportunityAmountController.searchOpportunities';
import saveOpportunityAmounts from '@salesforce/apex/OpportunityAmountController.saveOpportunityAmounts';
import refreshOpportunity from '@salesforce/apex/OpportunityAmountController.refreshOpportunity';

export default class OpportunityAmountTracker extends LightningElement {

    @track searchName = '';
    @track suggestions = [];
    @track selectedOpp = null;
    @track isLoading = false;
    pickedOpp = null;

    // ---------- Arrow Icon Logic ----------
    get amount1Icon() {
        return this.getIconName(this.selectedOpp?.Amount_1__c);
    }
    get amount1Variant() {
        return this.getIconVariant(this.selectedOpp?.Amount_1__c);
    }
    get showAmount1Arrow() {
        return this.hasValue(this.selectedOpp?.Amount_1__c);
    }

    get amount2Icon() {
        return this.getIconName(this.selectedOpp?.Amount_2__c);
    }
    get amount2Variant() {
        return this.getIconVariant(this.selectedOpp?.Amount_2__c);
    }
    get showAmount2Arrow() {
        return this.hasValue(this.selectedOpp?.Amount_2__c);
    }

    get amount3Icon() {
        return this.getIconName(this.selectedOpp?.Amount_3__c);
    }
    get amount3Variant() {
        return this.getIconVariant(this.selectedOpp?.Amount_3__c);
    }
    get showAmount3Arrow() {
        return this.hasValue(this.selectedOpp?.Amount_3__c);
    }

    // Value ahe ka check karto (null, undefined, blank string handle karto)
    hasValue(value) {
        return value !== null && value !== undefined && value !== '';
    }

    getIconName(value) {
        const num = Number(value);
        return num >= 0 ? 'utility:arrowup' : 'utility:arrowdown';
    }

    getIconVariant(value) {
        const num = Number(value);
        return num >= 0 ? 'success' : 'error';
    }

    get showSuggestions() {
        return this.suggestions && this.suggestions.length > 0;
    }

    // ---------- Live Search ----------
    handleSearchNameChange(event) {
        this.searchName = event.target.value;

        // User type karto ahe — stale picked opp clear kara
        this.pickedOpp = null;

        if (!this.searchName || this.searchName.trim() === '') {
            this.suggestions = [];
            return;
        }

        // Debounce: 300ms wait karto user thaambla ki Apex call jato
        window.clearTimeout(this.delayTimeout);
        this.delayTimeout = setTimeout(() => {
            this.fetchSuggestions(this.searchName);
        }, 300);
    }

    fetchSuggestions(name) {
        searchOpportunities({ searchName: name })
            .then(result => {
                this.suggestions = result || [];
            })
            .catch(error => {
                this.suggestions = [];
                console.error('Suggestion fetch failed:', error);
            });
    }

    // ---------- Suggestion Pick (Dropdown click) ----------
    handlePickSuggestion(event) {
        const oppId = event.currentTarget.dataset.id;
        const opp = this.suggestions.find(o => o.Id === oppId);
        if (opp) {
            this.searchName = opp.Name;
            this.pickedOpp = { ...opp };
            this.suggestions = [];

            // FIX 1: Khalcha details box turant hide kara
            // Jenekarun adhichi opportunity chi data disu naye
            this.selectedOpp = null;
        }
    }

    // ---------- Select Button Click ----------
    handleSelect() {
        if (!this.searchName || this.searchName.trim() === '') {
            this.showToast('Warning', 'Please enter an opportunity name.', 'warning');
            return;
        }

        // Adhicha selectedOpp clear kara, naveen show karaychya adhi
        this.selectedOpp = null;

        // Jar user ne dropdown madhun pick kelay, tar to use kara
        if (this.pickedOpp && this.pickedOpp.Name === this.searchName) {
            this.selectedOpp = { ...this.pickedOpp };
            this.suggestions = [];
            return;
        }

        // Nahi tar Apex search marun match shodha
        this.isLoading = true;
        searchOpportunities({ searchName: this.searchName })
            .then(result => {
                if (!result || result.length === 0) {
                    this.showToast('Info', 'No opportunity found with that name.', 'info');
                    this.selectedOpp = null;
                    return;
                }
                const exact = result.find(o => o.Name.toLowerCase() === this.searchName.toLowerCase());
                this.selectedOpp = { ...(exact || result[0]) };
                this.suggestions = [];
            })
            .catch(error => {
                this.showToast('Error', this.getErrorMessage(error), 'error');
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    // ---------- Edit / Save / Refresh ----------
    handleAmountChange(event) {
        const field = event.target.dataset.field;
        const value = event.target.value;
        this.selectedOpp = {
            ...this.selectedOpp,
            [field]: value === '' ? null : Number(value)
        };
    }

    handleSave() {
        if (!this.selectedOpp || !this.selectedOpp.Id) {
            this.showToast('Error', 'No opportunity selected.', 'error');
            return;
        }

        this.isLoading = true;
        saveOpportunityAmounts({
            oppId: this.selectedOpp.Id,
            amt1: this.selectedOpp.Amount_1__c,
            amt2: this.selectedOpp.Amount_2__c,
            amt3: this.selectedOpp.Amount_3__c
        })
            .then(result => {
                this.selectedOpp = { ...result };
                this.showToast('Success', 'Amounts saved successfully.', 'success');
            })
            .catch(error => {
                this.showToast('Error', this.getErrorMessage(error), 'error');
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    handleRefresh() {
        if (!this.selectedOpp || !this.selectedOpp.Id) {
            return;
        }

        this.isLoading = true;
        refreshOpportunity({ oppId: this.selectedOpp.Id })
            .then(result => {
                this.selectedOpp = { ...result };
                this.showToast('Success', 'Refreshed.', 'success');
            })
            .catch(error => {
                this.showToast('Error', this.getErrorMessage(error), 'error');
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    // ---------- Helpers ----------
    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        }));
    }

    getErrorMessage(error) {
        if (error && error.body && error.body.message) {
            return error.body.message;
        }
        return 'An unexpected error occurred.';
    }
}