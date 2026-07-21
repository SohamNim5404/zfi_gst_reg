@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'GST Input Inv Summary'
@Metadata.allowExtensions: true
define view entity ZI_GST_INV_SUM
  as select distinct from I_AccountingDocumentJournal( P_Language: 'E' )
{
  key FiscalYear,
  key CompanyCode,
  key AccountingDocument,
  key AccountingDocumentItem,
  key TaxCode,

      sum(
        case when TransactionTypeDetermination = 'JIC'
             then case when DebitCreditCode = 'S'
                       then cast(DebitAmountInCoCodeCrcy as abap.dec(23,2))
                       else - cast(CreditAmountInCoCodeCrcy as abap.dec(23,2))
                  end
             else cast(0 as abap.dec(23,2))
        end )        as CGSTAmount,

      sum(
        case
                   when TransactionTypeDetermination = 'JIS'
                   then
                       case
                           when DebitCreditCode = 'S'
                           then cast( DebitAmountInCoCodeCrcy as abap.dec(23,2) )
                           else - cast( CreditAmountInCoCodeCrcy as abap.dec(23,2) )
                       end
                   else cast( 0 as abap.dec(23,2) )
               end ) as SGSTAmount,

      sum(
        case
                   when TransactionTypeDetermination = 'JII'
                   then
                       case
                           when DebitCreditCode = 'S'
                           then cast( DebitAmountInCoCodeCrcy as abap.dec(23,2) )
                           else - cast( CreditAmountInCoCodeCrcy as abap.dec(23,2) )
                       end
                   else cast( 0 as abap.dec(23,2) )
               end ) as IGSTAmount,

      sum(
        case
                   when TransactionTypeDetermination = 'PRD'
                   then
                       case
                           when DebitCreditCode = 'S'
                           then cast( DebitAmountInCoCodeCrcy as abap.dec(23,2) )
                           else - cast( CreditAmountInCoCodeCrcy as abap.dec(23,2) )
                       end
                   else cast( 0 as abap.dec(23,2) )
               end ) as PriceDifference,

      sum(
        case
                   when TransactionTypeDetermination = 'JRS'
                   then
                       case
                           when DebitCreditCode = 'S'
                           then cast( DebitAmountInCoCodeCrcy as abap.dec(23,2) )
                           else - cast( CreditAmountInCoCodeCrcy as abap.dec(23,2) )
                       end
                   else cast( 0 as abap.dec(23,2) )
               end ) as SGSTRevAmt,

      sum(
        case
                   when TransactionTypeDetermination = 'JRC'
                   then
                       case
                           when DebitCreditCode = 'S'
                           then cast( DebitAmountInCoCodeCrcy as abap.dec(23,2) )
                           else - cast( CreditAmountInCoCodeCrcy as abap.dec(23,2) )
                       end
                   else cast( 0 as abap.dec(23,2) )
               end ) as CGSTRevAmt,

      sum(
        case
                   when TransactionTypeDetermination = 'JRI'
                   then
                       case
                           when DebitCreditCode = 'S'
                           then cast( DebitAmountInCoCodeCrcy as abap.dec(23,2) )
                           else - cast( CreditAmountInCoCodeCrcy as abap.dec(23,2) )
                       end
                   else cast( 0 as abap.dec(23,2) )
               end ) as IGSTRevAmt,

      sum(
        case
                   when TransactionTypeDetermination = 'JIM'
                   then
                       case
                           when DebitCreditCode = 'S'
                           then cast( DebitAmountInCoCodeCrcy as abap.dec(23,2) )
                           else - cast( CreditAmountInCoCodeCrcy as abap.dec(23,2) )
                       end
                   else cast( 0 as abap.dec(23,2) )
               end ) as ImpGSTDedAmt,

      sum(
        case
                   when TransactionTypeDetermination = 'JTI'
                   then
                       case
                           when DebitCreditCode = 'S'
                           then cast( DebitAmountInCoCodeCrcy as abap.dec(23,2) )
                           else - cast( CreditAmountInCoCodeCrcy as abap.dec(23,2) )
                       end
                   else cast( 0 as abap.dec(23,2) )
               end ) as TCS,

      sum(
        case
                   when TransactionTypeDetermination = 'WIT'
                   then
                       case
                           when DebitCreditCode = 'S'
                           then cast( DebitAmountInCoCodeCrcy as abap.dec(23,2) )
                           else - cast( CreditAmountInCoCodeCrcy as abap.dec(23,2) )
                       end
                   else cast( 0 as abap.dec(23,2) )
               end ) as TDS

      

}
where
       Ledger                       =    '0L'

  and(
       TransactionTypeDetermination like 'JI%'
    or TransactionTypeDetermination like 'JC%'
    or TransactionTypeDetermination like 'JR%'
    or TransactionTypeDetermination like 'JT%'
    or TransactionTypeDetermination =    'PRD'
    or TransactionTypeDetermination =    'WIT'
  )
group by
  FiscalYear,
  AccountingDocument,
  CompanyCode,
  TransactionCurrency,
  TaxCode,
  AccountingDocumentItem 
