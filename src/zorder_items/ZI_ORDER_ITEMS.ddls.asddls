@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Order Items - Basis View (ex SQ02 ZORDER_ITEMS)'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
  serviceQuality: #C,
  sizeCategory: #L,
  dataClass: #TRANSACTIONAL
}

// =====================================================================
//  ZI_ORDER_ITEMS
//  ---------------------------------------------------------------------
//  Re-implementation of the SAP Query InfoSet "ZORDER_ITEMS" as a
//  reusable CDS interface (basis) view. One row per SALES ORDER ITEM.
//
//  Join graph (mirrors the InfoSet DBJC section):
//     VBAP (Item)  --[VBELN]-->            VBAK (Header)        inner
//     VBAK (Header)--[KUNNR]-->            KNA1 (Customer)      inner
//     VBAP (Item)  --[MATNR/WERKS]-->      MARC (Plant/Matl)    left
//     VBAP (Item)  --[VBELN/POSNR]-->      VBKD (Business Data) left
//     VBAP (Item)  --[VBELN/POSNR]-->      VBUP (Item Status)   left
//
//  NOTE: only fields that map directly to database columns (or to a
//  trivial CDS expression) are included here. The InfoSet's ~40
//  ABAP-coded "additional fields" (pricing condition reads, READ_TEXT,
//  ATP checks, VBPA partner look-ups, ...) cannot be expressed in pure
//  CDS - see README.md for the full list and the recommended approach.
// =====================================================================

define view entity ZI_ORDER_ITEMS
  as select from    vbap as Item
    inner join      vbak as Header       on  Header.vbeln       = Item.vbeln
    inner join      kna1 as Customer     on  Customer.kunnr     = Header.kunnr
    left outer join marc as Plant        on  Plant.matnr        = Item.matnr
                                         and Plant.werks        = Item.werks
    left outer join vbkd as BusinessData on  BusinessData.vbeln = Item.vbeln
                                         and BusinessData.posnr = Item.posnr
    left outer join vbup as ItemStatus   on  ItemStatus.vbeln   = Item.vbeln
                                         and ItemStatus.posnr   = Item.posnr
{
      // ---------------- Key -------------------------------------------
  key Item.vbeln                       as SalesDocument,
  key Item.posnr                       as SalesDocumentItem,

      // ---------------- Header (VBAK) ---------------------------------
      @EndUserText.label: 'Sales Document Type'
      Header.auart                     as SalesDocumentType,
      @EndUserText.label: 'Order Reason'
      Header.augru                     as OrderReason,
      @EndUserText.label: 'Customer PO Number'
      Header.bstnk                      as PurchaseOrderNumber,
      @EndUserText.label: 'Customer PO Type'
      Header.bsark                      as PurchaseOrderType,
      @EndUserText.label: 'PO Number Supplement'
      Header.bstzd                      as PurchaseOrderSuppl,
      @EndUserText.label: 'Sold-To Party'
      Header.kunnr                      as SoldToParty,
      @EndUserText.label: 'Created On'
      Header.erdat                      as CreatedOn,
      @EndUserText.label: 'Entry Time'
      Header.erzet                      as EntryTime,
      @EndUserText.label: 'Created By'
      Header.ernam                      as CreatedBy,
      @EndUserText.label: 'Document Date'
      Header.audat                      as DocumentDate,
      @EndUserText.label: 'Requested Delivery Date'
      Header.vdatu                      as RequestedDeliveryDate,
      @EndUserText.label: 'Sales Organization'
      Header.vkorg                      as SalesOrganization,
      @EndUserText.label: 'Distribution Channel'
      Header.vtweg                      as DistributionChannel,
      @EndUserText.label: 'Division'
      Header.spart                      as Division,
      @EndUserText.label: 'Sales Office'
      Header.vkbur                      as SalesOffice,
      @EndUserText.label: 'Delivery Block (Header)'
      Header.lifsk                      as DeliveryBlock,
      @EndUserText.label: 'Billing Block (Header)'
      Header.faksk                      as BillingBlock,
      @EndUserText.label: 'Shipping Conditions'
      Header.vsbed                      as ShippingConditions,
      @EndUserText.label: 'Usage Indicator (Header)'
      Header.abrvw                      as UsageIndicatorHeader,
      @EndUserText.label: 'Header Reference Document'
      Header.vgbel                      as HeaderReferenceDocument,
      @EndUserText.label: 'Route (Header)'
      Header.zzroute                    as RouteHeader,
      @EndUserText.label: 'KEG Route'
      Header.zzroute_keg                as KegRoute,
      @EndUserText.label: 'Route Stop (non KEG)'
      Header.zzroute_stop               as RouteStop,
      @EndUserText.label: 'SD Document Currency'
      Header.waerk                      as DocumentCurrency,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      @EndUserText.label: 'Header Net Value'
      Header.netwr                      as HeaderNetValue,
      // technical fields used by derived columns / pricing look-ups
      @EndUserText.label: 'SD Document Category'
      Header.vbtyp                      as SDDocumentCategory,
      @EndUserText.label: 'Condition Document Number'
      Header.knumv                      as ConditionRecordNumber,

      // ---------------- Customer (KNA1) -------------------------------
      @EndUserText.label: 'Customer Account Group'
      Customer.ktokd                    as CustomerAccountGroup,
      @EndUserText.label: 'City'
      Customer.ort01                    as City,
      @EndUserText.label: 'Postal Code'
      Customer.pstlz                    as PostalCode,
      @EndUserText.label: 'County Code'
      Customer.counc                    as CountyCode,
      @EndUserText.label: 'Chain Store'
      Customer.chain_no                 as ChainStore,

      // ---------------- Item (VBAP) -----------------------------------
      @EndUserText.label: 'Item Category'
      Item.pstyv                        as ItemCategory,
      @EndUserText.label: 'Material'
      Item.matnr                        as Material,
      @EndUserText.label: 'Item Description'
      Item.arktx                        as ItemDescription,
      @EndUserText.label: 'Customer Material Number'
      Item.kdmat                        as CustomerMaterialNumber,
      @EndUserText.label: 'EAN/UPC'
      Item.ean11                        as InternationalArticleNumber,
      @EndUserText.label: 'Material Group'
      Item.matkl                        as MaterialGroup,
      @EndUserText.label: 'Product Hierarchy'
      Item.prodh                        as ProductHierarchy,
      // Brand = chars 3-6 of product hierarchy  (InfoSet: prodh+2(4))
      @EndUserText.label: 'Brand'
      substring(Item.prodh, 3, 4)       as Brand,
      @EndUserText.label: 'Plant'
      Item.werks                        as Plant,
      @EndUserText.label: 'Storage Location'
      Item.lgort                        as StorageLocation,
      @EndUserText.label: 'Profit Center'
      Item.prctr                        as ProfitCenter,
      @EndUserText.label: 'Rejection Reason'
      Item.abgru                        as RejectionReason,
      @EndUserText.label: 'Usage Indicator (Item)'
      Item.vkaus                        as UsageIndicatorItem,
      @EndUserText.label: 'Item Route'
      Item.route                        as ItemRoute,
      @EndUserText.label: 'Higher-Level Item'
      Item.uepos                        as HigherLevelItem,
      @EndUserText.label: 'Item Reference Document'
      Item.vgbel                        as ItemReferenceDocument,
      @EndUserText.label: 'Item Reference Item'
      Item.vgpos                        as ItemReferenceItem,
      @EndUserText.label: 'PO Item Number (Underlying)'
      Item.posex                        as UnderlyingPOItem,
      @EndUserText.label: 'Discount on Item'
      Item.zzper_discount               as DiscountPercent,
      @EndUserText.label: 'Sales Deal'
      Item.knuma_ag                     as SalesDeal,
      @EndUserText.label: 'Deal Requested'
      Item.zzknuma_req                  as DealRequested,
      @EndUserText.label: 'Requested Deal Suffix'
      Item.zzirm_gdlsfx                 as RequestedDealSuffix,
      @EndUserText.label: 'Legacy Deal Number'
      Item.zzirm_leg_deal               as LegacyDealNumber,
      @EndUserText.label: 'Qualified Deal Suffix'
      Item.zzqual_gdlsfx                as QualifiedDealSuffix,

      // ---- Quantities -------------------------------------------------
      @EndUserText.label: 'Sales Unit'
      Item.vrkme                        as SalesUnit,
      @Semantics.quantity.unitOfMeasure: 'SalesUnit'
      @EndUserText.label: 'Order Quantity'
      Item.kwmeng                       as OrderQuantity,
      @EndUserText.label: 'Target Quantity Unit'
      Item.zieme                        as TargetQuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'TargetQuantityUnit'
      @EndUserText.label: 'Target Quantity'
      Item.zmeng                        as TargetQuantity,

      // ---- Amounts ----------------------------------------------------
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      @EndUserText.label: 'Item Net Value'
      Item.netwr                        as ItemNetValue,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      @EndUserText.label: 'Tax Amount'
      Item.mwsbp                        as TaxAmount,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      @EndUserText.label: 'Subtotal 2'
      Item.kzwi2                        as Subtotal2,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      @EndUserText.label: 'Cost in Document Currency'
      Item.wavwr                        as Cost,

      // ---- Simple sign-adjusted measures (InfoSet additional fields) --
      // ZNET_SIG / ZCOST_SIGN / ZQTY_SIGN: flip sign for returns (VBTYP = 'H')
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      @EndUserText.label: 'Net Value with Sign'
      case when Header.vbtyp = 'H' then Item.netwr * -1 else Item.netwr end
                                        as NetValueWithSign,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      @EndUserText.label: 'Cost with Sign'
      case when Header.vbtyp = 'H' then Item.wavwr * -1 else Item.wavwr end
                                        as CostWithSign,
      @Semantics.quantity.unitOfMeasure: 'SalesUnit'
      @EndUserText.label: 'Quantity with Sign'
      case when Header.vbtyp = 'H' then Item.kwmeng * -1 else Item.kwmeng end
                                        as QuantityWithSign,

      // ---------------- Business Data (VBKD) --------------------------
      @EndUserText.label: 'Customer Group'
      BusinessData.kdgrp                as CustomerGroup,
      @EndUserText.label: 'Ship-To PO Number'
      BusinessData.bstkd_e              as ShipToPONumber,
      @EndUserText.label: 'Your Reference'
      BusinessData.ihrez                as YourReference,

      // ---------------- Item Status (VBUP) ----------------------------
      @EndUserText.label: 'Delivery Status'
      ItemStatus.lfsta                  as DeliveryStatus,

      // ---------------- Plant / Material (MARC) -----------------------
      @EndUserText.label: 'ABC Indicator'
      Plant.maabc                       as ABCIndicator
}
