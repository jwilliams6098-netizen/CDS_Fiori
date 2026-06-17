@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Order Items - Consumption View'
@Metadata.allowExtensions: true
@Search.searchable: true

// =====================================================================
//  ZC_ORDER_ITEMS
//  ---------------------------------------------------------------------
//  Consumption / projection view on top of ZI_ORDER_ITEMS, annotated for
//  SAP Fiori elements (List Report / Object Page).
//
//  All SQL-capable InfoSet fields come straight from ZI_ORDER_ITEMS and
//  are fully filterable / sortable. The InfoSet's function-module fields
//  are added here as VIRTUAL ELEMENTS computed by ZCL_ORDER_ITEMS_VE:
//  these are DISPLAY-ONLY (not filterable / sortable) and - because each
//  one runs ABAP per row - are placed on the OBJECT PAGE rather than the
//  list, so large lists stay fast.
//
//      ZC_ORDER_ITEMS -> ZI_ORDER_ITEMS -> VBAP/VBAK/KNA1/MARC/VBKD/VBUP
// =====================================================================

define view entity ZC_ORDER_ITEMS
  as projection on ZI_ORDER_ITEMS
{
      @UI.facet: [
        { id: 'Item',       purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE,
          label: 'Order Item',  position: 10 },
        { id: 'Pricing',    purpose: #STANDARD, type: #FIELDGROUP_REFERENCE,
          label: 'Pricing & Margin', position: 20, targetQualifier: 'Pricing' },
        { id: 'Procure',    purpose: #STANDARD, type: #FIELDGROUP_REFERENCE,
          label: 'Procurement / ATP', position: 30, targetQualifier: 'Procurement' },
        { id: 'Texts',      purpose: #STANDARD, type: #FIELDGROUP_REFERENCE,
          label: 'Order Texts', position: 40, targetQualifier: 'Texts' }
      ]

      @UI.lineItem:       [{ position: 10, importance: #HIGH }]
      @UI.identification: [{ position: 10 }]
      @UI.selectionField: [{ position: 10 }]
  key SalesDocument,

      @UI.lineItem:       [{ position: 20, importance: #HIGH }]
      @UI.identification: [{ position: 20 }]
  key SalesDocumentItem,

      @UI.lineItem:       [{ position: 30, importance: #HIGH }]
      @UI.identification: [{ position: 30 }]
      @UI.selectionField: [{ position: 20 }]
      @Search.defaultSearchElement: true
      Material,
      MaterialName,

      @UI.lineItem:       [{ position: 40, importance: #HIGH }]
      @UI.identification: [{ position: 40 }]
      @Search.defaultSearchElement: true
      ItemDescription,

      @UI.lineItem:       [{ position: 50, importance: #MEDIUM }]
      @UI.identification: [{ position: 50 }]
      @UI.selectionField: [{ position: 30 }]
      @Search.defaultSearchElement: true
      SoldToParty,
      SoldToPartyName,

      @UI.lineItem:       [{ position: 60, importance: #HIGH }]
      @UI.identification: [{ position: 60 }]
      OrderQuantity,
      SalesUnit,

      @UI.lineItem:       [{ position: 70, importance: #HIGH }]
      @UI.identification: [{ position: 70 }]
      ItemNetValue,
      DocumentCurrency,

      @UI.lineItem:       [{ position: 80, importance: #MEDIUM }]
      @UI.identification: [{ position: 80 }]
      @UI.selectionField: [{ position: 40 }]
      SalesDocumentType,
      SalesDocumentTypeName,

      @UI.lineItem:       [{ position: 90, importance: #MEDIUM }]
      @UI.identification: [{ position: 90 }]
      @UI.selectionField: [{ position: 50 }]
      SalesOrganization,

      @UI.lineItem:       [{ position: 100, importance: #MEDIUM }]
      @UI.identification: [{ position: 100 }]
      @UI.selectionField: [{ position: 60 }]
      Plant,
      PlantName,

      @UI.lineItem:       [{ position: 110, importance: #LOW }]
      @UI.identification: [{ position: 110 }]
      DeliveryStatus,

      @UI.lineItem:       [{ position: 120, importance: #MEDIUM }]
      @UI.identification: [{ position: 120 }]
      @UI.selectionField: [{ position: 70 }]
      DocumentDate,

      @UI.identification: [{ position: 130 }]
      RequestedDeliveryDate,

      // ---- Pricing & margin (field group 'Pricing') ------------------
      @UI.fieldGroup: [{ qualifier: 'Pricing', position: 10 }]
      NetValueWithSign,
      @UI.fieldGroup: [{ qualifier: 'Pricing', position: 20 }]
      CostWithSign,
      @UI.fieldGroup: [{ qualifier: 'Pricing', position: 30 }]
      QuantityWithSign,
      @UI.fieldGroup: [{ qualifier: 'Pricing', position: 40 }]
      MarginAmount,
      @UI.fieldGroup: [{ qualifier: 'Pricing', position: 50 }]
      CommissionAmount,
      @UI.fieldGroup: [{ qualifier: 'Pricing', position: 60 }]
      DealPriceAmount,
      @UI.fieldGroup: [{ qualifier: 'Pricing', position: 70 }]
      FadAmount,
      @UI.fieldGroup: [{ qualifier: 'Pricing', position: 80 }]
      NdaAmount,
      @UI.fieldGroup: [{ qualifier: 'Pricing', position: 90 }]
      P34Amount,
      @UI.fieldGroup: [{ qualifier: 'Pricing', position: 100 }]
      SplitAmount,

      // ---- Texts field group -----------------------------------------
      @UI.fieldGroup: [{ qualifier: 'Texts', position: 10 }]
      OrderReason,
      OrderReasonName,
      @UI.fieldGroup: [{ qualifier: 'Texts', position: 20 }]
      ItemCategory,
      ItemCategoryName,
      @UI.fieldGroup: [{ qualifier: 'Texts', position: 30 }]
      ProductHierarchy,
      ProductHierarchyName,
      @UI.fieldGroup: [{ qualifier: 'Texts', position: 40 }]
      RejectionReason,
      RejectionReasonName,
      @UI.fieldGroup: [{ qualifier: 'Texts', position: 50 }]
      CustomerGroup,
      CustomerGroupName,
      @UI.fieldGroup: [{ qualifier: 'Texts', position: 60 }]
      SalesOffice,
      SalesOfficeName,

      // ---- remaining SQL fields (object page / ad-hoc) ---------------
      Brand,
      PurchaseOrderNumber,
      PurchaseOrderType,
      PurchaseOrderSuppl,
      CreatedOn,
      EntryTime,
      CreatedBy,
      DistributionChannel,
      Division,
      DeliveryBlock,
      BillingBlock,
      ShippingConditions,
      UsageIndicatorHeader,
      UsageIndicatorItem,
      HeaderReferenceDocument,
      RouteHeader,
      KegRoute,
      RouteStop,
      ItemRoute,
      HeaderNetValue,
      CustomerAccountGroup,
      City,
      PostalCode,
      CountyCode,
      ChainStore,
      CustomerMaterialNumber,
      InternationalArticleNumber,
      MaterialGroup,
      StorageLocation,
      ProfitCenter,
      HigherLevelItem,
      ItemReferenceDocument,
      ItemReferenceItem,
      UnderlyingPOItem,
      DiscountPercent,
      SalesDeal,
      DealRequested,
      RequestedDealSuffix,
      LegacyDealNumber,
      QualifiedDealSuffix,
      TargetQuantity,
      TargetQuantityUnit,
      TaxAmount,
      Subtotal2,
      Cost,
      ShipToPONumber,
      YourReference,
      ABCIndicator,
      BillToParty,
      BillToName,
      Vendor,
      VendorName,
      SampleRequester,
      SampleRequesterName,
      ItemSalesRep,
      ItemSalesRepName,
      ConfirmedDate,
      ScheduleLineDate,
      ItemRequestedDate,

      // technical (kept for the calc class / not for UI display)
      SDDocumentCategory,
      ConditionRecordNumber,

      // =================================================================
      //  VIRTUAL ELEMENTS - InfoSet function-module fields.
      //  Computed row-by-row in ABAP (ZCL_ORDER_ITEMS_VE). Display-only:
      //  not filterable / not sortable. Surfaced on the object page.
      // =================================================================
      @ObjectModel.virtualElement: true
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_ORDER_ITEMS_VE'
      @Semantics.quantity.unitOfMeasure: 'SalesUnit'
      @UI.fieldGroup: [{ qualifier: 'Procurement', position: 10 }]
      @EndUserText.label: 'ATP Quantity'
      virtual AtpQuantity        : abap.quan(15,3),

      @ObjectModel.virtualElement: true
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_ORDER_ITEMS_VE'
      @Semantics.quantity.unitOfMeasure: 'TargetQuantityUnit'
      @UI.fieldGroup: [{ qualifier: 'Procurement', position: 20 }]
      @EndUserText.label: 'Case Quantity'
      virtual CaseQuantity       : abap.quan(15,3),

      @ObjectModel.virtualElement: true
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_ORDER_ITEMS_VE'
      @Semantics.quantity.unitOfMeasure: 'SalesUnit'
      @UI.fieldGroup: [{ qualifier: 'Procurement', position: 30 }]
      @EndUserText.label: 'PO Quantity'
      virtual PoQuantity         : abap.quan(15,3),

      @ObjectModel.virtualElement: true
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_ORDER_ITEMS_VE'
      @UI.fieldGroup: [{ qualifier: 'Procurement', position: 40 }]
      @EndUserText.label: 'Open PO'
      virtual OpenPO             : abap.char(10),

      @ObjectModel.virtualElement: true
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_ORDER_ITEMS_VE'
      @UI.fieldGroup: [{ qualifier: 'Procurement', position: 50 }]
      @EndUserText.label: 'Open PO Item'
      virtual OpenPOItem         : abap.numc(5),

      @ObjectModel.virtualElement: true
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_ORDER_ITEMS_VE'
      @UI.fieldGroup: [{ qualifier: 'Procurement', position: 60 }]
      @EndUserText.label: 'Buyer ID'
      virtual BuyerId            : abap.char(3),

      @ObjectModel.virtualElement: true
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_ORDER_ITEMS_VE'
      @UI.fieldGroup: [{ qualifier: 'Procurement', position: 70 }]
      @EndUserText.label: 'Buyer Name'
      virtual BuyerName          : abap.char(18),

      @ObjectModel.virtualElement: true
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_ORDER_ITEMS_VE'
      @UI.fieldGroup: [{ qualifier: 'Procurement', position: 80 }]
      @EndUserText.label: 'Profit Center Name'
      virtual ProfitCenterName   : abap.char(20),

      @ObjectModel.virtualElement: true
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_ORDER_ITEMS_VE'
      @UI.fieldGroup: [{ qualifier: 'Texts', position: 100 }]
      @EndUserText.label: 'Size'
      virtual ProductSize        : abap.char(70),

      @ObjectModel.virtualElement: true
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_ORDER_ITEMS_VE'
      @UI.fieldGroup: [{ qualifier: 'Texts', position: 110 }]
      @EndUserText.label: 'Drivers Instructions'
      virtual Drivers            : abap.char(255),

      @ObjectModel.virtualElement: true
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_ORDER_ITEMS_VE'
      @UI.fieldGroup: [{ qualifier: 'Texts', position: 120 }]
      @EndUserText.label: 'Special Instructions'
      virtual SpecialInstructions : abap.char(255),

      @ObjectModel.virtualElement: true
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_ORDER_ITEMS_VE'
      @UI.fieldGroup: [{ qualifier: 'Texts', position: 130 }]
      @EndUserText.label: 'PA Comments'
      virtual PaComments         : abap.char(255)
}
