@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Tax Base GST'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_TAXBASE_GROUP
  as select from I_OperationalAcctgDocItem
{
    key CompanyCode,
    key FiscalYear,
    key AccountingDocument,
    key AccountingDocumentItem,
        TaxCode,
        TaxItemAcctgDocItemRef
}

