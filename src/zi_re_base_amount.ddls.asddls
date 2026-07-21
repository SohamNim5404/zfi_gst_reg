@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Tax Base GST'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_RE_BASE_AMOUNT
  as select from I_OperationalAcctgDocItem
{
  key CompanyCode,
  key FiscalYear,
  key AccountingDocument,
  key TaxCode,
  key TaxItemAcctgDocItemRef,
      AccountingDocumentItemType,
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      //    max( TaxBaseAmountInCoCodeCrcy ) as BaseAmount,
      TaxBaseAmountInCoCodeCrcy as BaseAmount,
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      TaxAmount,
      TaxItemGroup,

      CompanyCodeCurrency
}
where
      TaxBaseAmountInCoCodeCrcy  <> 0
  and AccountingDocumentItemType =  'T'
group by
  CompanyCode,
  FiscalYear,
  AccountingDocument,
  TaxCode,
  TaxItemAcctgDocItemRef,
  AccountingDocumentItemType,
  TaxBaseAmountInCoCodeCrcy,
  TaxAmount,
  TaxItemGroup,
  CompanyCodeCurrency;
