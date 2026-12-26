"! The selection of a table: its name, select-options for every field with
"! selection variants and, to display, a layout. Two modes:
"!   display  - Go shows the rows (z2ui5_cl_asc_app_display); the start by URL
"!              (?app_start=z2ui5_cl_asc_app_select)
"!   maintain - the selection of the maintenance: z2ui5_cl_asc_app_maint calls it
"!              with factory( ), and Go hands table and filter back to it
"!              (result( ))
CLASS zabap2ui5_cl_asc_app_select DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES zabap2ui5_if_app.

    CONSTANTS:
      BEGIN OF cs_mode,
        display  TYPE string VALUE `DISPLAY`,
        maintain TYPE string VALUE `MAINTAIN`,
      END OF cs_mode.

    TYPES:
      BEGIN OF ty_s_result,
        check_confirmed TYPE abap_bool,
        table           TYPE string,
        t_filter        TYPE zabap2ui5_cl_utk_util_context=>ty_t_filter_multi,
      END OF ty_s_result.

    DATA mv_tabname     TYPE string.
    DATA mr_table       TYPE REF TO data.
    DATA mo_multiselect TYPE REF TO zabap2ui5_cl_utk_var_filter.
    DATA ms_layout      TYPE zabap2ui5_utk1.

    "! The selection in a mode of cs_mode, for a table and its filter when
    "! there is one already.
    CLASS-METHODS factory
      IMPORTING
        i_mode        TYPE clike DEFAULT cs_mode-display
        i_table       TYPE clike OPTIONAL
        i_filter      TYPE zabap2ui5_cl_utk_util_context=>ty_t_filter_multi OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO zabap2ui5_cl_asc_app_select.

    "! The WHERE clause of a filter for a table - with the conditions on its
    "! fields only: the select-options are bound to the view, so their names
    "! come from the browser, and a name that is no field of the table made
    "! the dynamic SELECT dump. Raises z2ui5_cx_utk_util_error when the
    "! fields of the table cannot be read - never an empty clause instead.
    CLASS-METHODS get_where
      IMPORTING
        tabname       TYPE clike
        filter        TYPE zabap2ui5_cl_utk_util_context=>ty_t_filter_multi
      RETURNING
        VALUE(result) TYPE string.

    "! maintain mode: Go pressed (check_confirmed), the table and its filter
    METHODS result
      RETURNING
        VALUE(result) TYPE ty_s_result.

    "! The client field of a table by its fields - empty for a table
    "! without one. By the fields alone: a cross-client table whose first
    "! key field is a client (T000) counts as well, whether a table is
    "! client-dependent is DD02L-CLIDEP, which no util method reads yet
    CLASS-METHODS get_client_field
      IMPORTING
        dfies         TYPE zabap2ui5_cl_utk_util_context=>ty_t_dfies
      RETURNING
        VALUE(result) TYPE string.

    METHODS on_navigated.

  PROTECTED SECTION.
    DATA client TYPE REF TO zabap2ui5_if_client.
    DATA mv_mode TYPE string.
    DATA ms_result TYPE ty_s_result.
    " the filter factory( ) brought along - put into the select-options when
    " they are built for that table
    DATA mt_filter_init TYPE zabap2ui5_cl_utk_util_context=>ty_t_filter_multi.
    " the table the select-options were built for - mv_tabname is the input
    " field and may have been changed since
    DATA mv_tabname_loaded TYPE string.
    " set while z2ui5_cl_asc_app_display runs: on_navigated tells by it, not by a
    " cast, that the result list returned (no type reference - the two
    " classes would be cyclic)
    DATA mv_check_list_open TYPE abap_bool.

    METHODS on_event.
    METHODS view_display.
    METHODS on_init.

    "! Takes the client out of the select-options: the rows are those of
    "! the logon client, whatever is selected there. Before every display
    "! and before Go - a variant saved with the client brings it back.
    METHODS drop_client_filter.

  PRIVATE SECTION.
ENDCLASS.


CLASS zabap2ui5_cl_asc_app_select IMPLEMENTATION.

  METHOD factory.

    CREATE OBJECT result.
    result->mv_mode = to_upper( i_mode ).
    result->mv_tabname = to_upper( i_table ).
    result->mt_filter_init = i_filter.

  ENDMETHOD.

  METHOD get_where.

    DATA lt_filter TYPE zabap2ui5_cl_utk_util_context=>ty_t_filter_multi.
        DATA lt_comp TYPE abap_component_tab.
    DATA ls_filter LIKE LINE OF filter.
      DATA temp1 TYPE string.
      DATA temp2 LIKE sy-subrc.

    TRY.

        lt_comp = zabap2ui5_cl_utk_util_context=>rtti_get_t_attri_by_table_name( tabname ).
      CATCH cx_root.
        " fail closed: an empty WHERE clause would select the whole table
        RAISE EXCEPTION TYPE zabap2ui5_cx_utk_util_error
          EXPORTING
            val = |The fields of { tabname } cannot be read - the selection cannot be applied|.
    ENDTRY.


    LOOP AT filter INTO ls_filter WHERE t_range IS NOT INITIAL.

      temp1 = to_upper( ls_filter-name ).

      READ TABLE lt_comp WITH KEY name = temp1 TRANSPORTING NO FIELDS.
      temp2 = sy-subrc.
      IF temp2 = 0.
        INSERT ls_filter INTO TABLE lt_filter.
      ENDIF.
    ENDLOOP.

    result = zabap2ui5_cl_utk_util_context=>filter_get_sql_where( lt_filter ).

  ENDMETHOD.

  METHOD result.
    result = ms_result.
  ENDMETHOD.

  METHOD on_event.
        DATA temp2 TYPE REF TO zabap2ui5_cl_asc_app_display.

    CASE client->get_event( ).

      WHEN `POPUP_LAYOUT`.
        client->nav_app_call( zabap2ui5_cl_utk_layo_manager=>choose_layout(
            handle01 = `ZSE16`
            handle02 = mv_tabname ) ).

      WHEN `UPDATE_TABLE`.
        on_init( ).

      WHEN `GO`.
        IF mo_multiselect IS NOT BOUND.
          client->message_toast_display( `Load a table first` ).
          RETURN.
        ENDIF.
        " another name typed in without Load: the select-options and the
        " layout belong to the old table, and a name that does not exist
        " ended in a short dump on the result screen - load it first
        IF mv_tabname <> mv_tabname_loaded.
          on_init( ).
          RETURN.
        ENDIF.
        drop_client_filter( ).
        IF mv_mode = cs_mode-maintain.
          CLEAR ms_result.
          ms_result-check_confirmed = abap_true.
          ms_result-table = mv_tabname_loaded.
          ms_result-t_filter = mo_multiselect->ms_result-t_filter.
          client->nav_app_leave( ).
          RETURN.
        ENDIF.
        " the hook decides who may see the rows (z2ui5_if_asc_auth)
        IF zabap2ui5_cl_asc_auth=>check( action = zabap2ui5_if_asc_auth=>cs_action-table_display
                                     object = mv_tabname_loaded ) = abap_false.
          client->message_box_display( text = |You are not authorized to display table { mv_tabname_loaded }.|
                                       type = `error` ).
          RETURN.
        ENDIF.
        mv_check_list_open = abap_true.

        CREATE OBJECT temp2 TYPE zabap2ui5_cl_asc_app_display.
        client->nav_app_call( temp2 ).

      WHEN `BACK`.
        client->nav_app_leave( ).

    ENDCASE.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA temp3 TYPE string.
    DATA page TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA vbox TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA temp4 TYPE string.
    view = zabap2ui5_cl_ui5_view_builder=>factory(
                     )->ele( n = `View` ns = `mvc`
                     )->a( n = `xmlns` v = `sap.m`
                     )->a( n = `xmlns:mvc` v = `sap.ui.core.mvc`
                     )->a( n = `displayBlock` v = `true`
                     )->a( n = `height` v = `100%` ).

    IF mv_mode = cs_mode-maintain.
      temp3 = `Maintain Table - Selection`.
    ELSE.
      temp3 = `Display Table - Selection`.
    ENDIF.

    page = view->ele( `Shell`
                     )->ele( `Page`
                     )->a( n = `title` t = temp3
                     )->a( n = `navButtonPress` v = client->_event( `BACK` )
                     )->a( n = `showNavButton` b = client->check_app_prev_stack( )
                     )->a( n = `floatingFooter` b = abap_true ).

    vbox = page->ele( `VBox` ).

    " a table name has up to thirty characters - room for it, and both
    " inputs off the edge of the page
    vbox->ele( `HBox`
        )->a( n = `class` v = `sapUiSmallMarginBegin sapUiTinyMarginTop`
        )->a( n = `alignItems` v = `Center`
        )->a( n = `wrap` v = `Wrap`
        )->tag( `Label`
        )->a( n = `text` v = `Table`
        )->a( n = `width` v = `4rem`
        )->tag( `Input`
        )->a( n = `value` v = client->_bind( mv_tabname )
        )->a( n = `width` v = `20rem`
        )->a( n = `class` v = `sapUiTinyMarginEnd`
        )->a( n = `submit` v = client->_event( `UPDATE_TABLE` )
        )->tag( `Button`
        )->a( n = `press` v = client->_event( `UPDATE_TABLE` )
        )->a( n = `text` v = `Load` ).
    " the maintenance keeps layouts of its own - chosen in its table
    IF mv_mode <> cs_mode-maintain.
      vbox->ele( `HBox`
          )->a( n = `class` v = `sapUiSmallMarginBegin`
          )->a( n = `alignItems` v = `Center`
          )->a( n = `wrap` v = `Wrap`
          )->tag( `Label`
          )->a( n = `text` v = `Layout`
          )->a( n = `width` v = `4rem`
          )->tag( `Input`
          )->a( n = `value` v = client->_bind( ms_layout-layout )
          )->a( n = `width` v = `20rem`
          )->a( n = `class` v = `sapUiTinyMarginEnd`
          )->a( n = `enabled` b = abap_false
          )->tag( `Button`
          )->a( n = `press` v = client->_event( `POPUP_LAYOUT` )
          )->a( n = `text` v = `Choose Layout` ).
    ENDIF.
    IF mo_multiselect IS BOUND.
      drop_client_filter( ).
      mo_multiselect->set_output( client = client view = vbox ).
    ENDIF.

    IF mv_mode = cs_mode-maintain.
      temp4 = `Maintain`.
    ELSE.
      temp4 = `Go`.
    ENDIF.
    page->ele( `footer`
        )->ele( `OverflowToolbar`
        )->tag( `ToolbarSpacer`
        )->tag( `Button`
        )->a( n = `text` t = temp4
        )->a( n = `type` v = `Emphasized`
        )->a( n = `press` v = client->_event( `GO` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

  METHOD drop_client_filter.

    DATA lv_client TYPE string.

    IF mo_multiselect IS NOT BOUND.
      RETURN.
    ENDIF.
    TRY.
        lv_client = get_client_field( zabap2ui5_cl_utk_util_context=>rtti_get_t_dfies_by_table_name( mv_tabname_loaded ) ).
      CATCH cx_root.
        RETURN.
    ENDTRY.
    IF lv_client IS NOT INITIAL.
      DELETE mo_multiselect->ms_result-t_filter WHERE name = lv_client.
      DELETE mo_multiselect->mt_component WHERE name = lv_client.
    ENDIF.

  ENDMETHOD.

  METHOD get_client_field.

    DATA ls_dfies TYPE zabap2ui5_cl_utk_util_context=>ty_s_dfies.

    " the first key field, of the dictionary type CLNT or named MANDT - the
    " column the lists hide by that name as well; where the dictionary
    " names no type (ABAP Cloud) also a first key field CLIENT of three
    " characters
    READ TABLE dfies INTO ls_dfies WITH KEY keyflag = abap_true.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    IF ls_dfies-datatype = `CLNT`
        OR ls_dfies-fieldname = `MANDT`
        OR ( ls_dfies-datatype IS INITIAL AND ls_dfies-leng = 3 AND ls_dfies-fieldname = `CLIENT` ).
      result = ls_dfies-fieldname.
    ENDIF.

  ENDMETHOD.

  METHOD zabap2ui5_if_app~main.
        DATA x TYPE REF TO cx_root.
    TRY.
        me->client = client.

        IF client->check_on_init( ) IS NOT INITIAL.
          IF mv_mode IS INITIAL.
            mv_mode = cs_mode-display.
          ENDIF.
          on_init( ).
        ELSEIF mo_multiselect IS BOUND AND mo_multiselect->main( client ) IS NOT INITIAL.
          " the multi-select popup handled the roundtrip itself
          RETURN.
        ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
          on_navigated( ).
        ELSE.
          on_event( ).
        ENDIF.


      CATCH cx_root INTO x.
        client->message_box_display( x ).
    ENDTRY.
  ENDMETHOD.

  METHOD on_init.
        DATA temp5 TYPE zabap2ui5_cl_utk_var_db=>ty_s_db.
        DATA ls_filter LIKE LINE OF mt_filter_init.
          FIELD-SYMBOLS <filter> LIKE LINE OF mo_multiselect->ms_result-t_filter.

    " the name as typed - a blank copied along before or after it is no
    " part of the name
    mv_tabname = to_upper( condense( mv_tabname ) ).

    " a layout belongs to the table it was chosen for (handle02) - loading
    " another table must not carry it over, or GO applies it to the wrong table
    IF to_upper( ms_layout-handle02 ) <> mv_tabname.
      CLEAR ms_layout.
    ENDIF.

    " no table yet, or one that does not exist: show the screen without
    " select-options, so the user can enter a name - GO asks for one first
    CLEAR: mr_table, mo_multiselect.
    mv_tabname_loaded = mv_tabname.
    IF mv_tabname IS NOT INITIAL.
      mr_table = zabap2ui5_cl_utk_util_context=>rtti_create_tab_by_name( mv_tabname ).
      IF mr_table IS BOUND.
        " the selection variants are shared by display and maintenance

        CLEAR temp5.
        temp5-handle01 = `ZSE16`.
        temp5-handle02 = mv_tabname.
        mo_multiselect = zabap2ui5_cl_utk_var_filter=>factory_by_name(
                             val       = mv_tabname
                             s_variant = temp5 ).
        " the filter the caller brought along - once, for its table

        LOOP AT mt_filter_init INTO ls_filter WHERE t_range IS NOT INITIAL.

          UNASSIGN <filter>.
          READ TABLE mo_multiselect->ms_result-t_filter WITH KEY name = ls_filter-name ASSIGNING <filter>.
          IF <filter> IS ASSIGNED.
            <filter>-t_range = ls_filter-t_range.
            <filter>-t_token = zabap2ui5_cl_utk_util_context=>filter_get_token_t_by_range_t( ls_filter-t_range ).
          ENDIF.
        ENDLOOP.
        CLEAR mt_filter_init.
      ELSE.
        client->message_toast_display( |Table { mv_tabname } not found| ).
      ENDIF.
    ENDIF.

    view_display( ).

  ENDMETHOD.

  METHOD on_navigated.

    " which app handed control back decides what to do - the layout popup is
    " asked with a cast (IS INSTANCE OF has no 7.02 downport). The TRY holds
    " only the cast, so an error in the branch that does run still reaches the
    " message box in main.
    DATA lo_layo_pop TYPE REF TO zabap2ui5_cl_utk_layo_pop_sel.
      DATA lo_layout TYPE zabap2ui5_cl_utk_layo_pop_sel=>ty_s_result.
        FIELD-SYMBOLS <layout> TYPE zabap2ui5_utk1.
    TRY.
        lo_layo_pop ?= client->get_app_prev( ).
      CATCH cx_sy_move_cast_error.
        CLEAR lo_layo_pop.
    ENDTRY.

    IF lo_layo_pop IS BOUND.

      lo_layout = lo_layo_pop->result( ).

      IF lo_layout-check_confirmed = abap_true.

        ASSIGN lo_layout-row->* TO <layout>.
        ms_layout = <layout>.
        view_display( ).
      ENDIF.

    ELSEIF mv_check_list_open = abap_true.
      mv_check_list_open = abap_false.
      view_display( ).
    ENDIF.
  ENDMETHOD.

ENDCLASS.
