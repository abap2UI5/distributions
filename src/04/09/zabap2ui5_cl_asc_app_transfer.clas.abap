"! Table transfer - the rows of any number of database tables from one
"! system into another, as a file: Export writes the tables named into a
"! transfer package (a ZIP archive, see z2ui5_cl_asc_transfer), Import
"! writes the tables of a package into the logon client of this system.
"! A tool for experts: it writes the database directly, without the checks
"! of a maintenance dialog - so an import is fenced in:
"!
"! - the authorization hook is asked for every table (z2ui5_if_asc_auth:
"!   table_export to read, table_import to write - by default only tables
"!   of the customer, and only with the change authorization of SM30), and
"!   table_import_prod before anything is written into a productive client;
"! - the client settings of SCC4 apply as in SM30: no changes to
"!   customizing, or only with a transport request;
"! - a test run says what the import will do to every table (rows new,
"!   changed, deleted, unchanged) and what its fields differ in - nothing is
"!   imported that was not tested with the modes chosen;
"! - the tables are backed up as a package of their own first, unless the
"!   user switches that off;
"! - the rows written and deleted are recorded on a transport request,
"!   unless the user switches that off (Standard ABAP) - on request also
"!   the rows of the package the table has already, unchanged;
"! - the user confirms by typing system and client;
"! - the tables are locked while they are written, the import refuses to
"!   run when the rows changed since the test run, and all tables are
"!   written in one LUW - all of them, or none.
"!
"! The tables of an export are names or patterns (ZTAB*, every transparent
"! table whose name matches; -ZTAB_LOG leaves one out) - Check lists the
"! tables a pattern stands for. They are kept as a selection variant of
"! ui-toolkit (Load Variant, Save Variant): a line of the list is a value
"! of the variant, so the same tables are exported again without typing
"! them.
"!
"! Start with ?app_start=z2ui5_cl_asc_app_transfer. Embedded like
"! z2ui5_cl_asc_app_maint (mo_parent_view, mv_view_display).
CLASS zabap2ui5_cl_asc_app_transfer DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zabap2ui5_if_app.

    TYPES:
      "! a table of the export list
      BEGIN OF ty_s_export_row,
        tabname   TYPE string,
        condition TYPE string,
        row_count TYPE string,
        info      TYPE string,
        status    TYPE string,
        state     TYPE string,
      END OF ty_s_export_row.
    TYPES ty_t_export_row TYPE STANDARD TABLE OF ty_s_export_row WITH DEFAULT KEY.

    TYPES:
      "! a table of the package to import - bound, so it comes back from
      "! the browser: only its mode is read
      BEGIN OF ty_s_import_row,
        tabname   TYPE string,
        mode      TYPE string,
        rows_file TYPE string,
        rows_db   TYPE string,
        result    TYPE string,
        status    TYPE string,
        state     TYPE string,
        message   TYPE string,
      END OF ty_s_import_row.
    TYPES ty_t_import_row TYPE STANDARD TABLE OF ty_s_import_row WITH DEFAULT KEY.

    CONSTANTS:
      BEGIN OF cs_tab,
        export_tab TYPE string VALUE `EXPORT`,
        import_tab TYPE string VALUE `IMPORT`,
      END OF cs_tab.

    "! the embedding: set by the app, the embedder displays its view again
    "! and clears it
    DATA mv_view_display TYPE abap_bool. " abap2ui5lint-disable-line unbound-public-attribute -- the embedding contract: read by an embedder
    "! the embedding: the node this app renders into - set by the embedder
    "! before every main( ); unbound, the app displays a view of its own
    DATA mo_parent_view TYPE REF TO zabap2ui5_cl_ui5_view_builder. " abap2ui5lint-disable-line nonserializable-attribute -- set by the embedder each roundtrip

    "! the selected tab - cs_tab
    DATA mv_tab TYPE string.
    "! the tables to export, as typed
    DATA mv_tables TYPE string.
    "! the most rows a table may have to be exported - empty or 0: no limit
    DATA mv_max_rows TYPE string.
    DATA mt_export TYPE ty_t_export_row.
    DATA mt_import TYPE ty_t_import_row.
    DATA mv_no_backup TYPE abap_bool.
    "! the import runs without a transport request - where the client
    "! settings do not ask for one anyway
    DATA mv_no_transport TYPE abap_bool.
    "! the rows of the package the table has already, unchanged, are
    "! recorded on the transport request as well
    DATA mv_record_unchanged TYPE abap_bool.
    "! where the package comes from and where it goes
    DATA mv_package_text TYPE string.
    "! why nothing can be imported here at all - empty when it can
    DATA mv_block_text TYPE string.

    "! the totals of a test run as the confirmation names them
    CLASS-METHODS get_totals_text
      IMPORTING
        plans         TYPE STANDARD TABLE
      RETURNING
        VALUE(result) TYPE string.

    "! what a test run found for a table, as the list shows it
    CLASS-METHODS get_result_text
      IMPORTING
        plan          TYPE zabap2ui5_cl_asc_transfer=>ty_s_plan
      RETURNING
        VALUE(result) TYPE string.

    "! the tables typed as the selection a variant keeps: one field, a
    "! line of the list (table and condition, as typed) per value
    CLASS-METHODS get_variant_filter
      IMPORTING
        tables        TYPE string
      RETURNING
        VALUE(result) TYPE zabap2ui5_cl_utk_util_context=>ty_t_filter_multi.

    "! the tables of a variant as they are typed, one per line - empty for
    "! a selection that is none of get_variant_filter( )
    CLASS-METHODS get_variant_tables
      IMPORTING
        filter        TYPE zabap2ui5_cl_utk_util_context=>ty_t_filter_multi
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.
    CONSTANTS:
      BEGIN OF cs_pending,
        upload    TYPE string VALUE `UPLOAD`,
        confirm   TYPE string VALUE `CONFIRM`,
        transport TYPE string VALUE `TRANSPORT`,
        var_read  TYPE string VALUE `VAR_READ`,
        var_save  TYPE string VALUE `VAR_SAVE`,
      END OF cs_pending.

    "! the variants of the export among the selection variants (HANDLE01)
    CONSTANTS cv_variant_handle TYPE string VALUE `ZASC_TRANSFER`.
    "! the field of the variant that holds the lines of the list
    CONSTANTS cv_variant_field TYPE string VALUE `TABLES`.

    TYPES ty_t_plan TYPE STANDARD TABLE OF zabap2ui5_cl_asc_transfer=>ty_s_plan WITH DEFAULT KEY.
    TYPES ty_t_info TYPE STANDARD TABLE OF zabap2ui5_cl_asc_transfer=>ty_s_info WITH DEFAULT KEY.

    DATA client TYPE REF TO zabap2ui5_if_client.
    DATA check_initialized TYPE abap_bool.
    DATA mv_check_authorized TYPE abap_bool.
    DATA mv_check_cloud TYPE abap_bool.
    "! the package uploaded, as it came - never bound: the browser sends
    "! the modes, the rows come from here
    DATA mv_package TYPE xstring.
    DATA mv_package_name TYPE string.
    "! the plans of the last test run, one per table of the package - what
    "! the user confirms and what the import compares itself with
    DATA mt_plan TYPE ty_t_plan.
    "! the tables of this system were downloaded as a backup since the
    "! package was uploaded
    DATA mv_backup_done TYPE abap_bool.
    DATA ms_transport TYPE zabap2ui5_cl_utk_util_context=>ty_s_transport.
    "! the popup the app waits for - cs_pending
    DATA mv_pending TYPE string.
    "! what the user has to type to confirm the import
    DATA mv_confirm_token TYPE string.

    METHODS on_init.
    METHODS on_event.
    METHODS on_navigated.
    METHODS view_display.

    "! the tables typed - those of a pattern from the dictionary -, each
    "! with what an export would find - abap_true when every one of them
    "! can be exported
    METHODS check_export
      RETURNING
        VALUE(result) TYPE abap_bool.
    METHODS get_max_rows
      RETURNING
        VALUE(result) TYPE i.
    METHODS run_export.
    "! the save popup of the selection variants, for the tables typed
    METHODS save_variant.

    METHODS on_upload.
    METHODS clear_package.
    "! the test run: a plan for every table of the package, with the modes
    "! of the list
    METHODS run_test.
    METHODS get_mode
      IMPORTING
        tabname       TYPE string
      RETURNING
        VALUE(result) TYPE string.
    METHODS set_import_row
      IMPORTING
        plan TYPE zabap2ui5_cl_asc_transfer=>ty_s_plan
        done TYPE abap_bool DEFAULT abap_false.
    "! abap_true when the last test run is the one of the modes on the
    "! screen, and found no table that cannot be imported
    METHODS check_tested
      RETURNING
        VALUE(result) TYPE abap_bool.
    METHODS run_backup.
    METHODS ask_import.
    METHODS run_import.
    METHODS download
      IMPORTING
        package TYPE zabap2ui5_cl_asc_transfer=>ty_s_package
        prefix  TYPE string.

  PRIVATE SECTION.
ENDCLASS.


CLASS zabap2ui5_cl_asc_app_transfer IMPLEMENTATION.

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
    mv_check_authorized = zabap2ui5_cl_asc_auth=>check( zabap2ui5_if_asc_auth=>cs_action-table_export ).
    mv_tab = cs_tab-export_tab.
    mv_max_rows = `100000`.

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

      WHEN `EXPORT_CHECK`.
        check_export( ).
        view_display( ).

      WHEN `EXPORT_RUN`.
        run_export( ).

      WHEN `EXPORT_VAR_LOAD`.
        mv_pending = cs_pending-var_read.
        client->nav_app_call( zabap2ui5_cl_utk_var_pop_read=>factory( var_handle1 = cv_variant_handle ) ).

      WHEN `EXPORT_VAR_SAVE`.
        save_variant( ).

      WHEN `IMPORT_UPLOAD`.
        mv_pending = cs_pending-upload.
        client->nav_app_call( zabap2ui5_cl_utk_pop_file_ul=>factory( i_title     = `Table Transfer Package`
                                                                 i_text      = `Choose the package (.zip) to import:`
                                                                 i_file_type = `zip` ) ).

      WHEN `IMPORT_TEST`.
        run_test( ).
        view_display( ).

      WHEN `IMPORT_BACKUP`.
        run_backup( ).

      WHEN `IMPORT_TRANSPORT`.
        mv_pending = cs_pending-transport.
        client->nav_app_call( zabap2ui5_cl_utk_pop_show_tr=>factory( ) ).

      WHEN `IMPORT_RUN`.
        ask_import( ).

      WHEN `IMPORT_CLEAR`.
        clear_package( ).
        view_display( ).

      WHEN `BACK`.
        client->nav_app_leave( ).

    ENDCASE.

  ENDMETHOD.

  METHOD on_navigated.

    DATA lo_upload TYPE REF TO zabap2ui5_cl_utk_pop_file_ul.
    DATA lo_input TYPE REF TO zabap2ui5_cl_utk_pop_input.
    DATA lo_transport TYPE REF TO zabap2ui5_cl_utk_pop_show_tr.
    DATA lo_variant TYPE REF TO zabap2ui5_cl_utk_var_pop_read.
    DATA ls_variant TYPE zabap2ui5_cl_utk_var_pop_read=>ty_s_result.
    DATA lv_pending TYPE string.
    DATA lv_typed TYPE string.

    lv_pending = mv_pending.
    CLEAR mv_pending.

    TRY.
        CASE lv_pending.

          WHEN cs_pending-upload.
            lo_upload ?= client->get_app_prev( ).
            IF lo_upload->result( )-check_confirmed = abap_true.
              on_upload( ).
            ENDIF.

          WHEN cs_pending-var_read.
            lo_variant ?= client->get_app_prev( ).
            ls_variant = lo_variant->result( ).
            IF ls_variant-check_confirmed = abap_true.
              " the list of the last check belongs to the tables typed before
              mv_tables = get_variant_tables( ls_variant-t_filter ).
              CLEAR mt_export.
            ENDIF.
            " cs_pending-var_save: the popup has stored its variant itself

          WHEN cs_pending-transport.
            lo_transport ?= client->get_app_prev( ).
            IF lo_transport->check_confirmed( ) = abap_true.
              ms_transport = lo_transport->ms_transport.
              " a table that waited for a request is tested again
              IF mv_package IS NOT INITIAL.
                run_test( ).
              ENDIF.
            ENDIF.

          WHEN cs_pending-confirm.
            lo_input ?= client->get_app_prev( ).
            IF lo_input->result( )-check_confirmed = abap_true.
              lv_typed = lo_input->result( )-value.
              lv_typed = to_upper( condense( lv_typed ) ).
              IF lv_typed = mv_confirm_token.
                run_import( ).
              ELSE.
                client->message_box_display( text = |Not confirmed with { mv_confirm_token } - nothing was imported.|
                                             type = `warning` ).
              ENDIF.
            ENDIF.

        ENDCASE.

      CATCH cx_sy_move_cast_error ##NO_HANDLER.
        " another app came back than the popup waited for
    ENDTRY.

    view_display( ).

  ENDMETHOD.

  METHOD get_variant_filter.

    DATA lv_text TYPE string.
    DATA lt_line TYPE string_table.
    DATA lv_line TYPE string.
    DATA ls_filter TYPE zabap2ui5_cl_utk_util_context=>ty_s_filter_multi.
    DATA ls_range TYPE zabap2ui5_cl_utk_util_context=>ty_s_range.

    lv_text = replace( val  = tables
                       sub  = |\r|
                       with = ``
                       occ  = 0 ).
    SPLIT lv_text AT |\n| INTO TABLE lt_line.

    ls_filter-name = cv_variant_field.
    LOOP AT lt_line INTO lv_line.
      " a line as typed - a condition keeps the blanks of its literals
      IF condense( lv_line ) = ``.
        CONTINUE.
      ENDIF.
      CLEAR ls_range.
      ls_range-sign   = `I`.
      ls_range-option = `EQ`.
      ls_range-low    = lv_line.
      INSERT ls_range INTO TABLE ls_filter-t_range.
    ENDLOOP.
    ls_filter-t_token = zabap2ui5_cl_utk_util_context=>filter_get_token_t_by_range_t( ls_filter-t_range ).
    INSERT ls_filter INTO TABLE result.

  ENDMETHOD.

  METHOD get_variant_tables.

    DATA ls_filter TYPE zabap2ui5_cl_utk_util_context=>ty_s_filter_multi.
    DATA ls_range TYPE zabap2ui5_cl_utk_util_context=>ty_s_range.
    DATA lt_line TYPE string_table.

    READ TABLE filter WITH KEY name = cv_variant_field INTO ls_filter.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    LOOP AT ls_filter-t_range INTO ls_range.
      INSERT ls_range-low INTO TABLE lt_line.
    ENDLOOP.
    result = concat_lines_of( table = lt_line
                              sep   = |\n| ).

  ENDMETHOD.

  METHOD save_variant.

    DATA ls_selection TYPE zabap2ui5_cl_utk_var_filter=>ty_s_result.
    DATA ls_filter TYPE zabap2ui5_cl_utk_util_context=>ty_s_filter_multi.

    ls_selection-tab_name = `Tables`.
    ls_selection-t_filter = get_variant_filter( mv_tables ).
    READ TABLE ls_selection-t_filter INDEX 1 INTO ls_filter.
    IF ls_filter-t_range IS INITIAL.
      client->message_toast_display( `Type the tables to export first` ).
      RETURN.
    ENDIF.

    mv_pending = cs_pending-var_save.
    client->nav_app_call( zabap2ui5_cl_utk_var_pop_save=>factory( val         = ls_selection
                                                              var_handle1 = cv_variant_handle ) ).

  ENDMETHOD.

  METHOD get_max_rows.

    DATA lv_text TYPE string.

    lv_text = condense( mv_max_rows ).
    IF lv_text = `` OR lv_text CN `0123456789` OR strlen( lv_text ) > 9.
      RETURN.
    ENDIF.
    result = lv_text.

  ENDMETHOD.

  METHOD check_export.

    DATA lt_request TYPE zabap2ui5_cl_asc_transfer=>ty_t_request.
    DATA ls_request TYPE zabap2ui5_cl_asc_transfer=>ty_s_request.
    DATA ls_info TYPE zabap2ui5_cl_asc_transfer=>ty_s_info.
    DATA ls_row TYPE ty_s_export_row.
    DATA lv_count TYPE i.
    DATA lv_max TYPE i.
    DATA lv_tables TYPE i.
    DATA lv_rows TYPE i.
    DATA lx_error TYPE REF TO cx_root.

    CLEAR mt_export.
    lv_max = get_max_rows( ).
    lt_request = zabap2ui5_cl_asc_transfer=>parse_requests( mv_tables ).
    IF lt_request IS INITIAL.
      client->message_toast_display( `Enter the tables to export` ).
      RETURN.
    ENDIF.

    " a pattern is the transparent tables of this system it matches
    TRY.
        lt_request = zabap2ui5_cl_asc_transfer=>resolve_requests( lt_request ).
      CATCH cx_root INTO lx_error.
        client->message_box_display( text = lx_error->get_text( )
                                     type = `error` ).
        RETURN.
    ENDTRY.
    IF lt_request IS INITIAL.
      client->message_toast_display( `Every table named is left out again - nothing to export` ).
      RETURN.
    ENDIF.

    result = abap_true.
    LOOP AT lt_request INTO ls_request.

      CLEAR ls_row.
      ls_row-tabname   = ls_request-tabname.
      ls_row-condition = ls_request-condition.
      ls_row-state     = `Error`.

      TRY.
          IF zabap2ui5_cl_asc_transfer=>check_pattern( ls_request-tabname ) = abap_true.
            ls_row-status = `No transparent table matches this pattern`.
          ELSEIF zabap2ui5_cl_asc_transfer=>check_name( ls_request-tabname ) = abap_false.
            ls_row-status = `No table name`.
          ELSEIF zabap2ui5_cl_asc_auth=>check( action = zabap2ui5_if_asc_auth=>cs_action-table_export
                                           object = ls_request-tabname ) = abap_false.
            ls_row-status = `You are not authorized to display this table`.
          ELSE.
            ls_info = zabap2ui5_cl_asc_transfer=>get_info( ls_request-tabname ).
            IF ls_info-check_exists = abap_false.
              ls_row-status = `No table of this system`.
            ELSE.
              IF ls_info-client_dependent = abap_true.
                ls_row-info = |Client { sy-mandt }|.
              ELSE.
                ls_row-info = `Cross-client`.
              ENDIF.
              IF ls_info-contflag IS NOT INITIAL.
                ls_row-info = |{ ls_row-info }, delivery class { ls_info-contflag }|.
              ENDIF.
              lv_count = zabap2ui5_cl_asc_transfer=>count_rows( tabname   = ls_info-tabname
                                                            condition = ls_request-condition ).
              ls_row-row_count = |{ lv_count }|.
              IF lv_max > 0 AND lv_count > lv_max.
                ls_row-status = |More than { lv_max } rows - raise the limit or add a condition|.
              ELSE.
                ls_row-status = `Ready`.
                ls_row-state  = `Success`.
                lv_tables = lv_tables + 1.
                lv_rows = lv_rows + lv_count.
              ENDIF.
            ENDIF.
          ENDIF.
        CATCH cx_root INTO lx_error.
          ls_row-status = lx_error->get_text( ).
      ENDTRY.

      IF ls_row-state = `Error`.
        result = abap_false.
      ENDIF.
      INSERT ls_row INTO TABLE mt_export.

    ENDLOOP.

    IF result = abap_true.
      client->message_toast_display( |{ lv_tables } tables with { lv_rows } rows can be exported| ).
    ENDIF.

  ENDMETHOD.

  METHOD run_export.

    DATA lt_request TYPE zabap2ui5_cl_asc_transfer=>ty_t_request.
    DATA ls_request TYPE zabap2ui5_cl_asc_transfer=>ty_s_request.
    DATA ls_row TYPE ty_s_export_row.
    DATA lx_error TYPE REF TO cx_root.

    IF check_export( ) = abap_false.
      IF mt_export IS NOT INITIAL.
        client->message_box_display( text = `Not every table can be exported - see the list. Nothing was exported.`
                                     type = `error` ).
      ENDIF.
      view_display( ).
      RETURN.
    ENDIF.

    " the tables are those the check just listed - the ones of a pattern
    " are not read from the dictionary a second time
    LOOP AT mt_export INTO ls_row.
      CLEAR ls_request.
      ls_request-tabname   = ls_row-tabname.
      ls_request-condition = ls_row-condition.
      INSERT ls_request INTO TABLE lt_request.
    ENDLOOP.

    TRY.
        download( package = zabap2ui5_cl_asc_transfer=>export_tables( requests = lt_request
                                                                  max_rows = get_max_rows( ) )
                  prefix  = `transfer` ).
      CATCH cx_root INTO lx_error.
        client->message_box_display( text = |{ lx_error->get_text( ) } - nothing was exported.|
                                     type = `error` ).
    ENDTRY.
    view_display( ).

  ENDMETHOD.

  METHOD download.

    DATA ls_file TYPE zabap2ui5_cl_asc_file=>ty_s_file.

    ls_file-name     = |{ prefix }_{ package-manifest-sysid }_{ package-manifest-mandt }_{ package-manifest-created_at }.zip|.
    ls_file-mimetype = `application/zip`.
    ls_file-content  = zabap2ui5_cl_asc_transfer=>pack( package ).
    zabap2ui5_cl_asc_file=>download( client = client
                                 file   = ls_file ).

  ENDMETHOD.

  METHOD clear_package.

    CLEAR: mv_package, mv_package_name, mv_package_text, mv_block_text,
           mt_import, mt_plan, mv_backup_done, mv_no_backup, mv_no_transport,
           mv_record_unchanged, mv_confirm_token.

  ENDMETHOD.

  METHOD on_upload.

    DATA lo_upload TYPE REF TO zabap2ui5_cl_utk_pop_file_ul.
    DATA ls_file TYPE zabap2ui5_cl_utk_pop_file_ul=>ty_s_result.
    DATA ls_package TYPE zabap2ui5_cl_asc_transfer=>ty_s_package.
    DATA ls_content TYPE zabap2ui5_cl_asc_transfer=>ty_s_content.
    DATA ls_row TYPE ty_s_import_row.
    DATA lv_created TYPE string.
    DATA lx_error TYPE REF TO cx_root.

    lo_upload ?= client->get_app_prev( ).
    ls_file = lo_upload->result( ).
    IF ls_file-content IS INITIAL.
      RETURN.
    ENDIF.

    TRY.
        ls_package = zabap2ui5_cl_asc_transfer=>unpack( ls_file-content ).
      CATCH cx_root INTO lx_error.
        client->message_box_display( text = |{ ls_file-name }: { lx_error->get_text( ) }|
                                     type = `error` ).
        RETURN.
    ENDTRY.

    clear_package( ).
    mv_package      = ls_file-content.
    mv_package_name = ls_file-name.
    mv_tab          = cs_tab-import_tab.

    lv_created = ls_package-manifest-created_at.
    IF strlen( lv_created ) = 14.
      lv_created = |{ lv_created(4) }-{ lv_created+4(2) }-{ lv_created+6(2) } | &&
                   |{ lv_created+8(2) }:{ lv_created+10(2) } UTC|.
    ENDIF.
    mv_package_text = |{ mv_package_name }: { lines( ls_package-manifest-contents ) } tables | &&
                      |of { ls_package-manifest-sysid }, client { ls_package-manifest-mandt }, | &&
                      |exported { lv_created } by { ls_package-manifest-uname }. | &&
                      |The import writes into { sy-sysid }, client { sy-mandt }.|.

    " the careful mode first: nothing that exists is touched
    LOOP AT ls_package-manifest-contents INTO ls_content.
      CLEAR ls_row.
      ls_row-tabname = ls_content-tabname.
      ls_row-mode    = zabap2ui5_cl_asc_transfer=>cs_mode-insert_new.
      INSERT ls_row INTO TABLE mt_import.
    ENDLOOP.

    run_test( ).

  ENDMETHOD.

  METHOD get_mode.

    DATA ls_row TYPE ty_s_import_row.

    READ TABLE mt_import INTO ls_row WITH KEY tabname = tabname.
    result = ls_row-mode.
    IF result IS INITIAL.
      result = zabap2ui5_cl_asc_transfer=>cs_mode-insert_new.
    ENDIF.

  ENDMETHOD.

  METHOD get_result_text.

    IF plan-check_error = abap_true.
      RETURN.
    ENDIF.
    result = |{ plan-to_insert } new, { plan-to_update } changed, { plan-to_delete } deleted, { plan-unchanged } unchanged|.
    IF plan-skipped > 0.
      result = |{ result }, { plan-skipped } existing with other values (left as they are)|.
    ENDIF.

  ENDMETHOD.

  METHOD get_totals_text.

    DATA ls_plan TYPE zabap2ui5_cl_asc_transfer=>ty_s_plan.
    DATA lv_insert TYPE i.
    DATA lv_update TYPE i.
    DATA lv_delete TYPE i.
    FIELD-SYMBOLS <plan> TYPE any.

    LOOP AT plans ASSIGNING <plan>.
      ls_plan = <plan>.
      lv_insert = lv_insert + ls_plan-to_insert.
      lv_update = lv_update + ls_plan-to_update.
      lv_delete = lv_delete + ls_plan-to_delete.
    ENDLOOP.
    result = |{ lv_insert } rows inserted, { lv_update } updated, { lv_delete } deleted|.

  ENDMETHOD.

  METHOD set_import_row.

    DATA lv_message TYPE string.
    FIELD-SYMBOLS <row> TYPE ty_s_import_row.

    READ TABLE mt_import WITH KEY tabname = plan-tabname ASSIGNING <row>.
    IF <row> IS NOT ASSIGNED.
      INSERT INITIAL LINE INTO TABLE mt_import ASSIGNING <row>.
      <row>-tabname = plan-tabname.
    ENDIF.

    <row>-mode      = plan-mode.
    <row>-rows_file = |{ plan-rows_file }|.
    <row>-rows_db   = |{ plan-rows_db }|.
    <row>-result    = get_result_text( plan ).

    CLEAR <row>-message.
    LOOP AT plan-messages INTO lv_message.
      IF <row>-message IS INITIAL.
        <row>-message = lv_message.
      ELSE.
        <row>-message = |{ <row>-message }\n{ lv_message }|.
      ENDIF.
    ENDLOOP.

    IF plan-check_error = abap_true.
      <row>-status = `Not possible`.
      <row>-state  = `Error`.
    ELSEIF done = abap_true.
      <row>-status = `Imported`.
      <row>-state  = `Success`.
    ELSEIF plan-to_insert = 0 AND plan-to_update = 0 AND plan-to_delete = 0.
      <row>-status = `Nothing to do`.
      <row>-state  = `None`.
    ELSEIF plan-messages IS NOT INITIAL.
      <row>-status = `Ready - see the notes`.
      <row>-state  = `Warning`.
    ELSE.
      <row>-status = `Ready`.
      <row>-state  = `Success`.
    ENDIF.

  ENDMETHOD.

  METHOD run_test.

    DATA ls_package TYPE zabap2ui5_cl_asc_transfer=>ty_s_package.
    DATA ls_content TYPE zabap2ui5_cl_asc_transfer=>ty_s_content.
    DATA ls_plan TYPE zabap2ui5_cl_asc_transfer=>ty_s_plan.
    DATA ls_info TYPE zabap2ui5_cl_asc_transfer=>ty_s_info.
    DATA ls_client TYPE zabap2ui5_cl_asc_transfer=>ty_s_client.
    DATA lv_message TYPE string.
    DATA lv_rule TYPE string.

    CLEAR: mt_plan, mv_block_text.
    IF mv_package IS INITIAL.
      RETURN.
    ENDIF.

    ls_package = zabap2ui5_cl_asc_transfer=>unpack( mv_package ).
    ls_client  = zabap2ui5_cl_asc_transfer=>get_client( ).

    " a productive client takes no rows from a file, unless the system
    " says otherwise through the hook
    IF ls_client-role = `P`
        AND zabap2ui5_cl_asc_auth=>check( zabap2ui5_if_asc_auth=>cs_action-table_import_prod ) = abap_false.
      mv_block_text = |Client { sy-mandt } of { sy-sysid } is a productive client - nothing is imported here.|.
    ENDIF.

    " the tables are those of the package - of what the browser sent, only
    " the mode of a table is read
    LOOP AT ls_package-manifest-contents INTO ls_content.

      CLEAR ls_plan.
      ls_plan-tabname = ls_content-tabname.
      ls_plan-mode    = get_mode( ls_content-tabname ).

      IF zabap2ui5_cl_asc_auth=>check( action = zabap2ui5_if_asc_auth=>cs_action-table_import
                                   object = ls_content-tabname ) = abap_false.
        ls_plan-rows_file   = ls_content-row_count.
        ls_plan-check_error = abap_true.
        lv_message = `You are not authorized to import into this table - by default a table of the ` &&
                     `customer (Z, Y or a namespace that is not SAP's) with the change authorization of SM30`.
        INSERT lv_message INTO TABLE ls_plan-messages.
      ELSE.
        ls_plan = zabap2ui5_cl_asc_transfer=>simulate_table( package = ls_package
                                                         tabname = ls_content-tabname
                                                         mode    = ls_plan-mode ).
      ENDIF.

      IF ls_plan-check_error = abap_false.
        ls_info = zabap2ui5_cl_asc_transfer=>get_info( ls_content-tabname ).
        lv_rule = zabap2ui5_cl_asc_transfer=>get_client_rule( info   = ls_info
                                                          client = ls_client ).
        IF lv_rule = zabap2ui5_cl_asc_transfer=>cs_client_rule-locked.
          ls_plan-check_error = abap_true.
          lv_message = |Client { sy-mandt } allows no changes to customizing (SCC4)|.
          INSERT lv_message INTO TABLE ls_plan-messages.
        ELSEIF lv_rule = zabap2ui5_cl_asc_transfer=>cs_client_rule-recording
            AND ( ms_transport-task IS INITIAL OR ms_transport-locl = abap_true ).
          ls_plan-check_error = abap_true.
          lv_message = |Client { sy-mandt } records customizing changes (SCC4) - choose a transport request|.
          INSERT lv_message INTO TABLE ls_plan-messages.
        ENDIF.
      ENDIF.

      IF mv_block_text IS NOT INITIAL.
        ls_plan-check_error = abap_true.
      ENDIF.

      INSERT ls_plan INTO TABLE mt_plan.

    ENDLOOP.

    " the list anew, in the order of the package
    CLEAR mt_import.
    LOOP AT mt_plan INTO ls_plan.
      set_import_row( ls_plan ).
    ENDLOOP.

  ENDMETHOD.

  METHOD check_tested.

    DATA ls_plan TYPE zabap2ui5_cl_asc_transfer=>ty_s_plan.

    IF mt_plan IS INITIAL OR lines( mt_plan ) <> lines( mt_import ).
      RETURN.
    ENDIF.
    LOOP AT mt_plan INTO ls_plan.
      IF ls_plan-check_error = abap_true OR ls_plan-mode <> get_mode( ls_plan-tabname ).
        RETURN.
      ENDIF.
    ENDLOOP.
    result = abap_true.

  ENDMETHOD.

  METHOD run_backup.

    DATA ls_package TYPE zabap2ui5_cl_asc_transfer=>ty_s_package.
    DATA ls_content TYPE zabap2ui5_cl_asc_transfer=>ty_s_content.
    DATA lt_request TYPE zabap2ui5_cl_asc_transfer=>ty_t_request.
    DATA ls_request TYPE zabap2ui5_cl_asc_transfer=>ty_s_request.
    DATA ls_info TYPE zabap2ui5_cl_asc_transfer=>ty_s_info.
    DATA lx_error TYPE REF TO cx_root.

    IF mv_package IS INITIAL.
      RETURN.
    ENDIF.

    TRY.
        ls_package = zabap2ui5_cl_asc_transfer=>unpack( mv_package ).

        " the tables of the package as they are here now - whole, whatever
        " part of them the package holds
        LOOP AT ls_package-manifest-contents INTO ls_content.
          ls_info = zabap2ui5_cl_asc_transfer=>get_info( ls_content-tabname ).
          IF ls_info-check_exists = abap_false.
            CONTINUE.
          ENDIF.
          IF zabap2ui5_cl_asc_auth=>check( action = zabap2ui5_if_asc_auth=>cs_action-table_export
                                       object = ls_content-tabname ) = abap_false.
            client->message_box_display( text = |You are not authorized to display { ls_content-tabname } - no backup was written.|
                                         type = `error` ).
            RETURN.
          ENDIF.
          CLEAR ls_request.
          ls_request-tabname = ls_content-tabname.
          INSERT ls_request INTO TABLE lt_request.
        ENDLOOP.

        IF lt_request IS INITIAL.
          client->message_toast_display( `No table of the package exists here - nothing to back up` ).
          RETURN.
        ENDIF.

        download( package = zabap2ui5_cl_asc_transfer=>export_tables( lt_request )
                  prefix  = `backup` ).
        mv_backup_done = abap_true.

      CATCH cx_root INTO lx_error.
        client->message_box_display( text = |{ lx_error->get_text( ) } - no backup was written.|
                                     type = `error` ).
    ENDTRY.

  ENDMETHOD.

  METHOD ask_import.

    IF mv_package IS INITIAL.
      RETURN.
    ENDIF.
    IF mv_block_text IS NOT INITIAL.
      client->message_box_display( text = mv_block_text
                                   type = `error` ).
      RETURN.
    ENDIF.

    " the modes on the screen are the ones tested - a mode changed without
    " a test run is tested now, and the user reads the result first
    IF check_tested( ) = abap_false.
      run_test( ).
      view_display( ).
      IF check_tested( ) = abap_true.
        client->message_box_display( text = `The test run was repeated with the modes chosen - check the result, then press Import again.`
                                     type = `information` ).
      ELSE.
        client->message_box_display( text = `Not every table of the package can be imported - see the list. Nothing was imported.`
                                     type = `error` ).
      ENDIF.
      RETURN.
    ENDIF.

    IF mv_backup_done = abap_false AND mv_no_backup = abap_false.
      client->message_box_display( text = `Download the backup of the tables first - or switch on "Import without backup".`
                                   type = `warning` ).
      RETURN.
    ENDIF.

    " ABAP Cloud records nothing on a transport request (README)
    IF mv_check_cloud = abap_false AND mv_no_transport = abap_false
        AND ( ms_transport-task IS INITIAL OR ms_transport-locl = abap_true ).
      client->message_box_display( text = `Choose the transport request the rows are recorded on first - ` &&
                                          `or switch on "Import without transport request".`
                                   type = `warning` ).
      RETURN.
    ENDIF.

    mv_confirm_token = |{ sy-sysid }/{ sy-mandt }|.
    mv_pending = cs_pending-confirm.
    client->nav_app_call( zabap2ui5_cl_utk_pop_input=>factory(
        text                = |{ lines( mt_plan ) } tables of { sy-sysid }, client { sy-mandt }: | &&
                              |{ get_totals_text( mt_plan ) }. Type { mv_confirm_token } to import.|
        title               = `Import into the Database`
        button_text_confirm = `Import`
        button_text_cancel  = `Cancel` ) ).

  ENDMETHOD.

  METHOD run_import.

    DATA ls_package TYPE zabap2ui5_cl_asc_transfer=>ty_s_package.
    DATA ls_plan TYPE zabap2ui5_cl_asc_transfer=>ty_s_plan.
    DATA ls_done TYPE zabap2ui5_cl_asc_transfer=>ty_s_plan.
    DATA lt_done TYPE ty_t_plan.
    DATA ls_info TYPE zabap2ui5_cl_asc_transfer=>ty_s_info.
    DATA lt_locked TYPE ty_t_info.
    DATA lv_message TYPE string.
    DATA lx_error TYPE REF TO cx_root.

    " the popup was open for a while, and the modes came back from the
    " browser once more
    IF mv_block_text IS NOT INITIAL OR check_tested( ) = abap_false.
      client->message_box_display( text = `The import is no longer the one of the test run - run the test again. Nothing was imported.`
                                   type = `error` ).
      RETURN.
    ENDIF.

    TRY.

        ls_package = zabap2ui5_cl_asc_transfer=>unpack( mv_package ).

        LOOP AT mt_plan INTO ls_plan.
          ls_info = zabap2ui5_cl_asc_transfer=>get_info( ls_plan-tabname ).
          lv_message = zabap2ui5_cl_asc_transfer=>lock_table( ls_info ).
          IF lv_message IS NOT INITIAL.
            EXIT.
          ENDIF.
          INSERT ls_info INTO TABLE lt_locked.
        ENDLOOP.

        IF lv_message IS INITIAL.
          LOOP AT mt_plan INTO ls_plan.
            " asked again: the test run is a roundtrip ago
            IF zabap2ui5_cl_asc_auth=>check( action = zabap2ui5_if_asc_auth=>cs_action-table_import
                                         object = ls_plan-tabname ) = abap_false.
              lv_message = |You are not authorized to import into { ls_plan-tabname }|.
              EXIT.
            ENDIF.
            ls_done = zabap2ui5_cl_asc_transfer=>import_table( package          = ls_package
                                                           tabname          = ls_plan-tabname
                                                           mode             = ls_plan-mode
                                                           expected         = ls_plan
                                                           transport        = ms_transport
                                                           record_unchanged = mv_record_unchanged ).
            INSERT ls_done INTO TABLE lt_done.
          ENDLOOP.
        ENDIF.

      CATCH cx_root INTO lx_error.
        lv_message = lx_error->get_text( ).
    ENDTRY.

    " every table, or none
    IF lv_message IS INITIAL.
      COMMIT WORK AND WAIT.
    ELSE.
      ROLLBACK WORK.
    ENDIF.

    LOOP AT lt_locked INTO ls_info.
      zabap2ui5_cl_asc_transfer=>unlock_table( ls_info ).
    ENDLOOP.

    IF lv_message IS NOT INITIAL.
      client->message_box_display( text = |{ lv_message } - nothing was imported.|
                                   type = `error` ).
      RETURN.
    ENDIF.

    LOOP AT lt_done INTO ls_done.
      " a buffered table would answer with the old rows until the next
      " buffer synchronisation
      zabap2ui5_cl_utk_util_context=>db_reset_table_buffer( ls_done-tabname ).
      set_import_row( plan = ls_done
                      done = abap_true ).
    ENDLOOP.

    client->message_box_display( text = |{ lines( lt_done ) } tables imported: { get_totals_text( lt_done ) }.|
                                 type = `success` ).

    " another import of the package is a new one: a new test run and a new
    " backup, of the rows as they are now
    CLEAR: mt_plan, mv_backup_done, mv_confirm_token.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA page TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA tabs TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA content TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA bar TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA list TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA cells TYPE REF TO zabap2ui5_cl_ui5_view_builder.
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
              )->a( n = `title`          v = `Table Transfer`
              )->a( n = `navButtonPress` v = client->_event( `BACK` )
              )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).
    ENDIF.

    IF mv_check_authorized = abap_false.
      page->ele( `VBox`
          )->a( n = `class` v = `sapUiSmallMargin`
          )->tag( `MessageStrip`
              )->a( n = `text`     v = `You are not authorized to use the table transfer.`
              )->a( n = `type`     v = `Error`
              )->a( n = `showIcon` b = abap_true ).
    ELSE.

      tabs = page->ele( `IconTabBar`
          )->a( n = `selectedKey` v = client->_bind( mv_tab )
          )->a( n = `expandable`  b = abap_false
          )->ele( `items` ).

      content = tabs->ele( `IconTabFilter`
          )->a( n = `key`  v = cs_tab-export_tab
          )->a( n = `text` v = `Export`
          )->a( n = `icon` v = `sap-icon://download`
          )->ele( `VBox` ).

      content->tag( `MessageStrip`
          )->a( n = `text`     t = |The tables to export, one per line - ZTABLE, ZTABLE WHERE LAND1 = 'DE' for a part of | &&
                                   |its rows, or a pattern: ZTAB* stands for every transparent table whose name begins | &&
                                   |with ZTAB (* any characters, + one), -ZTAB_LOG leaves a table out again. Check | &&
                                   |lists the tables found. The package holds their rows of client { sy-mandt } of | &&
                                   |{ sy-sysid }, without the client column.|
          )->a( n = `type`     v = `Information`
          )->a( n = `showIcon` b = abap_true
          )->a( n = `class`    v = `sapUiSmallMarginBottom` ).

      content->tag( `TextArea`
          )->a( n = `value`       v = client->_bind( mv_tables )
          )->a( n = `rows`        v = `6`
          )->a( n = `width`       v = `100%`
          )->a( n = `placeholder` v = `Table names or patterns` ).

      bar = content->ele( `HBox`
          )->a( n = `alignItems` v = `Center`
          )->a( n = `wrap`       v = `Wrap`
          )->a( n = `class`      v = `sapUiSmallMarginTop` ).
      bar->tag( `Label`
          )->a( n = `text`  v = `Most rows per table`
          )->a( n = `class` v = `sapUiTinyMarginEnd` ).
      bar->tag( `Input`
          )->a( n = `value` v = client->_bind( mv_max_rows )
          )->a( n = `type`  v = `Number`
          )->a( n = `width` v = `8rem`
          )->a( n = `class` v = `sapUiSmallMarginEnd` ).
      bar->tag( `Button`
          )->a( n = `text`  v = `Check`
          )->a( n = `icon`  v = `sap-icon://survey`
          )->a( n = `press` v = client->_event( `EXPORT_CHECK` )
          )->a( n = `class` v = `sapUiTinyMarginEnd` ).
      bar->tag( `Button`
          )->a( n = `text`  v = `Export`
          )->a( n = `icon`  v = `sap-icon://download`
          )->a( n = `type`  v = `Emphasized`
          )->a( n = `press` v = client->_event( `EXPORT_RUN` )
          )->a( n = `class` v = `sapUiSmallMarginEnd` ).
      bar->tag( `Button`
          )->a( n = `text`  v = `Load Variant`
          )->a( n = `icon`  v = `sap-icon://download-from-cloud`
          )->a( n = `press` v = client->_event( `EXPORT_VAR_LOAD` )
          )->a( n = `class` v = `sapUiTinyMarginEnd` ).
      bar->tag( `Button`
          )->a( n = `text`  v = `Save Variant`
          )->a( n = `icon`  v = `sap-icon://save`
          )->a( n = `press` v = client->_event( `EXPORT_VAR_SAVE` ) ).

      list = content->ele( `Table`
          )->a( n = `class`      v = `sapUiSmallMarginTop`
          )->a( n = `noDataText` v = `Check lists the tables with their number of rows`
          )->a( n = `items`      v = client->_bind( mt_export ) ).

      list->ele( `columns`
          )->ele( `Column`
              )->tag( `Text`
                  )->a( n = `text` v = `Table`
          )->end(
          )->ele( `Column`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Condition`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `6rem`
              )->a( n = `hAlign`         v = `End`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Rows`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `16rem`
              )->a( n = `minScreenWidth` v = `Desktop`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Table Kind`
          )->end(
          )->ele( `Column`
              )->tag( `Text`
                  )->a( n = `text` v = `Status` ).

      list->ele( `items`
          )->ele( `ColumnListItem`
              )->ele( `cells`
                  )->tag( `ObjectIdentifier`
                      )->a( n = `title` v = `{TABNAME}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{CONDITION}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{ROW_COUNT}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{INFO}`
                  )->tag( `ObjectStatus`
                      )->a( n = `text`  v = `{STATUS}`
                      )->a( n = `state` v = `{STATE}` ).

      content = tabs->ele( `IconTabFilter`
          )->a( n = `key`  v = cs_tab-import_tab
          )->a( n = `text` v = `Import`
          )->a( n = `icon` v = `sap-icon://upload`
          )->ele( `VBox` ).

      IF mv_package IS INITIAL.
        content->tag( `MessageStrip`
            )->a( n = `text`     t = |Upload a package of the Export tab. Its tables are written into client { sy-mandt } | &&
                                     |of { sy-sysid } - after a test run, a backup and your confirmation.|
            )->a( n = `type`     v = `Information`
            )->a( n = `showIcon` b = abap_true
            )->a( n = `class`    v = `sapUiSmallMarginBottom` ).
        content->tag( `Button`
            )->a( n = `text`  v = `Upload Package`
            )->a( n = `icon`  v = `sap-icon://upload`
            )->a( n = `type`  v = `Emphasized`
            )->a( n = `press` v = client->_event( `IMPORT_UPLOAD` ) ).

      ELSE.

        content->tag( `MessageStrip`
            )->a( n = `text`     v = client->_bind( mv_package_text )
            )->a( n = `type`     v = `Information`
            )->a( n = `showIcon` b = abap_true
            )->a( n = `class`    v = `sapUiSmallMarginBottom` ).
        IF mv_block_text IS NOT INITIAL.
          content->tag( `MessageStrip`
              )->a( n = `text`     v = client->_bind( mv_block_text )
              )->a( n = `type`     v = `Error`
              )->a( n = `showIcon` b = abap_true
              )->a( n = `class`    v = `sapUiSmallMarginBottom` ).
        ENDIF.

        " the question of every first import: what happens to the rows the
        " table has already
        content->tag( `MessageStrip`
            )->a( n = `text`     t = `Mode, per table - what happens to the rows the table has already: Insert adds ` &&
                                     `the rows whose key is not in the table and leaves every existing row as it is. ` &&
                                     `Update also overwrites the rows whose key exists with the values of the ` &&
                                     `package (MODIFY). Replace also deletes the rows of the table that are not in ` &&
                                     `the package. The test run counts each, before anything is written.`
            )->a( n = `type`     v = `Information`
            )->a( n = `showIcon` b = abap_true
            )->a( n = `class`    v = `sapUiSmallMarginBottom` ).

        IF mv_check_cloud = abap_false.
          " shown with the switch, without a roundtrip
          content->tag( `MessageStrip`
              )->a( n = `text`     t = `Record unchanged rows: the rows of the package this table has already, with the ` &&
                                       `same values, are not written - but their keys are recorded on the transport ` &&
                                       `request as well, so the request carries every row of the package. Not the rows ` &&
                                       `Insert skips: the table keeps other values for them. The request gets larger, ` &&
                                       `and its import overwrites these rows in the systems that follow.`
              )->a( n = `type`     v = `Warning`
              )->a( n = `showIcon` b = abap_true
              )->a( n = `visible`  v = client->_bind( mv_record_unchanged )
              )->a( n = `class`    v = `sapUiSmallMarginBottom` ).
        ENDIF.

        list = content->ele( `Table`
            )->a( n = `items` v = client->_bind( mt_import ) ).

        bar = list->ele( `headerToolbar`
            )->ele( `OverflowToolbar` ).
        bar->tag( `Button`
            )->a( n = `text`  v = `Test Run`
            )->a( n = `icon`  v = `sap-icon://simulate`
            )->a( n = `press` v = client->_event( `IMPORT_TEST` ) ).
        bar->tag( `Button`
            )->a( n = `text`  v = `Download Backup`
            )->a( n = `icon`  v = `sap-icon://save`
            )->a( n = `press` v = client->_event( `IMPORT_BACKUP` ) ).
        bar->tag( `CheckBox`
            )->a( n = `text`     v = `Import without backup`
            )->a( n = `selected` v = client->_bind( mv_no_backup ) ).
        IF mv_check_cloud = abap_false.
          " ABAP Cloud records nothing on a transport request (README)
          lv_transport = `Transport Request`.
          IF ms_transport-transport IS NOT INITIAL.
            lv_transport = |Transport Request { ms_transport-transport }|.
          ENDIF.
          bar->tag( `Button`
              )->a( n = `text`  t = lv_transport
              )->a( n = `icon`  v = `sap-icon://shipping-status`
              )->a( n = `press` v = client->_event( `IMPORT_TRANSPORT` ) ).
          bar->tag( `CheckBox`
              )->a( n = `text`     v = `Import without transport request`
              )->a( n = `selected` v = client->_bind( mv_no_transport ) ).
          bar->tag( `CheckBox`
              )->a( n = `text`     v = `Record unchanged rows`
              )->a( n = `selected` v = client->_bind( mv_record_unchanged ) ).
        ENDIF.
        bar->tag( `ToolbarSpacer` ).
        bar->tag( `Button`
            )->a( n = `text`  v = `Other Package`
            )->a( n = `icon`  v = `sap-icon://upload`
            )->a( n = `press` v = client->_event( `IMPORT_UPLOAD` ) ).
        bar->tag( `Button`
            )->a( n = `text`  v = `Remove Package`
            )->a( n = `icon`  v = `sap-icon://decline`
            )->a( n = `press` v = client->_event( `IMPORT_CLEAR` ) ).
        bar->tag( `Button`
            )->a( n = `text`  v = `Import`
            )->a( n = `icon`  v = `sap-icon://database`
            )->a( n = `type`  v = `Emphasized`
            )->a( n = `press` v = client->_event( `IMPORT_RUN` ) ).

        " the table names the row and has no width; the counts and the test
        " run move under the row below a tablet, the mode - three buttons,
        " 18rem - below a desktop. The names of the modes are one word each:
        " popped in on a phone the three share some 300px, and "Insert +
        " update" was cut to "Insert + up...". The test run has 20rem, the
        " width of "0 new, 0 changed, 0 deleted, 7 unchanged", and the counts
        " 8rem with headers of two words: on OpenUI5 1.71 at 1280px the
        " result of the test run and "Rows in Package" (6rem) broke onto two
        " lines
        list->ele( `columns`
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Table`
            )->end(
            )->ele( `Column`
                )->a( n = `width`          v = `8rem`
                )->a( n = `hAlign`         v = `End`
                )->a( n = `minScreenWidth` v = `Tablet`
                )->a( n = `demandPopin`    b = abap_true
                )->tag( `Text`
                    )->a( n = `text` v = `Package Rows`
            )->end(
            )->ele( `Column`
                )->a( n = `width`          v = `8rem`
                )->a( n = `hAlign`         v = `End`
                )->a( n = `minScreenWidth` v = `Tablet`
                )->a( n = `demandPopin`    b = abap_true
                )->tag( `Text`
                    )->a( n = `text` v = `Table Rows`
            )->end(
            )->ele( `Column`
                )->a( n = `width`          v = `18rem`
                )->a( n = `minScreenWidth` v = `Desktop`
                )->a( n = `demandPopin`    b = abap_true
                )->tag( `Text`
                    )->a( n = `text` v = `Mode`
            )->end(
            )->ele( `Column`
                )->a( n = `width`          v = `20rem`
                )->a( n = `minScreenWidth` v = `Tablet`
                )->a( n = `demandPopin`    b = abap_true
                )->tag( `Text`
                    )->a( n = `text` v = `Test Run`
            )->end(
            )->ele( `Column`
                )->a( n = `width` v = `8rem`
                )->tag( `Text`
                    )->a( n = `text` v = `Status` ).

        cells = list->ele( `items`
            )->ele( `ColumnListItem`
                )->a( n = `vAlign` v = `Middle`
                )->ele( `cells` ).
        cells->tag( `ObjectIdentifier`
            )->a( n = `title` v = `{TABNAME}` ).
        cells->tag( `Text`
            )->a( n = `text` v = `{ROWS_FILE}` ).
        cells->tag( `Text`
            )->a( n = `text` v = `{ROWS_DB}` ).
        " a change of the mode is tested at once: what the list says is always
        " what the mode chosen would do
        cells->ele( `SegmentedButton`
            )->a( n = `selectedKey`     v = `{MODE}`
            )->a( n = `width`           v = `100%`
            )->a( n = `selectionChange` v = client->_event( `IMPORT_TEST` )
            )->ele( `items`
                )->tag( `SegmentedButtonItem`
                    )->a( n = `key`  v = zabap2ui5_cl_asc_transfer=>cs_mode-insert_new
                    )->a( n = `text` v = `Insert`
                )->tag( `SegmentedButtonItem`
                    )->a( n = `key`  v = zabap2ui5_cl_asc_transfer=>cs_mode-upsert
                    )->a( n = `text` v = `Update`
                )->tag( `SegmentedButtonItem`
                    )->a( n = `key`  v = zabap2ui5_cl_asc_transfer=>cs_mode-replace_all
                    )->a( n = `text` v = `Replace` ).
        cells->ele( `VBox`
            )->tag( `Text`
                )->a( n = `text` v = `{RESULT}`
            )->tag( `Text`
                )->a( n = `text` v = `{MESSAGE}` ).
        cells->tag( `ObjectStatus`
            )->a( n = `text`  v = `{STATUS}`
            )->a( n = `state` v = `{STATE}` ).

      ENDIF.

    ENDIF.

    IF mo_parent_view IS BOUND.
      mv_view_display = abap_true.
    ELSE.
      client->view_display( view->stringify( ) ).
    ENDIF.

  ENDMETHOD.

ENDCLASS.
