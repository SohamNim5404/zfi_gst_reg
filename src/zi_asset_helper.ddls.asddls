@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Asset Helper'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_ASSET_HELPER
  as select from I_OperationalAcctgDocItem
{
    key CompanyCode,
    key FiscalYear,
    key AccountingDocument,
    key TaxItemAcctgDocItemRef,
    MasterFixedAsset as FixedAsset
}
where MasterFixedAsset <> ''

group by
    CompanyCode,
    FiscalYear,
    AccountingDocument,
    MasterFixedAsset,
    TaxItemAcctgDocItemRef;
