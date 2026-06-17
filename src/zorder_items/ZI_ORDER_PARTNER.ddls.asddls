@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Order - Partner Number and Name'
@Metadata.ignorePropagatedAnnotations: true

// =====================================================================
//  ZI_ORDER_PARTNER
//  ---------------------------------------------------------------------
//  Helper view: one row per document / item / partner role (VBPA), with
//  the partner number and the resolved name (customer name from KNA1 for
//  customer roles, vendor name from LFA1 for the vendor role 'LF').
//
//  Reached from the basis view through [0..1] associations filtered by
//  partner function (PARVW) - replaces the InfoSet additional fields
//  BILLTO, VENDOR, VENDOR_NAME, ZSAM_REQ(_NAME), ZSITEMREP, ZSNAME.
// =====================================================================

define view entity ZI_ORDER_PARTNER
  as select from    vbpa as Partner
    left outer join kna1 as Cust   on kna1.kunnr = Partner.kunnr
    left outer join lfa1 as Vendor on lfa1.lifnr = Partner.lifnr
{
  key Partner.vbeln                                                   as SalesDocument,
  key Partner.posnr                                                   as SalesDocumentItem,
  key Partner.parvw                                                   as PartnerFunction,
      @EndUserText.label: 'Partner Number'
      case when Partner.lifnr <> '' then Partner.lifnr
           else Partner.kunnr end                                     as PartnerNumber,
      @EndUserText.label: 'Partner Name'
      case when Partner.lifnr <> '' then Vendor.name1
           else Cust.name1 end                                        as PartnerName
}
