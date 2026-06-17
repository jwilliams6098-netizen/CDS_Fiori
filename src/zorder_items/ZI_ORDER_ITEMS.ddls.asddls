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
//  This view carries every InfoSet field that can be produced in pure
//  SQL/CDS: the 6-table core join, foreign-key TEXT descriptions, the
//  pricing condition values + margin, partner numbers & names, and the
//  schedule-line dates.
//
//  The InfoSet's remaining ABAP/function-module fields (ATP check,
//  READ_TEXT long texts, UoM conversion, classification, open-PO read,
//  buyer/profit-centre look-ups) are added on top as VIRTUAL ELEMENTS
//  in the consumption view ZC_ORDER_ITEMS (calc class ZCL_ORDER_ITEMS_VE).
//
//  Core join (mirrors the InfoSet DBJC section):
//     VBAP (Item) --VBELN-->            VBAK (Header)        inner
//     VBAK (Header)--KUNNR-->           KNA1 (Customer)      inner
//     VBAP (Item) --MATNR/WERKS-->      MARC (Plant/Matl)    left
//     VBAP (Item) --VBELN/POSNR-->      VBKD (Business Data) left
//     VBAP (Item) --VBELN/POSNR-->      VBUP (Item Status)   left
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

  // ---- Header business data at header level (POSNR 000000) -----------
  association [0..1] to vbkd               as _HdrBizData on  _HdrBizData.vbeln = Item.vbeln
                                                          and _HdrBizData.posnr = '000000'

  // ---- Foreign-key text associations --------------------------------
  association [0..1] to makt               as _MaterialTxt on  _MaterialTxt.matnr = Item.matnr
                                                           and _MaterialTxt.spras = $session.system_language
  association [0..1] to tvakt              as _OrderTypeTxt on  _OrderTypeTxt.auart = Header.auart
                                                            and _OrderTypeTxt.spras = $session.system_language
  association [0..1] to tvaut              as _OrderReasonTxt on  _OrderReasonTxt.augru = Header.augru
                                                              and _OrderReasonTxt.spras = $session.system_language
  association [0..1] to tvkbt              as _SalesOfficeTxt on  _SalesOfficeTxt.vkbur = Header.vkbur
                                                              and _SalesOfficeTxt.spras = $session.system_language
  association [0..1] to t151t              as _CustGroupTxt on  _CustGroupTxt.kdgrp = _HdrBizData.kdgrp
                                                            and _CustGroupTxt.spras = $session.system_language
  association [0..1] to tvagt              as _RejReasonTxt on  _RejReasonTxt.abgru = Item.abgru
                                                            and _RejReasonTxt.spras = $session.system_language
  association [0..1] to t179t              as _ProdHierTxt on  _ProdHierTxt.prodh = Item.prodh
                                                           and _ProdHierTxt.spras = $session.system_language
  association [0..1] to tvapt              as _ItemCatTxt on  _ItemCatTxt.pstyv = Item.pstyv
                                                          and _ItemCatTxt.spras = $session.system_language
  association [0..1] to t001w              as _PlantTxt on  _PlantTxt.werks = Item.werks

  // ---- Pricing condition values (one [0..1] association per KSCHL) ----
  association [0..1] to ZI_ORDER_ITEM_PRICE as _Commission on  _Commission.ConditionRecordNumber = Header.knumv
                                                            and _Commission.SalesDocumentItem      = Item.posnr
                                                            and _Commission.ConditionType          = 'ZCOM'
  association [0..1] to ZI_ORDER_ITEM_PRICE as _DealPrice  on  _DealPrice.ConditionRecordNumber  = Header.knumv
                                                            and _DealPrice.SalesDocumentItem       = Item.posnr
                                                            and _DealPrice.ConditionType           = 'ZDPL'
  association [0..1] to ZI_ORDER_ITEM_PRICE as _Fad        on  _Fad.ConditionRecordNumber        = Header.knumv
                                                            and _Fad.SalesDocumentItem             = Item.posnr
                                                            and _Fad.ConditionType                 = 'ZFAD'
  association [0..1] to ZI_ORDER_ITEM_PRICE as _Nda        on  _Nda.ConditionRecordNumber        = Header.knumv
                                                            and _Nda.SalesDocumentItem             = Item.posnr
                                                            and _Nda.ConditionType                 = 'ZNDA'
  association [0..1] to ZI_ORDER_ITEM_PRICE as _P34        on  _P34.ConditionRecordNumber        = Header.knumv
                                                            and _P34.SalesDocumentItem             = Item.posnr
                                                            and _P34.ConditionType                 = 'ZP34'
  association [0..1] to ZI_ORDER_ITEM_PRICE as _Split      on  _Split.ConditionRecordNumber      = Header.knumv
                                                            and _Split.SalesDocumentItem           = Item.posnr
                                                            and _Split.ConditionType               = 'ZSPL'

  // ---- Partner numbers / names (VBPA by partner function) ------------
  association [0..1] to ZI_ORDER_PARTNER   as _BillTo    on  _BillTo.SalesDocument     = Item.vbeln
                                                         and _BillTo.SalesDocumentItem = '000000'
                                                         and _BillTo.PartnerFunction   = 'RE'
  association [0..1] to ZI_ORDER_PARTNER   as _Vendor    on  _Vendor.SalesDocument     = Item.vbeln
                                                         and _Vendor.SalesDocumentItem = Item.posnr
                                                         and _Vendor.PartnerFunction   = 'LF'
  association [0..1] to ZI_ORDER_PARTNER   as _SampleReq on  _SampleReq.SalesDocument     = Item.vbeln
                                                         and _SampleReq.SalesDocumentItem = '000000'
                                                         and _SampleReq.PartnerFunction   = 'YR'
  association [0..1] to ZI_ORDER_PARTNER   as _ItemRep   on  _ItemRep.SalesDocument     = Item.vbeln
                                                         and _ItemRep.SalesDocumentItem = Item.posnr
                                                         and _ItemRep.PartnerFunction   = 'ZS'

  // ---- Schedule-line dates (VBEP) ------------------------------------
  association [0..1] to ZI_ORDER_SCHEDLINE as _SchedLine on  _SchedLine.SalesDocument     = Item.vbeln
                                                         and _SchedLine.SalesDocumentItem = Item.posnr
{
      // ---------------- Key -------------------------------------------
  key Item.vbeln                       as SalesDocument,
  key Item.posnr                       as SalesDocumentItem,

      // ---------------- Header (VBAK) ---------------------------------
      @EndUserText.label: 'Sales Document Type'
      @ObjectModel.text.element: ['SalesDocumentTypeName']
      Header.auart                     as SalesDocumentType,
      @EndUserText.label: 'Sales Document Type Name'
      _OrderTypeTxt.bezei              as SalesDocumentTypeName,
      @EndUserText.label: 'Order Reason'
      @ObjectModel.text.element: ['OrderReasonName']
      Header.augru                     as OrderReason,
      @EndUserText.label: 'Order Reason Name'
      _OrderReasonTxt.bezei            as OrderReasonName,
      @EndUserText.label: 'Customer PO Number'
      Header.bstnk                     as PurchaseOrderNumber,
      @EndUserText.label: 'Customer PO Type'
      Header.bsark                     as PurchaseOrderType,
      @EndUserText.label: 'PO Number Supplement'
      Header.bstzd                     as PurchaseOrderSuppl,
      @EndUserText.label: 'Sold-To Party'
      @ObjectModel.text.element: ['SoldToPartyName']
      Header.kunnr                     as SoldToParty,
      @EndUserText.label: 'Sold-To Party Name'
      Customer.name1                   as SoldToPartyName,
      @EndUserText.label: 'Created On'
      Header.erdat                     as CreatedOn,
      @EndUserText.label: 'Entry Time'
      Header.erzet                     as EntryTime,
      @EndUserText.label: 'Created By'
      Header.ernam                     as CreatedBy,
      @EndUserText.label: 'Document Date'
      Header.audat                     as DocumentDate,
      @EndUserText.label: 'Requested Delivery Date'
      Header.vdatu                     as RequestedDeliveryDate,
      @EndUserText.label: 'Sales Organization'
      Header.vkorg                     as SalesOrganization,
      @EndUserText.label: 'Distribution Channel'
      Header.vtweg                     as DistributionChannel,
      @EndUserText.label: 'Division'
      Header.spart                     as Division,
      @EndUserText.label: 'Sales Office'
      @ObjectModel.text.element: ['SalesOfficeName']
      Header.vkbur                     as SalesOffice,
      @EndUserText.label: 'Sales Office Name'
      _SalesOfficeTxt.bezei            as SalesOfficeName,
      @EndUserText.label: 'Delivery Block (Header)'
      Header.lifsk                     as DeliveryBlock,
      @EndUserText.label: 'Billing Block (Header)'
      Header.faksk                     as BillingBlock,
      @EndUserText.label: 'Shipping Conditions'
      Header.vsbed                     as ShippingConditions,
      @EndUserText.label: 'Usage Indicator (Header)'
      Header.abrvw                     as UsageIndicatorHeader,
      @EndUserText.label: 'Header Reference Document'
      Header.vgbel                     as HeaderReferenceDocument,
      @EndUserText.label: 'Route (Header)'
      Header.zzroute                   as RouteHeader,
      @EndUserText.label: 'KEG Route'
      Header.zzroute_keg               as KegRoute,
      @EndUserText.label: 'Route Stop (non KEG)'
      Header.zzroute_stop              as RouteStop,
      @EndUserText.label: 'SD Document Currency'
      Header.waerk                     as DocumentCurrency,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      @EndUserText.label: 'Header Net Value'
      Header.netwr                     as HeaderNetValue,
      // technical fields (sign logic, pricing key) - hidden in UI layer
      @EndUserText.label: 'SD Document Category'
      Header.vbtyp                     as SDDocumentCategory,
      @EndUserText.label: 'Condition Document Number'
      Header.knumv                     as ConditionRecordNumber,

      // ---------------- Customer (KNA1) -------------------------------
      @EndUserText.label: 'Customer Account Group'
      Customer.ktokd                   as CustomerAccountGroup,
      @EndUserText.label: 'City'
      Customer.ort01                   as City,
      @EndUserText.label: 'Postal Code'
      Customer.pstlz                   as PostalCode,
      @EndUserText.label: 'County Code'
      Customer.counc                   as CountyCode,
      @EndUserText.label: 'Chain Store'
      Customer.chain_no                as ChainStore,

      // ---------------- Item (VBAP) -----------------------------------
      @EndUserText.label: 'Item Category'
      @ObjectModel.text.element: ['ItemCategoryName']
      Item.pstyv                       as ItemCategory,
      @EndUserText.label: 'Item Category Name'
      _ItemCatTxt.vtext                as ItemCategoryName,
      @EndUserText.label: 'Material'
      @ObjectModel.text.element: ['MaterialName']
      Item.matnr                       as Material,
      @EndUserText.label: 'Material Name'
      _MaterialTxt.maktx               as MaterialName,
      @EndUserText.label: 'Item Description'
      Item.arktx                       as ItemDescription,
      @EndUserText.label: 'Customer Material Number'
      Item.kdmat                       as CustomerMaterialNumber,
      @EndUserText.label: 'EAN/UPC'
      Item.ean11                       as InternationalArticleNumber,
      @EndUserText.label: 'Material Group'
      Item.matkl                       as MaterialGroup,
      @EndUserText.label: 'Product Hierarchy'
      @ObjectModel.text.element: ['ProductHierarchyName']
      Item.prodh                       as ProductHierarchy,
      @EndUserText.label: 'Product Hierarchy Name'
      _ProdHierTxt.vtext               as ProductHierarchyName,
      // Brand = chars 3-6 of product hierarchy  (InfoSet: prodh+2(4))
      @EndUserText.label: 'Brand'
      substring(Item.prodh, 3, 4)      as Brand,
      @EndUserText.label: 'Plant'
      @ObjectModel.text.element: ['PlantName']
      Item.werks                       as Plant,
      @EndUserText.label: 'Plant Name'
      _PlantTxt.name1                  as PlantName,
      @EndUserText.label: 'Storage Location'
      Item.lgort                       as StorageLocation,
      @EndUserText.label: 'Profit Center'
      Item.prctr                       as ProfitCenter,
      @EndUserText.label: 'Rejection Reason'
      @ObjectModel.text.element: ['RejectionReasonName']
      Item.abgru                       as RejectionReason,
      @EndUserText.label: 'Rejection Reason Name'
      _RejReasonTxt.bezei              as RejectionReasonName,
      @EndUserText.label: 'Usage Indicator (Item)'
      Item.vkaus                       as UsageIndicatorItem,
      @EndUserText.label: 'Item Route'
      Item.route                       as ItemRoute,
      @EndUserText.label: 'Higher-Level Item'
      Item.uepos                       as HigherLevelItem,
      @EndUserText.label: 'Item Reference Document'
      Item.vgbel                       as ItemReferenceDocument,
      @EndUserText.label: 'Item Reference Item'
      Item.vgpos                       as ItemReferenceItem,
      @EndUserText.label: 'PO Item Number (Underlying)'
      Item.posex                       as UnderlyingPOItem,
      @EndUserText.label: 'Discount on Item'
      Item.zzper_discount              as DiscountPercent,
      @EndUserText.label: 'Sales Deal'
      Item.knuma_ag                    as SalesDeal,
      @EndUserText.label: 'Deal Requested'
      Item.zzknuma_req                 as DealRequested,
      @EndUserText.label: 'Requested Deal Suffix'
      Item.zzirm_gdlsfx                as RequestedDealSuffix,
      @EndUserText.label: 'Legacy Deal Number'
      Item.zzirm_leg_deal              as LegacyDealNumber,
      @EndUserText.label: 'Qualified Deal Suffix'
      Item.zzqual_gdlsfx               as QualifiedDealSuffix,

      // ---- Quantities -------------------------------------------------
      @EndUserText.label: 'Sales Unit'
      Item.vrkme                       as SalesUnit,
      @Semantics.quantity.unitOfMeasure: 'SalesUnit'
      @EndUserText.label: 'Order Quantity'
      Item.kwmeng                      as OrderQuantity,
      @EndUserText.label: 'Target Quantity Unit'
      Item.zieme                       as TargetQuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'TargetQuantityUnit'
      @EndUserText.label: 'Target Quantity'
      Item.zmeng                       as TargetQuantity,

      // ---- Amounts ----------------------------------------------------
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      @EndUserText.label: 'Item Net Value'
      Item.netwr                       as ItemNetValue,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      @EndUserText.label: 'Tax Amount'
      Item.mwsbp                       as TaxAmount,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      @EndUserText.label: 'Subtotal 2'
      Item.kzwi2                       as Subtotal2,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      @EndUserText.label: 'Cost in Document Currency'
      Item.wavwr                       as Cost,

      // ---- Sign-adjusted measures (InfoSet ZNET_SIG / ZCOST_SIGN / ZQTY_SIGN)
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

      // ---- Pricing condition values with InfoSet sign logic ----------
      //  ZCOM / ZFAD / ZSPL flip for VBTYP in ('K','H')
      //  ZDPL / ZNDA / ZP34 flip for VBTYP in ('O','N')
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      @EndUserText.label: 'Commission Amount (ZCOM)'
      case when Header.vbtyp in ('K','H') then coalesce(_Commission.ConditionValue, cast(0 as abap.curr(15,2))) * -1
           else coalesce(_Commission.ConditionValue, cast(0 as abap.curr(15,2))) end
                                       as CommissionAmount,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      @EndUserText.label: 'Deal Price (ZDPL)'
      case when Header.vbtyp in ('O','N') then coalesce(_DealPrice.ConditionValue, cast(0 as abap.curr(15,2))) * -1
           else coalesce(_DealPrice.ConditionValue, cast(0 as abap.curr(15,2))) end
                                       as DealPriceAmount,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      @EndUserText.label: 'FAD Amount (ZFAD)'
      case when Header.vbtyp in ('K','H') then coalesce(_Fad.ConditionValue, cast(0 as abap.curr(15,2))) * -1
           else coalesce(_Fad.ConditionValue, cast(0 as abap.curr(15,2))) end
                                       as FadAmount,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      @EndUserText.label: 'NDA Amount (ZNDA)'
      case when Header.vbtyp in ('O','N') then coalesce(_Nda.ConditionValue, cast(0 as abap.curr(15,2))) * -1
           else coalesce(_Nda.ConditionValue, cast(0 as abap.curr(15,2))) end
                                       as NdaAmount,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      @EndUserText.label: 'P34 Amount (ZP34)'
      case when Header.vbtyp in ('O','N') then coalesce(_P34.ConditionValue, cast(0 as abap.curr(15,2))) * -1
           else coalesce(_P34.ConditionValue, cast(0 as abap.curr(15,2))) end
                                       as P34Amount,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      @EndUserText.label: 'Split Amount (ZSPL)'
      case when Header.vbtyp in ('K','H') then coalesce(_Split.ConditionValue, cast(0 as abap.curr(15,2))) * -1
           else coalesce(_Split.ConditionValue, cast(0 as abap.curr(15,2))) end
                                       as SplitAmount,

      // ---- Margin (InfoSet ZMARGIN / MGN) ----------------------------
      //  ZMARGIN = ZNET_SIG + ZDPL - ZNDA - ZCOST_SIGN   (when net<>0 and ZP34<>0)
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      @EndUserText.label: 'Margin Amount'
      case when ( case when Header.vbtyp = 'H' then Item.netwr * -1 else Item.netwr end ) <> 0
            and coalesce(_P34.ConditionValue, cast(0 as abap.curr(15,2))) <> 0
           then ( case when Header.vbtyp = 'H' then Item.netwr * -1 else Item.netwr end )
              + ( case when Header.vbtyp in ('O','N') then coalesce(_DealPrice.ConditionValue, cast(0 as abap.curr(15,2))) * -1 else coalesce(_DealPrice.ConditionValue, cast(0 as abap.curr(15,2))) end )
              - ( case when Header.vbtyp in ('O','N') then coalesce(_Nda.ConditionValue, cast(0 as abap.curr(15,2))) * -1 else coalesce(_Nda.ConditionValue, cast(0 as abap.curr(15,2))) end )
              - ( case when Header.vbtyp = 'H' then Item.wavwr * -1 else Item.wavwr end )
           else cast(0 as abap.curr(15,2)) end
                                       as MarginAmount,

      // ---------------- Business Data (VBKD) --------------------------
      @EndUserText.label: 'Customer Group'
      @ObjectModel.text.element: ['CustomerGroupName']
      _HdrBizData.kdgrp                as CustomerGroup,
      @EndUserText.label: 'Customer Group Name'
      _CustGroupTxt.ktext              as CustomerGroupName,
      @EndUserText.label: 'Your Reference'
      _HdrBizData.ihrez                as YourReference,
      @EndUserText.label: 'Ship-To PO Number'
      BusinessData.bstkd_e             as ShipToPONumber,

      // ---------------- Item Status (VBUP) ----------------------------
      @EndUserText.label: 'Delivery Status'
      ItemStatus.lfsta                 as DeliveryStatus,

      // ---------------- Plant / Material (MARC) -----------------------
      @EndUserText.label: 'ABC Indicator'
      Plant.maabc                      as ABCIndicator,

      // ---------------- Partner numbers / names (VBPA) ----------------
      @EndUserText.label: 'Bill-To Party (Header)'
      @ObjectModel.text.element: ['BillToName']
      _BillTo.PartnerNumber            as BillToParty,
      @EndUserText.label: 'Bill-To Name'
      _BillTo.PartnerName              as BillToName,
      @EndUserText.label: 'Vendor'
      @ObjectModel.text.element: ['VendorName']
      _Vendor.PartnerNumber            as Vendor,
      @EndUserText.label: 'Vendor Name'
      _Vendor.PartnerName              as VendorName,
      @EndUserText.label: 'Sample Requester'
      @ObjectModel.text.element: ['SampleRequesterName']
      _SampleReq.PartnerNumber         as SampleRequester,
      @EndUserText.label: 'Sample Requester Name'
      _SampleReq.PartnerName           as SampleRequesterName,
      @EndUserText.label: 'Item Sales Rep'
      @ObjectModel.text.element: ['ItemSalesRepName']
      _ItemRep.PartnerNumber           as ItemSalesRep,
      @EndUserText.label: 'Item Sales Rep Name'
      _ItemRep.PartnerName             as ItemSalesRepName,

      // ---------------- Schedule-line dates (VBEP) --------------------
      @EndUserText.label: 'Confirmed Date'
      _SchedLine.ConfirmedDate         as ConfirmedDate,
      @EndUserText.label: 'Schedule Line Date'
      _SchedLine.ScheduleLineDate      as ScheduleLineDate,
      @EndUserText.label: 'Item Requested Date'
      _SchedLine.ItemRequestedDate     as ItemRequestedDate,

      // ---- Expose associations for reuse / further composition -------
      _BillTo,
      _Vendor,
      _SampleReq,
      _ItemRep,
      _SchedLine
}
