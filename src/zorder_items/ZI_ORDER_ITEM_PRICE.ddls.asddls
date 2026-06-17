@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Order Item - Pricing Condition Values'
@Metadata.ignorePropagatedAnnotations: true

// =====================================================================
//  ZI_ORDER_ITEM_PRICE
//  ---------------------------------------------------------------------
//  Helper view: condition value (KWERT) per pricing condition type,
//  aggregated to ONE row per document / item / condition type so it can
//  be reached through a [0..1] association from the basis view.
//
//  In S/4HANA the former cluster table KONV is stored in PRCD_ELEMENTS,
//  so a single read of PRCD_ELEMENTS replaces the InfoSet's date-based
//  KONV / PRCD_ELEMENTS branching. SUM(KWERT) collapses multiple
//  condition counters (incl. the InfoSet's "max ZAEHK" case for ZP34)
//  into the effective condition value.
// =====================================================================

define view entity ZI_ORDER_ITEM_PRICE
  as select from prcd_elements as Cond
{
  key Cond.knumv                  as ConditionRecordNumber,
  key Cond.kposn                  as SalesDocumentItem,
  key Cond.kschl                  as ConditionType,
      Cond.waers                  as ConditionCurrency,
      @Semantics.amount.currencyCode: 'ConditionCurrency'
      @EndUserText.label: 'Condition Value'
      sum(Cond.kwert)             as ConditionValue
}
where
      Cond.kposn <> '000000'
group by
  Cond.knumv,
  Cond.kposn,
  Cond.kschl,
  Cond.waers
