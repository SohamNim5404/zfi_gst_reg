@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'GST GL Helper'

define view entity ZI_GST_GL_HELPER
  as select from I_OperationalAcctgDocItem
{
    key CompanyCode,
    key FiscalYear,
    key AccountingDocument,
    key AccountingDocumentItem,

    GLAccount,

    @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
    AmountInCompanyCodeCurrency,

    CompanyCodeCurrency
}
where
      GLAccount = '0000270011'
   or GLAccount = '0000270018'
   or GLAccount = '0000270031';
