# ZORDER_ITEMS – CDS View for a UI5 Application

This repository turns the classic **SAP Query InfoSet `ZORDER_ITEMS`** (SQ02,
ABAP-based `>QUERY_OBJECT_FILE` export) into a modern **CDS view stack** that
can serve as the data basis for an SAP Fiori / UI5 application.

## Artifacts

| File | Object | Purpose |
|------|--------|---------|
| `src/zorder_items/ZI_ORDER_ITEMS.ddls.asddls` | CDS view entity | **Basis / interface view** – the 6-table join + all directly mappable fields. One row per sales-order item. |
| `src/zorder_items/ZC_ORDER_ITEMS.ddls.asddls` | CDS projection view | **Consumption view** with Fiori (`@UI`) annotations – List Report / Object Page ready. |
| `src/zorder_items/ZUI_ORDER_ITEMS.srvd.srvdsrv` | Service definition | Exposes `ZC_ORDER_ITEMS` as the OData entity set `OrderItems`. |

> File suffixes follow the ADT / `abapGit` convention (`.ddls.asddls`,
> `.srvd.srvdsrv`). Import them into an ABAP package via *abapGit* or recreate
> the objects in Eclipse ADT and paste the source.

## How to deploy & build the UI5 app

1. **Create the CDS objects** in an ABAP package (`ZI_ORDER_ITEMS` first, then
   `ZC_ORDER_ITEMS`, then the service definition). Activate each.
2. **Create a Service Binding** on `ZUI_ORDER_ITEMS`:
   - *OData V4 – UI* for a Fiori elements V4 app, **or**
   - *OData V2 – UI* if you need the SAP Fiori tools V2 templates / classic UI5.
   Activate and note the service URL.
3. **Generate the app** with SAP Fiori tools (`Fiori: Open Application
   Generator`) → *List Report Object Page* → pick the service → main entity
   `OrderItems`. The `@UI` annotations already drive the columns, filter bar
   and object page.

## Source InfoSet structure (what was translated)

The InfoSet joins six tables (faithfully reproduced in `ZI_ORDER_ITEMS`):

```
VBAP (Item) ──VBELN──────────► VBAK (Header)          inner
VBAK (Header) ──KUNNR────────► KNA1 (Customer)        inner
VBAP (Item) ──MATNR/WERKS────► MARC (Plant/Material)  left outer
VBAP (Item) ──VBELN/POSNR────► VBKD (Business Data)   left outer
VBAP (Item) ──VBELN/POSNR────► VBUP (Item Status)     left outer
```

All InfoSet output fields that map to a real database column – plus a few
trivial expressions – are exposed with readable element names and labels taken
from the InfoSet field texts.

### Simple "additional fields" that were reproduced in CDS

| InfoSet field | CDS element | Logic |
|---------------|-------------|-------|
| `BRAND` | `Brand` | `substring(prodh, 3, 4)` (was `prodh+2(4)`) |
| `ZNET_SIG` | `NetValueWithSign` | `VBTYP = 'H'` → negate `VBAP-NETWR` |
| `ZCOST_SIGN` | `CostWithSign` | `VBTYP = 'H'` → negate `VBAP-WAVWR` |
| `ZQTY_SIGN` | `QuantityWithSign` | `VBTYP = 'H'` → negate `VBAP-KWMENG` |

## What was **NOT** translated (and why)

The InfoSet contains ~40 *additional fields* implemented with ABAP coding in
the `DBZL` section. These rely on procedural logic that **cannot** be expressed
in plain CDS. They are intentionally omitted from the basis view. Options to
bring them back are listed after the table.

| InfoSet field(s) | Source / logic | Why not pure CDS |
|------------------|----------------|------------------|
| `ZCOM`, `ZDPL`, `ZFAD`, `ZNDA`, `ZP34`, `ZSPL` | Pricing condition value `KWERT` from `PRCD_ELEMENTS` (or `KONV` before 2023-04-08) by `KNUMV/KPOSN/KSCHL` | Conditional table source by date; `ZP34` needs "max `ZAEHK`". Feasible via per-condition associations/sub-selects, not a 1:1 column. |
| `ZMARGIN`, `MGN` | Margin = `ZNET_SIG + ZDPL − ZNDA − ZCOST_SIGN` (and `/ZNET_SIG*100`) | Depends on the pricing fields above. |
| `ATP_QTY`, `PO_QTY`, `OPEN_PO`, `OPEN_PO_ITM` | `CALL FUNCTION 'AVAILABILITY_CHECK_S4'`, `EKPO`/`EKET` look-ups | Function-module call / multi-step procedural logic. |
| `DRIVERS`, `SPECIAL`, `PACOMMENTS` | `CALL FUNCTION 'READ_TEXT'` (SAPscript text IDs Z001/Z002/Z005) | Long-text reads are not available in CDS. |
| `CASE_QTY` | `CALL FUNCTION 'MATERIAL_CONVERT_QUANTITY'` (UoM → `CS`) | Function-module call. |
| `SIZE` | Classification value from `AUSP` (`ATINN=0000000001`, `KLART=001`) | Characteristic look-up – possible but bespoke. |
| `BILLTO`, `VENDOR`, `ZSAM_REQ`, `ZSITEMREP` | Partner numbers from `VBPA` by partner role (`RE`/`LF`/`YR`/`ZS`) | Per-role partner sub-selects; add as associations if needed. |
| `VENDOR_NAME`, `ZSNAME`, `ZSAM_REQ_NAME`, `BUYERNAME`, `BUYERID` | Names from `KNA1` / `LFA1` / `LFM2` + `T024D` driven by the partner fields above | Depend on the derived partner fields. |
| `CONF_DATE`, `SLDATE`, `ITEMREQDATE` | Schedule-line date `EDATU` from `VBEP` (different `ETENR` / `BMENG` filters) | Add a join/association to `VBEP`. |
| `CUSTGRP`, `YOURREF` | `VBKD` at **header** level (`POSNR = '000000'`) | The InfoSet re-reads VBKD at header; the basis view joins VBKD at item level (`KDGRP`, `BSTKD_E`, `IHREZ`). Add a second header-level VBKD association if required. |
| `TEXT_*` (e.g. `TEXT_VBAK_AUART`, `TEXT_VBAP_MATNR`, …) | Foreign-key description texts (`TVAKT`, `MAKT`, `TVKBT`, `T179T`, …) | Best added as **text associations** (`@ObjectModel.text.element`) or by reusing released S/4 CDS (`I_SalesOrderType`, `I_Product`, …). |

### Recommended ways to add the missing fields

- **Texts / descriptions** → add CDS *text associations* to the relevant text
  tables, or compose with released basic interface views (`I_*`) and use
  `@ObjectModel.text.association`.
- **Pricing conditions** (`Zxxx`) → add one association per condition type to
  `PRCD_ELEMENTS` filtered by `KSCHL`, then expose `KWERT`; wrap the
  date-dependent `KONV` fallback in the DB layer if historical orders matter.
- **Schedule-line dates** → association to `VBEP`.
- **Partners & their names** → associations to `VBPA` (filtered by `PARVW`)
  and onward to `KNA1`/`LFA1`.
- **Function-module logic** (ATP, READ_TEXT, UoM conversion, classification)
  → expose via an **AMDP table function** or a **custom entity** with an ABAP
  query-implementation class, then compose it into the consumption view.

These are deliberately left out so the basis view stays a clean, performant,
fully push-down-capable SQL view. Layer the procedural extras on top only where
the UI actually needs them.
