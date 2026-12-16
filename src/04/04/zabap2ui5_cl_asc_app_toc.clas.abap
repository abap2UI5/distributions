"! Transport of copies: create, release and import a transport of copies of
"! a request with one click - per row, or for every selected row at once.
"!
"! A port of the abap2UI5 app zcl_zabap_toc_ui5 of
"! abap2UI5-addons/fork-abapToC, the fork of abapToC by Marcin Kaszuba:
"! https://github.com/Kaszub09/abapToC (MIT licence, Copyright (c) 2023
"! Marcin Kaszuba). The transport logic runs on the utilities of ui-toolkit
"! (z2ui5_cl_utk_util_context=>tr_*) instead of zcl_zabap_toc: create is
"! tr_create of type T and tr_copy_objects, release tr_release, import
"! tr_import into every system of tr_get_target_systems( ) - through the RFC
"! destination of the same name as the system, as the fork calls its
"! function module there -, the status tr_check_status. The description of
"! the new request is z2ui5_cl_asc_toc_descr; a custom one is asked with
"! z2ui5_cl_utk_pop_textedit.
"!
"! Standard ABAP only - there are no transports of copies on ABAP Cloud.
"! The list needs z2ui5_if_asc_auth=&gt;cs_action-toc_display, every action
"! toc_create for the request it copies.
"!
"! Start with ?app_start=z2ui5_cl_asc_app_toc. Embedded like
"! z2ui5_cl_asc_app_maint (mo_parent_view, mv_view_display).
CLASS zabap2ui5_cl_asc_app_toc DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zabap2ui5_if_app.

    CONSTANTS:
      BEGIN OF cs_action,
        create         TYPE string VALUE `TOC_C`,
        create_release TYPE string VALUE `TOC_CR`,
        create_import  TYPE string VALUE `TOC_CRI`,
      END OF cs_action.

    TYPES:
      "! the select-options - read with tr_get_requests
      BEGIN OF ty_s_sel,
        trkorr TYPE string,
        owner  TYPE string,
        text   TYPE string,
      END OF ty_s_sel.

    TYPES:
      "! the options of the selection screen of the fork
      BEGIN OF ty_s_option,
        "! a target system or transport group instead of the request's own
        target_system    TYPE string,
        include_released TYPE abap_bool,
        include_tocs     TYPE abap_bool,
        include_subs     TYPE abap_bool,
        "! z2ui5_cl_asc_toc_descr=&gt;cs_mode as text: 0 ToC, 1 original, 2 custom
        desc_mode        TYPE string,
        "! custom: `#n` behind the text
        use_counter      TYPE abap_bool,
        "! custom: ask before every copy, not only the first one of a request
        ask_each         TYPE abap_bool,
        ignore_version   TYPE abap_bool,
        max_wait_sec     TYPE i,
      END OF ty_s_option.

    TYPES:
      BEGIN OF ty_s_row,
        selkz          TYPE abap_bool,
        released_text  TYPE string,
        main_transport TYPE string,
        transport      TYPE string,
        type           TYPE string,
        target_system  TYPE string,
        owner          TYPE string,
        creation_date  TYPE d,
        description    TYPE string,
        toc_number     TYPE string,
        toc_status     TYPE string,
        "! None, Success, Warning, Error, Information
        highlight      TYPE string,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

    "! the embedding: set by the app, the embedder displays its view again
    "! and clears it
    DATA mv_view_display TYPE abap_bool. " abap2ui5lint-disable-line unbound-public-attribute -- the embedding contract: read by an embedder
    "! the embedding: the node this app renders into - set by the embedder
    "! before every main( ); unbound, the app displays a view of its own
    DATA mo_parent_view TYPE REF TO zabap2ui5_cl_ui5_view_builder. " abap2ui5lint-disable-line nonserializable-attribute -- set by the embedder each roundtrip

    DATA mo_filter TYPE REF TO zabap2ui5_cl_utk_var_filter.
    DATA ms_option TYPE ty_s_option.
    DATA mt_row    TYPE ty_t_row.

    "! the rows of tr_get_requests as the fork lists them: a request and its
    "! tasks together, newest request first; a task without a target of its
    "! own shows the one of its request
    CLASS-METHODS rows_by_requests
      IMPORTING
        val           TYPE zabap2ui5_cl_utk_util_context=>ty_t_tr_header
      RETURNING
        VALUE(result) TYPE ty_t_row.

    "! the highlight of an import return code of tp: 0 ok, 4 warnings
    CLASS-METHODS highlight_by_rc
      IMPORTING
        rc            TYPE i
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO zabap2ui5_if_client.
    DATA mv_check_authorized TYPE abap_bool.
    DATA mv_check_cloud TYPE abap_bool.
    DATA mo_descr TYPE REF TO zabap2ui5_cl_asc_toc_descr.

    TYPES:
      BEGIN OF ty_s_pending,
        action    TYPE string,
        transport TYPE string,
      END OF ty_s_pending.
    TYPES ty_t_pending TYPE STANDARD TABLE OF ty_s_pending WITH DEFAULT KEY.

    "! the actions still to run - one row at a time; a custom description
    "! stops the queue until the user answered the text popup
    DATA mt_pending TYPE ty_t_pending.

    METHODS on_init.
    METHODS on_event.
    METHODS on_navigated.
    METHODS on_search.

    "! queue the action for the transports and run the queue
    METHODS queue_action
      IMPORTING
        !action    TYPE string
        transports TYPE string_table.

    "! runs the queue until it is empty or the user is to be asked first
    METHODS run_queue.

    METHODS execute_action
      IMPORTING
        !action TYPE string
        !row    TYPE REF TO ty_s_row.

    "! imports toc into every system of the target - raises with the
    "! systems imported so far and the one that failed
    METHODS import
      IMPORTING
        toc           TYPE string
        target_system TYPE string
      RETURNING
        VALUE(result) TYPE i.

    METHODS on_status.
    METHODS view_display.

  PRIVATE SECTION.
ENDCLASS.


CLASS zabap2ui5_cl_asc_app_toc IMPLEMENTATION.

  METHOD rows_by_requests.

    TYPES:
      BEGIN OF ty_s_sort,
        main_date TYPE d,
        row       TYPE ty_s_row,
      END OF ty_s_sort.
    DATA lt_sort TYPE STANDARD TABLE OF ty_s_sort WITH DEFAULT KEY.
    DATA ls_sort TYPE ty_s_sort.
    DATA ls_req TYPE zabap2ui5_cl_utk_util_context=>ty_s_tr_header.
    DATA ls_parent TYPE zabap2ui5_cl_utk_util_context=>ty_s_tr_header.

    LOOP AT val INTO ls_req.
      CLEAR ls_sort.
      ls_sort-row-transport     = ls_req-trkorr.
      ls_sort-row-type          = ls_req-type.
      ls_sort-row-owner         = ls_req-owner.
      ls_sort-row-creation_date = ls_req-date.
      ls_sort-row-description   = ls_req-description.
      ls_sort-row-target_system = ls_req-target.
      ls_sort-row-highlight     = `None`.
      IF ls_req-status = `D` OR ls_req-status = `L`.
        ls_sort-row-released_text = `Open`.
      ELSE.
        ls_sort-row-released_text = `Released`.
      ENDIF.
      ls_sort-main_date = ls_req-date.
      ls_sort-row-main_transport = ls_req-trkorr.
      IF ls_req-parent IS NOT INITIAL.
        ls_sort-row-main_transport = ls_req-parent.
        READ TABLE val INTO ls_parent WITH KEY trkorr = ls_req-parent.
        IF sy-subrc = 0.
          ls_sort-main_date = ls_parent-date.
          IF ls_sort-row-target_system IS INITIAL.
            ls_sort-row-target_system = ls_parent-target.
          ENDIF.
        ENDIF.
      ENDIF.
      INSERT ls_sort INTO TABLE lt_sort.
    ENDLOOP.

    " the order the report's ALV sorts in: a request's tasks stay together
    " under it, the newest request first
    SORT lt_sort BY main_date DESCENDING
                    row-main_transport ASCENDING
                    row-type ASCENDING
                    row-creation_date DESCENDING.

    LOOP AT lt_sort INTO ls_sort.
      INSERT ls_sort-row INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD highlight_by_rc.

    CASE rc.
      WHEN 0.
        result = `Success`.
      WHEN 4.
        result = `Warning`.
      WHEN OTHERS.
        result = `Error`.
    ENDCASE.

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

    DATA ls_sel TYPE ty_s_sel.
    DATA ls_variant TYPE zabap2ui5_cl_utk_var_db=>ty_s_db.
    FIELD-SYMBOLS <filter> TYPE zabap2ui5_cl_utk_util_context=>ty_s_filter_multi.
    DATA temp1 TYPE zabap2ui5_cl_utk_var_filter=>ty_t_label.
    DATA temp2 LIKE LINE OF temp1.

    mv_check_cloud = zabap2ui5_cl_utk_util_context=>check_abap_cloud( ).
    IF mv_check_cloud = abap_false.
      mv_check_authorized = zabap2ui5_cl_asc_auth=>check( zabap2ui5_if_asc_auth=>cs_action-toc_display ).
    ENDIF.

    " the defaults of the fork's selection screen
    ms_option-max_wait_sec   = 30.
    ms_option-ignore_version = abap_true.
    ms_option-desc_mode      = `0`.

    ls_variant-handle01 = `ZASC_TOC`.
    " the Name column of the select-options: a label, the field under it
    CLEAR temp1.
    temp2-name = `TRKORR`.
    temp2-label = `Request`.
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `OWNER`.
    temp2-label = `Owner`.
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `TEXT`.
    temp2-label = `Description`.
    INSERT temp2 INTO TABLE temp1.
    mo_filter = zabap2ui5_cl_utk_var_filter=>factory_by_data( val       = ls_sel
                                                          s_variant = ls_variant
                                                          t_label   = temp1 ).
    mo_filter->ms_result-tab_name = `Requests`.

    " the own requests, as the report proposes - unless a default variant
    " says otherwise
    READ TABLE mo_filter->ms_result-t_filter WITH KEY name = `OWNER` ASSIGNING <filter>.
    IF sy-subrc = 0 AND <filter>-t_range IS INITIAL.
      <filter>-t_range = zabap2ui5_cl_asc_sel=>range_by_input( zabap2ui5_cl_utk_util_context=>sy_get( )-uname ).
      <filter>-t_token = zabap2ui5_cl_utk_util_context=>filter_get_token_t_by_range_t( <filter>-t_range ).
    ENDIF.

    view_display( ).

  ENDMETHOD.

  METHOD on_event.

    DATA lt_transport TYPE string_table.
    DATA ls_row TYPE ty_s_row.

    IF mv_check_authorized = abap_false.
      IF client->get_event( ) = `BACK`.
        client->nav_app_leave( ).
      ENDIF.
      RETURN.
    ENDIF.

    CASE client->get_event( ).

      WHEN `SEARCH`.
        on_search( ).

      WHEN `RESET`.
        CLEAR: mt_row, mt_pending.

      WHEN `TOC_C` OR `TOC_CR` OR `TOC_CRI`.
        " one row: the event argument names it
        INSERT client->get_event_arg( ) INTO TABLE lt_transport.
        queue_action( action     = client->get_event( )
                      transports = lt_transport ).

      WHEN `MASS_C` OR `MASS_CR` OR `MASS_CRI`.
        " the selected rows - the selection is all the browser decides
        LOOP AT mt_row INTO ls_row WHERE selkz = abap_true.
          INSERT ls_row-transport INTO TABLE lt_transport.
        ENDLOOP.
        IF lt_transport IS INITIAL.
          client->message_toast_display( `Select the requests first` ).
          RETURN.
        ENDIF.
        queue_action( action     = |TOC_{ substring_after( val = client->get_event( )
                                                             sub = `_` ) }|
                      transports = lt_transport ).

      WHEN `STATUS`.
        on_status( ).

      WHEN `BACK`.
        client->nav_app_leave( ).
        RETURN.

    ENDCASE.

    view_display( ).

  ENDMETHOD.

  METHOD on_navigated.

    DATA lo_text TYPE REF TO zabap2ui5_cl_utk_pop_textedit.
    DATA ls_pending TYPE ty_s_pending.

    " back from the text popup: the description for the first row queued
    TRY.
        lo_text ?= client->get_app_prev( ).
      CATCH cx_sy_move_cast_error.
        CLEAR lo_text.
    ENDTRY.

    IF lo_text IS BOUND AND mt_pending IS NOT INITIAL.
      READ TABLE mt_pending INTO ls_pending INDEX 1.
      IF lo_text->check_confirmed( ) = abap_true.
        mo_descr->set_custom( transport   = ls_pending-transport
                              description = lo_text->value_string( )
                              use_counter = ms_option-use_counter
                              ask_user    = ms_option-ask_each ).
        run_queue( ).
      ELSE.
        " cancelled: this row and the rows queued after it are dropped
        CLEAR mt_pending.
        client->message_toast_display( `Cancelled` ).
      ENDIF.
    ENDIF.

    view_display( ).

  ENDMETHOD.

  METHOD on_search.

    DATA lt_filter TYPE zabap2ui5_cl_utk_util_context=>ty_t_filter_multi.
    DATA lt_req TYPE zabap2ui5_cl_utk_util_context=>ty_t_tr_header.

    lt_filter = mo_filter->ms_result-t_filter.
    lt_req = zabap2ui5_cl_utk_util_context=>tr_get_requests(
                 t_trkorr      = zabap2ui5_cl_asc_sel=>range( filter = lt_filter
                                                          name   = `TRKORR` )
                 t_owner       = zabap2ui5_cl_asc_sel=>range( filter = lt_filter
                                                          name   = `OWNER` )
                 t_text        = zabap2ui5_cl_asc_sel=>range( filter = lt_filter
                                                          name   = `TEXT` )
                 with_released = ms_option-include_released
                 with_tasks    = ms_option-include_subs
                 with_copies   = ms_option-include_tocs ).
    mt_row = rows_by_requests( lt_req ).
    CLEAR mt_pending.

    IF mt_row IS INITIAL.
      client->message_toast_display( `No transports match the selection` ).
    ENDIF.

  ENDMETHOD.

  METHOD queue_action.

    DATA ls_pending TYPE ty_s_pending.
    DATA lv_transport TYPE string.
    DATA lv_mode TYPE i.

    " a mode changed since the last copy starts the descriptions afresh
    lv_mode = ms_option-desc_mode.
    IF mo_descr IS NOT BOUND OR mo_descr->get_mode( ) <> lv_mode.
      CREATE OBJECT mo_descr EXPORTING mode = lv_mode.
    ENDIF.

    CLEAR mt_pending.
    LOOP AT transports INTO lv_transport.
      IF zabap2ui5_cl_asc_auth=>check( action = zabap2ui5_if_asc_auth=>cs_action-toc_create
                                   object = lv_transport ) = abap_false.
        client->message_box_display( text = |You are not authorized to copy { lv_transport }.|
                                     type = `error` ).
        CLEAR mt_pending.
        RETURN.
      ENDIF.
      ls_pending-action    = action.
      ls_pending-transport = lv_transport.
      INSERT ls_pending INTO TABLE mt_pending.
    ENDLOOP.

    run_queue( ).

  ENDMETHOD.

  METHOD run_queue.

    DATA ls_pending TYPE ty_s_pending.
    DATA lr_row TYPE REF TO ty_s_row.

    WHILE mt_pending IS NOT INITIAL.
      READ TABLE mt_pending INTO ls_pending INDEX 1.

      READ TABLE mt_row REFERENCE INTO lr_row WITH KEY transport = ls_pending-transport.
      IF sy-subrc <> 0.
        DELETE mt_pending INDEX 1.
        CONTINUE.
      ENDIF.

      " a custom description is asked before the copy - the queue goes on
      " when the popup returns (on_navigated)
      IF mo_descr->check_ask_user( ls_pending-transport ) = abap_true.
        client->nav_app_call( zabap2ui5_cl_utk_pop_textedit=>factory(
            i_textarea       = lr_row->description
            i_title          = |Description of the transport of copies of { ls_pending-transport }|
            i_check_editable = abap_true ) ).
        RETURN.
      ENDIF.

      DELETE mt_pending INDEX 1.
      execute_action( action = ls_pending-action
                      row    = lr_row ).
    ENDWHILE.

  ENDMETHOD.

  METHOD execute_action.

    DATA lv_target TYPE string.
    DATA lv_text TYPE string.
    DATA lv_rc TYPE i.
    DATA lx_error TYPE REF TO cx_root.

    IF ms_option-target_system IS INITIAL.
      lv_target = row->target_system.
    ELSE.
      lv_target = to_upper( ms_option-target_system ).
    ENDIF.

    CLEAR: row->highlight, row->toc_status, row->toc_number.

    TRY.
        lv_text = mo_descr->get_description( transport = row->transport
                                             original  = row->description ).
        " E07T-AS4TEXT has 60 characters
        IF strlen( lv_text ) > 60.
          lv_text = substring( val = lv_text
                               len = 60 ).
        ENDIF.

        row->toc_number = zabap2ui5_cl_utk_util_context=>tr_create( text   = lv_text
                                                                target = lv_target
                                                                type   = `T` ).
        zabap2ui5_cl_utk_util_context=>tr_copy_objects( source      = row->transport
                                                    destination = row->toc_number ).
        row->toc_status = `Created`.
        row->highlight  = `Success`.

        IF action = cs_action-create_release OR action = cs_action-create_import.
          zabap2ui5_cl_utk_util_context=>tr_release( row->toc_number ).
          row->toc_status = `Created + Released`.
        ENDIF.

        IF action = cs_action-create_import.
          lv_rc = import( toc           = row->toc_number
                          target_system = lv_target ).
          row->toc_status = |Imported (rc={ lv_rc })|.
          row->highlight  = highlight_by_rc( lv_rc ).
        ENDIF.

      CATCH cx_root INTO lx_error.
        row->toc_status = |{ row->toc_status } { lx_error->get_text( ) }|.
        CONDENSE row->toc_status.
        row->highlight = `Error`.
    ENDTRY.

    client->message_toast_display( |{ row->transport }: { row->toc_status }| ).

  ENDMETHOD.

  METHOD import.

    DATA lt_system TYPE string_table.
    DATA lv_system TYPE string.
    DATA lv_rc TYPE i.
    DATA lv_done TYPE string.

    lt_system = zabap2ui5_cl_utk_util_context=>tr_get_target_systems( target_system ).
    IF lt_system IS INITIAL.
      RAISE EXCEPTION TYPE zabap2ui5_cx_utk_util_error
        EXPORTING
          val = |No target system for { target_system }|.
    ENDIF.

    LOOP AT lt_system INTO lv_system.
      " the fork calls its import module through an RFC destination named
      " like the target - SYSTEM or SYSTEM.CLIENT
      lv_rc = zabap2ui5_cl_utk_util_context=>tr_import( trkorr           = toc
                                                    target_system    = lv_system
                                                    ignore_version   = ms_option-ignore_version
                                                    destination      = lv_system
                                                    max_wait_seconds = ms_option-max_wait_sec ).
      IF lv_rc <> 0 AND lv_rc <> 4.
        RAISE EXCEPTION TYPE zabap2ui5_cx_utk_util_error
          EXPORTING
            val = |{ lv_done } Import error at { lv_system } - rc { lv_rc }|.
      ENDIF.
      lv_done = |{ lv_done } Unpacked in { lv_system }.|.
      IF lv_rc > result.
        result = lv_rc.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD on_status.

    DATA lr_row TYPE REF TO ty_s_row.
    DATA lt_system TYPE string_table.
    DATA lv_system TYPE string.
    DATA lv_name TYPE string.
    DATA lv_imported TYPE abap_bool.
    DATA lv_rc TYPE i.
    DATA lv_text TYPE string.
    DATA lv_worst TYPE i.
    DATA lv_missing TYPE abap_bool.
    DATA lx_error TYPE REF TO cx_root.

    READ TABLE mt_row REFERENCE INTO lr_row WITH KEY transport = client->get_event_arg( ).
    IF sy-subrc <> 0 OR lr_row->toc_number IS INITIAL.
      RETURN.
    ENDIF.

    TRY.
        IF ms_option-target_system IS INITIAL.
          lt_system = zabap2ui5_cl_utk_util_context=>tr_get_target_systems( lr_row->target_system ).
        ELSE.
          lt_system = zabap2ui5_cl_utk_util_context=>tr_get_target_systems( to_upper( ms_option-target_system ) ).
        ENDIF.
        CLEAR lr_row->toc_status.
        LOOP AT lt_system INTO lv_system.
          " the transport log knows the system, not its client
          SPLIT lv_system AT `.` INTO lv_name lv_text.
          zabap2ui5_cl_utk_util_context=>tr_check_status( EXPORTING trkorr   = lr_row->toc_number
                                                                system   = lv_name
                                                      IMPORTING imported = lv_imported
                                                                rc       = lv_rc ).
          IF lv_imported = abap_true.
            lv_text = |{ lv_name }: imported (rc={ lv_rc })|.
            IF lv_rc > lv_worst.
              lv_worst = lv_rc.
            ENDIF.
          ELSE.
            lv_text = |{ lv_name }: not imported|.
            lv_missing = abap_true.
          ENDIF.
          IF lr_row->toc_status IS INITIAL.
            lr_row->toc_status = lv_text.
          ELSE.
            lr_row->toc_status = |{ lr_row->toc_status }, { lv_text }|.
          ENDIF.
        ENDLOOP.
        IF lv_missing = abap_true.
          lr_row->highlight = `Information`.
        ELSE.
          lr_row->highlight = highlight_by_rc( lv_worst ).
        ENDIF.

      CATCH cx_root INTO lx_error.
        lr_row->toc_status = lx_error->get_text( ).
        lr_row->highlight  = `Error`.
    ENDTRY.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA page TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA content TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA form TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA list TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA toolbar TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA cells TYPE REF TO zabap2ui5_cl_ui5_view_builder.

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
              )->a( n = `title`          v = `Transport of Copies`
              )->a( n = `navButtonPress` v = client->_event( `BACK` )
              )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).
    ENDIF.

    content = page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin` ).

    IF mv_check_cloud = abap_true.
      content->tag( `MessageStrip`
          )->a( n = `text`     v = `Transports of copies are not available on ABAP Cloud.`
          )->a( n = `type`     v = `Warning`
          )->a( n = `showIcon` b = abap_true ).
    ELSEIF mv_check_authorized = abap_false.
      content->tag( `MessageStrip`
          )->a( n = `text`     v = `You are not authorized for transports of copies (transaction SE01).`
          )->a( n = `type`     v = `Error`
          )->a( n = `showIcon` b = abap_true ).
    ELSE.

      mo_filter->set_output( client = client
                             view   = content ).

      " plain sap.m: embedded, the root of the embedder's view declares the
      " namespaces, and it need not know sap.ui.layout.form
      form = content->ele( `Panel`
          )->a( n = `headerText` v = `Options`
          )->a( n = `expandable` b = abap_true
          )->a( n = `expanded`   b = abap_true
          )->ele( `HBox`
              )->a( n = `wrap` v = `Wrap` ).

      form->ele( `VBox`
          )->a( n = `class` v = `sapUiSmallMarginEnd`
          )->tag( `Label`
              )->a( n = `text` v = `Target System / Group`
          )->tag( `Input`
              )->a( n = `value`       v = client->_bind( ms_option-target_system )
              )->a( n = `width`       v = `16rem`
              )->a( n = `placeholder` v = `own target, or Q01 or /GROUP/` ).
      form->ele( `VBox`
          )->a( n = `class` v = `sapUiSmallMarginEnd`
          )->tag( `Label`
              )->a( n = `text` v = `Include`
          )->tag( `CheckBox`
              )->a( n = `text`     v = `Released requests`
              )->a( n = `selected` v = client->_bind( ms_option-include_released )
          )->tag( `CheckBox`
              )->a( n = `text`     v = `Transports of copies`
              )->a( n = `selected` v = client->_bind( ms_option-include_tocs )
          )->tag( `CheckBox`
              )->a( n = `text`     v = `Tasks`
              )->a( n = `selected` v = client->_bind( ms_option-include_subs ) ).
      " a width per item of the segmented button: left alone the three share
      " the space evenly and the text of the widest is cut off ("ToC + r...")
      form->ele( `VBox`
          )->a( n = `class` v = `sapUiSmallMarginEnd`
          )->tag( `Label`
              )->a( n = `text` v = `Description`
          )->ele( `SegmentedButton`
              )->a( n = `selectedKey` v = client->_bind( ms_option-desc_mode )
              )->ele( `items`
                  )->tag( `SegmentedButtonItem`
                      )->a( n = `key`   v = `0`
                      )->a( n = `text`  v = `ToC + request`
                      )->a( n = `width` v = `8.5rem`
                  )->tag( `SegmentedButtonItem`
                      )->a( n = `key`   v = `1`
                      )->a( n = `text`  v = `Original`
                      )->a( n = `width` v = `5.5rem`
                  )->tag( `SegmentedButtonItem`
                      )->a( n = `key`   v = `2`
                      )->a( n = `text`  v = `Custom`
                      )->a( n = `width` v = `5.5rem`
                  )->end(
              )->end(
          )->tag( `CheckBox`
              )->a( n = `text`     v = `Custom: number the copies (#n)`
              )->a( n = `selected` v = client->_bind( ms_option-use_counter )
          )->tag( `CheckBox`
              )->a( n = `text`     v = `Custom: ask for every copy`
              )->a( n = `selected` v = client->_bind( ms_option-ask_each ) ).
      form->ele( `VBox`
          )->tag( `Label`
              )->a( n = `text` v = `Import: wait for the queue (seconds)`
          )->tag( `Input`
              )->a( n = `value` v = client->_bind( ms_option-max_wait_sec )
              )->a( n = `type`  v = `Number`
              )->a( n = `width` v = `8rem`
          )->tag( `CheckBox`
              )->a( n = `text`     v = `Ignore version`
              )->a( n = `selected` v = client->_bind( ms_option-ignore_version ) ).

      list = content->ele( `Table`
          )->a( n = `growing`          b = abap_true
          )->a( n = `growingThreshold` v = `100`
          )->a( n = `mode`             v = `MultiSelect`
          )->a( n = `noDataText`       v = `No requests - choose a selection and press Search`
          )->a( n = `items`            v = client->_bind( mt_row ) ).

      toolbar = list->ele( `headerToolbar`
          )->ele( `OverflowToolbar` ).
      toolbar->tag( `Title`
          )->a( n = `text` v = `Requests` ).
      toolbar->tag( `ToolbarSpacer` ).
      toolbar->tag( `Button`
          )->a( n = `text`  v = `Search`
          )->a( n = `icon`  v = `sap-icon://search`
          )->a( n = `type`  v = `Emphasized`
          )->a( n = `press` v = client->_event( `SEARCH` ) ).
      toolbar->tag( `Button`
          )->a( n = `text`  v = `Clear`
          )->a( n = `icon`  v = `sap-icon://eraser`
          )->a( n = `press` v = client->_event( `RESET` ) ).
      toolbar->tag( `Button`
          )->a( n = `text`  v = `Create for Selected`
          )->a( n = `press` v = client->_event( `MASS_C` ) ).
      toolbar->tag( `Button`
          )->a( n = `text`  v = `+ Release`
          )->a( n = `press` v = client->_event( `MASS_CR` ) ).
      toolbar->tag( `Button`
          )->a( n = `text`  v = `+ Import`
          )->a( n = `press` v = client->_event( `MASS_CRI` ) ).

      list->ele( `columns`
          )->ele( `Column`
              )->a( n = `width`          v = `5rem`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Status`
          )->end(
          )->ele( `Column`
              )->a( n = `width` v = `8rem`
              )->tag( `Text`
                  )->a( n = `text` v = `Request`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `4rem`
              )->a( n = `minScreenWidth` v = `Desktop`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Type`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `5rem`
              )->a( n = `minScreenWidth` v = `Desktop`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Target`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `8rem`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Owner`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `7rem`
              )->a( n = `minScreenWidth` v = `Desktop`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Created`
          )->end(
          )->ele( `Column`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Description`
          )->end(
          )->ele( `Column`
              )->a( n = `width` v = `8.5rem`
              )->tag( `Text`
                  )->a( n = `text` v = `Copy`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `11rem`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `New ToC / Result` ).

      cells = list->ele( `items`
          )->ele( `ColumnListItem`
              )->a( n = `selected`  v = `{SELKZ}`
              )->a( n = `highlight` v = `{HIGHLIGHT}`
              )->ele( `cells` ).
      cells->tag( `Text`
          )->a( n = `text` v = `{RELEASED_TEXT}` ).
      cells->tag( `Text`
          )->a( n = `text` v = `{TRANSPORT}` ).
      cells->tag( `Text`
          )->a( n = `text` v = `{TYPE}` ).
      cells->tag( `Text`
          )->a( n = `text` v = `{TARGET_SYSTEM}` ).
      cells->tag( `Text`
          )->a( n = `text` v = `{OWNER}` ).
      cells->tag( `Text`
          )->a( n = `text` v = `{CREATION_DATE}` ).
      cells->tag( `Text`
          )->a( n = `text` v = `{DESCRIPTION}` ).
      " the three hotspot columns of the report
      cells->ele( `HBox`
          )->tag( `Button`
              )->a( n = `icon`    v = `sap-icon://create`
              )->a( n = `tooltip` v = `Create ToC`
              )->a( n = `type`    v = `Transparent`
              )->a( n = `press`   v = client->_event( val = `TOC_C`
                                                      arg = `${TRANSPORT}` )
          )->tag( `Button`
              )->a( n = `icon`    v = `sap-icon://activate`
              )->a( n = `tooltip` v = `Create + Release ToC`
              )->a( n = `type`    v = `Transparent`
              )->a( n = `press`   v = client->_event( val = `TOC_CR`
                                                      arg = `${TRANSPORT}` )
          )->tag( `Button`
              )->a( n = `icon`    v = `sap-icon://process`
              )->a( n = `tooltip` v = `Create + Release + Import ToC`
              )->a( n = `type`    v = `Transparent`
              )->a( n = `press`   v = client->_event( val = `TOC_CRI`
                                                      arg = `${TRANSPORT}` ) ).
      " the copy and what became of it in one cell: a column of its own for
      " the result took a share of the page from the description while it
      " stood empty for every request nothing was done with
      cells->ele( `VBox`
          )->ele( `HBox`
              )->a( n = `alignItems` v = `Center`
              )->tag( `Text`
                  )->a( n = `text` v = `{TOC_NUMBER}`
              )->tag( `Button`
                  )->a( n = `icon`    v = `sap-icon://status-in-process`
                  )->a( n = `tooltip` v = `Import status in the target systems`
                  )->a( n = `type`    v = `Transparent`
                  )->a( n = `visible` v = `{= !!${TOC_NUMBER} }`
                  )->a( n = `press`   v = client->_event( val = `STATUS`
                                                          arg = `${TRANSPORT}` )
          )->end(
          )->tag( `Text`
              )->a( n = `text` v = `{TOC_STATUS}` ).

    ENDIF.

    IF mo_parent_view IS BOUND.
      mv_view_display = abap_true.
    ELSE.
      client->view_display( view->stringify( ) ).
    ENDIF.

  ENDMETHOD.

ENDCLASS.
