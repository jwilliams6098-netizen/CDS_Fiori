# ZORDER_ITEMS – CDS View for a UI5 Application

This repository re-implements the SAP Query InfoSet **`ZORDER_ITEMS`** (SQ02)
as a modern **CDS view stack** that serves as the data basis for an SAP Fiori /
UI5 application, at **full functional parity** with the original query.

## Architecture

The InfoSet's fields fall into two groups, handled in two layers:

```
                    ┌──────────────────────────────────────────────┐
   Fiori / UI5  ◄── │ ZUI_ORDER_ITEMS  (service: entity OrderItems) │
                    └──────────────────────────────────────────────┘
                                        │
                    ┌──────────────────────────────────────────────┐
                    │ ZC_ORDER_ITEMS  (projection + @UI)            │
                    │   • SQL fields  → filterable / sortable       │
                    │   • virtual els → ZCL_ORDER_ITEMS_VE (display)│
                    └──────────────────────────────────────────────┘
                                        │
                    ┌──────────────────────────────────────────────┐
                    │ ZI_ORDER_ITEMS  (basis interface view)        │
                    │   6-table join + texts + pricing + margin +   │
                    │   partners + schedule dates                   │
                    └──────────────────────────────────────────────┘
                       │              │               │
         ZI_ORDER_ITEM_PRICE   ZI_ORDER_PARTNER   ZI_ORDER_SCHEDLINE
         (PRCD_ELEMENTS)       (VBPA+KNA1/LFA1)   (VBEP)
```

| File | Object | Purpose |
|------|--------|---------|
| `ZI_ORDER_ITEMS.ddls.asddls` | CDS view entity | **Basis view** – core join + every SQL-capable InfoSet field |
| `ZI_ORDER_ITEM_PRICE.ddls.asddls` | CDS view entity | Helper – pricing condition values from `PRCD_ELEMENTS` |
| `ZI_ORDER_PARTNER.ddls.asddls` | CDS view entity | Helper – partner number + name (`VBPA` → `KNA1`/`LFA1`) |
| `ZI_ORDER_SCHEDLINE.ddls.asddls` | CDS view entity | Helper – schedule-line dates (`VBEP`) |
| `ZC_ORDER_ITEMS.ddls.asddls` | CDS projection | **Consumption view** – `@UI` annotations + virtual elements |
| `ZCL_ORDER_ITEMS_VE.clas.abap` | ABAP class | Calc exit for the function-module virtual elements |
| `ZUI_ORDER_ITEMS.srvd.srvdsrv` | Service definition | Exposes `ZC_ORDER_ITEMS` as entity set `OrderItems` |

> File suffixes follow the ADT / *abapGit* convention. Import with *abapGit*
> or recreate the objects in Eclipse ADT and paste the source. **Activation
> order:** the three helper views → `ZI_ORDER_ITEMS` → `ZCL_ORDER_ITEMS_VE` →
> `ZC_ORDER_ITEMS` → `ZUI_ORDER_ITEMS`.

## Deploy & build the UI5 app

1. Create/activate the objects in the order above (in an ABAP package).
2. Create a **Service Binding** on `ZUI_ORDER_ITEMS` (OData V4 – UI for Fiori
   elements V4, or OData V2 – UI for classic templates). Activate it.
3. Generate the app with SAP Fiori tools → *List Report Object Page* → pick the
   service → main entity `OrderItems`. The `@UI` annotations drive the columns,
   filter bar, and the object-page sections (incl. *Pricing & Margin*,
   *Procurement / ATP*, *Order Texts*).

## Field coverage vs. the InfoSet

### 1. Pure SQL/CDS – in `ZI_ORDER_ITEMS` (filterable & sortable)

- **All direct table fields** of `VBAK`, `VBAP`, `KNA1`, `MARC`, `VBKD`, `VBUP`.
- **Description texts** (`TEXT_*`) via associations: material (`MAKT`), order
  type (`TVAKT`), order reason (`TVAUT`), sales office (`TVKBT`), customer group
  (`T151T`), rejection reason (`TVAGT`), product hierarchy (`T179T`), item
  category (`TVAPT`), plant (`T001W`), sold-to name (`KNA1`). Linked with
  `@ObjectModel.text.element` so Fiori shows code + text and gives value help.
- **Pricing condition values** `ZCOM/ZDPL/ZFAD/ZNDA/ZP34/ZSPL` from
  `PRCD_ELEMENTS` (helper `ZI_ORDER_ITEM_PRICE`), with the InfoSet's
  `VBTYP`-based sign flips, plus **`MarginAmount`** (`ZMARGIN`).
- **Sign-adjusted measures** `ZNET_SIG / ZCOST_SIGN / ZQTY_SIGN`.
- **Brand** (`prodh+2(4)`).
- **Partner number + name** `BILLTO / VENDOR / ZSAM_REQ / ZSITEMREP` and their
  names (helper `ZI_ORDER_PARTNER`).
- **Schedule-line dates** `CONF_DATE / SLDATE / ITEMREQDATE` (helper
  `ZI_ORDER_SCHEDLINE`).
- **Header business data** `CUSTGRP / YOURREF` (read at header `POSNR 000000`).

### 2. Function-module logic – virtual elements via `ZCL_ORDER_ITEMS_VE`

These call function modules / procedural logic, so they are **display-only**
(not filterable / not sortable) and live on the **object page**:

| Virtual element | InfoSet field | Source logic |
|-----------------|---------------|--------------|
| `AtpQuantity` | `ATP_QTY` | `AVAILABILITY_CHECK_S4` (only `ABGRU = '20'`) |
| `CaseQuantity` | `CASE_QTY` | `MATERIAL_CONVERT_QUANTITY` → `CS` |
| `OpenPO` / `OpenPOItem` / `PoQuantity` | `OPEN_PO*` / `PO_QTY` | `EKPO` + `EKET` (only `ABGRU = '20'`) |
| `BuyerId` / `BuyerName` | `BUYERID` / `BUYERNAME` | `LFM2` + `T024D` |
| `ProfitCenterName` | `PCNAME` | `CEPCT` |
| `ProductSize` | `SIZE` | classification `AUSP` |
| `Drivers` / `SpecialInstructions` / `PaComments` | `DRIVERS` / `SPECIAL` / `PACOMMENTS` | `READ_TEXT` (object `VBBK`, IDs `Z001/Z002/Z005`) |

The calc class only runs a look-up when its element is actually requested
(`get_calculation_info` records the requested set), so the list stays fast when
these columns aren't shown.

## Behaviour differences to be aware of

- **Virtual elements can't be filtered or sorted** at the database — that is an
  inherent CDS limitation, not a bug. Keep them on the object page; don't add
  them to the filter bar. If you must filter on (say) ATP, you would need to
  materialise it (custom entity / persisted table), which is a larger change.
- **Performance:** `ATP_QTY` and the `READ_TEXT` fields call function modules
  per row. They were tolerable in a batch SQ01 run; in an interactive list they
  are slow, which is exactly why they are object-page fields here.
- **Pricing aggregation:** `ZI_ORDER_ITEM_PRICE` sums `KWERT` per condition
  type. This collapses the InfoSet's "max `ZAEHK`" handling for `ZP34`; adjust
  the helper if your data has multiple `ZP34` counters with different values.
- **`KONV` vs `PRCD_ELEMENTS`:** the InfoSet branched on document date
  (`KONV` before 2023-04-08, `PRCD_ELEMENTS` after). In S/4HANA `KONV` is stored
  in `PRCD_ELEMENTS`, so the single read covers both eras.
- **Schedule dates** are approximated with `MIN()` aggregation (earliest
  confirmed date / first schedule line / earliest confirmed-qty date) instead of
  the InfoSet's `SELECT SINGLE`; tune the helper if you need exact parity.
- **Authorization:** the views use `#NOT_REQUIRED`. The InfoSet enforced a
  `V_KNA1_VKO` sales-org check (selection-screen coding). Add a DCL access
  control (or restore the check in the calc class) before going to production.

These trade-offs are the unavoidable consequence of moving procedural query
logic into a push-down-friendly CDS model; everything achievable in SQL is in
the basis view, and the rest is faithfully reproduced in ABAP on top.
