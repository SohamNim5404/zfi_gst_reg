@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'TDS GST'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_TDS
  as select from I_Withholdingtaxitem
{
    key AccountingDocument,
    key AccountingDocumentItem,
    key FiscalYear,
    key CompanyCode,
    @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
    @Aggregation.default: #SUM
    WhldgTaxAmtInCoCodeCrcy as TDS,
    CompanyCodeCurrency
}
