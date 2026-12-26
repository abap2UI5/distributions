"! Number ranges - what SNRO / SNUM show in SAP GUI: the intervals of the
"! number range objects selected, with their limits, the number given last
"! and how much of the interval is used. Read-only; Standard ABAP only -
"! NRIV is no released table.
"!
"! Start with ?app_start=z2ui5_cl_asc_app_numrange. Embedded like
"! z2ui5_cl_asc_app_maint (mo_parent_view, mv_view_display).
CLASS zabap2ui5_cl_asc_app_numrange DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zabap2ui5_if_app.

    TYPES:
      "! the select-option - numrange_get_intervals takes it as a range
      BEGIN OF ty_s_sel,
        object TYPE string,
      END OF ty_s_sel.

    TYPES:
      BEGIN OF ty_s_row,
        object      TYPE string,
        subobject   TYPE string,
        interval    TYPE string,
        toyear      TYPE string,
        from_number TYPE string,
        to_number   TYPE string,
        current     TYPE string,
        external    TYPE string,
        "! the share of the interval given, 0 to 100 - 0 for an external or
        "! alphanumeric interval, which has no share
        used        TYPE i,
        "! the share as the list shows it (`25 %`) - empty where there is none
        used_text   TYPE string,
        "! the ValueState of the share: Error from 90 %, Warning from 70 %
        state       TYPE string,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

    "! the embedding: set by the app, the embedder displays its view again
    "! and clears it
    DATA mv_view_display TYPE abap_bool. " abap2ui5lint-disable-line unbound-public-attribute -- the embedding contract: read by an embedder
    "! the embedding: the node this app renders into - set by the embedder
    "! before every main( ); unbound, the app displays a view of its own
    DATA mo_parent_view TYPE REF TO zabap2ui5_cl_ui5_view_builder. " abap2ui5lint-disable-line nonserializable-attribute -- set by the embedder each roundtrip

    DATA mo_filter TYPE REF TO zabap2ui5_cl_utk_var_filter.
    DATA mt_row    TYPE ty_t_row.

    "! the row of an interval, with the share of it given
    CLASS-METHODS row_by_interval
      IMPORTING
        val           TYPE zabap2ui5_cl_utk_util_context=>ty_s_numrange_interval
      RETURNING
        VALUE(result) TYPE ty_s_row.

  PROTECTED SECTION.
    CONSTANTS mc_max_rows TYPE i VALUE 500.

    DATA client TYPE REF TO zabap2ui5_if_client.
    DATA mv_check_authorized TYPE abap_bool.
    DATA mv_check_cloud TYPE abap_bool.

    METHODS on_init.
    METHODS on_event.
    METHODS on_search.
    METHODS view_display.

  PRIVATE SECTION.
ENDCLASS.


CLASS zabap2ui5_cl_asc_app_numrange IMPLEMENTATION.

  METHOD row_by_interval.

    " 20 digits at most (NRIV-FROMNUMBER) - a packed number of 31 holds them
    DATA lv_from TYPE p LENGTH 16 DECIMALS 0.
    DATA lv_to TYPE p LENGTH 16 DECIMALS 0.
    DATA lv_current TYPE p LENGTH 16 DECIMALS 0.
    DATA lv_used TYPE p LENGTH 16 DECIMALS 2.

    result-object      = val-object.
    result-subobject   = val-subobject.
    result-interval    = val-interval.
    result-toyear      = val-toyear.
    result-from_number = val-from_number.
    result-to_number   = val-to_number.
    result-current     = val-current.
    result-state       = `None`.
    IF val-external = abap_true.
      result-external = `X`.
      RETURN.
    ENDIF.

    " alphanumeric intervals have no share
    IF val-from_number CN ` 0123456789` OR val-to_number CN ` 0123456789`
        OR val-current CN ` 0123456789` OR val-from_number IS INITIAL OR val-to_number IS INITIAL.
      RETURN.
    ENDIF.

    TRY.
        lv_from = val-from_number.
        lv_to = val-to_number.
        IF val-current IS INITIAL.
          " nothing given yet
          lv_current = lv_from.
        ELSE.
          lv_current = val-current.
        ENDIF.
        IF lv_to <= lv_from.
          RETURN.
        ENDIF.
        lv_used = ( lv_current - lv_from ) * 100 / ( lv_to - lv_from ).
        IF lv_used < 0.
          lv_used = 0.
        ELSEIF lv_used > 100.
          lv_used = 100.
        ENDIF.
        result-used = lv_used.
      CATCH cx_sy_arithmetic_error cx_sy_conversion_error.
        RETURN.
    ENDTRY.

    result-used_text = |{ result-used } %|.
    IF result-used >= 90.
      result-state = `Error`.
    ELSEIF result-used >= 70.
      result-state = `Warning`.
    ELSE.
      result-state = `Success`.
    ENDIF.

  ENDMETHOD.

  METHOD zabap2ui5_if_app~main.

    DATA lx_error TYPE REF TO cx_root.

    me->client = client.

    TRY.
        IF mo_filter IS NOT BOUND.
          on_init( ).
          RETURN.
        ENDIF.

        IF mo_filter->main( client ) = abap_true.
          IF client->check_on_navigated( ) = abap_true.
            view_display( ).
          ENDIF.
          RETURN.
        ENDIF.

        IF client->check_on_navigated( ) = abap_true.
          view_display( ).
          RETURN.
        ENDIF.

        on_event( ).

      CATCH cx_root INTO lx_error.
        client->message_box_display( text = lx_error->get_text( )
                                     type = `error` ).
    ENDTRY.

  ENDMETHOD.

  METHOD on_init.

    DATA ls_sel TYPE ty_s_sel.
    DATA ls_variant TYPE zabap2ui5_cl_utk_var_db=>ty_s_db.
    DATA temp1 TYPE zabap2ui5_cl_utk_var_filter=>ty_t_label.
    DATA temp2 LIKE LINE OF temp1.

    mv_check_cloud = zabap2ui5_cl_utk_util_context=>check_abap_cloud( ).
    IF mv_check_cloud = abap_false.
      mv_check_authorized = zabap2ui5_cl_asc_auth=>check( zabap2ui5_if_asc_auth=>cs_action-numrange_display ).
    ENDIF.

    ls_variant-handle01 = `ZASC_NUMRANGE`.
    " the Name column of the select-options: a label, the field under it
    CLEAR temp1.
    temp2-name = `OBJECT`.
    temp2-label = `Number Range Object`.
    INSERT temp2 INTO TABLE temp1.
    mo_filter = zabap2ui5_cl_utk_var_filter=>factory_by_data( val       = ls_sel
                                                          s_variant = ls_variant
                                                          t_label   = temp1 ).
    mo_filter->ms_result-tab_name = `Number Range Objects`.

    view_display( ).

  ENDMETHOD.

  METHOD on_event.

    IF mv_check_authorized = abap_false.
      IF client->get_event( ) = `BACK`.
        client->nav_app_leave( ).
      ENDIF.
      RETURN.
    ENDIF.

    CASE client->get_event( ).

      WHEN `NR_SEARCH`.
        on_search( ).
        view_display( ).

      WHEN `BACK`.
        client->nav_app_leave( ).

    ENDCASE.

  ENDMETHOD.

  METHOD on_search.

    DATA lt_interval TYPE zabap2ui5_cl_utk_util_context=>ty_t_numrange_interval.
    DATA ls_interval TYPE zabap2ui5_cl_utk_util_context=>ty_s_numrange_interval.

    CLEAR mt_row.
    lt_interval = zabap2ui5_cl_utk_util_context=>numrange_get_intervals(
                      t_object = zabap2ui5_cl_asc_sel=>range( filter = mo_filter->ms_result-t_filter
                                                          name   = `OBJECT` )
                      max_rows = mc_max_rows + 1 ).

    LOOP AT lt_interval INTO ls_interval TO mc_max_rows.
      INSERT row_by_interval( ls_interval ) INTO TABLE mt_row.
    ENDLOOP.

    IF lines( lt_interval ) > mc_max_rows.
      client->message_toast_display( |Only the first { mc_max_rows } intervals are shown - narrow the selection| ).
    ELSEIF mt_row IS INITIAL.
      client->message_toast_display( `No intervals match the selection` ).
    ENDIF.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA page TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA content TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA list TYPE REF TO zabap2ui5_cl_ui5_view_builder.

    IF mo_parent_view IS BOUND.
      page = mo_parent_view.
    ELSE.
      view = zabap2ui5_cl_ui5_view_builder=>factory(
          )->ele( n = `View` ns = `mvc`
              )->a( n = `xmlns`        v = `sap.m`
              )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
              )->a( n = `displayBlock` v = `true`
              )->a( n = `height`       v = `100%` ).
      page = view->ele( `Shell`
          )->ele( `Page`
              )->a( n = `title`          v = `Number Ranges`
              )->a( n = `navButtonPress` v = client->_event( `BACK` )
              )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).
    ENDIF.

    content = page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin` ).

    IF mv_check_cloud = abap_true.
      content->tag( `MessageStrip`
          )->a( n = `text`     v = `The number range intervals cannot be read on ABAP Cloud.`
          )->a( n = `type`     v = `Warning`
          )->a( n = `showIcon` b = abap_true ).
    ELSEIF mv_check_authorized = abap_false.
      content->tag( `MessageStrip`
          )->a( n = `text`     v = `You are not authorized to display number ranges (transaction SNRO).`
          )->a( n = `type`     v = `Error`
          )->a( n = `showIcon` b = abap_true ).
    ELSE.

      mo_filter->set_output( client = client
                             view   = content ).

      list = content->ele( `Table`
          )->a( n = `noDataText` v = `No intervals - choose the objects and press Search`
          )->a( n = `growing`    b = abap_true
          )->a( n = `items`      v = client->_bind( mt_row ) ).

      list->ele( `headerToolbar`
          )->ele( `OverflowToolbar`
              )->tag( `Title`
                  )->a( n = `text` v = `Intervals`
              )->tag( `ToolbarSpacer`
              )->tag( `Button`
                  )->a( n = `text`  v = `Search`
                  )->a( n = `icon`  v = `sap-icon://search`
                  )->a( n = `type`  v = `Emphasized`
                  )->a( n = `press` v = client->_event( `NR_SEARCH` ) ).

      list->ele( `columns`
          )->ele( `Column`
              )->tag( `Text`
                  )->a( n = `text` v = `Object`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `8rem`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Subobject`
          )->end(
          )->ele( `Column`
              )->a( n = `width` v = `6rem`
              )->tag( `Text`
                  )->a( n = `text` v = `Interval`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `5rem`
              )->a( n = `minScreenWidth` v = `Desktop`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Year`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `11rem`
              )->a( n = `hAlign`         v = `End`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `From`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `11rem`
              )->a( n = `hAlign`         v = `End`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `To`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `11rem`
              )->a( n = `hAlign`         v = `End`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Current`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `6rem`
              )->a( n = `hAlign`         v = `Center`
              )->a( n = `minScreenWidth` v = `Desktop`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `External`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `6rem`
              )->a( n = `hAlign`         v = `End`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Used` ).

      list->ele( `items`
          )->ele( `ColumnListItem`
              )->ele( `cells`
                  )->tag( `Text`
                      )->a( n = `text` v = `{OBJECT}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{SUBOBJECT}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{INTERVAL}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{TOYEAR}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{FROM_NUMBER}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{TO_NUMBER}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{CURRENT}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{EXTERNAL}`
                  )->tag( `ObjectStatus`
                      )->a( n = `text`  v = `{USED_TEXT}`
                      )->a( n = `state` v = `{STATE}` ).

    ENDIF.

    IF mo_parent_view IS BOUND.
      mv_view_display = abap_true.
    ELSE.
      client->view_display( view->stringify( ) ).
    ENDIF.

  ENDMETHOD.

ENDCLASS.
