"! <p class="shorttext synchronized">Order Items - virtual element calculation</p>
"! Calculation exit for the virtual elements of ZC_ORDER_ITEMS.
"! Ports the function-module / procedural "additional fields" of the SQ02
"! InfoSet ZORDER_ITEMS that cannot be expressed in pure CDS:
"! ATP quantity, case quantity (UoM convert), open PO / PO qty, buyer,
"! profit-centre name, classification size, and the READ_TEXT long texts
"! (drivers / special instructions / PA comments).
"!
"! NOTE: these run row-by-row, so the consumption view surfaces them on
"! the object page rather than the list. Keep result sets small.
CLASS zcl_order_items_ve DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_sadl_exit_calc_element_read.

  PRIVATE SECTION.

    "! Original (source) fields requested from ZI_ORDER_ITEMS
    TYPES: BEGIN OF ty_orig,
             salesdocument      TYPE vbeln_va,
             salesdocumentitem  TYPE posnr_va,
             material           TYPE matnr,
             plant              TYPE werks_d,
             storagelocation    TYPE lgort_d,
             rejectionreason    TYPE abgru_va,
             orderquantity      TYPE kwmeng,
             salesunit          TYPE vrkme,
             targetquantityunit TYPE meins,
             profitcenter       TYPE prctr,
             vendor             TYPE lifnr,
             sddocumentcategory TYPE vbtyp,
           END OF ty_orig.

    DATA mt_requested TYPE if_sadl_exit_calc_element_read=>tt_calc_element.

    METHODS is_requested
      IMPORTING iv_name          TYPE string
      RETURNING VALUE(rv_wanted) TYPE abap_bool.

    "! Write a value into a (calculated) row component addressed by name,
    "! tolerating rows whose line type does not contain the component.
    METHODS set_char
      IMPORTING iv_name  TYPE string
                iv_value TYPE string
      CHANGING  cs_row   TYPE any.

    METHODS set_quan
      IMPORTING iv_name  TYPE string
                iv_value TYPE menge_d
      CHANGING  cs_row   TYPE any.

    METHODS read_text_concat
      IMPORTING iv_id          TYPE thead-tdid
                iv_name        TYPE thead-tdname
      RETURNING VALUE(rv_text) TYPE string.

    METHODS get_case_qty
      IMPORTING is_orig       TYPE ty_orig
      RETURNING VALUE(rv_qty) TYPE menge_d.

    METHODS get_profit_center_name
      IMPORTING iv_prctr       TYPE prctr
      RETURNING VALUE(rv_text) TYPE ktext.

    METHODS get_size
      IMPORTING iv_matnr       TYPE matnr
      RETURNING VALUE(rv_size) TYPE atwrt.

    METHODS get_buyer
      IMPORTING iv_lifnr  TYPE lifnr
                iv_werks  TYPE werks_d
      EXPORTING ev_dispo  TYPE dispo
                ev_dsnam  TYPE dsnam.

    METHODS get_open_po
      IMPORTING iv_matnr  TYPE matnr
                iv_werks  TYPE werks_d
                iv_abgru  TYPE abgru_va
      EXPORTING ev_ebeln  TYPE ebeln
                ev_ebelp  TYPE ebelp
                ev_po_qty TYPE menge_d.

    METHODS get_atp
      IMPORTING is_orig       TYPE ty_orig
      RETURNING VALUE(rv_qty) TYPE menge_d.

ENDCLASS.


CLASS zcl_order_items_ve IMPLEMENTATION.

  METHOD if_sadl_exit_calc_element_read~get_calculation_info.

    " remember which virtual elements were actually requested, so the
    " expensive look-ups only run when the consumer asked for them
    mt_requested = it_requested_calc_elements.

    " declare the source fields needed to compute them
    ct_requested_orig_elements = VALUE #( BASE ct_requested_orig_elements
      ( `SALESDOCUMENT` )      ( `SALESDOCUMENTITEM` )  ( `MATERIAL` )
      ( `PLANT` )              ( `STORAGELOCATION` )    ( `REJECTIONREASON` )
      ( `ORDERQUANTITY` )      ( `SALESUNIT` )          ( `TARGETQUANTITYUNIT` )
      ( `PROFITCENTER` )       ( `VENDOR` )             ( `SDDOCUMENTCATEGORY` ) ).

    SORT ct_requested_orig_elements.
    DELETE ADJACENT DUPLICATES FROM ct_requested_orig_elements.

  ENDMETHOD.


  METHOD if_sadl_exit_calc_element_read~calculate.

    DATA lt_orig TYPE STANDARD TABLE OF ty_orig.

    " source rows are index-aligned with the calculated rows
    lt_orig = CORRESPONDING #( it_original_data ).

    LOOP AT ct_calculated_data ASSIGNING FIELD-SYMBOL(<calc>).

      READ TABLE lt_orig INDEX sy-tabix ASSIGNING FIELD-SYMBOL(<o>).
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.

      " ---- READ_TEXT long texts (object VBBK, name = sales document) --
      IF is_requested( `DRIVERS` ).
        set_char( EXPORTING iv_name = `DRIVERS`
                            iv_value = read_text_concat( iv_id = 'Z001' iv_name = CONV #( <o>-salesdocument ) )
                  CHANGING  cs_row  = <calc> ).
      ENDIF.
      IF is_requested( `SPECIALINSTRUCTIONS` ).
        set_char( EXPORTING iv_name = `SPECIALINSTRUCTIONS`
                            iv_value = read_text_concat( iv_id = 'Z002' iv_name = CONV #( <o>-salesdocument ) )
                  CHANGING  cs_row  = <calc> ).
      ENDIF.
      IF is_requested( `PACOMMENTS` ).
        set_char( EXPORTING iv_name = `PACOMMENTS`
                            iv_value = read_text_concat( iv_id = 'Z005' iv_name = CONV #( <o>-salesdocument ) )
                  CHANGING  cs_row  = <calc> ).
      ENDIF.

      " ---- Case quantity (UoM convert to 'CS', sign flip for returns) -
      IF is_requested( `CASEQUANTITY` ).
        DATA(lv_case) = get_case_qty( <o> ).
        IF <o>-sddocumentcategory = 'H'.
          lv_case = lv_case * -1.
        ENDIF.
        set_quan( EXPORTING iv_name = `CASEQUANTITY` iv_value = lv_case
                  CHANGING  cs_row  = <calc> ).
      ENDIF.

      " ---- Classification size (AUSP) --------------------------------
      IF is_requested( `PRODUCTSIZE` ).
        set_char( EXPORTING iv_name = `PRODUCTSIZE`
                            iv_value = CONV string( get_size( <o>-material ) )
                  CHANGING  cs_row  = <calc> ).
      ENDIF.

      " ---- Profit-centre name (CEPCT) --------------------------------
      IF is_requested( `PROFITCENTERNAME` ).
        set_char( EXPORTING iv_name = `PROFITCENTERNAME`
                            iv_value = CONV string( get_profit_center_name( <o>-profitcenter ) )
                  CHANGING  cs_row  = <calc> ).
      ENDIF.

      " ---- Buyer ID / name (LFM2 + T024D) ----------------------------
      IF is_requested( `BUYERID` ) OR is_requested( `BUYERNAME` ).
        get_buyer( EXPORTING iv_lifnr = <o>-vendor iv_werks = <o>-plant
                   IMPORTING ev_dispo = DATA(lv_dispo) ev_dsnam = DATA(lv_dsnam) ).
        set_char( EXPORTING iv_name = `BUYERID`   iv_value = CONV string( lv_dispo ) CHANGING cs_row = <calc> ).
        set_char( EXPORTING iv_name = `BUYERNAME` iv_value = CONV string( lv_dsnam ) CHANGING cs_row = <calc> ).
      ENDIF.

      " ---- Open PO / PO quantity (EKPO + EKET, only for ABGRU '20') ---
      IF is_requested( `OPENPO` ) OR is_requested( `OPENPOITEM` ) OR is_requested( `POQUANTITY` ).
        get_open_po( EXPORTING iv_matnr = <o>-material iv_werks = <o>-plant iv_abgru = <o>-rejectionreason
                     IMPORTING ev_ebeln = DATA(lv_ebeln) ev_ebelp = DATA(lv_ebelp) ev_po_qty = DATA(lv_poqty) ).
        set_char( EXPORTING iv_name = `OPENPO`     iv_value = CONV string( lv_ebeln ) CHANGING cs_row = <calc> ).
        set_char( EXPORTING iv_name = `OPENPOITEM` iv_value = CONV string( lv_ebelp ) CHANGING cs_row = <calc> ).
        set_quan( EXPORTING iv_name = `POQUANTITY` iv_value = lv_poqty CHANGING cs_row = <calc> ).
      ENDIF.

      " ---- ATP quantity (AVAILABILITY_CHECK_S4, only for ABGRU '20') --
      IF is_requested( `ATPQUANTITY` ).
        set_quan( EXPORTING iv_name = `ATPQUANTITY` iv_value = get_atp( <o> )
                  CHANGING  cs_row  = <calc> ).
      ENDIF.

    ENDLOOP.

  ENDMETHOD.


  METHOD is_requested.
    rv_wanted = xsdbool( line_exists( mt_requested[ table_line = to_upper( iv_name ) ] ) ).
  ENDMETHOD.


  METHOD set_char.
    ASSIGN COMPONENT iv_name OF STRUCTURE cs_row TO FIELD-SYMBOL(<f>).
    IF sy-subrc = 0.
      <f> = iv_value.
    ENDIF.
  ENDMETHOD.


  METHOD set_quan.
    ASSIGN COMPONENT iv_name OF STRUCTURE cs_row TO FIELD-SYMBOL(<f>).
    IF sy-subrc = 0.
      <f> = iv_value.
    ENDIF.
  ENDMETHOD.


  METHOD read_text_concat.

    DATA lt_lines TYPE STANDARD TABLE OF tline.

    CALL FUNCTION 'READ_TEXT'
      EXPORTING
        id                      = iv_id
        language                = 'E'
        name                    = iv_name
        object                  = 'VBBK'
      TABLES
        lines                   = lt_lines
      EXCEPTIONS
        id                      = 1
        language                = 2
        name                    = 3
        not_found               = 4
        object                  = 5
        reference_check         = 6
        wrong_access_to_archive = 7
        OTHERS                  = 8.

    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    LOOP AT lt_lines ASSIGNING FIELD-SYMBOL(<l>).
      rv_text = |{ rv_text }{ <l>-tdline }|.
    ENDLOOP.

  ENDMETHOD.


  METHOD get_case_qty.

    DATA lv_meinh TYPE lrmei.

    SELECT SINGLE meinh FROM marm
      INTO @lv_meinh
      WHERE matnr = @is_orig-material
        AND meinh = 'CS'.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    CALL FUNCTION 'MATERIAL_CONVERT_QUANTITY'
      EXPORTING
        pi_material_src    = is_orig-material
        pi_meinh_src       = is_orig-salesunit
        pi_quantity_src    = is_orig-orderquantity
        pi_material_dst    = is_orig-material
        pi_meinh_dst       = 'CS'
      IMPORTING
        pe_quantity_dst    = rv_qty
      EXCEPTIONS
        wrong_call         = 1
        material_not_found = 2
        no_conversion      = 3
        OTHERS             = 4.
    IF sy-subrc <> 0.
      CLEAR rv_qty.
    ENDIF.

  ENDMETHOD.


  METHOD get_profit_center_name.

    " InfoSet hard-codes controlling area 1000 / language E
    SELECT ktext FROM cepct
      INTO @rv_text
      UP TO 1 ROWS
      WHERE spras = 'E'
        AND kokrs = '1000'
        AND prctr = @iv_prctr
      ORDER BY datbi DESCENDING.
      EXIT.
    ENDSELECT.

  ENDMETHOD.


  METHOD get_size.

    DATA lv_objek TYPE objnum.

    lv_objek = iv_matnr.

    SELECT SINGLE atwrt FROM ausp
      INTO @rv_size
      WHERE objek = @lv_objek
        AND atinn = '0000000001'
        AND klart = '001'.

  ENDMETHOD.


  METHOD get_buyer.

    SELECT a~dispo b~dsnam
      INTO (@ev_dispo, @ev_dsnam)
      UP TO 1 ROWS
      FROM lfm2 AS a
      INNER JOIN t024d AS b
        ON  a~werks = b~werks
        AND a~dispo = b~dispo
      WHERE a~lifnr = @iv_lifnr
        AND a~werks = @iv_werks.
      EXIT.
    ENDSELECT.

  ENDMETHOD.


  METHOD get_open_po.

    IF iv_abgru <> '20'.
      RETURN.
    ENDIF.

    " latest open schedule line for the material/plant (no GR yet)
    SELECT a~ebeln a~ebelp b~menge
      INTO (@ev_ebeln, @ev_ebelp, @ev_po_qty)
      UP TO 1 ROWS
      FROM ekpo AS a
      INNER JOIN eket AS b
        ON  a~ebeln = b~ebeln
        AND a~ebelp = b~ebelp
      WHERE a~matnr = @iv_matnr
        AND a~werks = @iv_werks
        AND a~loekz = @space
        AND a~elikz = @space
        AND b~menge > 0
        AND b~wemng = 0
      ORDER BY b~eindt DESCENDING.
      EXIT.
    ENDSELECT.

  ENDMETHOD.


  METHOD get_atp.

    DATA: ls_atpca   TYPE atpca,
          lt_atp     TYPE STANDARD TABLE OF atpcs,
          lt_atpds   TYPE STANDARD TABLE OF atpds,
          ls_atpcs   TYPE atpcs,
          ls_atpds   TYPE atpds.

    " InfoSet only computes ATP for rejected-for-PO items (ABGRU '20')
    IF is_orig-rejectionreason <> '20'.
      RETURN.
    ENDIF.

    ls_atpca-anwdg      = '8'.
    ls_atpca-anwdg_orig = 'A'.
    ls_atpca-azerg      = 'T'.
    ls_atpca-rdmod      = 'A'.
    ls_atpca-xenqmd     = 'N'.

    ls_atpcs-matnr  = is_orig-material.
    ls_atpcs-werks  = is_orig-plant.
    ls_atpcs-prreg  = 'A'.            " 'A' rule = on-hand stock
    ls_atpcs-chmod  = 'EXP'.
    ls_atpcs-delkz  = 'VC'.
    ls_atpcs-bdter  = sy-datum.
    ls_atpcs-xline  = '1'.
    ls_atpcs-trtyp  = 'A'.
    ls_atpcs-idxatp = '1'.
    ls_atpcs-resmd  = 'X'.
    ls_atpcs-chkflg = 'X'.
    ls_atpcs-lgort  = is_orig-storagelocation.
    APPEND ls_atpcs TO lt_atp.

    CALL FUNCTION 'AVAILABILITY_CHECK_S4'
      TABLES
        p_atpcsx = lt_atp
        p_atpdsx = lt_atpds
      CHANGING
        p_atpca  = ls_atpca
      EXCEPTIONS
        error    = 1
        OTHERS   = 2.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    " plant stock total for the item's storage location
    READ TABLE lt_atpds INTO ls_atpds
      WITH KEY delkz = 'LB'.
    IF sy-subrc = 0.
      rv_qty = ls_atpds-qty.
    ENDIF.

  ENDMETHOD.

ENDCLASS.
