"! Short dumps - the list ST22 shows in SAP GUI: the dumps of a date range
"! and user, newest first, each with its runtime error and the program that
"! was running. A dump chosen shows all the fields the list has of it.
"! Read-only: nothing is deleted or kept. Standard ABAP only.
"!
"! The data comes from z2ui5_cl_utk_util_context=&gt;dump_search, which reads
"! the first row of each dump - the list, not the long text of a dump.
"!
"! Start with ?app_start=z2ui5_cl_asc_app_dump. Embedded like
"! z2ui5_cl_asc_app_maint (mo_parent_view, mv_view_display).
CLASS zabap2ui5_cl_asc_app_dump DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zabap2ui5_if_app.

    TYPES:
      "! the select-options - dump_search takes them as ranges
      BEGIN OF ty_s_sel,
        user TYPE string,
      END OF ty_s_sel.

    TYPES:
      BEGIN OF ty_s_row,
        "! the position in the list - the browser names a row by it
        row_id        TYPE string,
        "! date and time of the dump
        occurred      TYPE string,
        host          TYPE string,
        user          TYPE string,
        client        TYPE string,
        modno         TYPE string,
        runtime_error TYPE string,
        program       TYPE string,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

    "! the embedding: set by the app, the embedder displays its view again
    "! and clears it
    DATA mv_view_display TYPE abap_bool. " abap2ui5lint-disable-line unbound-public-attribute -- the embedding contract: read by an embedder
    "! the embedding: the node this app renders into - set by the embedder
    "! before every main( ); unbound, the app displays a view of its own
    DATA mo_parent_view TYPE REF TO zabap2ui5_cl_ui5_view_builder. " abap2ui5lint-disable-line nonserializable-attribute -- set by the embedder each roundtrip

    DATA mo_filter    TYPE REF TO zabap2ui5_cl_utk_var_filter.
    "! the time span of the dumps, as the DatePicker writes it (yyyyMMdd)
    DATA mv_date_from TYPE string.
    DATA mv_date_to   TYPE string.
    DATA mt_row       TYPE ty_t_row.
    "! the fields of the dump chosen
    DATA mv_detail_title TYPE string.
    DATA mt_detail    TYPE zabap2ui5_cl_utk_util_context=>ty_t_name_value.

    CLASS-METHODS row_by_dump
      IMPORTING
        val           TYPE zabap2ui5_cl_utk_util_context=>ty_s_dump
        row_id        TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_s_row.

    "! the fields of a dump, label and value, for the detail
    CLASS-METHODS detail_by_row
      IMPORTING
        val           TYPE ty_s_row
      RETURNING
        VALUE(result) TYPE zabap2ui5_cl_utk_util_context=>ty_t_name_value.

  PROTECTED SECTION.
    CONSTANTS mc_max_rows TYPE i VALUE 500.

    DATA client TYPE REF TO zabap2ui5_if_client.
    DATA mv_check_authorized TYPE abap_bool.
    DATA mv_check_cloud TYPE abap_bool.

    METHODS on_init.
    METHODS on_event.
    METHODS on_search.
    METHODS on_detail.
    METHODS view_display.

  PRIVATE SECTION.
ENDCLASS.


CLASS zabap2ui5_cl_asc_app_dump IMPLEMENTATION.

  METHOD row_by_dump.

    result-row_id        = row_id.
    result-occurred      = zabap2ui5_cl_asc_sel=>date_time_text( date = val-date
                                                             time = val-time ).
    result-host          = val-host.
    result-user          = val-user.
    result-client        = val-client.
    result-modno         = val-modno.
    result-runtime_error = val-runtime_error.
    result-program       = val-program.

  ENDMETHOD.

  METHOD detail_by_row.

    DATA ls_line TYPE zabap2ui5_cl_utk_util_context=>ty_s_name_value.

    ls_line-n = `Runtime error`.
    ls_line-v = val-runtime_error.
    INSERT ls_line INTO TABLE result.
    ls_line-n = `Program`.
    ls_line-v = val-program.
    INSERT ls_line INTO TABLE result.
    ls_line-n = `Date and time`.
    ls_line-v = val-occurred.
    INSERT ls_line INTO TABLE result.
    ls_line-n = `User`.
    ls_line-v = val-user.
    INSERT ls_line INTO TABLE result.
    ls_line-n = `Client`.
    ls_line-v = val-client.
    INSERT ls_line INTO TABLE result.
    ls_line-n = `Application server`.
    ls_line-v = val-host.
    INSERT ls_line INTO TABLE result.
    ls_line-n = `Work process`.
    ls_line-v = val-modno.
    INSERT ls_line INTO TABLE result.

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
      mv_check_authorized = zabap2ui5_cl_asc_auth=>check( zabap2ui5_if_asc_auth=>cs_action-dump_display ).
    ENDIF.

    ls_variant-handle01 = `ZASC_DUMP`.
    " the Name column of the select-options: a label, the field under it
    CLEAR temp1.
    temp2-name = `USER`.
    temp2-label = `User`.
    INSERT temp2 INTO TABLE temp1.
    mo_filter = zabap2ui5_cl_utk_var_filter=>factory_by_data( val       = ls_sel
                                                          s_variant = ls_variant
                                                          t_label   = temp1 ).
    mo_filter->ms_result-tab_name = `Short Dumps`.

    " the default of ST22: the dumps of today
    mv_date_from = zabap2ui5_cl_utk_util_context=>sy_get( )-datum.
    mv_date_to   = mv_date_from.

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

      WHEN `DUMP_SEARCH`.
        on_search( ).
        view_display( ).

      WHEN `DUMP_DETAIL`.
        on_detail( ).
        view_display( ).

      WHEN `BACK`.
        client->nav_app_leave( ).

    ENDCASE.

  ENDMETHOD.

  METHOD on_search.

    DATA lt_dump TYPE zabap2ui5_cl_utk_util_context=>ty_t_dump.
    DATA ls_dump TYPE zabap2ui5_cl_utk_util_context=>ty_s_dump.
    DATA lv_key TYPE string.

    CLEAR: mt_row, mt_detail, mv_detail_title.

    " one row more than shown: only then are there more
    lt_dump = zabap2ui5_cl_utk_util_context=>dump_search(
                  t_user    = zabap2ui5_cl_asc_sel=>range( filter = mo_filter->ms_result-t_filter
                                                       name   = `USER` )
                  date_from = zabap2ui5_cl_asc_sel=>date( mv_date_from )
                  date_to   = zabap2ui5_cl_asc_sel=>date( mv_date_to )
                  max_rows  = mc_max_rows + 1 ).

    LOOP AT lt_dump INTO ls_dump TO mc_max_rows.
      lv_key = sy-tabix.
      CONDENSE lv_key.
      INSERT row_by_dump( val    = ls_dump
                          row_id = lv_key ) INTO TABLE mt_row.
    ENDLOOP.

    IF lines( lt_dump ) > mc_max_rows.
      client->message_toast_display( |Only the newest { mc_max_rows } dumps are shown| ).
    ELSEIF mt_row IS INITIAL.
      client->message_toast_display( `No short dumps match the selection` ).
    ENDIF.

  ENDMETHOD.

  METHOD on_detail.

    DATA ls_row TYPE ty_s_row.
    DATA lv_key TYPE string.

    CLEAR: mt_detail, mv_detail_title.
    lv_key = client->get_event_arg( ).
    READ TABLE mt_row INTO ls_row WITH KEY row_id = lv_key.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    mt_detail       = detail_by_row( ls_row ).
    mv_detail_title = |Short dump { ls_row-runtime_error } - { ls_row-occurred }|.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA page TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA content TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA list TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA lt_arg TYPE string_table.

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
              )->a( n = `title`          v = `Short Dumps`
              )->a( n = `navButtonPress` v = client->_event( `BACK` )
              )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).
    ENDIF.

    content = page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin` ).

    IF mv_check_cloud = abap_true.
      content->tag( `MessageStrip`
          )->a( n = `text`     v = `Short dumps cannot be read on ABAP Cloud.`
          )->a( n = `type`     v = `Warning`
          )->a( n = `showIcon` b = abap_true ).
    ELSEIF mv_check_authorized = abap_false.
      content->tag( `MessageStrip`
          )->a( n = `text`     v = `You are not authorized to display short dumps (transaction ST22).`
          )->a( n = `type`     v = `Error`
          )->a( n = `showIcon` b = abap_true ).
    ELSE.

      " a label and its pickers wrap together on a narrow page
      content->ele( `HBox`
          )->a( n = `alignItems` v = `Center`
          )->a( n = `wrap`       v = `Wrap`
          )->ele( `HBox`
              )->a( n = `alignItems` v = `Center`
              )->a( n = `wrap`       v = `Wrap`
              )->tag( `Label`
                  )->a( n = `text`  v = `From`
                  )->a( n = `class` v = `sapUiTinyMarginEnd`
              )->tag( `DatePicker`
                  )->a( n = `value`         v = client->_bind( mv_date_from )
                  )->a( n = `valueFormat`   v = `yyyyMMdd`
                  )->a( n = `displayFormat` v = `medium`
                  )->a( n = `width`         v = `12rem`
                  )->a( n = `class`         v = `sapUiSmallMarginEnd`
          )->end(
          )->ele( `HBox`
              )->a( n = `alignItems` v = `Center`
              )->a( n = `wrap`       v = `Wrap`
              )->tag( `Label`
                  )->a( n = `text`  v = `To`
                  )->a( n = `class` v = `sapUiTinyMarginEnd`
              )->tag( `DatePicker`
                  )->a( n = `value`         v = client->_bind( mv_date_to )
                  )->a( n = `valueFormat`   v = `yyyyMMdd`
                  )->a( n = `displayFormat` v = `medium`
                  )->a( n = `width`         v = `12rem`
                  )->a( n = `class`         v = `sapUiSmallMarginEnd`
          )->end(
          )->tag( `Button`
              )->a( n = `text`  v = `Search`
              )->a( n = `icon`  v = `sap-icon://search`
              )->a( n = `type`  v = `Emphasized`
              )->a( n = `press` v = client->_event( `DUMP_SEARCH` ) ).

      mo_filter->set_output( client = client
                             view   = content ).

      INSERT `${ROW_ID}` INTO TABLE lt_arg.

      " the hint in a text of its own, which wraps - in the header of the
      " list it was cut on a phone
      content->tag( `Text`
          )->a( n = `text`  v = `The short dumps of all clients. Choose one for its fields.`
          )->a( n = `class` v = `sapUiSmallMarginTop` ).

      list = content->ele( `Table`
          )->a( n = `headerText` v = `Short Dumps Found`
          )->a( n = `noDataText` v = `No short dumps - choose a selection and press Search`
          )->a( n = `growing`    b = abap_true
          )->a( n = `items`      v = client->_bind( mt_row ) ).

      list->ele( `columns`
          )->ele( `Column`
              )->a( n = `width`          v = `11rem`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Date and Time`
          )->end(
          )->ele( `Column`
              )->tag( `Text`
                  )->a( n = `text` v = `Runtime Error`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `20rem`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Program`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `8rem`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `User`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `4.5rem`
              )->a( n = `minScreenWidth` v = `Desktop`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Client`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `12rem`
              )->a( n = `minScreenWidth` v = `Desktop`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Application Server` ).

      list->ele( `items`
          )->ele( `ColumnListItem`
              )->a( n = `type`  v = `Active`
              )->a( n = `press` v = client->_event( val   = `DUMP_DETAIL`
                                                    t_arg = lt_arg )
              )->ele( `cells`
                  )->tag( `Text`
                      )->a( n = `text` v = `{OCCURRED}`
                  )->tag( `ObjectStatus`
                      )->a( n = `text`  v = `{RUNTIME_ERROR}`
                      )->a( n = `state` v = `Error`
                  )->tag( `Text`
                      )->a( n = `text` v = `{PROGRAM}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{USER}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{CLIENT}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{HOST}` ).

      IF mt_detail IS NOT INITIAL.
        content->ele( `Panel`
            )->a( n = `headerText` v = client->_bind( mv_detail_title )
            )->a( n = `class`      v = `sapUiSmallMarginTop`
            )->ele( `List`
                )->a( n = `items` v = client->_bind( mt_detail )
                )->tag( `DisplayListItem`
                    )->a( n = `label` v = `{N}`
                    )->a( n = `value` v = `{V}` ).
      ENDIF.

    ENDIF.

    IF mo_parent_view IS BOUND.
      mv_view_display = abap_true.
    ELSE.
      client->view_display( view->stringify( ) ).
    ENDIF.

  ENDMETHOD.

ENDCLASS.
