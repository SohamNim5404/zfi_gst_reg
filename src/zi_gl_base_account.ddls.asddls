@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Tax Base GST'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_GL_BASE_ACCOUNT
  as select from I_OperationalAcctgDocItem as A

    inner join ZI_FIRST_GL_ITEM as F
      on  A.CompanyCode            = F.CompanyCode
      and A.FiscalYear             = F.FiscalYear
      and A.AccountingDocument     = F.AccountingDocument
      and A.TaxCode                = F.TaxCode
      and A.TaxItemAcctgDocItemRef = F.TaxItemAcctgDocItemRef
      and A.AccountingDocumentItem = F.FirstItem
{
    key A.CompanyCode,
    key A.FiscalYear,
    key A.AccountingDocument,
    key A.TaxCode,
    key A.TaxItemAcctgDocItemRef,

    A.GLAccount
}
where A.TaxBaseAmountInCoCodeCrcy = 0;
    
