"! Mass transport - all entries of many tables on one transport request, in
"! one step: the tables by name or pattern (`/ABC/TAB*`, `-ZTAB_LOG` to
"! leave one out), a test run that lists every table with its number of
"! entries and what stands in its way, the request chosen in the popup of
"! ui-toolkit, and per table R3TR TABU with the generic key `*` (the client and `*`
"! for a client-dependent table) recorded on it - see z2ui5_cl_asc_mass_tr.
"! The successor of a SAP GUI report for the mass transport, which wrote
"! into a hard-coded request.
"!
"! Fenced in like the table transfer: the authorization hook is asked for
"! every table (z2ui5_if_asc_auth table_transport) at the test run and
"! again before anything is recorded; the client settings of SCC4 and the
"! delivery class apply as in the maintenance; nothing is recorded without
"! a test run of the selection on the screen, and the tables recorded are
"! those of the test run kept on the server - all of them in one LUW, or
"! none. Standard ABAP only: ABAP Cloud records no table entries on a
"! transport request, and the app says so.
"!
"! Start with ?app_start=z2ui5_cl_asc_app_mass_tr. Embedded like
"! z2ui5_cl_asc_app_maint (mo_parent_view, mv_view_display).
CLASS zabap2ui5_cl_asc_app_mass_tr DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zabap2ui5_if_app.

    TYPES:
      "! a table of the list - bound, so it comes back from the browser:
      "! nothing of it is read
      BEGIN OF ty_s_row,
        tabname TYPE string,
        entries TYPE string,
        info    TYPE string,
        status  TYPE string,
        state   TYPE string,
        message TYPE string,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

    TYPES:
      "! what the test run found for a table - kept on the server
      BEGIN OF ty_s_plan,
        tabname          TYPE string,
        client_dependent TYPE abap_bool,
        entries          TYPE i,
        check_error      TYPE abap_bool,
        check_warning    TYPE abap_bool,
        message          TYPE string,
      END OF ty_s_plan.
    TYPES ty_t_plan TYPE STANDARD TABLE OF ty_s_plan WITH DEFAULT KEY.

    "! the embedding: set by the app, the embedder displays its view again
    "! and clears it
    DATA mv_view_display TYPE abap_bool. " abap2ui5lint-disable-line unbound-public-attribute -- the embedding contract: read by an embedder
    "! the embedding: the node this app renders into - set by the embedder
    "! before every main( ); unbound, the app displays a view of its own
    DATA mo_parent_view TYPE REF TO zabap2ui5_cl_ui5_view_builder. " abap2ui5lint-disable-line nonserializable-attribute -- set by the embedder each roundtrip

    "! the tables, as typed
    DATA mv_selection TYPE string.
    DATA mt_row TYPE ty_t_row.

    "! the totals of a test run, as the list and the confirmation name them
    CLASS-METHODS get_totals_text
      IMPORTING
        plans         TYPE ty_t_plan
      RETURNING
        VALUE(result) TYPE string.

    "! the row of the list for a table of the test run
    CLASS-METHODS get_row
      IMPORTING
        plan          TYPE ty_s_plan
      RETURNING
        VALUE(result) TYPE ty_s_row.

  PROTECTED SECTION.
    CONSTANTS:
      BEGIN OF cs_pending,
        transport TYPE string VALUE `TRANSPORT`,
        "! the request was asked for on the way to Record
        record_tr TYPE string VALUE `RECORD_TR`,
        confirm   TYPE string VALUE `CONFIRM`,
      END OF cs_pending.

    DATA client TYPE REF TO zabap2ui5_if_client.
    DATA check_initialized TYPE abap_bool.
    DATA mv_check_authorized TYPE abap_bool.
    DATA mv_check_cloud TYPE abap_bool.
    "! the plans of the last test run - what is recorded
    DATA mt_plan TYPE ty_t_plan.
    "! the selection of the last test run, as typed
    DATA mv_selection_tested TYPE string.
    "! a message about the selection as a whole (more tables than the
    "! limit, an entry that is no name) - empty when there is none
    DATA mv_block_text TYPE string.
    DATA ms_transport TYPE zabap2ui5_cl_utk_util_context=>ty_s_transport.
    "! the popup the app waits for - cs_pending
    DATA mv_pending TYPE string.

    METHODS on_init.
    METHODS on_event.
    METHODS on_navigated.
    METHODS view_display.

    "! the test run: the tables of the selection, each with its entries and
    "! what stands in its way
    METHODS run_test.
    "! the check of one table - the hook, the dictionary and the client
    METHODS check_table
      IMPORTING
        tabname       TYPE string
        client        TYPE zabap2ui5_cl_asc_transfer=>ty_s_client
      RETURNING
        VALUE(result) TYPE ty_s_plan.
    "! abap_true when the last test run is the one of the selection on the
    "! screen and found no table that cannot be recorded
    METHODS check_tested
      RETURNING
        VALUE(result) TYPE abap_bool.
    METHODS ask_record.
    METHODS run_record.

  PRIVATE SECTION.
ENDCLASS.


CLASS zabap2ui5_cl_asc_app_mass_tr IMPLEMENTATION.

  METHOD zabap2ui5_if_app~main.

    DATA lx_error TYPE REF TO cx_root.

    me->client = client.

    TRY.
        " a flag, not check_on_init( ): embedded, the first roundtrip of
        " this instance is not the first of the session
        IF check_initialized = abap_false.
          check_initialized = abap_true.
          on_init( ).
          RETURN.
        ENDIF.

        IF client->check_on_navigated( ) = abap_true.
          on_navigated( ).
          RETURN.
        ENDIF.

        on_event( ).

      CATCH cx_root INTO lx_error.
        client->message_box_display( text = lx_error->get_text( )
                                     type = `error` ).
    ENDTRY.

  ENDMETHOD.

  METHOD on_init.

    mv_check_cloud = zabap2ui5_cl_utk_util_context=>check_abap_cloud( ).
    mv_check_authorized = zabap2ui5_cl_asc_auth=>check( zabap2ui5_if_asc_auth=>cs_action-table_transport ).
    view_display( ).

  ENDMETHOD.

  METHOD on_event.

    IF mv_check_authorized = abap_false OR mv_check_cloud = abap_true.
      IF client->get_event( ) = `BACK`.
        client->nav_app_leave( ).
      ENDIF.
      RETURN.
    ENDIF.

    CASE client->get_event( ).

      WHEN `TEST`.
        run_test( ).
        view_display( ).

      WHEN `TRANSPORT`.
        mv_pending = cs_pending-transport.
        client->nav_app_call( zabap2ui5_cl_utk_pop_show_tr=>factory( ) ).

      WHEN `RECORD`.
        ask_record( ).

      WHEN `BACK`.
        client->nav_app_leave( ).

    ENDCASE.

  ENDMETHOD.

  METHOD on_navigated.

    DATA lo_transport TYPE REF TO zabap2ui5_cl_utk_pop_show_tr.
    DATA lo_confirm TYPE REF TO zabap2ui5_cl_utk_pop_confirm.
    DATA lv_pending TYPE string.

    lv_pending = mv_pending.
    CLEAR mv_pending.

    TRY.
        CASE lv_pending.

          WHEN cs_pending-transport OR cs_pending-record_tr.
            lo_transport ?= client->get_app_prev( ).
            IF lo_transport->check_confirmed( ) = abap_true.
              IF lo_transport->ms_transport-locl = abap_true.
                " No Transport records nothing - the tool is for nothing else
                CLEAR ms_transport.
                client->message_box_display( text = `No Transport records nothing - choose a transport request.`
                                             type = `warning` ).
              ELSE.
                ms_transport = lo_transport->ms_transport.
                IF lv_pending = cs_pending-record_tr.
                  view_display( ).
                  ask_record( ).
                  RETURN.
                ENDIF.
              ENDIF.
            ENDIF.

          WHEN cs_pending-confirm.
            lo_confirm ?= client->get_app_prev( ).
            IF lo_confirm->check_confirmed( ) = abap_true.
              run_record( ).
            ENDIF.

        ENDCASE.

      CATCH cx_sy_move_cast_error ##NO_HANDLER.
        " another app came back than the popup waited for
    ENDTRY.

    view_display( ).

  ENDMETHOD.

  METHOD check_table.

    DATA ls_info TYPE zabap2ui5_cl_asc_transfer=>ty_s_info.
    DATA ls_check TYPE zabap2ui5_cl_asc_mass_tr=>ty_s_check.
    DATA lx_error TYPE REF TO cx_root.

    result-tabname = tabname.

    IF zabap2ui5_cl_asc_auth=>check( action = zabap2ui5_if_asc_auth=>cs_action-table_transport
                                 object = tabname ) = abap_false.
      result-check_error = abap_true.
      result-message     = `You are not authorized to transport this table - by default the change ` &&
                           `authorization of SM30 (S_TABU_DIS or S_TABU_NAM with activity 02, S_TABU_CLI for a cross-client table)`.
      RETURN.
    ENDIF.

    ls_info = zabap2ui5_cl_asc_transfer=>get_info( tabname ).
    result-client_dependent = ls_info-client_dependent.
    ls_check = zabap2ui5_cl_asc_mass_tr=>check_table( info   = ls_info
                                                  client = client ).
    result-check_error   = ls_check-check_error.
    result-check_warning = ls_check-check_warning.
    result-message       = ls_check-message.
    IF result-check_error = abap_true.
      RETURN.
    ENDIF.

    TRY.
        result-entries = zabap2ui5_cl_asc_transfer=>count_rows( tabname ).
      CATCH cx_root INTO lx_error.
        result-check_error = abap_true.
        result-message     = lx_error->get_text( ).
    ENDTRY.

  ENDMETHOD.

  METHOD run_test.

    DATA lt_range TYPE zabap2ui5_cl_asc_mass_tr=>ty_t_range.
    DATA lt_found TYPE string_table.
    DATA lt_named TYPE string_table.
    DATA lv_tabname TYPE string.
    DATA ls_client TYPE zabap2ui5_cl_asc_transfer=>ty_s_client.
    DATA ls_plan TYPE ty_s_plan.
    DATA lx_error TYPE REF TO cx_root.

    CLEAR: mt_plan, mt_row, mv_block_text.
    mv_selection_tested = mv_selection.

    TRY.
        lt_range = zabap2ui5_cl_asc_mass_tr=>parse_selection( mv_selection ).
        lt_found = zabap2ui5_cl_asc_mass_tr=>find_tables( lt_range ).
      CATCH cx_root INTO lx_error.
        mv_block_text = lx_error->get_text( ).
        RETURN.
    ENDTRY.

    IF lines( lt_found ) > zabap2ui5_cl_asc_mass_tr=>mc_max_tables.
      mv_block_text = |More than { zabap2ui5_cl_asc_mass_tr=>mc_max_tables } tables match - narrow the selection.|.
      RETURN.
    ENDIF.

    " a table named that the dictionary did not return is listed with its
    " reason, not left out without a word
    lt_named = zabap2ui5_cl_asc_mass_tr=>get_names( lt_range ).
    LOOP AT lt_named INTO lv_tabname.
      READ TABLE lt_found WITH KEY table_line = lv_tabname TRANSPORTING NO FIELDS.
      IF sy-subrc <> 0.
        INSERT lv_tabname INTO TABLE lt_found.
      ENDIF.
    ENDLOOP.
    SORT lt_found.

    IF lt_found IS INITIAL.
      mv_block_text = `No transparent table matches the selection.`.
      RETURN.
    ENDIF.

    ls_client = zabap2ui5_cl_asc_transfer=>get_client( ).
    LOOP AT lt_found INTO lv_tabname.
      ls_plan = check_table( tabname = lv_tabname
                             client  = ls_client ).
      INSERT ls_plan INTO TABLE mt_plan.
      INSERT get_row( ls_plan ) INTO TABLE mt_row.
    ENDLOOP.

    client->message_toast_display( get_totals_text( mt_plan ) ).

  ENDMETHOD.

  METHOD get_row.

    result-tabname = plan-tabname.
    result-message = plan-message.
    IF plan-check_error = abap_true.
      result-status = `Not possible`.
      result-state  = `Error`.
      RETURN.
    ENDIF.

    result-entries = |{ plan-entries }|.
    IF plan-client_dependent = abap_true.
      result-info = |Client { sy-mandt }|.
    ELSE.
      result-info = `Cross-client`.
    ENDIF.
    IF plan-check_warning = abap_true.
      result-status = `Ready - see the note`.
      result-state  = `Warning`.
    ELSE.
      result-status = `Ready`.
      result-state  = `Success`.
    ENDIF.

  ENDMETHOD.

  METHOD get_totals_text.

    DATA ls_plan TYPE ty_s_plan.
    DATA lv_tables TYPE i.
    DATA lv_entries TYPE i.
    DATA lv_errors TYPE i.

    LOOP AT plans INTO ls_plan.
      IF ls_plan-check_error = abap_true.
        lv_errors = lv_errors + 1.
      ELSE.
        lv_tables  = lv_tables + 1.
        lv_entries = lv_entries + ls_plan-entries.
      ENDIF.
    ENDLOOP.

    result = |{ lv_tables } tables with { lv_entries } entries|.
    IF lv_errors > 0.
      result = |{ result }, { lv_errors } not possible|.
    ENDIF.

  ENDMETHOD.

  METHOD check_tested.

    DATA ls_plan TYPE ty_s_plan.

    IF mt_plan IS INITIAL OR mv_block_text IS NOT INITIAL OR mv_selection_tested <> mv_selection.
      RETURN.
    ENDIF.
    LOOP AT mt_plan INTO ls_plan WHERE check_error = abap_true.
      RETURN.
    ENDLOOP.
    result = abap_true.

  ENDMETHOD.

  METHOD ask_record.

    " the selection on the screen is the one tested - a selection changed
    " without a test run is tested now, and the user reads the result first
    IF check_tested( ) = abap_false.
      run_test( ).
      view_display( ).
      IF check_tested( ) = abap_true.
        client->message_box_display( text = `The test run was repeated with the selection on the screen - check the list, then press Record again.`
                                     type = `information` ).
      ELSE.
        client->message_box_display( text = `Not every table of the selection can be recorded - see the list, leave a table out with -NAME. Nothing was recorded.`
                                     type = `error` ).
      ENDIF.
      RETURN.
    ENDIF.

    IF ms_transport-task IS INITIAL OR ms_transport-locl = abap_true.
      mv_pending = cs_pending-record_tr.
      client->nav_app_call( zabap2ui5_cl_utk_pop_show_tr=>factory( ) ).
      RETURN.
    ENDIF.

    mv_pending = cs_pending-confirm.
    client->nav_app_call( zabap2ui5_cl_utk_pop_confirm=>factory(
        i_question_text       = |Record all entries of { get_totals_text( mt_plan ) } of client { sy-mandt } | &&
                                |on request { ms_transport-transport } (task { ms_transport-task })? | &&
                                |The request carries the tables as they are when it is released.|
        i_title               = `Mass Transport`
        i_icon                = `sap-icon://shipping-status`
        i_button_text_confirm = `Record`
        i_button_text_cancel  = `Cancel` ) ).

  ENDMETHOD.

  METHOD run_record.

    DATA ls_client TYPE zabap2ui5_cl_asc_transfer=>ty_s_client.
    DATA ls_plan TYPE ty_s_plan.
    DATA ls_check TYPE ty_s_plan.
    DATA lt_table TYPE zabap2ui5_cl_asc_mass_tr=>ty_t_table.
    DATA ls_table TYPE zabap2ui5_cl_asc_mass_tr=>ty_s_table.
    DATA lv_message TYPE string.
    DATA lx_error TYPE REF TO cx_root.

    " the popup was open for a while, and the selection came back from the
    " browser once more
    IF check_tested( ) = abap_false OR ms_transport-task IS INITIAL OR ms_transport-locl = abap_true.
      client->message_box_display( text = `The selection is no longer the one of the test run - run the test again. Nothing was recorded.`
                                   type = `error` ).
      RETURN.
    ENDIF.

    " asked again: the test run is a roundtrip ago - the tables are those of
    " the test run, never what the browser sent
    ls_client = zabap2ui5_cl_asc_transfer=>get_client( ).
    LOOP AT mt_plan INTO ls_plan.
      ls_check = check_table( tabname = ls_plan-tabname
                              client  = ls_client ).
      IF ls_check-check_error = abap_true.
        lv_message = |{ ls_plan-tabname }: { ls_check-message }|.
        EXIT.
      ENDIF.
      CLEAR ls_table.
      ls_table-tabname          = ls_plan-tabname.
      ls_table-client_dependent = ls_check-client_dependent.
      INSERT ls_table INTO TABLE lt_table.
    ENDLOOP.

    IF lv_message IS INITIAL.
      TRY.
          zabap2ui5_cl_asc_mass_tr=>record( tables    = lt_table
                                        transport = ms_transport ).
        CATCH cx_root INTO lx_error.
          lv_message = lx_error->get_text( ).
      ENDTRY.
    ENDIF.

    " every table, or none
    IF lv_message IS INITIAL.
      COMMIT WORK AND WAIT.
    ELSE.
      ROLLBACK WORK.
      client->message_box_display( text = |{ lv_message } - nothing was recorded.|
                                   type = `error` ).
      RETURN.
    ENDIF.

    client->message_box_display( text = |All entries of { lines( lt_table ) } tables recorded on request | &&
                                        |{ ms_transport-transport } (task { ms_transport-task }).|
                                 type = `success` ).

    " another recording is a new one, with a new test run
    CLEAR: mt_plan, mv_selection_tested.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA page TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA content TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA bar TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA list TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA lv_transport TYPE string.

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
              )->a( n = `title`          v = `Mass Transport`
              )->a( n = `navButtonPress` v = client->_event( `BACK` )
              )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).
    ENDIF.

    content = page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin` ).

    IF mv_check_cloud = abap_true.
      content->tag( `MessageStrip`
          )->a( n = `text`     v = `The mass transport runs on Standard ABAP only - ABAP Cloud records no table entries on a transport request.`
          )->a( n = `type`     v = `Warning`
          )->a( n = `showIcon` b = abap_true ).

    ELSEIF mv_check_authorized = abap_false.
      content->tag( `MessageStrip`
          )->a( n = `text`     v = `You are not authorized to use the mass transport.`
          )->a( n = `type`     v = `Error`
          )->a( n = `showIcon` b = abap_true ).

    ELSE.

      content->tag( `MessageStrip`
          )->a( n = `text`     t = |The tables whose entries go on a transport request, one per line: ZTABLE, a pattern such as | &&
                                   |/ABC/TAB*, or -ZTABLE to leave one out. Transparent tables only. Each is recorded whole | &&
                                   |(R3TR TABU, key *) - for a client-dependent table the entries of client { sy-mandt }.|
          )->a( n = `type`     v = `Information`
          )->a( n = `showIcon` b = abap_true
          )->a( n = `class`    v = `sapUiSmallMarginBottom` ).

      content->tag( `TextArea`
          )->a( n = `value`       v = client->_bind( mv_selection )
          )->a( n = `rows`        v = `5`
          )->a( n = `width`       v = `100%`
          )->a( n = `placeholder` v = `Table names and patterns` ).

      IF mv_block_text IS NOT INITIAL.
        content->tag( `MessageStrip`
            )->a( n = `text`     t = mv_block_text
            )->a( n = `type`     v = `Error`
            )->a( n = `showIcon` b = abap_true
            )->a( n = `class`    v = `sapUiSmallMarginTop` ).
      ENDIF.

      lv_transport = `Transport Request`.
      IF ms_transport-transport IS NOT INITIAL.
        lv_transport = |Transport Request { ms_transport-transport }|.
      ENDIF.

      list = content->ele( `Table`
          )->a( n = `class`      v = `sapUiSmallMarginTop`
          )->a( n = `noDataText` v = `Test Run lists the tables with their number of entries`
          )->a( n = `items`      v = client->_bind( mt_row ) ).

      bar = list->ele( `headerToolbar`
          )->ele( `OverflowToolbar` ).
      bar->tag( `Button`
          )->a( n = `text`  v = `Test Run`
          )->a( n = `icon`  v = `sap-icon://simulate`
          )->a( n = `press` v = client->_event( `TEST` ) ).
      bar->tag( `Button`
          )->a( n = `text`  t = lv_transport
          )->a( n = `icon`  v = `sap-icon://shipping-status`
          )->a( n = `press` v = client->_event( `TRANSPORT` ) ).
      bar->tag( `ToolbarSpacer` ).
      bar->tag( `Button`
          )->a( n = `text`  v = `Record on Request`
          )->a( n = `icon`  v = `sap-icon://save`
          )->a( n = `type`  v = `Emphasized`
          )->a( n = `press` v = client->_event( `RECORD` ) ).

      list->ele( `columns`
          )->ele( `Column`
              )->a( n = `width` v = `16rem`
              )->tag( `Text`
                  )->a( n = `text` v = `Table`
          )->end(
          )->ele( `Column`
              )->a( n = `width`  v = `8rem`
              )->a( n = `hAlign` v = `End`
              )->tag( `Text`
                  )->a( n = `text` v = `Entries`
          )->end(
          )->ele( `Column`
              )->a( n = `width` v = `8rem`
              )->tag( `Text`
                  )->a( n = `text` v = `Client`
          )->end(
          )->ele( `Column`
              )->a( n = `width` v = `10rem`
              )->tag( `Text`
                  )->a( n = `text` v = `Status`
          )->end(
          )->ele( `Column`
              )->tag( `Text`
                  )->a( n = `text` v = `Note` ).

      list->ele( `items`
          )->ele( `ColumnListItem`
              )->ele( `cells`
                  )->tag( `ObjectIdentifier`
                      )->a( n = `title` v = `{TABNAME}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{ENTRIES}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{INFO}`
                  )->tag( `ObjectStatus`
                      )->a( n = `text`  v = `{STATUS}`
                      )->a( n = `state` v = `{STATE}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{MESSAGE}` ).

    ENDIF.

    IF mo_parent_view IS BOUND.
      mv_view_display = abap_true.
    ELSE.
      client->view_display( view->stringify( ) ).
    ENDIF.

  ENDMETHOD.

ENDCLASS.
