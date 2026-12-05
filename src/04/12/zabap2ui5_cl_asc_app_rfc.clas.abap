"! The tRFC and qRFC monitor - what SM58, SMQ1 and SMQ2 show in SAP GUI: the
"! transactional RFC calls that are not through (recorded and not yet sent,
"! or failed), the outbound queues and the inbound queues with their status
"! and number of entries. A row chosen shows all its fields. Read-only:
"! nothing is restarted, reprocessed or deleted. Standard ABAP only.
"!
"! The data comes from z2ui5_cl_utk_util_context=&gt;trfc_search,
"! qrfc_out_get_overview and qrfc_in_get_overview. A queue overview takes
"! one generic queue name: a select-option of one value or pattern goes to
"! the method, everything else is applied to what it returned.
"!
"! Start with ?app_start=z2ui5_cl_asc_app_rfc. Embedded like
"! z2ui5_cl_asc_app_maint (mo_parent_view, mv_view_display).
CLASS zabap2ui5_cl_asc_app_rfc DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zabap2ui5_if_app.

    CONSTANTS:
      "! what the list shows
      BEGIN OF cs_mode,
        trfc TYPE string VALUE `TRFC`,
        qout TYPE string VALUE `QOUT`,
        qin  TYPE string VALUE `QIN`,
      END OF cs_mode.

    TYPES:
      "! the select-options: destination, function, status and user select
      "! the tRFC calls; queue, destination (outbound) and status the queues
      BEGIN OF ty_s_sel,
        dest     TYPE string,
        function TYPE string,
        status   TYPE string,
        user     TYPE string,
        queue    TYPE string,
      END OF ty_s_sel.

    TYPES:
      "! a tRFC call
      BEGIN OF ty_s_row,
        "! the position in the list - the browser names a row by it
        row_id     TYPE string,
        tid        TYPE string,
        luw_count  TYPE string,
        dest       TYPE string,
        function   TYPE string,
        status     TYPE string,
        "! the ValueState of the status
        state      TYPE string,
        error_text TYPE string,
        user       TYPE string,
        "! date and time of the call
        called     TYPE string,
        retries    TYPE string,
        tcode      TYPE string,
        host       TYPE string,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

    TYPES:
      "! a qRFC queue
      BEGIN OF ty_s_queue,
        row_id  TYPE string,
        client  TYPE string,
        qname   TYPE string,
        dest    TYPE string,
        qstate  TYPE string,
        state   TYPE string,
        qdeep   TYPE string,
        errmess TYPE string,
      END OF ty_s_queue.
    TYPES ty_t_queue TYPE STANDARD TABLE OF ty_s_queue WITH DEFAULT KEY.

    "! the embedding: set by the app, the embedder displays its view again
    "! and clears it
    DATA mv_view_display TYPE abap_bool. " abap2ui5lint-disable-line unbound-public-attribute -- the embedding contract: read by an embedder
    "! the embedding: the node this app renders into - set by the embedder
    "! before every main( ); unbound, the app displays a view of its own
    DATA mo_parent_view TYPE REF TO zabap2ui5_cl_ui5_view_builder. " abap2ui5lint-disable-line nonserializable-attribute -- set by the embedder each roundtrip

    DATA mo_filter    TYPE REF TO zabap2ui5_cl_utk_var_filter.
    "! one of cs_mode
    DATA mv_mode      TYPE string.
    "! the time span of the tRFC calls, as the DatePicker writes it (yyyyMMdd)
    DATA mv_date_from TYPE string.
    DATA mv_date_to   TYPE string.
    DATA mt_row       TYPE ty_t_row.
    DATA mt_queue     TYPE ty_t_queue.
    "! the fields of the row chosen
    DATA mv_detail_title TYPE string.
    DATA mt_detail    TYPE zabap2ui5_cl_utk_util_context=>ty_t_name_value.

    "! the ValueState of a tRFC status: CPICERR and SYSFAIL Error, SYSLOAD
    "! and the other waiting ones Warning, EXECUTED Success, RECORDED None
    CLASS-METHODS trfc_state
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! the ValueState of a queue status: SYSFAIL, CPICERR and the other
    "! failures Error, STOP, WAITING, RETRY and the like Warning, RUNNING
    "! Information, READY and the others None
    CLASS-METHODS queue_state
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS row_by_trfc
      IMPORTING
        val           TYPE zabap2ui5_cl_utk_util_context=>ty_s_trfc
        row_id        TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_s_row.

    CLASS-METHODS row_by_queue
      IMPORTING
        val           TYPE zabap2ui5_cl_utk_util_context=>ty_s_qrfc_queue
        row_id        TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_s_queue.

    "! the queues whose name, destination and status the select-options
    "! take - an empty select-option takes every queue
    CLASS-METHODS filter_queues
      IMPORTING
        t_queue  TYPE zabap2ui5_cl_utk_util_context=>ty_t_range OPTIONAL
        t_dest   TYPE zabap2ui5_cl_utk_util_context=>ty_t_range OPTIONAL
        t_status TYPE zabap2ui5_cl_utk_util_context=>ty_t_range OPTIONAL
      CHANGING
        queues   TYPE zabap2ui5_cl_utk_util_context=>ty_t_qrfc_queue.

    "! the fields of a tRFC call, label and value, for the detail
    CLASS-METHODS detail_by_row
      IMPORTING
        val           TYPE ty_s_row
      RETURNING
        VALUE(result) TYPE zabap2ui5_cl_utk_util_context=>ty_t_name_value.

    "! the fields of a queue, label and value, for the detail
    CLASS-METHODS detail_by_queue
      IMPORTING
        val           TYPE ty_s_queue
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
    METHODS search_trfc.
    METHODS search_queues.
    METHODS on_detail.
    METHODS view_display.
    METHODS view_trfc
      IMPORTING
        content TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    METHODS view_queues
      IMPORTING
        content TYPE REF TO zabap2ui5_cl_ui5_view_builder.

  PRIVATE SECTION.
ENDCLASS.


CLASS zabap2ui5_cl_asc_app_rfc IMPLEMENTATION.

  METHOD trfc_state.

    DATA temp1 TYPE string.
    temp1 = to_upper( val ).
    CASE temp1.
      WHEN `CPICERR` OR `SYSFAIL` OR `ANORETRY` OR `ARETRY`.
        result = `Error`.
      WHEN `SYSLOAD` OR `RETRY` OR `MODIFY` OR `NOSEND` OR `NOSENDS` OR `WAITING` OR `WCONFIRM`.
        result = `Warning`.
      WHEN `EXECUTED` OR `CONFIRMED`.
        result = `Success`.
      WHEN `SENDED` OR `SENT` OR `RUNNING`.
        result = `Information`.
      WHEN OTHERS.
        result = `None`.
    ENDCASE.

  ENDMETHOD.

  METHOD queue_state.

    DATA temp1 TYPE string.
    temp1 = to_upper( val ).
    CASE temp1.
      WHEN `SYSFAIL` OR `CPICERR` OR `ANORETRY` OR `ARETRY`.
        result = `Error`.
      WHEN `STOP` OR `WAITSTOP` OR `WAITING` OR `WAITUPDA` OR `RETRY` OR `NOSEND` OR `NOSENDS`
          OR `MODIFY` OR `SYSLOAD` OR `NOEXEC` OR `WCONFIRM`.
        result = `Warning`.
      WHEN `RUNNING` OR `EXECUTED`.
        result = `Information`.
      WHEN OTHERS.
        result = `None`.
    ENDCASE.

  ENDMETHOD.

  METHOD row_by_trfc.

    result-row_id     = row_id.
    result-tid        = val-tid.
    result-luw_count  = val-luw_count.
    result-dest       = val-dest.
    result-function   = val-function.
    result-status     = val-status.
    result-state      = trfc_state( val-status ).
    result-error_text = val-error_text.
    result-user       = val-user.
    result-called     = zabap2ui5_cl_asc_sel=>date_time_text( date = val-date
                                                          time = val-time ).
    result-retries    = |{ val-retries }|.
    result-tcode      = val-tcode.
    result-host       = val-host.

  ENDMETHOD.

  METHOD row_by_queue.

    result-row_id  = row_id.
    result-client  = val-client.
    result-qname   = val-qname.
    result-dest    = val-dest.
    result-qstate  = val-qstate.
    result-state   = queue_state( val-qstate ).
    result-qdeep   = |{ val-qdeep }|.
    result-errmess = val-errmess.

  ENDMETHOD.

  METHOD filter_queues.

    DATA ls_queue TYPE zabap2ui5_cl_utk_util_context=>ty_s_qrfc_queue.
    DATA lv_index TYPE i.

    LOOP AT queues INTO ls_queue.
      lv_index = sy-tabix.
      IF zabap2ui5_cl_utk_util_context=>range_check( val   = ls_queue-qname
                                                 range = t_queue ) = abap_false
          OR zabap2ui5_cl_utk_util_context=>range_check( val   = ls_queue-dest
                                                     range = t_dest ) = abap_false
          OR zabap2ui5_cl_utk_util_context=>range_check( val   = ls_queue-qstate
                                                     range = t_status ) = abap_false.
        DELETE queues INDEX lv_index.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD detail_by_row.

    DATA ls_line TYPE zabap2ui5_cl_utk_util_context=>ty_s_name_value.

    ls_line-n = `Transaction ID`.
    ls_line-v = val-tid.
    INSERT ls_line INTO TABLE result.
    ls_line-n = `Call in the LUW`.
    ls_line-v = val-luw_count.
    INSERT ls_line INTO TABLE result.
    ls_line-n = `Destination`.
    ls_line-v = val-dest.
    INSERT ls_line INTO TABLE result.
    ls_line-n = `Function`.
    ls_line-v = val-function.
    INSERT ls_line INTO TABLE result.
    ls_line-n = `Status`.
    ls_line-v = val-status.
    INSERT ls_line INTO TABLE result.
    ls_line-n = `Error`.
    ls_line-v = val-error_text.
    INSERT ls_line INTO TABLE result.
    ls_line-n = `User`.
    ls_line-v = val-user.
    INSERT ls_line INTO TABLE result.
    ls_line-n = `Called`.
    ls_line-v = val-called.
    INSERT ls_line INTO TABLE result.
    ls_line-n = `Attempts`.
    ls_line-v = val-retries.
    INSERT ls_line INTO TABLE result.
    ls_line-n = `Transaction`.
    ls_line-v = val-tcode.
    INSERT ls_line INTO TABLE result.
    ls_line-n = `Host`.
    ls_line-v = val-host.
    INSERT ls_line INTO TABLE result.

  ENDMETHOD.

  METHOD detail_by_queue.

    DATA ls_line TYPE zabap2ui5_cl_utk_util_context=>ty_s_name_value.

    ls_line-n = `Queue`.
    ls_line-v = val-qname.
    INSERT ls_line INTO TABLE result.
    ls_line-n = `Client`.
    ls_line-v = val-client.
    INSERT ls_line INTO TABLE result.
    ls_line-n = `Destination`.
    ls_line-v = val-dest.
    INSERT ls_line INTO TABLE result.
    ls_line-n = `Status`.
    ls_line-v = val-qstate.
    INSERT ls_line INTO TABLE result.
    ls_line-n = `Entries`.
    ls_line-v = val-qdeep.
    INSERT ls_line INTO TABLE result.
    ls_line-n = `Error`.
    ls_line-v = val-errmess.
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
      mv_check_authorized = zabap2ui5_cl_asc_auth=>check( zabap2ui5_if_asc_auth=>cs_action-rfc_display ).
    ENDIF.

    ls_variant-handle01 = `ZASC_RFC`.
    " the Name column of the select-options: a label, the field under it
    CLEAR temp1.
    temp2-name = `DEST`.
    temp2-label = `Destination`.
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `FUNCTION`.
    temp2-label = `Function Module`.
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `STATUS`.
    temp2-label = `Status`.
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `USER`.
    temp2-label = `User`.
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `QUEUE`.
    temp2-label = `Queue`.
    INSERT temp2 INTO TABLE temp1.
    mo_filter = zabap2ui5_cl_utk_var_filter=>factory_by_data( val       = ls_sel
                                                          s_variant = ls_variant
                                                          t_label   = temp1 ).
    mo_filter->ms_result-tab_name = `RFC Calls and Queues`.

    mv_mode = cs_mode-trfc.

    view_display( ).

  ENDMETHOD.

  METHOD on_event.

    IF mv_check_authorized = abap_false.
      IF client->get_event( ) = `BACK`.
        client->nav_app_leave( ).
      ENDIF.
      RETURN.
    ENDIF.

    " the mode comes from the browser - one of the three, or the first
    IF mv_mode <> cs_mode-qout AND mv_mode <> cs_mode-qin.
      mv_mode = cs_mode-trfc.
    ENDIF.

    CASE client->get_event( ).

      WHEN `RFC_SEARCH`.
        on_search( ).
        view_display( ).

      WHEN `RFC_MODE`.
        CLEAR: mt_row, mt_queue, mt_detail, mv_detail_title.
        view_display( ).

      WHEN `RFC_DETAIL`.
        on_detail( ).
        view_display( ).

      WHEN `BACK`.
        client->nav_app_leave( ).

    ENDCASE.

  ENDMETHOD.

  METHOD on_search.

    CLEAR: mt_row, mt_queue, mt_detail, mv_detail_title.
    IF mv_mode = cs_mode-trfc.
      search_trfc( ).
    ELSE.
      search_queues( ).
    ENDIF.

  ENDMETHOD.

  METHOD search_trfc.

    DATA lt_filter TYPE zabap2ui5_cl_utk_util_context=>ty_t_filter_multi.
    DATA lt_trfc TYPE zabap2ui5_cl_utk_util_context=>ty_t_trfc.
    DATA ls_trfc TYPE zabap2ui5_cl_utk_util_context=>ty_s_trfc.
    DATA lv_key TYPE string.

    lt_filter = mo_filter->ms_result-t_filter.

    " one row more than shown: only then are there more
    lt_trfc = zabap2ui5_cl_utk_util_context=>trfc_search(
                  t_dest     = zabap2ui5_cl_asc_sel=>range( filter = lt_filter
                                                        name   = `DEST` )
                  t_function = zabap2ui5_cl_asc_sel=>range( filter = lt_filter
                                                        name   = `FUNCTION` )
                  t_status   = zabap2ui5_cl_asc_sel=>range( filter = lt_filter
                                                        name   = `STATUS` )
                  t_user     = zabap2ui5_cl_asc_sel=>range( filter = lt_filter
                                                        name   = `USER` )
                  date_from  = zabap2ui5_cl_asc_sel=>date( mv_date_from )
                  date_to    = zabap2ui5_cl_asc_sel=>date( mv_date_to )
                  max_rows   = mc_max_rows + 1 ).

    LOOP AT lt_trfc INTO ls_trfc TO mc_max_rows.
      lv_key = sy-tabix.
      CONDENSE lv_key.
      INSERT row_by_trfc( val    = ls_trfc
                          row_id = lv_key ) INTO TABLE mt_row.
    ENDLOOP.

    IF lines( lt_trfc ) > mc_max_rows.
      client->message_toast_display( |Only the newest { mc_max_rows } calls are shown| ).
    ELSEIF mt_row IS INITIAL.
      client->message_toast_display( `No tRFC calls match the selection` ).
    ENDIF.

  ENDMETHOD.

  METHOD search_queues.

    DATA lt_filter TYPE zabap2ui5_cl_utk_util_context=>ty_t_filter_multi.
    DATA lt_queue TYPE zabap2ui5_cl_utk_util_context=>ty_t_qrfc_queue.
    DATA ls_queue TYPE zabap2ui5_cl_utk_util_context=>ty_s_qrfc_queue.
    DATA lv_qname TYPE string.
    DATA lv_key TYPE string.
    DATA lv_count TYPE i.

    lt_filter = mo_filter->ms_result-t_filter.

    " the overview takes one generic name - a select-option of more than
    " one row reads all queues, and the rows are applied below
    lv_qname = zabap2ui5_cl_asc_sel=>pattern( filter = lt_filter
                                          name   = `QUEUE` ).
    IF lv_qname IS INITIAL.
      lv_qname = `*`.
    ENDIF.

    IF mv_mode = cs_mode-qout.
      lt_queue = zabap2ui5_cl_utk_util_context=>qrfc_out_get_overview(
                     qname = lv_qname
                     dest  = zabap2ui5_cl_asc_sel=>pattern( filter = lt_filter
                                                        name   = `DEST` ) ).
      filter_queues( EXPORTING t_queue  = zabap2ui5_cl_asc_sel=>range( filter = lt_filter
                                                                   name   = `QUEUE` )
                               t_dest   = zabap2ui5_cl_asc_sel=>range( filter = lt_filter
                                                                   name   = `DEST` )
                               t_status = zabap2ui5_cl_asc_sel=>range( filter = lt_filter
                                                                   name   = `STATUS` )
                     CHANGING  queues   = lt_queue ).
    ELSE.
      " an inbound queue has no destination to select by
      lt_queue = zabap2ui5_cl_utk_util_context=>qrfc_in_get_overview( qname = lv_qname ).
      filter_queues( EXPORTING t_queue  = zabap2ui5_cl_asc_sel=>range( filter = lt_filter
                                                                   name   = `QUEUE` )
                               t_status = zabap2ui5_cl_asc_sel=>range( filter = lt_filter
                                                                   name   = `STATUS` )
                     CHANGING  queues   = lt_queue ).
    ENDIF.

    lv_count = lines( lt_queue ).
    LOOP AT lt_queue INTO ls_queue TO mc_max_rows.
      lv_key = sy-tabix.
      CONDENSE lv_key.
      INSERT row_by_queue( val    = ls_queue
                           row_id = lv_key ) INTO TABLE mt_queue.
    ENDLOOP.

    IF lv_count > mc_max_rows.
      client->message_toast_display( |{ lv_count } queues match, only the first { mc_max_rows } are shown| ).
    ELSEIF mt_queue IS INITIAL.
      client->message_toast_display( `No queues match the selection` ).
    ENDIF.

  ENDMETHOD.

  METHOD on_detail.

    DATA ls_row TYPE ty_s_row.
    DATA ls_queue TYPE ty_s_queue.
    DATA lv_key TYPE string.

    CLEAR: mt_detail, mv_detail_title.
    lv_key = client->get_event_arg( ).

    IF mv_mode = cs_mode-trfc.
      READ TABLE mt_row INTO ls_row WITH KEY row_id = lv_key.
      IF sy-subrc = 0.
        mt_detail       = detail_by_row( ls_row ).
        mv_detail_title = |tRFC call { ls_row-function } to { ls_row-dest }|.
      ENDIF.
    ELSE.
      READ TABLE mt_queue INTO ls_queue WITH KEY row_id = lv_key.
      IF sy-subrc = 0.
        mt_detail       = detail_by_queue( ls_queue ).
        mv_detail_title = |Queue { ls_queue-qname }|.
      ENDIF.
    ENDIF.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA page TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA content TYPE REF TO zabap2ui5_cl_ui5_view_builder.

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
              )->a( n = `title`          v = `tRFC and qRFC Monitor`
              )->a( n = `navButtonPress` v = client->_event( `BACK` )
              )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).
    ENDIF.

    content = page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin` ).

    IF mv_check_cloud = abap_true.
      content->tag( `MessageStrip`
          )->a( n = `text`     v = `The tRFC calls and qRFC queues cannot be read on ABAP Cloud.`
          )->a( n = `type`     v = `Warning`
          )->a( n = `showIcon` b = abap_true ).
    ELSEIF mv_check_authorized = abap_false.
      content->tag( `MessageStrip`
          )->a( n = `text`     v = `You are not authorized to display tRFC calls and qRFC queues (transaction SM58).`
          )->a( n = `type`     v = `Error`
          )->a( n = `showIcon` b = abap_true ).
    ELSE.

      " short texts: the three items share the width of a phone - the
      " list below names the mode in full
      content->ele( `SegmentedButton`
          )->a( n = `selectedKey`     v = client->_bind( mv_mode )
          )->a( n = `selectionChange` v = client->_event( `RFC_MODE` )
          )->ele( `items`
              )->tag( `SegmentedButtonItem`
                  )->a( n = `key`     v = cs_mode-trfc
                  )->a( n = `text`    v = `tRFC`
                  )->a( n = `tooltip` v = `tRFC Calls (SM58)`
              )->tag( `SegmentedButtonItem`
                  )->a( n = `key`     v = cs_mode-qout
                  )->a( n = `text`    v = `qRFC Out`
                  )->a( n = `tooltip` v = `Outbound Queues (SMQ1)`
              )->tag( `SegmentedButtonItem`
                  )->a( n = `key`     v = cs_mode-qin
                  )->a( n = `text`    v = `qRFC In`
                  )->a( n = `tooltip` v = `Inbound Queues (SMQ2)` ).

      IF mv_mode = cs_mode-trfc.
        " a label and its pickers wrap together on a narrow page
        content->ele( `HBox`
            )->a( n = `alignItems` v = `Center`
            )->a( n = `wrap`       v = `Wrap`
            )->a( n = `class`      v = `sapUiTinyMarginTop`
            )->ele( `HBox`
                )->a( n = `alignItems` v = `Center`
                )->a( n = `wrap`       v = `Wrap`
                )->tag( `Label`
                    )->a( n = `text`  v = `Called from`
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
                )->a( n = `press` v = client->_event( `RFC_SEARCH` ) ).
      ELSE.
        content->ele( `HBox`
            )->a( n = `alignItems` v = `Center`
            )->a( n = `class`      v = `sapUiTinyMarginTop`
            )->tag( `Button`
                )->a( n = `text`  v = `Search`
                )->a( n = `icon`  v = `sap-icon://search`
                )->a( n = `type`  v = `Emphasized`
                )->a( n = `class` v = `sapUiSmallMarginEnd`
                )->a( n = `press` v = client->_event( `RFC_SEARCH` )
            )->tag( `Text`
                )->a( n = `text` v = `Queues are selected by Queue, Dest (outbound) and Status.` ).
      ENDIF.

      mo_filter->set_output( client = client
                             view   = content ).

      IF mv_mode = cs_mode-trfc.
        view_trfc( content ).
      ELSE.
        view_queues( content ).
      ENDIF.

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

  METHOD view_trfc.

    DATA list TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA lt_arg TYPE string_table.

    INSERT `${ROW_ID}` INTO TABLE lt_arg.

    " the hint in a text of its own, which wraps - in the header of the
    " list it was cut on a phone
    content->tag( `Text`
        )->a( n = `text`  v = `The tRFC calls that are not through. Choose one for its fields.`
        )->a( n = `class` v = `sapUiSmallMarginTop` ).

    list = content->ele( `Table`
        )->a( n = `headerText` v = `tRFC Calls (SM58)`
        )->a( n = `noDataText` v = `No tRFC calls - choose a selection and press Search`
        )->a( n = `growing`    b = abap_true
        )->a( n = `items`      v = client->_bind( mt_row ) ).

    list->ele( `columns`
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text` v = `Function`
        )->end(
        )->ele( `Column`
            )->a( n = `width`          v = `14rem`
            )->a( n = `minScreenWidth` v = `Tablet`
            )->a( n = `demandPopin`    b = abap_true
            )->tag( `Text`
                )->a( n = `text` v = `Destination`
        )->end(
        )->ele( `Column`
            )->a( n = `width`          v = `7rem`
            )->a( n = `minScreenWidth` v = `Tablet`
            )->a( n = `demandPopin`    b = abap_true
            )->tag( `Text`
                )->a( n = `text` v = `Status`
        )->end(
        )->ele( `Column`
            )->a( n = `minScreenWidth` v = `Desktop`
            )->a( n = `demandPopin`    b = abap_true
            )->tag( `Text`
                )->a( n = `text` v = `Error`
        )->end(
        )->ele( `Column`
            )->a( n = `width`          v = `8rem`
            )->a( n = `minScreenWidth` v = `Desktop`
            )->a( n = `demandPopin`    b = abap_true
            )->tag( `Text`
                )->a( n = `text` v = `User`
        )->end(
        )->ele( `Column`
            )->a( n = `width`          v = `11rem`
            )->a( n = `minScreenWidth` v = `Tablet`
            )->a( n = `demandPopin`    b = abap_true
            )->tag( `Text`
                )->a( n = `text` v = `Called` ).

    list->ele( `items`
        )->ele( `ColumnListItem`
            )->a( n = `type`  v = `Active`
            )->a( n = `press` v = client->_event( val   = `RFC_DETAIL`
                                                  t_arg = lt_arg )
            )->ele( `cells`
                )->tag( `ObjectIdentifier`
                    )->a( n = `title` v = `{FUNCTION}`
                    )->a( n = `text`  v = `{TID}`
                )->tag( `Text`
                    )->a( n = `text` v = `{DEST}`
                )->tag( `ObjectStatus`
                    )->a( n = `text`  v = `{STATUS}`
                    )->a( n = `state` v = `{STATE}`
                )->tag( `Text`
                    )->a( n = `text` v = `{ERROR_TEXT}`
                )->tag( `Text`
                    )->a( n = `text` v = `{USER}`
                )->tag( `Text`
                    )->a( n = `text` v = `{CALLED}` ).

  ENDMETHOD.

  METHOD view_queues.

    DATA list TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA lv_header TYPE string.
    DATA lt_arg TYPE string_table.

    INSERT `${ROW_ID}` INTO TABLE lt_arg.

    IF mv_mode = cs_mode-qout.
      lv_header = `Outbound Queues (SMQ1)`.
    ELSE.
      lv_header = `Inbound Queues (SMQ2)`.
    ENDIF.

    content->tag( `Text`
        )->a( n = `text`  v = `Choose a queue for its fields.`
        )->a( n = `class` v = `sapUiSmallMarginTop` ).

    list = content->ele( `Table`
        )->a( n = `headerText` t = lv_header
        )->a( n = `noDataText` v = `No queues - choose a selection and press Search`
        )->a( n = `growing`    b = abap_true
        )->a( n = `items`      v = client->_bind( mt_queue ) ).

    list->ele( `columns`
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text` v = `Queue`
        )->end(
        )->ele( `Column`
            )->a( n = `width`          v = `14rem`
            )->a( n = `minScreenWidth` v = `Tablet`
            )->a( n = `demandPopin`    b = abap_true
            )->tag( `Text`
                )->a( n = `text` v = `Destination`
        )->end(
        )->ele( `Column`
            )->a( n = `width`          v = `7rem`
            )->a( n = `minScreenWidth` v = `Tablet`
            )->a( n = `demandPopin`    b = abap_true
            )->tag( `Text`
                )->a( n = `text` v = `Status`
        )->end(
        )->ele( `Column`
            )->a( n = `width`          v = `6rem`
            )->a( n = `hAlign`         v = `End`
            )->a( n = `minScreenWidth` v = `Tablet`
            )->a( n = `demandPopin`    b = abap_true
            )->tag( `Text`
                )->a( n = `text` v = `Entries`
        )->end(
        )->ele( `Column`
            )->a( n = `minScreenWidth` v = `Desktop`
            )->a( n = `demandPopin`    b = abap_true
            )->tag( `Text`
                )->a( n = `text` v = `Error` ).

    list->ele( `items`
        )->ele( `ColumnListItem`
            )->a( n = `type`  v = `Active`
            )->a( n = `press` v = client->_event( val   = `RFC_DETAIL`
                                                  t_arg = lt_arg )
            )->ele( `cells`
                )->tag( `ObjectIdentifier`
                    )->a( n = `title` v = `{QNAME}`
                    )->a( n = `text`  v = `{CLIENT}`
                )->tag( `Text`
                    )->a( n = `text` v = `{DEST}`
                )->tag( `ObjectStatus`
                    )->a( n = `text`  v = `{QSTATE}`
                    )->a( n = `state` v = `{STATE}`
                )->tag( `Text`
                    )->a( n = `text` v = `{QDEEP}`
                )->tag( `Text`
                    )->a( n = `text` v = `{ERRMESS}` ).

  ENDMETHOD.

ENDCLASS.
