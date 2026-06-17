@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Order Item - Schedule Line Dates'
@Metadata.ignorePropagatedAnnotations: true

// =====================================================================
//  ZI_ORDER_SCHEDLINE
//  ---------------------------------------------------------------------
//  Helper view: schedule-line dates (VBEP) collapsed to one row per
//  document / item, reached through a [0..1] association from the basis
//  view. Replaces the InfoSet additional fields CONF_DATE, SLDATE and
//  ITEMREQDATE.
//
//    ConfirmedDate     ~ earliest confirmed date           (CONF_DATE)
//    ScheduleLineDate  ~ date of the first schedule line   (SLDATE, ETENR 0001)
//    ItemRequestedDate ~ earliest date with confirmed qty  (ITEMREQDATE, BMENG > 0)
// =====================================================================

define view entity ZI_ORDER_SCHEDLINE
  as select from vbep
{
  key vbeln                                                       as SalesDocument,
  key posnr                                                       as SalesDocumentItem,
      @EndUserText.label: 'Confirmed Date'
      min(edatu)                                                  as ConfirmedDate,
      @EndUserText.label: 'Schedule Line Date'
      min(case when etenr = '0001' then edatu end)                as ScheduleLineDate,
      @EndUserText.label: 'Item Requested Date'
      min(case when bmeng > 0 then edatu end)                     as ItemRequestedDate
}
group by
  vbeln,
  posnr
