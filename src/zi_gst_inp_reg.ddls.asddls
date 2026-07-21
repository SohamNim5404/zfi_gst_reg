@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'GST Input Register Cube'
@Metadata.allowExtensions: true
@Analytics.dataCategory: #CUBE
@VDM.viewType: #COMPOSITE

define view entity ZI_GST_INP_REG
  as select distinct from I_AccountingDocumentJournal( P_Language: 'E' ) as a
    left outer join       I_SuplrInvcItemPurOrdRefAPI01                  as b   on  a.ReferenceDocument = b.SupplierInvoice
                                                                                and a.FiscalYear        = b.FiscalYear

    left outer join       I_SupplierInvoiceAPI01                         as c   on  b.SupplierInvoice = c.SupplierInvoice
                                                                                and b.FiscalYear      = c.FiscalYear

    left outer join       I_PurchaseOrderItemAPI01                       as d   on  b.PurchaseOrder     = d.PurchaseOrder
                                                                                and b.PurchaseOrderItem = d.PurchaseOrderItem

    left outer join       I_Supplier                                     as e   on(
        c.InvoicingParty = e.Supplier
        or a.Supplier    = e.Supplier
      )

    left outer join       I_JournalEntryItem                             as tax on  a.CompanyCode        = tax.CompanyCode
                                                                                and a.FiscalYear         = tax.FiscalYear
                                                                                and a.AccountingDocument = tax.AccountingDocument
                                                                                and tax.Ledger           = a.Ledger
                                                                                and tax.LedgerGLLineItem = '000002'

    left outer join       I_ProductPlantBasic                            as f   on  d.Material = f.Product
                                                                                and d.Plant    = f.Plant

    left outer join       I_ProductDescription                           as g   on d.Material = g.Product

    left outer join       ZI_TAX_RATE_SUM                                as h   on a.TaxCode = h.TaxCode

    left outer join       ZI_GST_INV_SUM                                 as i   on  a.AccountingDocument = i.AccountingDocument
                                                                                and a.FiscalYear         = i.FiscalYear
                                                                                and a.CompanyCode        = i.CompanyCode

    left outer join       ZI_TAXBASE                                     as t   on  a.AccountingDocument = t.AccountingDocument
                                                                                and a.FiscalYear         = t.FiscalYear
                                                                                and a.CompanyCode        = t.CompanyCode

{
  key a.CompanyCode,
  key a.FiscalYear,
  key a.Ledger,
  key a.AccountingDocument,
      b.SupplierInvoice,
      a.PostingDate,
      a.DocumentDate,
      a.AccountingDocumentType,
      a.ProfitCenter,
      tax.TaxCode                              as TaxCode,
      a.ReferenceDocument,
      max(a.GLAccount)                         as GLAccount,
      max(a.GLAccountName)                     as GLAccountName,
      coalesce( c.InvoicingParty, a.Supplier ) as Supplier,
      e.SupplierName,
      a.TransactionCurrency,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      @DefaultAggregation: #SUM
      sum( a.DebitAmountInTransCrcy )          as DebitAmountInTransCrcy,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      @DefaultAggregation: #SUM
      sum( a.CreditAmountInTransCrcy )         as CreditAmountInTransCrcy,


      b.PurchaseOrder,
      b.PurchaseOrderItem,
      b.Plant,
      c.BusinessPlace,
      c.PaymentTerms,
      cast(c.ExchangeRate as abap.dec(9,5))    as ExchangeRate,
      d.Material,
      g.ProductDescription,
      @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
      @DefaultAggregation: #SUM
      b.QuantityInPurchaseOrderUnit,
      b.PurchaseOrderQuantityUnit,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      @DefaultAggregation: #SUM
      b.SupplierInvoiceItemAmount,
      b.DocumentCurrency,
      e.BusinessPartnerPanNumber,
      e.TaxNumber3,
      f.ConsumptionTaxCtrlCode,

      max(
      case
      when a.FinancialAccountType = 'K'
      then cast(a.DocumentItemText as abap.char(50))
      end
      )                                        as HeaderText,

      b.SupplierInvoiceItemText,


      /* CGST */
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      @DefaultAggregation: #SUM
      max( i.CGSTAmount )                      as CGSTAmt,


      /* SGST */
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      @DefaultAggregation: #SUM
      max(i.SGSTAmount )                       as SGSTAmt,


      /* IGST */
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      @DefaultAggregation: #SUM
      max(i.IGSTAmount )                       as IGSTAmt,


      @Semantics.amount.currencyCode: 'TransactionCurrency'
      @DefaultAggregation: #SUM
      max(i.SGSTRevAmt )                       as SGSTRevAmt,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      @DefaultAggregation: #SUM
      max( i.CGSTRevAmt )                      as CGSTRevAmt,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      @DefaultAggregation: #SUM
      max(i.IGSTRevAmt )                       as IGSTRevAmt,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      @DefaultAggregation: #SUM
      max(i.ImpGSTDedAmt )                     as ImpGSTDedAmt,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      @DefaultAggregation: #SUM
      max(i.TDS )                              as TDS,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      @DefaultAggregation: #SUM
      max(i.TCS )                              as TCS,


      max(h.CGSTRate)                          as CGSTRate,

      max(h.SGSTRate)                          as SGSTRate,

      max(h.IGSTRate)                          as IGSTRate,

      max(h.TCSRate)                           as TCSRate,

      max(h.CGSTRevRate)                       as CGSTRevRate,

      max(h.SGSTRevRate)                       as SGSTRevRate,

      max(h.SGSTRevRate)                       as IGSTRevRate,

      max(h.ImpGSTDedRate)                     as ImpGSTDedRate,

      max(t.TaxBaseAmt)                        as TaxBaseAmt

}
where
       a.Ledger               =  '0L'
  and  a.TaxCode              <> ''
  and  a.FinancialAccountType =  'K'
group by

  a.AccountingDocument,
  a.CompanyCode,
  a.FiscalYear,
  a.Ledger,
  a.PostingDate,
  a.DocumentDate,
  a.AccountingDocumentType,
  a.ProfitCenter,
  tax.TaxCode,
  a.Supplier,
  a.ReferenceDocument,
  c.InvoicingParty,
  e.SupplierName,
  a.TransactionCurrency,
  b.SupplierInvoice,
  b.PurchaseOrder,
  b.PurchaseOrderItem,
  b.Plant,
  b.QuantityInPurchaseOrderUnit,
  b.SupplierInvoiceItemAmount,
  c.BusinessPlace,
  c.PaymentTerms,
  c.ExchangeRate,
  d.Material,
  g.ProductDescription,
  e.BusinessPartnerPanNumber,
  e.TaxNumber3,
  f.ConsumptionTaxCtrlCode,
  a.DocumentItemText,
  b.SupplierInvoiceItemText,
  b.PurchaseOrderQuantityUnit,
  b.DocumentCurrency
