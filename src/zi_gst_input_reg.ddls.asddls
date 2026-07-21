@AbapCatalog.sqlViewName: 'ZGSTINPREG'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface View for Gst Input Reg'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
    }
@Analytics.dataCategory: #CUBE
@VDM.viewType: #COMPOSITE

define view ZI_GST_INPUT_REG
  //  as select distinct from I_OperationalAcctgDocItem     as a  By AM to retrieve multiple document line item 16072026
  as select from    I_OperationalAcctgDocItem     as a

    left outer join ZI_OPRNTNLACCDOCITM           as r     on  a.CompanyCode            = r.CompanyCode
                                                           and a.FiscalYear             = r.FiscalYear
                                                           and a.AccountingDocument     = r.AccountingDocument
                                                           and a.AccountingDocumentItem = r.AccountingDocumentItem

    left outer join I_SuplrInvcItemPurOrdRefAPI01 as b     on  r.ReferenceDocument      = b.SupplierInvoice
                                                           and r.ReferenceDocumentItem  = b.SupplierInvoiceItem
                                                           and a.FiscalYear             = b.FiscalYear
                                                           and a.PurchasingDocument     = b.PurchaseOrder
                                                           and a.PurchasingDocumentItem = b.PurchaseOrderItem

    left outer join ZI_TAXBASE_GROUP              as gb    on  a.CompanyCode            = gb.CompanyCode
                                                           and a.FiscalYear             = gb.FiscalYear
                                                           and a.AccountingDocument     = gb.AccountingDocument
                                                           and a.AccountingDocumentItem = gb.AccountingDocumentItem
                                                           and a.TaxCode                = gb.TaxCode


    left outer join ZI_RE_BASE_AMOUNT             as rb    on  gb.CompanyCode        = rb.CompanyCode
                                                           and gb.FiscalYear         = rb.FiscalYear
                                                           and gb.AccountingDocument = rb.AccountingDocument
                                                           and a.TaxItemGroup        = rb.TaxItemGroup
  //                                                                 and gb.TaxCode                = rb.TaxCode
  //                                                                 and gb.TaxItemAcctgDocItemRef = rb.TaxItemAcctgDocItemRef

    left outer join ZI_GL_BASE_ACCOUNT            as gba   on  gb.CompanyCode            = gba.CompanyCode
                                                           and gb.FiscalYear             = gba.FiscalYear
                                                           and gb.AccountingDocument     = gba.AccountingDocument
                                                           and gb.TaxCode                = gba.TaxCode
                                                           and gb.TaxItemAcctgDocItemRef = gba.TaxItemAcctgDocItemRef

    left outer join I_SupplierInvoiceAPI01        as c     on  b.SupplierInvoice = c.SupplierInvoice
                                                           and b.FiscalYear      = c.FiscalYear

    left outer join I_PurchaseOrderItemAPI01      as d     on  b.PurchaseOrder     = d.PurchaseOrder
                                                           and b.PurchaseOrderItem = d.PurchaseOrderItem


    left outer join I_ProductPlantBasic           as f     on  d.Material = f.Product
                                                           and d.Plant    = f.Plant

    left outer join I_ProductDescription          as g     on d.Material = g.Product

    left outer join ZI_TAX_RATE_SUM               as h     on a.TaxCode = h.TaxCode

    left outer join ZI_GST_INV_SUM                as i     on  a.AccountingDocument     = i.AccountingDocument
                                                           and a.AccountingDocumentItem = i.AccountingDocumentItem
                                                           and a.FiscalYear             = i.FiscalYear
                                                           and a.CompanyCode            = i.CompanyCode
                                                           and a.TaxCode                = i.TaxCode

    left outer join I_GLAccountText               as gl    on  a.GLAccount       = gl.GLAccount
                                                           and a.ChartOfAccounts = gl.ChartOfAccounts
                                                           and gl.Language       = 'E'

    left outer join I_GLAccountText               as gl_rb on  gba.GLAccount     = gl_rb.GLAccount
                                                           and a.ChartOfAccounts = gl_rb.ChartOfAccounts
                                                           and gl_rb.Language    = 'E'

    left outer join I_OperationalAcctgDocItem     as ven   on  a.CompanyCode            =  ven.CompanyCode
                                                           and a.FiscalYear             =  ven.FiscalYear
                                                           and a.AccountingDocument     =  ven.AccountingDocument
                                                           and ven.FinancialAccountType =  'K'
                                                           and ven.Supplier             <> ''

    left outer join I_Supplier                    as e     on ven.Supplier = e.Supplier

    left outer join I_OperationalAcctgDocTaxItem  as t     on  a.CompanyCode        = t.CompanyCode
                                                           and a.FiscalYear         = t.FiscalYear
                                                           and a.AccountingDocument = t.AccountingDocument
                                                           and a.TaxCode            = t.TaxCode
                                                           and t.TaxItem            = a.TaxItemGroup

    left outer join ZI_ASSET_HELPER               as ah    on  ah.CompanyCode            = a.CompanyCode
                                                           and ah.FiscalYear             = a.FiscalYear
                                                           and ah.AccountingDocument     = a.AccountingDocument
                                                           and ah.TaxItemAcctgDocItemRef = gb.TaxItemAcctgDocItemRef

    left outer join I_MasterFixedAsset            as fa    on  ah.CompanyCode = fa.CompanyCode
                                                           and ah.FixedAsset  = fa.MasterFixedAsset

    left outer join I_FixedAsset                  as af    on  ah.CompanyCode = af.CompanyCode
                                                           and ah.FixedAsset  = af.MasterFixedAsset

    left outer join I_AssetClassText              as act   on  af.AssetClass = act.AssetClass
                                                           and act.Language  = 'E'

{
  key a.CompanyCode,
  key a.FiscalYear,
  key a.AccountingDocument,
  key gb.TaxItemAcctgDocItemRef                       as AccountingDocumentItem,

      a.PostingDate,
      a.DocumentDate,
      a.AccountingDocumentType,
      a.ProfitCenter,
      case
          when a.AccountingDocumentType = 'RE'
               then gba.GLAccount
          else a.GLAccount
      end                                             as GLAccount,
      case
      when a.AccountingDocumentType = 'RE'
         then gl_rb.GLAccountName
      else gl.GLAccountName
      end                                             as GLAccountName,
      substring( a.OriginalReferenceDocument, 1, 10 ) as OriginalReferenceDocument,
      a.TaxCode,
      a.CompanyCodeCurrency,
      ah.FixedAsset,
      fa.MasterFixedAssetDescription,
      act.AssetClassName                              as AssetClass,
      ven.Supplier                                    as Supplier,
      e.SupplierName,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @DefaultAggregation: #MAX
      case
          when a.AccountingDocumentType = 'RE'
               then rb.BaseAmount
          else a.AmountInCompanyCodeCurrency
      end                                             as AmountInCompanyCodeCurrency,




      b.SupplierInvoice,
      b.PurchaseOrder,
      b.PurchaseOrderItem,
      b.Plant,

      a.BusinessPlace,
      a.PaymentTerms,

      cast( c.ExchangeRate as abap.dec(9,5) )         as ExchangeRate,

      d.Material,
      g.ProductDescription,

      b.QuantityInPurchaseOrderUnit,
      b.PurchaseOrderQuantityUnit,

      @Semantics.amount.currencyCode: 'DocumentCurrency'
      b.SupplierInvoiceItemAmount,

      b.DocumentCurrency,

      e.BusinessPartnerPanNumber,
      e.TaxNumber3,

      f.ConsumptionTaxCtrlCode,

      a.DocumentItemText                              as HeaderText,

      b.SupplierInvoiceItemText,

      r.DocumentReferenceID                           as SupplierInvoiceNo,
      r.AccountingDocumentHeaderText                  as STOInvoiceNo,

      h.CGSTRate,
      h.SGSTRate,
      h.IGSTRate,
      h.TCSRate,

      h.CGSTRevRate,
      h.SGSTRevRate,
      h.IGSTRevRate,
      h.ImpGSTDedRate,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @DefaultAggregation: #SUM
      case
      when a.AccountingDocumentType = 'RE'
      then cast(
            division(
                rb.BaseAmount * h.CGSTRate,
                100,
                2
            ) as abap.dec(23,2)
         )
      else cast(
            division(
                a.AmountInCompanyCodeCurrency * h.CGSTRate,
                100,
                2
            ) as abap.dec(23,2)
         )
      end                                             as CGSTAmt,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @DefaultAggregation: #SUM
      case
      when a.AccountingDocumentType = 'RE'
      then cast(
            division(
                rb.BaseAmount * h.SGSTRate,
                100,
                2
            ) as abap.dec(23,2)
         )
      else cast(
            division(
                a.AmountInCompanyCodeCurrency * h.SGSTRate,
                100,
                2
            ) as abap.dec(23,2)
         )
      end                                             as SGSTAmt,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @DefaultAggregation: #SUM
      case
      when a.AccountingDocumentType = 'RE'
      then cast(
            division(
                rb.BaseAmount * h.IGSTRate,
                100,
                2
            ) as abap.dec(23,2)
         )
      else cast(
            division(
                a.AmountInCompanyCodeCurrency * h.IGSTRate,
                100,
                2
            ) as abap.dec(23,2)
         )
      end                                             as IGSTAmt,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @DefaultAggregation: #SUM
      case when a.TaxCode = 'J1' or a.TaxCode = 'J2' or a.TaxCode = 'P5' or
                a.TaxCode = 'P6' or a.TaxCode = 'P7' or a.TaxCode = 'P8' or
                a.TaxCode = 'PB' or a.TaxCode = 'PC'
      then
        case
            when a.AccountingDocumentType = 'RE'
            then cast(
                    division(
                        rb.BaseAmount * h.CGSTRateP,
                        100,
                        2
                    ) as abap.dec(23,2)
                 )
            else cast(
                    division(
                        a.AmountInCompanyCodeCurrency * h.CGSTRateP,
                        100,
                        2
                    ) as abap.dec(23,2)
                 )
        end
      end                                             as CGSTRevAmtR,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @DefaultAggregation: #SUM
      case when a.TaxCode = 'J1' or a.TaxCode = 'J2' or a.TaxCode = 'P5' or
                a.TaxCode = 'P6' or a.TaxCode = 'P7' or a.TaxCode = 'P8' or
                a.TaxCode = 'PB' or a.TaxCode = 'PC'
      then
          case
              when a.AccountingDocumentType = 'RE'
              then cast(
                      division(
                          rb.BaseAmount * h.SGSTRateP,
                          100,
                          2
                      ) as abap.dec(23,2)
                   )
              else cast(
                      division(
                          a.AmountInCompanyCodeCurrency * h.SGSTRateP,
                          100,
                          2
                      ) as abap.dec(23,2)
                   )
          end
      end                                             as SGSTRevAmtR,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @DefaultAggregation: #SUM
      case when a.TaxCode = 'J1' or a.TaxCode = 'J2' or a.TaxCode = 'P5' or
                a.TaxCode = 'P6' or a.TaxCode = 'P7' or a.TaxCode = 'P8' or
                a.TaxCode = 'PB' or a.TaxCode = 'PC'
      then
          case
              when a.AccountingDocumentType = 'RE'
              then cast(
                      division(
                          rb.BaseAmount * h.IGSTRateP,
                          100,
                          2
                      ) as abap.dec(23,2)
                   )
              else cast(
                      division(
                          a.AmountInCompanyCodeCurrency * h.IGSTRateP,
                          100,
                          2
                      ) as abap.dec(23,2)
                   )
          end
      end                                             as IGSTRevAmtR,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @DefaultAggregation: #SUM
      case when a.TaxCode = 'J1' or a.TaxCode = 'J2' or a.TaxCode = 'P5' or
                a.TaxCode = 'P6' or a.TaxCode = 'P7' or a.TaxCode = 'P8' or
                a.TaxCode = 'PB' or a.TaxCode = 'PC'
      then
          case
              when a.AccountingDocumentType = 'RE'
              then cast(
                      division(
                          rb.BaseAmount * h.CGSTRevRate,
                          100,
                          2
                      ) as abap.dec(23,2)
                   )
              else cast(
                      division(
                          a.AmountInCompanyCodeCurrency * h.CGSTRevRate,
                          100,
                          2
                      ) as abap.dec(23,2)
                   )
          end
      end                                             as CGSTRevAmt,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @DefaultAggregation: #SUM
      case when a.TaxCode = 'J1' or a.TaxCode = 'J2' or a.TaxCode = 'P5' or
                a.TaxCode = 'P6' or a.TaxCode = 'P7' or a.TaxCode = 'P8' or
                a.TaxCode = 'PB' or a.TaxCode = 'PC'
      then
          case
              when a.AccountingDocumentType = 'RE'
              then cast(
                      division(
                          rb.BaseAmount * h.SGSTRevRate,
                          100,
                          2
                      ) as abap.dec(23,2)
                   )
              else cast(
                      division(
                          a.AmountInCompanyCodeCurrency * h.SGSTRevRate,
                          100,
                          2
                      ) as abap.dec(23,2)
                   )
          end
      end                                             as SGSTRevAmt,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @DefaultAggregation: #SUM
      case when a.TaxCode = 'J1' or a.TaxCode = 'J2' or a.TaxCode = 'P5' or
                a.TaxCode = 'P6' or a.TaxCode = 'P7' or a.TaxCode = 'P8' or
                a.TaxCode = 'PB' or a.TaxCode = 'PC'
      then
          case
              when a.AccountingDocumentType = 'RE'
              then cast(
                      division(
                          rb.BaseAmount * h.IGSTRevRate,
                          100,
                          2
                      ) as abap.dec(23,2)
                   )
              else cast(
                      division(
                          a.AmountInCompanyCodeCurrency * h.IGSTRevRate,
                          100,
                          2
                      ) as abap.dec(23,2)
                   )
          end
      end                                             as IGSTRevAmt,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @DefaultAggregation: #SUM
      case
          when t.TransactionTypeDetermination = 'JIM'
               then cast( t.TaxAmountInCoCodeCrcy as abap.dec(23,2) )

          when a.AccountingDocumentType = 'RE'
               then cast(
                       division(
                           rb.BaseAmount * h.ImpGSTDedRate,
                           100,
                           2
                       ) as abap.dec(23,2)
                    )

          else cast(
                  division(
                      a.AmountInCompanyCodeCurrency * h.ImpGSTDedRate,
                      100,
                      2
                  ) as abap.dec(23,2)
               )
      end                                             as ImpGSTDedAmt,

      // --- TOTAL AMOUNT CALCULATION ---
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @DefaultAggregation: #SUM
      case
          when a.AccountingDocumentType = 'RE'
          then cast(
                 (
                     coalesce( rb.BaseAmount, 0 )
                   + coalesce( cast( division( rb.BaseAmount * h.CGSTRate, 100, 2 ) as abap.dec(23,2) ), 0 )
                   + coalesce( cast( division( rb.BaseAmount * h.SGSTRate, 100, 2 ) as abap.dec(23,2) ), 0 )
                   + coalesce( cast( division( rb.BaseAmount * h.IGSTRate, 100, 2 ) as abap.dec(23,2) ), 0 )
                   + coalesce( cast( division( rb.BaseAmount * h.ImpGSTDedRate, 100, 2 ) as abap.dec(23,2) ), 0 )
                 )
                 as abap.dec(23,2)
               )

          else cast(
                 (
                     coalesce( a.AmountInCompanyCodeCurrency, 0 )
                   + coalesce( cast( division( a.AmountInCompanyCodeCurrency * h.CGSTRate, 100, 2 ) as abap.dec(23,2) ), 0 )
                   + coalesce( cast( division( a.AmountInCompanyCodeCurrency * h.SGSTRate, 100, 2 ) as abap.dec(23,2) ), 0 )
                   + coalesce( cast( division( a.AmountInCompanyCodeCurrency * h.IGSTRate, 100, 2 ) as abap.dec(23,2) ), 0 )
                   + coalesce( cast( division( a.AmountInCompanyCodeCurrency * h.ImpGSTDedRate, 100, 2 ) as abap.dec(23,2) ), 0 )
                 )
                 as abap.dec(23,2)
               )
      end                                             as TotalAmount


}
where
       a.AccountingDocumentItemType   <> 'T'
  and  a.FinancialAccountType         <> 'K'
  and  a.TransactionTypeDetermination <> 'WIT'
  and  a.TransactionTypeDetermination <> 'EKG'
  and  a.TransactionTypeDetermination <> 'FRE'
  and  a.TransactionTypeDetermination <> 'DIF'
  and  a.TransactionTypeDetermination <> 'ZR5'
  and  a.TransactionTypeDetermination <> 'EIN'

  and  a.TaxCode                      <> ''
  and(
       a.AccountingDocumentType       =  'RE'
    or a.AccountingDocumentType       =  'KR'
    or a.AccountingDocumentType       =  'KG'
    or a.AccountingDocumentType       =  'VI'
    or a.AccountingDocumentType       =  'IV'
    or a.AccountingDocumentType       =  'II'
    or a.AccountingDocumentType       =  'IJ'
    or a.AccountingDocumentType       =  'JV'
  )
