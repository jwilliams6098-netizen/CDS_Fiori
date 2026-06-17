@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Order Items - Consumption View'
@Metadata.allowExtensions: true
@Search.searchable: true

// =====================================================================
//  ZC_ORDER_ITEMS
//  ---------------------------------------------------------------------
//  Consumption / projection view on top of ZI_ORDER_ITEMS, annotated
//  for SAP Fiori elements (List Report / Object Page). Expose it through
//  a Service Definition + Service Binding (OData V2 or V4) and bind it
//  to a Fiori elements or freestyle UI5 app.
//
//      ZC_ORDER_ITEMS  ->  ZI_ORDER_ITEMS  ->  VBAP/VBAK/KNA1/...
// =====================================================================

define view entity ZC_ORDER_ITEMS
  as projection on ZI_ORDER_ITEMS
{
      @UI.facet: [
        { id: 'Header',   purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE,
          label: 'Order Item', position: 10 }
      ]

      @UI.lineItem:       [{ position: 10, importance: #HIGH }]
      @UI.identification: [{ position: 10 }]
      @UI.selectionField: [{ position: 10 }]
      @EndUserText.label: 'Sales Document'
  key SalesDocument,

      @UI.lineItem:       [{ position: 20, importance: #HIGH }]
      @UI.identification: [{ position: 20 }]
      @EndUserText.label: 'Item'
  key SalesDocumentItem,

      @UI.lineItem:       [{ position: 30, importance: #HIGH }]
      @UI.identification: [{ position: 30 }]
      @UI.selectionField: [{ position: 20 }]
      @Search.defaultSearchElement: true
      Material,

      @UI.lineItem:       [{ position: 40, importance: #HIGH }]
      @UI.identification: [{ position: 40 }]
      @Search.defaultSearchElement: true
      ItemDescription,

      @UI.lineItem:       [{ position: 50, importance: #MEDIUM }]
      @UI.identification: [{ position: 50 }]
      @UI.selectionField: [{ position: 30 }]
      @Search.defaultSearchElement: true
      SoldToParty,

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

      @UI.lineItem:       [{ position: 90, importance: #MEDIUM }]
      @UI.identification: [{ position: 90 }]
      @UI.selectionField: [{ position: 50 }]
      SalesOrganization,

      @UI.lineItem:       [{ position: 100, importance: #MEDIUM }]
      @UI.identification: [{ position: 100 }]
      @UI.selectionField: [{ position: 60 }]
      Plant,

      @UI.lineItem:       [{ position: 110, importance: #LOW }]
      @UI.identification: [{ position: 110 }]
      DeliveryStatus,

      @UI.lineItem:       [{ position: 120, importance: #MEDIUM }]
      @UI.identification: [{ position: 120 }]
      @UI.selectionField: [{ position: 70 }]
      DocumentDate,

      @UI.identification: [{ position: 130 }]
      RequestedDeliveryDate,

      // remaining elements (no list/selection annotation, available on
      // the object page / for ad-hoc selection in the app)
      OrderReason,
      PurchaseOrderNumber,
      PurchaseOrderType,
      CreatedOn,
      CreatedBy,
      DistributionChannel,
      Division,
      SalesOffice,
      DeliveryBlock,
      BillingBlock,
      ShippingConditions,
      HeaderReferenceDocument,
      RouteHeader,
      KegRoute,
      RouteStop,
      HeaderNetValue,
      CustomerAccountGroup,
      City,
      PostalCode,
      CountyCode,
      ChainStore,
      ItemCategory,
      CustomerMaterialNumber,
      InternationalArticleNumber,
      MaterialGroup,
      ProductHierarchy,
      Brand,
      StorageLocation,
      ProfitCenter,
      RejectionReason,
      UsageIndicatorItem,
      UsageIndicatorHeader,
      ItemRoute,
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
      NetValueWithSign,
      CostWithSign,
      QuantityWithSign,
      CustomerGroup,
      ShipToPONumber,
      YourReference,
      ABCIndicator,
      SDDocumentCategory,
      ConditionRecordNumber
}
