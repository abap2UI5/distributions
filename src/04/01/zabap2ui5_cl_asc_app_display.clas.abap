CLASS zabap2ui5_cl_asc_app_display DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES zabap2ui5_if_app.

    DATA mo_layout TYPE REF TO zabap2ui5_cl_utk_layo_manager.
    DATA mo_prev   TYPE REF TO zabap2ui5_cl_asc_app_select.
    DATA mr_table  TYPE REF TO data.

  PROTECTED SECTION.
    " the rows shown - and, larger, the rows an export writes
    CONSTANTS mc_max_rows TYPE i VALUE 100.
    CONSTANTS mc_max_rows_export TYPE i VALUE 10000.

    DATA client TYPE REF TO zabap2ui5_if_client.

    METHODS set_data.

    "! the rows of the selection, at most max_rows - abap_true when there
    "! are more
    METHODS read
      IMPORTING
        max_rows      TYPE i
        !data         TYPE REF TO data
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! the rows of the selection as a file of the format the menu item
    "! names - the columns of the layout
    METHODS on_event_export.

    METHODS on_event.
    METHODS view_display.
    METHODS on_navigated.
    METHODS on_init.

  PRIVATE SECTION.
ENDCLASS.


CLASS zabap2ui5_cl_asc_app_display IMPLEMENTATION.

  METHOD set_data.
        DATA lx_error TYPE REF TO cx_root.

    TRY.
        IF read( max_rows = mc_max_rows
                 data     = mr_table ) = abap_true.
          client->message_toast_display( |Only the first { mc_max_rows } rows are shown| ).
        ENDIF.

      CATCH cx_root INTO lx_error.
        client->message_toast_display( |Could not read the table: { lx_error->get_text( ) }| ).
    ENDTRY.

  ENDMETHOD.

  METHOD read.

    FIELD-SYMBOLS <tab> TYPE STANDARD TABLE.

    DATA lv_where TYPE string.
    DATA lv_read TYPE i.
    lv_where = zabap2ui5_cl_asc_app_select=>get_where( tabname = mo_prev->mv_tabname
                                                      filter  = mo_prev->mo_multiselect->ms_result-t_filter ).
    ASSIGN data->* TO <tab>.
    CLEAR <tab>.

    " one row more than is kept: only then are there more rows than that

    lv_read = max_rows + 1.
    TRY.
        SELECT * FROM (mo_prev->mv_tabname)
          WHERE (lv_where)
          ORDER BY PRIMARY KEY
          INTO CORRESPONDING FIELDS OF TABLE @<tab> UP TO @lv_read ROWS ##SUBRC_OK.

      CATCH cx_sy_dynamic_osql_error.
        " a view without key fields has no primary key to sort by - the
        " rows are read unsorted then
        SELECT * FROM (mo_prev->mv_tabname)
          WHERE (lv_where)
          INTO CORRESPONDING FIELDS OF TABLE @<tab> UP TO @lv_read ROWS ##SUBRC_OK. "#EC CI_NOORDER
    ENDTRY.

    IF lines( <tab> ) > max_rows.
      DELETE <tab> FROM lv_read.
      result = abap_true.
    ENDIF.

  ENDMETHOD.

  METHOD on_event_export.

    FIELD-SYMBOLS <tab> TYPE STANDARD TABLE.
        DATA lr_rows TYPE REF TO data.
        DATA lv_more TYPE abap_bool.
        DATA lx_error TYPE REF TO cx_root.

    TRY.

        lr_rows = zabap2ui5_cl_utk_util_context=>rtti_create_tab_by_name( mo_prev->mv_tabname ).

        lv_more = read( max_rows = mc_max_rows_export
                              data     = lr_rows ).
        ASSIGN lr_rows->* TO <tab>.
        zabap2ui5_cl_asc_file=>download( client = client
                                    file   = zabap2ui5_cl_asc_file=>get_file(
                                                 val    = <tab>
                                                 format = client->get_event_arg( )
                                                 name   = mo_prev->mv_tabname
                                                 fields = zabap2ui5_cl_asc_file=>get_fields_by_layout( mo_layout ) ) ).
        IF lv_more = abap_true.
          client->message_toast_display( |Only the first { mc_max_rows_export } rows are exported| ).
        ENDIF.

      CATCH cx_root INTO lx_error.
        client->message_box_display( text = lx_error->get_text( )
                                     type = `error` ).
    ENDTRY.

  ENDMETHOD.

  METHOD on_event.

    CASE client->get( )-event.
      WHEN `REFRESH`.
        set_data( ).
      WHEN `EXPORT`.
        on_event_export( ).
      WHEN `BACK`.
        client->nav_app_leave( ).
      WHEN OTHERS.
        zabap2ui5_cl_utk_layo_pop=>on_event_layout( client = client
                                            layout = mo_layout ).
    ENDCASE.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA page TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA toolbar TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA menu TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA temp3 TYPE string_table.
    DATA temp1 LIKE temp3.
    DATA lv_format LIKE LINE OF temp1.
      DATA temp2 TYPE string_table.
    view = zabap2ui5_cl_ui5_view_builder=>factory(
                     )->ele( n = `View` ns = `mvc`
                     )->a( n = `xmlns` v = `sap.m`
                     )->a( n = `xmlns:mvc` v = `sap.ui.core.mvc`
                     " abap2ui5lint-disable unused-namespace-declaration -- z2ui5_cl_utk_layo_builder writes controls with these prefixes into this view
                     )->a( n = `xmlns:core` v = `sap.ui.core`
                     )->a( n = `xmlns:form` v = `sap.ui.layout.form`
                     )->a( n = `xmlns:mchart` v = `sap.suite.ui.microchart`
                     )->a( n = `xmlns:si` v = `sap.suite.ui.commons.statusindicator`
                     " abap2ui5lint-enable unused-namespace-declaration
                     )->a( n = `displayBlock` v = `true`
                     )->a( n = `height` v = `100%` ).


    page = view->ele( `Shell`
                     )->ele( `Page`
                     )->a( n = `id` v = `page_main`
                     )->a( n = `title` t = |Display Table - { mo_prev->mv_tabname }|
                     )->a( n = `navButtonPress` v = client->_event( `BACK` )
                     )->a( n = `floatingFooter` b = abap_true
                     )->a( n = `showNavButton` b = client->check_app_prev_stack( ) ).

    zabap2ui5_cl_utk_layo_builder=>xml_build_table( i_data   = mr_table
                                                i_xml    = page
                                                i_client = client
                                                i_layout = mo_layout ).


    toolbar = page->ele( `footer`
                        )->ele( `OverflowToolbar` ).
    toolbar->tag( `Button`
        )->a( n = `text` v = `Back`
        )->a( n = `press` v = client->_event( `BACK` ) ).
    toolbar->tag( `ToolbarSpacer` ).
    toolbar->tag( `Button`
        )->a( n = `text` v = `Refresh`
        )->a( n = `press` v = client->_event( `REFRESH` ) ).

    " the rows of the selection as a file - the columns of the layout

    menu = toolbar->ele( `MenuButton`
                        )->a( n = `text` v = `Export`
                        )->a( n = `icon` v = `sap-icon://download`
                        )->ele( `menu`
                        )->ele( `Menu` ).

    CLEAR temp3.
    INSERT zabap2ui5_cl_asc_file=>cs_format-xlsx INTO TABLE temp3.
    INSERT zabap2ui5_cl_asc_file=>cs_format-csv INTO TABLE temp3.
    INSERT zabap2ui5_cl_asc_file=>cs_format-json INTO TABLE temp3.

    temp1 = temp3.

    LOOP AT temp1 INTO lv_format.

      CLEAR temp2.
      INSERT lv_format INTO TABLE temp2.
      menu->tag( `MenuItem`
          )->a( n = `text` t = lv_format
          )->a( n = `press` v = client->_event( val   = `EXPORT`
                                                t_arg = temp2 ) ).
    ENDLOOP.

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

  METHOD zabap2ui5_if_app~main.
        DATA x TYPE REF TO cx_root.
    TRY.

        me->client = client.

        IF client->check_on_init( ) IS NOT INITIAL.
          on_init( ).
        ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
          on_navigated( ).
        ELSEIF client->get( )-event IS NOT INITIAL.
          on_event( ).
        ENDIF.


      CATCH cx_root INTO x.
        client->message_box_display( x ).
    ENDTRY.
  ENDMETHOD.

  METHOD on_navigated.

    " only the layout popup hands back something to apply - asked with a cast
    " (IS INSTANCE OF has no 7.02 downport); the TRY holds only the cast
    DATA app TYPE REF TO zabap2ui5_cl_utk_layo_pop.
    TRY.
        app ?= client->get_app( client->get( )-s_draft-id_prev_app ).
      CATCH cx_sy_move_cast_error.
        RETURN.
    ENDTRY.
    mo_layout = app->mo_layout.

    IF app->mv_rerender = abap_true.
      " subcolumns need rerendering to work
      view_display( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_init.

    DATA temp4 TYPE REF TO zabap2ui5_cl_asc_app_select.
    temp4 ?= client->get_app_prev( ).
    mo_prev = temp4.
    mr_table = zabap2ui5_cl_utk_util_context=>rtti_create_tab_by_name( mo_prev->mv_tabname ).
    set_data( ).

    IF mo_layout IS NOT BOUND.

      mo_layout = zabap2ui5_cl_utk_layo_manager=>factory( control  = zabap2ui5_cl_utk_layo_manager=>m_table
                                                  data     = mr_table
                                                  handle01 = `ZSE16`
                                                  handle02 = mo_prev->mv_tabname ).

      IF mo_prev->ms_layout-guid IS NOT INITIAL.
        mo_layout = zabap2ui5_cl_utk_layo_manager=>factory_by_guid( layout_guid = mo_prev->ms_layout-guid
                                                            t_comps     = mo_layout->ms_layout-t_layout ).
      ENDIF.

    ENDIF.

    view_display( ).

  ENDMETHOD.

ENDCLASS.
