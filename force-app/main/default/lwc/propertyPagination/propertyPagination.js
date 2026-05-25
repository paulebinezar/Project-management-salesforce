import { LightningElement, track } from 'lwc';
import getProperties from '@salesforce/apex/PropertyPaginationController.getProperties';

export default class PropertyPagination extends LightningElement {

    // Track reactive properties
    @track properties = [];
    @track pageNumber = 1;
    @track totalPages = 1;
    @track totalRecords = 0;

    // Page size
    pageSize = 25;

    // Filter values — null/empty means ignore that filter
    minRent = null;
    maxRent = null;
    status = '';
    furnishingStatus = '';

    // Dropdown options — must match your picklist values exactly
    statusOptions = [
        { label: '-- Any --',  value: '' },
        { label: 'Available',  value: 'Available' },
        { label: 'Occupied',   value: 'Occupied' }
    ];

    furnishingOptions = [
        { label: '-- Any --',      value: '' },
        { label: 'Furnished',      value: 'Furnished' },
        { label: 'Semi-Furnished', value: 'Semi-Furnished' },
        { label: 'Unfurnished',    value: 'Unfurnished' }
    ];

    // Auto-load on component mount
    connectedCallback() {
        this.loadProperties();
    }

    // Core method — calls Apex and reads result map
    loadProperties() {
        getProperties({
            pageSize         : this.pageSize,
            pageNumber       : this.pageNumber,
            minRent          : this.minRent,
            maxRent          : this.maxRent,
            status           : this.status,
            furnishingStatus : this.furnishingStatus
        })
        .then(result => {
            // result is a Map from Apex — access keys directly
            this.properties   = result.records;
            this.totalRecords = result.totalRecords;
            this.totalPages   = result.totalPages;
        })
        .catch(error => {
            console.error('Error loading properties: ', JSON.stringify(error));
            this.properties   = [];
            this.totalRecords = 0;
            this.totalPages   = 1;
        });
    }

    // Filter change handlers
    handleMinRent(event) {
        this.minRent = event.target.value ? parseFloat(event.target.value) : null;
    }
    handleMaxRent(event) {
        this.maxRent = event.target.value ? parseFloat(event.target.value) : null;
    }
    handleStatus(event) {
        this.status = event.detail.value;
    }
    handleFurnishing(event) {
        this.furnishingStatus = event.detail.value;
    }

    // Search — reset to page 1 then load
    searchHandler() {
        this.pageNumber = 1;
        this.loadProperties();
    }

    // Clear all filters and reload
    clearHandler() {
        this.minRent          = null;
        this.maxRent          = null;
        this.status           = '';
        this.furnishingStatus = '';
        this.pageNumber       = 1;
        this.loadProperties();
    }

    // Pagination
    nextHandler() {
        if (this.pageNumber < this.totalPages) {
            this.pageNumber++;
            this.loadProperties();
        }
    }

    previousHandler() {
        if (this.pageNumber > 1) {
            this.pageNumber--;
            this.loadProperties();
        }
    }

    // Computed getters — used in HTML
    get hasRecords() {
        return this.properties && this.properties.length > 0;
    }
    get isFirstPage() {
        return this.pageNumber === 1;
    }
    get isLastPage() {
        return this.pageNumber >= this.totalPages;
    }
}