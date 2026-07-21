@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'First Accounting Item'

define view entity ZI_FIRST_GL_ITEM
  as select from I_OperationalAcctgDocItem
{
    key CompanyCode,
    key FiscalYear,
    key AccountingDocument,
    key TaxCode,
    key TaxItemAcctgDocItemRef,

    min( AccountingDocumentItem ) as FirstItem
}
where TaxBaseAmountInCoCodeCrcy = 0

group by
    CompanyCode,
    FiscalYear,
    AccountingDocument,
    TaxCode,
    TaxItemAcctgDocItemRef;
