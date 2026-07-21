@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Tax Base GST'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_TAXBASE as select distinct from I_AccountingDocumentJournal( P_Language: 'E' )
{
  key FiscalYear,
  key CompanyCode,
  key AccountingDocument,
  
  sum(
        case
                   when TransactionTypeDetermination = 'WRX'
                   or   TransactionTypeDetermination = ''
                   then
                       case
                           when DebitCreditCode = 'S'
                           then cast( DebitAmountInCoCodeCrcy as abap.dec(23,2) )
                           else - cast( CreditAmountInCoCodeCrcy as abap.dec(23,2) )
                       end
                   else cast( 0 as abap.dec(23,2) )
               end ) as TaxBaseAmt
}
where 
Ledger = '0L'
and (
      TransactionTypeDetermination = 'WRX'
   or TransactionTypeDetermination = ''
)
group by
FiscalYear,
CompanyCode,
AccountingDocument
