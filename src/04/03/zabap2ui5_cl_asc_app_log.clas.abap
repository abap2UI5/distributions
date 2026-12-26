"! The application log - what SLG1 shows in SAP GUI: the logs of an object,
"! subobject, external number, user and time span, and the messages of the
"! log chosen in the list below it. Read-only; Standard ABAP and ABAP Cloud.
"!
"! The mode Condensed reads the messages of every log of the selection and
"! lists each distinct message once, with its category and how often it
"! occurs - narrowed down by transaction, program, problem class and log
"! mode of the log header (Standard ABAP only: BALHDR) and by message type.
"!
"! Start with ?app_start=z2ui5_cl_asc_app_log (start parameters object,
"! subobject and id preset the selection), or nav_app_call( factory( ) ).
"! Embedded like z2ui5_cl_asc_app_maint: an embedder sets mo_parent_view to
"! the node the app renders into before every main( ) and displays its view
"! again when mv_view_display is set.
CLASS zabap2ui5_cl_asc_app_log DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zabap2ui5_if_app.

    TYPES:
      "! the select-options - the fields of the log header they filter
      BEGIN OF ty_s_sel,
        object      TYPE string,
        subobject   TYPE string,
        external_id TYPE string,
        user        TYPE string,
      END OF ty_s_sel.

    TYPES:
      "! the selection of the mode Condensed - beside the select-options
      BEGIN OF ty_s_cond_sel,
        "! transaction and program of the log header (BALHDR-ALTCODE,
        "! -ALPROG): several values separated by commas, `*` makes a pattern,
        "! `A..B` an interval, a leading `!` excludes
        "! (z2ui5_cl_asc_sel=>ranges_by_input) - Standard ABAP only
        tcode     TYPE string,
        program   TYPE string,
        "! problem class: 1 very important, 2 also important, 3 also less
        "! important logs, empty all logs (BALHDR-PROBCLASS) - Standard ABAP only
        probclass TYPE string,
        "! the problem class is that of each message (BALM-PROBCLASS), not of
        "! the log: a log is read whatever its class, and a message counts
        "! where its own class is selected - for a message whose class the
        "! utility layer does not hand over the log header decides
        probclass_msg TYPE abap_bool,
        "! log mode: D dialog, B batch, I batch input, empty any
        "! (BALHDR-ALMODE) - Standard ABAP only
        mode      TYPE string,
        "! the message types read: E/A/X, W, I, S
        error     TYPE abap_bool,
        warning   TYPE abap_bool,
        info      TYPE abap_bool,
        success   TYPE abap_bool,
        "! the logs read per package - the log memory is freed after each
        pack      TYPE i,
        "! the variables of a message do not keep it apart: `HU 4711 is
        "! locked` and `HU 4712 is locked` are one row, `HU &1 is locked`
        no_vars   TYPE abap_bool,
      END OF ty_s_cond_sel.

    TYPES:
      "! the fields of a log header the mode Condensed selects by (BALHDR)
      BEGIN OF ty_s_head,
        log_handle TYPE string,
        tcode      TYPE string,
        program    TYPE string,
        mode       TYPE string,
        probclass  TYPE string,
        "! the number of messages, of all and of each type
        cnt_all    TYPE i,
        cnt_a      TYPE i,
        cnt_e      TYPE i,
        cnt_w      TYPE i,
        cnt_i      TYPE i,
        cnt_s      TYPE i,
      END OF ty_s_head.
    TYPES ty_t_head TYPE STANDARD TABLE OF ty_s_head WITH DEFAULT KEY.

    TYPES:
      "! a distinct message of the logs read and how often it occurs
      BEGIN OF ty_s_cond,
        "! Error (E, A, X), Warning (W), Info (I), Success (S)
        category TYPE string,
        "! the value state and icon of the category, its order (1 Error)
        state    TYPE string,
        icon     TYPE string,
        rank     TYPE i,
        count    TYPE i,
        text     TYPE string,
        id       TYPE string,
        no       TYPE string,
        type     TYPE string,
        v1       TYPE string,
        v2       TYPE string,
        v3       TYPE string,
        v4       TYPE string,
        "! message class and number, as shown
        msgno    TYPE string,
        "! the logs the message occurs in, and the first and the last of
        "! them by the date and time of the log (yyyy-mm-dd hh:mm:ss)
        logs     TYPE i,
        first    TYPE string,
        last     TYPE string,
        "! what keeps a row apart beside class, number, type and variables:
        "! the text - empty where the variables are left out (no_vars)
        key_text TYPE string,
        "! the log counted last - a log counts once however often the
        "! message occurs in it
        last_log TYPE string,
      END OF ty_s_cond.
    TYPES ty_t_cond TYPE STANDARD TABLE OF ty_s_cond WITH DEFAULT KEY.
    "! the condensed messages while they are counted - one row a message
    TYPES ty_t_cond_key TYPE SORTED TABLE OF ty_s_cond
          WITH UNIQUE KEY type id no v1 v2 v3 v4 key_text.

    CONSTANTS:
      "! the modes: the list of logs, the condensed messages
      BEGIN OF cs_mode,
        logs      TYPE string VALUE `LOGS`,
        condensed TYPE string VALUE `CONDENSED`,
      END OF cs_mode.

    CONSTANTS:
      "! the orders of the condensed messages
      BEGIN OF cs_sort,
        count    TYPE string VALUE `COUNT`,
        category TYPE string VALUE `CATEGORY`,
        text     TYPE string VALUE `TEXT`,
        message  TYPE string VALUE `MESSAGE`,
      END OF cs_sort.

    "! the embedding: set by the app, the embedder displays its view again
    "! and clears it
    DATA mv_view_display TYPE abap_bool. " abap2ui5lint-disable-line unbound-public-attribute -- the embedding contract: read by an embedder
    "! the embedding: the node this app renders into - set by the embedder
    "! before every main( ); unbound, the app displays a view of its own
    DATA mo_parent_view TYPE REF TO zabap2ui5_cl_ui5_view_builder. " abap2ui5lint-disable-line nonserializable-attribute -- set by the embedder each roundtrip

    "! the select-options with selection variants
    DATA mo_filter    TYPE REF TO zabap2ui5_cl_utk_var_filter.
    "! the time span, as the DatePicker writes it (yyyyMMdd)
    DATA mv_date_from TYPE string.
    DATA mv_date_to   TYPE string.
    "! the time of the first and of the last day, as the TimePicker writes
    "! it (HHmmss) - a log counts from the time on the first day to the
    "! time on the last
    DATA mv_time_from TYPE string.
    DATA mv_time_to   TYPE string.
    "! the logs found
    DATA mt_log       TYPE zabap2ui5_cl_utk_util_context=>ty_t_bal_header.
    "! the messages of the chosen log, embedded below the list
    DATA mo_log       TYPE REF TO zabap2ui5_cl_utk_pop_log.

    "! the mode shown (cs_mode)
    DATA mv_mode      TYPE string.
    "! the selection of the mode Condensed
    DATA ms_cond_sel  TYPE ty_s_cond_sel.
    "! the condensed messages shown
    DATA mt_cond      TYPE ty_t_cond.
    "! the filter of the list - a category, a text - and its order (cs_sort)
    DATA mv_cond_category TYPE string.
    DATA mv_cond_search   TYPE string.
    DATA mv_cond_sort     TYPE string.

    "! the tool, its selection preset with an object, subobject and external
    "! number - each empty: no preset
    CLASS-METHODS factory
      IMPORTING
        i_object      TYPE clike OPTIONAL
        i_subobject   TYPE clike OPTIONAL
        i_id          TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO zabap2ui5_cl_asc_app_log.

    "! the logs of a search narrowed down to the select-options - bal_search
    "! takes a single value per field, the ranges are applied here - and to
    "! the log objects the user may see (z2ui5_if_asc_auth), newest first, at
    "! most max_rows; more: there were more
    CLASS-METHODS filter_logs
      IMPORTING
        filter   TYPE zabap2ui5_cl_utk_util_context=>ty_t_filter_multi
        max_rows TYPE i DEFAULT 500
      EXPORTING
        more     TYPE abap_bool
      CHANGING
        logs     TYPE zabap2ui5_cl_utk_util_context=>ty_t_bal_header.

    "! the logs between the time of the first day and the time of the last
    "! day - a time that is no time (HHmmss) does not restrict its day
    CLASS-METHODS filter_time
      IMPORTING
        date_from TYPE d
        time_from TYPE clike
        date_to   TYPE d
        time_to   TYPE clike
      CHANGING
        logs      TYPE zabap2ui5_cl_utk_util_context=>ty_t_bal_header.

    TYPES:
      "! a row of the export of the condensed messages
      BEGIN OF ty_s_export,
        category  TYPE string,
        count     TYPE i,
        logs      TYPE i,
        message   TYPE string,
        msg_class TYPE string,
        msg_no    TYPE string,
        first_log TYPE string,
        last_log  TYPE string,
      END OF ty_s_export.
    TYPES ty_t_export TYPE STANDARD TABLE OF ty_s_export WITH DEFAULT KEY.

    "! the condensed messages as they are exported, and a last row with the
    "! total of the counts
    CLASS-METHODS export_rows
      IMPORTING
        condensed     TYPE ty_t_cond
      RETURNING
        VALUE(result) TYPE ty_t_export.

    "! the category of a message type: Error (E, A, X), Warning (W),
    "! Success (S), Info (I and any other) - with its state, icon and rank
    CLASS-METHODS category
      IMPORTING
        !type         TYPE clike
      RETURNING
        VALUE(result) TYPE ty_s_cond.

    "! true where the selection reads messages of this type
    CLASS-METHODS type_selected
      IMPORTING
        !type         TYPE clike
        sel           TYPE ty_s_cond_sel
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! the log headers narrowed down to the selection of the mode Condensed:
    "! transaction, program, problem class, log mode - and the logs without
    "! a message of a type selected, where the counts of the header tell
    CLASS-METHODS filter_heads
      IMPORTING
        sel   TYPE ty_s_cond_sel
      CHANGING
        heads TYPE ty_t_head.

    "! adds the messages of a log to the condensed ones: a message of a type
    "! selected counts once more where class, number, type, variables and
    "! text are the same, else it is a row of its own. With sel-no_vars a
    "! message of a message class is the same whatever its variables are.
    "! @parameter log | the log the messages belong to - for the number of
    "!                  logs a message occurs in, and the first and the last
    CLASS-METHODS condense_log
      IMPORTING
        messages  TYPE zabap2ui5_cl_utk_util_context=>ty_t_msg
        sel       TYPE ty_s_cond_sel
        log       TYPE zabap2ui5_cl_utk_util_context=>ty_s_bal_header OPTIONAL
      CHANGING
        condensed TYPE ty_t_cond_key.

    "! the text of a message with its variables left out: every variable
    "! that occurs in the text gives way to its placeholder (&1 ... &4), the
    "! longest first, so a short one does not cut into a longer one
    CLASS-METHODS text_without_vars
      IMPORTING
        msg           TYPE zabap2ui5_cl_utk_util_context=>ty_s_msg
      RETURNING
        VALUE(result) TYPE string.

    "! the condensed messages shown: of a category (empty: all), with a text
    "! (in the message or its class, case does not matter), in an order
    "! (cs_sort - the count is the default, the most frequent first)
    CLASS-METHODS condensed_list
      IMPORTING
        condensed     TYPE ty_t_cond
        category      TYPE clike OPTIONAL
        search        TYPE clike OPTIONAL
        sort          TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_t_cond.

  PROTECTED SECTION.
    CONSTANTS mc_max_rows TYPE i VALUE 500.

    DATA client TYPE REF TO zabap2ui5_if_client.
    DATA mv_check_authorized TYPE abap_bool.
    DATA ms_preset TYPE ty_s_sel.
    DATA mv_log_title TYPE string.
    DATA mv_check_cloud TYPE abap_bool.
    "! every condensed message of the last run
    DATA mt_cond_all TYPE ty_t_cond.
    "! what the last run read
    DATA mv_cond_info TYPE string.

    METHODS on_init.
    METHODS on_event.
    METHODS on_search.
    "! why a search in the application log failed, said for the user: a
    "! system without the application log (no BAL_DB_SEARCH, as the demo
    "! without SAP) gets a sentence of its own, any other error its text
    CLASS-METHODS search_error_text
      IMPORTING
        !error        TYPE REF TO cx_root
      RETURNING
        VALUE(result) TYPE string.
    METHODS on_select.
    METHODS on_condense.
    METHODS view_display.
    METHODS view_condensed
      IMPORTING
        content TYPE REF TO zabap2ui5_cl_ui5_view_builder.

    "! the logs of the selection, all of them - the list of the mode Logs
    "! stops at mc_max_rows
    METHODS search_logs
      IMPORTING
        max_rows TYPE i
      EXPORTING
        logs     TYPE zabap2ui5_cl_utk_util_context=>ty_t_bal_header
        more     TYPE abap_bool.

    "! the headers of the logs in BALHDR (the util's bal_get_headers) -
    "! Standard ABAP only; raises where the table cannot be read
    CLASS-METHODS read_heads
      IMPORTING
        logs          TYPE zabap2ui5_cl_utk_util_context=>ty_t_bal_header
      RETURNING
        VALUE(result) TYPE ty_t_head.

    "! frees the log memory of the logs read (the util's bal_refresh) -
    "! Standard ABAP only; a failure leaves the memory as it is
    CLASS-METHODS free_logs
      IMPORTING
        handles TYPE string_table.

  PRIVATE SECTION.
ENDCLASS.


CLASS zabap2ui5_cl_asc_app_log IMPLEMENTATION.

  METHOD factory.

    CREATE OBJECT result.
    result->ms_preset-object      = i_object.
    result->ms_preset-subobject   = i_subobject.
    result->ms_preset-external_id = i_id.

  ENDMETHOD.

  METHOD filter_logs.

    DATA lt_object TYPE string_table.
    DATA lt_denied TYPE string_table.
    DATA ls_log TYPE zabap2ui5_cl_utk_util_context=>ty_s_bal_header.
    DATA lv_index TYPE i.

    more = abap_false.
    zabap2ui5_cl_utk_util_context=>filter_itab( EXPORTING filter = filter
                                            CHANGING  val    = logs ).

    " the hook once per log object
    LOOP AT logs INTO ls_log.
      READ TABLE lt_object WITH KEY table_line = ls_log-object TRANSPORTING NO FIELDS.
      IF sy-subrc = 0.
        CONTINUE.
      ENDIF.
      INSERT ls_log-object INTO TABLE lt_object.
      IF zabap2ui5_cl_asc_auth=>check( action = zabap2ui5_if_asc_auth=>cs_action-log_display
                                   object = ls_log-object ) = abap_false.
        INSERT ls_log-object INTO TABLE lt_denied.
      ENDIF.
    ENDLOOP.

    LOOP AT logs INTO ls_log.
      lv_index = sy-tabix.
      READ TABLE lt_denied WITH KEY table_line = ls_log-object TRANSPORTING NO FIELDS.
      IF sy-subrc = 0.
        DELETE logs INDEX lv_index.
      ENDIF.
    ENDLOOP.

    SORT logs BY log_date DESCENDING log_time DESCENDING.
    IF max_rows > 0 AND lines( logs ) > max_rows.
      lv_index = max_rows + 1.
      DELETE logs FROM lv_index.
      more = abap_true.
    ENDIF.

  ENDMETHOD.

  METHOD category.

    result-type = type.
    CASE type.
      WHEN `E` OR `A` OR `X`.
        result-category = `Error`.
        result-state    = `Error`.
        result-icon     = `sap-icon://message-error`.
        result-rank     = 1.
      WHEN `W`.
        result-category = `Warning`.
        result-state    = `Warning`.
        result-icon     = `sap-icon://message-warning`.
        result-rank     = 2.
      WHEN `S`.
        result-category = `Success`.
        result-state    = `Success`.
        result-icon     = `sap-icon://message-success`.
        result-rank     = 4.
      WHEN OTHERS.
        result-category = `Info`.
        result-state    = `Information`.
        result-icon     = `sap-icon://message-information`.
        result-rank     = 3.
    ENDCASE.

  ENDMETHOD.

  METHOD type_selected.

    DATA ls_cat TYPE ty_s_cond.

    ls_cat = category( type ).
    CASE ls_cat-rank.
      WHEN 1.
        result = sel-error.
      WHEN 2.
        result = sel-warning.
      WHEN 4.
        result = sel-success.
      WHEN OTHERS.
        result = sel-info.
    ENDCASE.

  ENDMETHOD.

  METHOD filter_heads.

    DATA lt_filter TYPE zabap2ui5_cl_utk_util_context=>ty_t_filter_multi.
    DATA ls_filter TYPE zabap2ui5_cl_utk_util_context=>ty_s_filter_multi.
    DATA ls_head TYPE ty_s_head.
    DATA lv_index TYPE i.
    DATA lv_probclass TYPE string.
    DATA lv_known TYPE i.
    DATA lv_selected TYPE i.

    " transaction and program as a select-option takes them
    ls_filter-name    = `TCODE`.
    ls_filter-t_range = zabap2ui5_cl_asc_sel=>ranges_by_input( to_upper( sel-tcode ) ).
    INSERT ls_filter INTO TABLE lt_filter.
    ls_filter-name    = `PROGRAM`.
    ls_filter-t_range = zabap2ui5_cl_asc_sel=>ranges_by_input( to_upper( sel-program ) ).
    INSERT ls_filter INTO TABLE lt_filter.
    zabap2ui5_cl_utk_util_context=>filter_itab( EXPORTING filter = lt_filter
                                            CHANGING  val    = heads ).

    LOOP AT heads INTO ls_head.
      lv_index = sy-tabix.

      " the problem class: 1 the very important logs only, 2 also the
      " important ones, 3 also the less important ones - a log without
      " one is of the least important class, 4
      IF sel-probclass IS NOT INITIAL AND sel-probclass_msg = abap_false.
        lv_probclass = ls_head-probclass.
        IF lv_probclass IS INITIAL.
          lv_probclass = `4`.
        ENDIF.
        IF lv_probclass > sel-probclass.
          DELETE heads INDEX lv_index.
          CONTINUE.
        ENDIF.
      ENDIF.

      IF sel-mode IS NOT INITIAL AND ls_head-mode <> sel-mode.
        DELETE heads INDEX lv_index.
        CONTINUE.
      ENDIF.

      " a log without messages is not read; nor is one without a message
      " of a type selected - where the counts of the types add up to all,
      " else a type without a count (X) may be in it
      IF ls_head-cnt_all = 0.
        DELETE heads INDEX lv_index.
        CONTINUE.
      ENDIF.
      lv_known = ls_head-cnt_a + ls_head-cnt_e + ls_head-cnt_w + ls_head-cnt_i + ls_head-cnt_s.
      CLEAR lv_selected.
      IF sel-error = abap_true.
        lv_selected = lv_selected + ls_head-cnt_a + ls_head-cnt_e.
      ENDIF.
      IF sel-warning = abap_true.
        lv_selected = lv_selected + ls_head-cnt_w.
      ENDIF.
      IF sel-info = abap_true.
        lv_selected = lv_selected + ls_head-cnt_i.
      ENDIF.
      IF sel-success = abap_true.
        lv_selected = lv_selected + ls_head-cnt_s.
      ENDIF.
      IF lv_selected = 0 AND lv_known = ls_head-cnt_all.
        DELETE heads INDEX lv_index.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD condense_log.

    DATA ls_msg TYPE zabap2ui5_cl_utk_util_context=>ty_s_msg.
    DATA ls_cond TYPE ty_s_cond.
    DATA ls_key TYPE ty_s_cond.
    DATA ls_meta TYPE zabap2ui5_cl_utk_util_context=>ty_s_name_value.
    DATA lv_stamp TYPE string.
    FIELD-SYMBOLS <cond> TYPE ty_s_cond.

    IF log-log_date IS NOT INITIAL.
      lv_stamp = |{ log-log_date DATE = ISO } { log-log_time TIME = ISO }|.
    ENDIF.

    LOOP AT messages INTO ls_msg.
      IF type_selected( type = ls_msg-type
                        sel  = sel ) = abap_false.
        CONTINUE.
      ENDIF.

      " the problem class of the message itself, where the utility layer
      " hands it over (PROBCLASS in the meta data): 1 very important ... 4,
      " and a message without one is of the least important class
      IF sel-probclass_msg = abap_true AND sel-probclass IS NOT INITIAL.
        READ TABLE ls_msg-t_meta INTO ls_meta WITH KEY n = `PROBCLASS`.
        IF sy-subrc = 0.
          IF ls_meta-v IS INITIAL.
            ls_meta-v = `4`.
          ENDIF.
          IF ls_meta-v > sel-probclass.
            CONTINUE.
          ENDIF.
        ENDIF.
      ENDIF.

      CLEAR ls_key.
      ls_key-type = ls_msg-type.
      ls_key-id   = ls_msg-id.
      ls_key-no   = ls_msg-no.
      IF sel-no_vars = abap_true AND ls_msg-id IS NOT INITIAL.
        " a message of a class: its number says what it is, the variables
        " and with them the text are left out of the key
        ls_key-text = text_without_vars( ls_msg ).
      ELSE.
        ls_key-v1       = ls_msg-v1.
        ls_key-v2       = ls_msg-v2.
        ls_key-v3       = ls_msg-v3.
        ls_key-v4       = ls_msg-v4.
        ls_key-text     = ls_msg-text.
        ls_key-key_text = ls_msg-text.
      ENDIF.

      READ TABLE condensed ASSIGNING <cond>
           WITH TABLE KEY type     = ls_key-type
                          id       = ls_key-id
                          no       = ls_key-no
                          v1       = ls_key-v1
                          v2       = ls_key-v2
                          v3       = ls_key-v3
                          v4       = ls_key-v4
                          key_text = ls_key-key_text.
      IF sy-subrc = 0.
        <cond>-count = <cond>-count + 1.
        IF log-log_handle IS NOT INITIAL AND log-log_handle <> <cond>-last_log.
          <cond>-logs     = <cond>-logs + 1.
          <cond>-last_log = log-log_handle.
        ENDIF.
        IF lv_stamp IS NOT INITIAL.
          IF <cond>-first IS INITIAL OR lv_stamp < <cond>-first.
            <cond>-first = lv_stamp.
          ENDIF.
          IF lv_stamp > <cond>-last.
            <cond>-last = lv_stamp.
          ENDIF.
        ENDIF.
        CONTINUE.
      ENDIF.

      ls_cond = category( ls_msg-type ).
      ls_cond-count    = 1.
      ls_cond-text     = ls_key-text.
      ls_cond-key_text = ls_key-key_text.
      ls_cond-id       = ls_key-id.
      ls_cond-no       = ls_key-no.
      ls_cond-v1       = ls_key-v1.
      ls_cond-v2       = ls_key-v2.
      ls_cond-v3       = ls_key-v3.
      ls_cond-v4       = ls_key-v4.
      IF ls_msg-id IS NOT INITIAL.
        ls_cond-msgno = |{ ls_msg-id } { ls_msg-no }|.
      ENDIF.
      IF log-log_handle IS NOT INITIAL.
        ls_cond-logs     = 1.
        ls_cond-last_log = log-log_handle.
      ENDIF.
      ls_cond-first = lv_stamp.
      ls_cond-last  = lv_stamp.
      INSERT ls_cond INTO TABLE condensed.
    ENDLOOP.

  ENDMETHOD.

  METHOD text_without_vars.

    TYPES:
      BEGIN OF ty_s_var,
        length TYPE i,
        value  TYPE string,
        name   TYPE string,
      END OF ty_s_var.
    DATA lt_var TYPE STANDARD TABLE OF ty_s_var WITH DEFAULT KEY.
    DATA ls_var TYPE ty_s_var.

    result = msg-text.

    ls_var-value = condense( msg-v1 ).
    ls_var-name  = `&1`.
    INSERT ls_var INTO TABLE lt_var.
    ls_var-value = condense( msg-v2 ).
    ls_var-name  = `&2`.
    INSERT ls_var INTO TABLE lt_var.
    ls_var-value = condense( msg-v3 ).
    ls_var-name  = `&3`.
    INSERT ls_var INTO TABLE lt_var.
    ls_var-value = condense( msg-v4 ).
    ls_var-name  = `&4`.
    INSERT ls_var INTO TABLE lt_var.

    DELETE lt_var WHERE value IS INITIAL.
    LOOP AT lt_var INTO ls_var.
      ls_var-length = strlen( ls_var-value ).
      MODIFY lt_var FROM ls_var.
    ENDLOOP.
    SORT lt_var BY length DESCENDING name ASCENDING.

    LOOP AT lt_var INTO ls_var.
      IF result CS ls_var-value.
        REPLACE FIRST OCCURRENCE OF ls_var-value IN result WITH ls_var-name.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD condensed_list.

    DATA ls_cond TYPE ty_s_cond.
    DATA lv_search TYPE string.

    lv_search = to_upper( condense( search ) ).

    LOOP AT condensed INTO ls_cond.
      IF category IS NOT INITIAL AND ls_cond-category <> category.
        CONTINUE.
      ENDIF.
      IF lv_search IS NOT INITIAL
          AND to_upper( ls_cond-text ) NS lv_search
          AND to_upper( ls_cond-msgno ) NS lv_search.
        CONTINUE.
      ENDIF.
      INSERT ls_cond INTO TABLE result.
    ENDLOOP.

    CASE sort.
      WHEN cs_sort-category.
        SORT result BY rank ASCENDING count DESCENDING text ASCENDING.
      WHEN cs_sort-text.
        SORT result BY text ASCENDING rank ASCENDING.
      WHEN cs_sort-message.
        SORT result BY id ASCENDING no ASCENDING rank ASCENDING text ASCENDING.
      WHEN OTHERS.
        SORT result BY count DESCENDING rank ASCENDING text ASCENDING.
    ENDCASE.

  ENDMETHOD.

  METHOD read_heads.

    DATA lt_handle TYPE string_table.
    DATA ls_log TYPE zabap2ui5_cl_utk_util_context=>ty_s_bal_header.
    DATA lt_count TYPE zabap2ui5_cl_utk_util_context=>ty_t_bal_header_count.
    DATA ls_count TYPE zabap2ui5_cl_utk_util_context=>ty_s_bal_header_count.
    DATA ls_head TYPE ty_s_head.

    LOOP AT logs INTO ls_log.
      INSERT ls_log-log_handle INTO TABLE lt_handle.
    ENDLOOP.
    IF lt_handle IS INITIAL.
      RETURN.
    ENDIF.

    " the caller reads the headers on Standard ABAP only
    lt_count = zabap2ui5_cl_utk_util_context=>bal_get_headers( lt_handle ).

    LOOP AT lt_count INTO ls_count.
      CLEAR ls_head.
      ls_head-log_handle = ls_count-log_handle.
      ls_head-tcode      = ls_count-tcode.
      ls_head-program    = ls_count-program.
      ls_head-mode       = ls_count-mode.
      ls_head-probclass  = ls_count-probclass.
      ls_head-cnt_all    = ls_count-cnt_all.
      ls_head-cnt_a      = ls_count-cnt_a.
      ls_head-cnt_e      = ls_count-cnt_e.
      ls_head-cnt_w      = ls_count-cnt_w.
      ls_head-cnt_i      = ls_count-cnt_i.
      ls_head-cnt_s      = ls_count-cnt_s.
      INSERT ls_head INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD free_logs.

    " never raises, and does nothing on ABAP Cloud - a failure leaves the
    " memory as it is
    zabap2ui5_cl_utk_util_context=>bal_refresh( handles ).

  ENDMETHOD.

  METHOD on_condense.

    DATA lt_log TYPE zabap2ui5_cl_utk_util_context=>ty_t_bal_header.
    DATA lt_log_by_handle TYPE zabap2ui5_cl_utk_util_context=>ty_t_bal_header.
    DATA ls_log TYPE zabap2ui5_cl_utk_util_context=>ty_s_bal_header.
    DATA lt_head TYPE ty_t_head.
    DATA ls_head TYPE ty_s_head.
    DATA lt_handle TYPE string_table.
    DATA lt_pack TYPE string_table.
    DATA lv_handle TYPE string.
    DATA lt_msg TYPE zabap2ui5_cl_utk_util_context=>ty_t_msg.
    DATA lt_key TYPE ty_t_cond_key.
    DATA lv_pack TYPE i.
    DATA lv_read TYPE i.
    DATA lv_failed TYPE i.
    DATA lx_error TYPE REF TO cx_root.

    IF mv_check_authorized = abap_false.
      RETURN.
    ENDIF.

    CLEAR: mt_cond_all, mt_cond, mv_cond_info, mv_cond_category, mv_cond_search.

    IF ms_cond_sel-error = abap_false AND ms_cond_sel-warning = abap_false
        AND ms_cond_sel-info = abap_false AND ms_cond_sel-success = abap_false.
      client->message_toast_display( `Choose at least one message type` ).
      RETURN.
    ENDIF.

    " every log of the selection - the list of the mode Logs stops at 500
    TRY.
        search_logs( EXPORTING max_rows = 0
                     IMPORTING logs     = lt_log ).
      CATCH cx_root INTO lx_error.
        client->message_box_display( text = search_error_text( lx_error )
                                     type = `error` ).
        RETURN.
    ENDTRY.

    IF mv_check_cloud = abap_true.
      " ABAP Cloud: no transaction, program, problem class or log mode in
      " the released API - the message types are applied while condensing
      LOOP AT lt_log INTO ls_log.
        INSERT ls_log-log_handle INTO TABLE lt_handle.
      ENDLOOP.
    ELSE.
      TRY.
          lt_head = read_heads( lt_log ).
        CATCH cx_root INTO lx_error.
          client->message_box_display( text = |The log headers (BALHDR) cannot be read: { lx_error->get_text( ) }|
                                       type = `error` ).
          RETURN.
      ENDTRY.
      filter_heads( EXPORTING sel   = ms_cond_sel
                    CHANGING  heads = lt_head ).
      SORT lt_head BY log_handle.
      " in the order of the search, the newest log first
      LOOP AT lt_log INTO ls_log.
        READ TABLE lt_head INTO ls_head WITH KEY log_handle = ls_log-log_handle BINARY SEARCH.
        IF sy-subrc = 0.
          INSERT ls_log-log_handle INTO TABLE lt_handle.
        ENDIF.
      ENDLOOP.
    ENDIF.

    " the date and time of a log, for the first and the last occurrence
    lt_log_by_handle = lt_log.
    SORT lt_log_by_handle BY log_handle.

    lv_pack = ms_cond_sel-pack.
    IF lv_pack <= 0.
      lv_pack = mc_max_rows.
      ms_cond_sel-pack = lv_pack.
    ENDIF.

    LOOP AT lt_handle INTO lv_handle.
      TRY.
          lt_msg = zabap2ui5_cl_utk_util_context=>bal_read_by_handle( lv_handle ).
          CLEAR ls_log.
          READ TABLE lt_log_by_handle INTO ls_log WITH KEY log_handle = lv_handle BINARY SEARCH.
          condense_log( EXPORTING messages  = lt_msg
                                  sel       = ms_cond_sel
                                  log       = ls_log
                        CHANGING  condensed = lt_key ).
          lv_read = lv_read + 1.
        CATCH zabap2ui5_cx_utk_util_error.
          " deleted since the search, or not readable - counted, not fatal
          lv_failed = lv_failed + 1.
      ENDTRY.
      INSERT lv_handle INTO TABLE lt_pack.
      IF lines( lt_pack ) >= lv_pack.
        free_logs( lt_pack ).
        CLEAR lt_pack.
      ENDIF.
    ENDLOOP.
    free_logs( lt_pack ).

    mt_cond_all = lt_key.
    mt_cond = condensed_list( condensed = mt_cond_all
                              sort      = mv_cond_sort ).

    mv_cond_info = |{ lv_read } of { lines( lt_log ) } logs read, { lines( mt_cond_all ) } distinct messages|.
    IF lv_failed > 0.
      mv_cond_info = |{ mv_cond_info } - { lv_failed } logs could not be read|.
    ENDIF.
    IF lt_log IS INITIAL.
      client->message_toast_display( `No logs match the selection` ).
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

        " the select-options handle their own events and popups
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
    DATA lv_from TYPE d.
    FIELD-SYMBOLS <filter> TYPE zabap2ui5_cl_utk_util_context=>ty_s_filter_multi.
    DATA temp1 TYPE zabap2ui5_cl_utk_var_filter=>ty_t_label.
    DATA temp2 LIKE LINE OF temp1.

    mv_check_authorized = zabap2ui5_cl_asc_auth=>check( zabap2ui5_if_asc_auth=>cs_action-log_display ).
    mv_check_cloud = zabap2ui5_cl_utk_util_context=>check_abap_cloud( ).

    mv_mode = cs_mode-logs.
    mv_cond_sort = cs_sort-count.
    " every message type, all logs, any mode - and packages of 500 logs
    ms_cond_sel-error   = abap_true.
    ms_cond_sel-warning = abap_true.
    ms_cond_sel-info    = abap_true.
    ms_cond_sel-success = abap_true.
    ms_cond_sel-pack    = mc_max_rows.

    " a start by URL or tile presets the selection like factory( ) does
    IF mo_parent_view IS NOT BOUND AND ms_preset IS INITIAL.
      ms_preset-object      = client->get_start_param( `object` ).
      ms_preset-subobject   = client->get_start_param( `subobject` ).
      ms_preset-external_id = client->get_start_param( `id` ).
    ENDIF.

    ls_variant-handle01 = `ZASC_LOG`.
    " the Name column of the select-options: a label, the field under it
    CLEAR temp1.
    temp2-name = `OBJECT`.
    temp2-label = `Object`.
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `SUBOBJECT`.
    temp2-label = `Subobject`.
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `EXTERNAL_ID`.
    temp2-label = `External ID`.
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `USER`.
    temp2-label = `User`.
    INSERT temp2 INTO TABLE temp1.
    mo_filter = zabap2ui5_cl_utk_var_filter=>factory_by_data( val       = ls_sel
                                                          s_variant = ls_variant
                                                          t_label   = temp1 ).
    mo_filter->ms_result-tab_name = `Log`.

    LOOP AT mo_filter->ms_result-t_filter ASSIGNING <filter>.
      CASE <filter>-name.
        WHEN `OBJECT`.
          <filter>-t_range = zabap2ui5_cl_asc_sel=>range_by_input( to_upper( ms_preset-object ) ).
        WHEN `SUBOBJECT`.
          <filter>-t_range = zabap2ui5_cl_asc_sel=>range_by_input( to_upper( ms_preset-subobject ) ).
        WHEN `EXTERNAL_ID`.
          <filter>-t_range = zabap2ui5_cl_asc_sel=>range_by_input( ms_preset-external_id ).
        WHEN OTHERS.
          CONTINUE.
      ENDCASE.
      <filter>-t_token = zabap2ui5_cl_utk_util_context=>filter_get_token_t_by_range_t( <filter>-t_range ).
    ENDLOOP.

    " the last week, as SLG1 proposes the day
    lv_from = zabap2ui5_cl_utk_util_context=>sy_get( )-datum - 7.
    mv_date_from = lv_from.
    mv_date_to   = zabap2ui5_cl_utk_util_context=>sy_get( )-datum.
    mv_time_from = `000000`.
    mv_time_to   = `235959`.

    IF mv_check_authorized = abap_true AND ms_preset IS NOT INITIAL.
      on_search( ).
    ENDIF.

    view_display( ).

  ENDMETHOD.

  METHOD on_event.

    DATA lx_error TYPE REF TO cx_root.

    CASE client->get_event( ).

      WHEN `LOG_SEARCH`.
        on_search( ).
        view_display( ).

      WHEN `LOG_SELECT`.
        on_select( ).
        view_display( ).

      WHEN `LOG_MODE`.
        view_display( ).

      WHEN `LOG_CONDENSE`.
        on_condense( ).
        view_display( ).

      WHEN `LOG_COND_LIST`.
        " a category, a text or an order chosen - the run is not repeated
        mt_cond = condensed_list( condensed = mt_cond_all
                                  category  = mv_cond_category
                                  search    = mv_cond_search
                                  sort      = mv_cond_sort ).
        view_display( ).

      WHEN `LOG_EXPORT`.
        " the list as it is shown - category, text and order applied
        TRY.
            zabap2ui5_cl_asc_file=>download( client = client
                                        file   = zabap2ui5_cl_asc_file=>get_file(
                                                     val    = export_rows( mt_cond )
                                                     format = zabap2ui5_cl_asc_file=>cs_format-xlsx
                                                     name   = `log_condensed` ) ).
          CATCH cx_root INTO lx_error.
            client->message_box_display( text = lx_error->get_text( )
                                         type = `error` ).
        ENDTRY.

      WHEN zabap2ui5_cl_utk_pop_log=>cs_event-filter.
        " the type filter of the message list - it reacts while rendering
        view_display( ).

      WHEN `LOG_CLOSE_MESSAGES`.
        CLEAR: mo_log, mv_log_title.
        view_display( ).

      WHEN `BACK`.
        client->nav_app_leave( ).

    ENDCASE.

  ENDMETHOD.

  METHOD search_error_text.

    " the cause is asked with a cast down the chain (IS INSTANCE OF has no
    " 7.02 downport): without the application log the search finds neither
    " its types (BAL_S_LFIL, BALHDR_T) nor its function module BAL_DB_SEARCH
    DATA lo_no_type TYPE REF TO cx_sy_create_data_error.
    DATA lo_no_func TYPE REF TO cx_sy_dyn_call_illegal_func.
    DATA lo_x       TYPE REF TO cx_root.

    lo_x = error.
    WHILE lo_x IS BOUND AND lo_no_type IS NOT BOUND AND lo_no_func IS NOT BOUND.
      TRY.
          lo_no_type ?= lo_x.
        CATCH cx_sy_move_cast_error.
          TRY.
              lo_no_func ?= lo_x.
            CATCH cx_sy_move_cast_error.
              lo_x = lo_x->previous.
          ENDTRY.
      ENDTRY.
    ENDWHILE.

    IF lo_no_type IS BOUND OR lo_no_func IS BOUND.
      result = `This system has no application log (BAL): its types and the function module BAL_DB_SEARCH are missing, as in the demo without an SAP system.`.
    ELSE.
      result = |The application log could not be searched: { error->get_text( ) }|.
    ENDIF.

  ENDMETHOD.

  METHOD on_search.

    DATA lv_more TYPE abap_bool.
        DATA lx_error TYPE REF TO cx_root.

    IF mv_check_authorized = abap_false.
      RETURN.
    ENDIF.

    CLEAR: mt_log, mo_log, mv_log_title.
    TRY.
        search_logs( EXPORTING max_rows = mc_max_rows
                     IMPORTING logs     = mt_log
                               more     = lv_more ).
      CATCH cx_root INTO lx_error.
        client->message_box_display( text = search_error_text( lx_error )
                                     type = `error` ).
        RETURN.
    ENDTRY.
    IF lv_more = abap_true.
      client->message_toast_display( |Only the newest { mc_max_rows } logs are shown| ).
    ELSEIF mt_log IS INITIAL.
      client->message_toast_display( `No logs match the selection` ).
    ENDIF.

  ENDMETHOD.

  METHOD search_logs.

    DATA lt_filter TYPE zabap2ui5_cl_utk_util_context=>ty_t_filter_multi.
    DATA lv_from TYPE d.
    DATA lv_to TYPE d.

    CLEAR: logs, more.
    lt_filter = mo_filter->ms_result-t_filter.
    lv_from = zabap2ui5_cl_asc_sel=>date( mv_date_from ).
    lv_to   = zabap2ui5_cl_asc_sel=>date( mv_date_to ).

    logs = zabap2ui5_cl_utk_util_context=>bal_search(
               object    = zabap2ui5_cl_asc_sel=>single( filter = lt_filter
                                                     name   = `OBJECT` )
               subobject = zabap2ui5_cl_asc_sel=>single( filter = lt_filter
                                                     name   = `SUBOBJECT` )
               id        = zabap2ui5_cl_asc_sel=>single( filter = lt_filter
                                                     name   = `EXTERNAL_ID` )
               date_from = lv_from
               date_to   = lv_to
               user      = zabap2ui5_cl_asc_sel=>single( filter = lt_filter
                                                     name   = `USER` ) ).

    filter_time( EXPORTING date_from = lv_from
                           time_from = mv_time_from
                           date_to   = lv_to
                           time_to   = mv_time_to
                 CHANGING  logs      = logs ).

    filter_logs( EXPORTING filter   = lt_filter
                           max_rows = max_rows
                 IMPORTING more     = more
                 CHANGING  logs     = logs ).

  ENDMETHOD.

  METHOD filter_time.

    DATA ls_log TYPE zabap2ui5_cl_utk_util_context=>ty_s_bal_header.
    DATA lv_index TYPE i.
    DATA lv_from TYPE t.
    DATA lv_to TYPE t.
    DATA lv_check_from TYPE abap_bool.
    DATA lv_check_to TYPE abap_bool.
    DATA lv_text TYPE string.

    lv_text = condense( time_from ).
    IF strlen( lv_text ) = 6 AND lv_text CO `0123456789` AND lv_text <> `000000` AND date_from IS NOT INITIAL.
      lv_from = lv_text.
      lv_check_from = abap_true.
    ENDIF.
    lv_text = condense( time_to ).
    IF strlen( lv_text ) = 6 AND lv_text CO `0123456789` AND lv_text <> `235959` AND date_to IS NOT INITIAL.
      lv_to = lv_text.
      lv_check_to = abap_true.
    ENDIF.
    IF lv_check_from = abap_false AND lv_check_to = abap_false.
      RETURN.
    ENDIF.

    LOOP AT logs INTO ls_log.
      lv_index = sy-tabix.
      IF lv_check_from = abap_true AND ls_log-log_date = date_from AND ls_log-log_time < lv_from.
        DELETE logs INDEX lv_index.
        CONTINUE.
      ENDIF.
      IF lv_check_to = abap_true AND ls_log-log_date = date_to AND ls_log-log_time > lv_to.
        DELETE logs INDEX lv_index.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD export_rows.

    DATA ls_cond TYPE ty_s_cond.
    DATA ls_row TYPE ty_s_export.
    DATA lv_total TYPE i.

    LOOP AT condensed INTO ls_cond.
      CLEAR ls_row.
      ls_row-category  = ls_cond-category.
      ls_row-count     = ls_cond-count.
      ls_row-logs      = ls_cond-logs.
      ls_row-message   = ls_cond-text.
      ls_row-msg_class = ls_cond-id.
      ls_row-msg_no    = ls_cond-no.
      ls_row-first_log = ls_cond-first.
      ls_row-last_log  = ls_cond-last.
      INSERT ls_row INTO TABLE result.
      lv_total = lv_total + ls_cond-count.
    ENDLOOP.

    IF result IS NOT INITIAL.
      CLEAR ls_row.
      ls_row-category = `Total`.
      ls_row-count    = lv_total.
      INSERT ls_row INTO TABLE result.
    ENDIF.

  ENDMETHOD.

  METHOD on_select.

    DATA ls_log TYPE zabap2ui5_cl_utk_util_context=>ty_s_bal_header.

    " the browser names the row, the log itself comes from the list read here
    READ TABLE mt_log INTO ls_log WITH KEY log_handle = client->get_event_arg( ).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    IF zabap2ui5_cl_asc_auth=>check( action = zabap2ui5_if_asc_auth=>cs_action-log_display
                                 object = ls_log-object ) = abap_false.
      client->message_box_display( text = |You are not authorized to display the logs of { ls_log-object }.|
                                   type = `error` ).
      RETURN.
    ENDIF.

    " exactly the chosen log, by its handle (bal_read_by_handle)
    mo_log = zabap2ui5_cl_utk_pop_log=>factory_by_handle( ls_log-log_handle ).
    mv_log_title = |Messages - { ls_log-object } { ls_log-subobject } { ls_log-external_id }|.

  ENDMETHOD.

  METHOD view_condensed.

    DATA form TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA list TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA ls_cond TYPE ty_s_cond.
    DATA lv_header TYPE boolean.
    DATA lv_count_all TYPE i.
    DATA lv_count_error TYPE i.
    DATA lv_count_warning TYPE i.
    DATA lv_count_info TYPE i.
    DATA lv_count_success TYPE i.

    lv_header = boolc( mv_check_cloud = abap_false ).

    IF mv_check_cloud = abap_true.
      content->tag( `MessageStrip`
          )->a( n = `text`     v = `Transaction, program, problem class and log mode select by the log header (BALHDR) - Standard ABAP only. On ABAP Cloud the message types narrow the run down.`
          )->a( n = `type`     v = `Information`
          )->a( n = `showIcon` b = abap_true
          )->a( n = `class`    v = `sapUiSmallMarginTop` ).
    ENDIF.

    form = content->ele( `HBox`
        )->a( n = `wrap`       v = `Wrap`
        )->a( n = `alignItems` v = `End`
        )->a( n = `class`      v = `sapUiSmallMarginTop` ).

    form->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMarginEnd`
        )->tag( `Label`
            )->a( n = `text` v = `Transaction`
        )->tag( `Input`
            )->a( n = `value`       v = client->_bind( ms_cond_sel-tcode )
            )->a( n = `placeholder` v = `e.g. VA01, VA*, !VA05`
            )->a( n = `tooltip`     v = `Several values with commas, * for a pattern, A..B for an interval, ! to exclude`
            )->a( n = `enabled`     b = lv_header
            )->a( n = `width`       v = `12rem` ).

    form->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMarginEnd`
        )->tag( `Label`
            )->a( n = `text` v = `Program`
        )->tag( `Input`
            )->a( n = `value`       v = client->_bind( ms_cond_sel-program )
            )->a( n = `placeholder` v = `e.g. Z*, !ZTEST*`
            )->a( n = `tooltip`     v = `Several values with commas, * for a pattern, A..B for an interval, ! to exclude`
            )->a( n = `enabled`     b = lv_header
            )->a( n = `width`       v = `12rem` ).

    form->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMarginEnd`
        )->tag( `Label`
            )->a( n = `text` v = `Problem Class`
        )->ele( `SegmentedButton`
            )->a( n = `selectedKey` v = client->_bind( ms_cond_sel-probclass )
            )->a( n = `enabled`     b = lv_header
            )->ele( `items`
                )->tag( `SegmentedButtonItem`
                    )->a( n = `key`  v = ``
                    )->a( n = `text` v = `All`
                )->tag( `SegmentedButtonItem`
                    )->a( n = `key`     v = `1`
                    )->a( n = `text`    v = `Very important`
                    )->a( n = `tooltip` v = `Only the very important logs`
                )->tag( `SegmentedButtonItem`
                    )->a( n = `key`     v = `2`
                    )->a( n = `text`    v = `Important`
                    )->a( n = `tooltip` v = `The very important and the important logs`
                )->tag( `SegmentedButtonItem`
                    )->a( n = `key`     v = `3`
                    )->a( n = `text`    v = `Less important`
                    )->a( n = `tooltip` v = `Also the less important logs` ).

    form->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMarginEnd`
        )->tag( `Label`
            )->a( n = `text` v = `Class of`
        )->tag( `CheckBox`
            )->a( n = `text`     v = `Each message`
            )->a( n = `tooltip`  v = `The problem class of each message decides, not that of its log`
            )->a( n = `enabled`  b = lv_header
            )->a( n = `selected` v = client->_bind( ms_cond_sel-probclass_msg ) ).

    form->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMarginEnd`
        )->tag( `Label`
            )->a( n = `text` v = `Log Mode`
        )->ele( `SegmentedButton`
            )->a( n = `selectedKey` v = client->_bind( ms_cond_sel-mode )
            )->a( n = `enabled`     b = lv_header
            )->ele( `items`
                )->tag( `SegmentedButtonItem`
                    )->a( n = `key`  v = ``
                    )->a( n = `text` v = `Any`
                )->tag( `SegmentedButtonItem`
                    )->a( n = `key`  v = `D`
                    )->a( n = `text` v = `Dialog`
                )->tag( `SegmentedButtonItem`
                    )->a( n = `key`  v = `B`
                    )->a( n = `text` v = `Batch`
                )->tag( `SegmentedButtonItem`
                    )->a( n = `key`  v = `I`
                    )->a( n = `text` v = `Batch input` ).

    form->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMarginEnd`
        )->tag( `Label`
            )->a( n = `text` v = `Logs per Package`
        )->tag( `StepInput`
            )->a( n = `value` v = client->_bind( ms_cond_sel-pack )
            )->a( n = `min`   v = `1`
            )->a( n = `step`  v = `100`
            )->a( n = `width` v = `9rem` ).

    form->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMarginEnd`
        )->tag( `Label`
            )->a( n = `text` v = `Variables`
        )->tag( `CheckBox`
            )->a( n = `text`     v = `Leave out`
            )->a( n = `tooltip`  v = `A message counts as the same whatever its variables are`
            )->a( n = `selected` v = client->_bind( ms_cond_sel-no_vars ) ).

    form->ele( `VBox`
        )->tag( `Label`
            )->a( n = `text` v = `Message Types`
        )->ele( `HBox`
            )->tag( `CheckBox`
                )->a( n = `text`     v = `Error`
                )->a( n = `selected` v = client->_bind( ms_cond_sel-error )
            )->tag( `CheckBox`
                )->a( n = `text`     v = `Warning`
                )->a( n = `selected` v = client->_bind( ms_cond_sel-warning )
            )->tag( `CheckBox`
                )->a( n = `text`     v = `Info`
                )->a( n = `selected` v = client->_bind( ms_cond_sel-info )
            )->tag( `CheckBox`
                )->a( n = `text`     v = `Success`
                )->a( n = `selected` v = client->_bind( ms_cond_sel-success ) ).

    IF mv_cond_info IS NOT INITIAL.
      content->tag( `MessageStrip`
          )->a( n = `text`     t = mv_cond_info
          )->a( n = `type`     v = `Information`
          )->a( n = `showIcon` b = abap_true
          )->a( n = `class`    v = `sapUiSmallMarginTop` ).
    ENDIF.

    " the distinct messages of each category, in the filter buttons
    LOOP AT mt_cond_all INTO ls_cond.
      lv_count_all = lv_count_all + 1.
      CASE ls_cond-rank.
        WHEN 1.
          lv_count_error = lv_count_error + 1.
        WHEN 2.
          lv_count_warning = lv_count_warning + 1.
        WHEN 4.
          lv_count_success = lv_count_success + 1.
        WHEN OTHERS.
          lv_count_info = lv_count_info + 1.
      ENDCASE.
    ENDLOOP.

    content->ele( `HBox`
        )->a( n = `wrap`       v = `Wrap`
        )->a( n = `alignItems` v = `Center`
        )->a( n = `class`      v = `sapUiSmallMarginTop`
        )->ele( `SegmentedButton`
            )->a( n = `selectedKey`     v = client->_bind( mv_cond_category )
            )->a( n = `selectionChange` v = client->_event( `LOG_COND_LIST` )
            )->a( n = `class`           v = `sapUiSmallMarginEnd`
            )->ele( `items`
                )->tag( `SegmentedButtonItem`
                    )->a( n = `key`  v = ``
                    )->a( n = `text` t = |All ({ lv_count_all })|
                )->tag( `SegmentedButtonItem`
                    )->a( n = `key`  v = `Error`
                    )->a( n = `icon` v = `sap-icon://message-error`
                    )->a( n = `text` t = |{ lv_count_error }|
                )->tag( `SegmentedButtonItem`
                    )->a( n = `key`  v = `Warning`
                    )->a( n = `icon` v = `sap-icon://message-warning`
                    )->a( n = `text` t = |{ lv_count_warning }|
                )->tag( `SegmentedButtonItem`
                    )->a( n = `key`  v = `Info`
                    )->a( n = `icon` v = `sap-icon://message-information`
                    )->a( n = `text` t = |{ lv_count_info }|
                )->tag( `SegmentedButtonItem`
                    )->a( n = `key`  v = `Success`
                    )->a( n = `icon` v = `sap-icon://message-success`
                    )->a( n = `text` t = |{ lv_count_success }|
            )->end(
        )->end(
        )->tag( `SearchField`
            )->a( n = `value`       v = client->_bind( mv_cond_search )
            )->a( n = `search`      v = client->_event( `LOG_COND_LIST` )
            )->a( n = `placeholder` v = `Message text or class`
            )->a( n = `width`       v = `16rem`
            )->a( n = `class`       v = `sapUiSmallMarginEnd`
        )->tag( `Label`
            )->a( n = `text`  v = `Sort by`
            )->a( n = `class` v = `sapUiTinyMarginEnd`
        )->ele( `SegmentedButton`
            )->a( n = `selectedKey`     v = client->_bind( mv_cond_sort )
            )->a( n = `selectionChange` v = client->_event( `LOG_COND_LIST` )
            )->ele( `items`
                )->tag( `SegmentedButtonItem`
                    )->a( n = `key`  v = cs_sort-count
                    )->a( n = `text` v = `Count`
                )->tag( `SegmentedButtonItem`
                    )->a( n = `key`  v = cs_sort-category
                    )->a( n = `text` v = `Category`
                )->tag( `SegmentedButtonItem`
                    )->a( n = `key`  v = cs_sort-text
                    )->a( n = `text` v = `Text`
                )->tag( `SegmentedButtonItem`
                    )->a( n = `key`  v = cs_sort-message
                    )->a( n = `text` v = `Message Class`
            )->end(
        )->end(
        )->tag( `Button`
            )->a( n = `text`    v = `Export`
            )->a( n = `icon`    v = `sap-icon://excel-attachment`
            )->a( n = `tooltip` v = `The list as shown, with the total of the counts (.xlsx)`
            )->a( n = `class`   v = `sapUiSmallMarginBegin`
            )->a( n = `press`   v = client->_event( `LOG_EXPORT` ) ).

    list = content->ele( `Table`
        )->a( n = `headerText` v = `Condensed Messages`
        )->a( n = `noDataText` v = `No messages - choose a selection and press Condense`
        )->a( n = `growing`    b = abap_true
        )->a( n = `items`      v = client->_bind( mt_cond ) ).

    list->ele( `columns`
        )->ele( `Column`
            )->a( n = `width` v = `9rem`
            )->tag( `Text`
                )->a( n = `text` v = `Category`
        )->end(
        )->ele( `Column`
            )->a( n = `width`  v = `6rem`
            )->a( n = `hAlign` v = `End`
            )->tag( `Text`
                )->a( n = `text` v = `Count`
        )->end(
        )->ele( `Column`
            )->a( n = `width`          v = `5rem`
            )->a( n = `hAlign`         v = `End`
            )->a( n = `minScreenWidth` v = `Tablet`
            )->a( n = `demandPopin`    b = abap_true
            )->tag( `Text`
                )->a( n = `text` v = `Logs`
        )->end(
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text` v = `Message`
        )->end(
        )->ele( `Column`
            )->a( n = `width`          v = `11rem`
            )->a( n = `minScreenWidth` v = `Desktop`
            )->a( n = `demandPopin`    b = abap_true
            )->tag( `Text`
                )->a( n = `text` v = `First Log`
        )->end(
        )->ele( `Column`
            )->a( n = `width`          v = `11rem`
            )->a( n = `minScreenWidth` v = `Desktop`
            )->a( n = `demandPopin`    b = abap_true
            )->tag( `Text`
                )->a( n = `text` v = `Last Log`
        )->end(
        )->ele( `Column`
            )->a( n = `width`          v = `11rem`
            )->a( n = `minScreenWidth` v = `Tablet`
            )->a( n = `demandPopin`    b = abap_true
            )->tag( `Text`
                )->a( n = `text` v = `Message Class / Number` ).

    list->ele( `items`
        )->ele( `ColumnListItem`
            )->ele( `cells`
                )->tag( `ObjectStatus`
                    )->a( n = `text`  v = `{CATEGORY}`
                    )->a( n = `icon`  v = `{ICON}`
                    )->a( n = `state` v = `{STATE}`
                )->tag( `ObjectNumber`
                    )->a( n = `number` v = `{COUNT}`
                )->tag( `Text`
                    )->a( n = `text` v = `{LOGS}`
                )->tag( `Text`
                    )->a( n = `text` v = `{TEXT}`
                )->tag( `Text`
                    )->a( n = `text` v = `{FIRST}`
                )->tag( `Text`
                    )->a( n = `text` v = `{LAST}`
                )->tag( `Text`
                    )->a( n = `text` v = `{MSGNO}` ).

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA page TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA content TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA list TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA ls_log TYPE zabap2ui5_cl_utk_util_context=>ty_s_bal_header.
    DATA lv_counted TYPE abap_bool.
    DATA panel TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA lv_button_text TYPE string.
    DATA lv_button_event TYPE string.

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
              )->a( n = `title`          v = `Application Log`
              )->a( n = `navButtonPress` v = client->_event( `BACK` )
              )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).
    ENDIF.

    content = page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin` ).

    IF mv_check_authorized = abap_false.
      content->tag( `MessageStrip`
          )->a( n = `text`     v = `You are not authorized to display application logs (transaction SLG1).`
          )->a( n = `type`     v = `Error`
          )->a( n = `showIcon` b = abap_true ).
    ELSE.

      content->ele( `SegmentedButton`
          )->a( n = `selectedKey`     v = client->_bind( mv_mode )
          )->a( n = `selectionChange` v = client->_event( `LOG_MODE` )
          )->a( n = `class`           v = `sapUiSmallMarginBottom`
          )->ele( `items`
              )->tag( `SegmentedButtonItem`
                  )->a( n = `key`  v = cs_mode-logs
                  )->a( n = `icon` v = `sap-icon://list`
                  )->a( n = `text` v = `Logs`
              )->tag( `SegmentedButtonItem`
                  )->a( n = `key`  v = cs_mode-condensed
                  )->a( n = `icon` v = `sap-icon://group-2`
                  )->a( n = `text` v = `Condensed` ).

      IF mv_mode = cs_mode-condensed.
        lv_button_text  = `Condense`.
        lv_button_event = `LOG_CONDENSE`.
      ELSE.
        lv_button_text  = `Search`.
        lv_button_event = `LOG_SEARCH`.
      ENDIF.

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
                  )->a( n = `class`         v = `sapUiTinyMarginEnd`
              )->tag( `TimePicker`
                  )->a( n = `value`         v = client->_bind( mv_time_from )
                  )->a( n = `valueFormat`   v = `HHmmss`
                  )->a( n = `displayFormat` v = `HH:mm`
                  )->a( n = `tooltip`       v = `From this time on the first day`
                  )->a( n = `width`         v = `7rem`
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
                  )->a( n = `class`         v = `sapUiTinyMarginEnd`
              )->tag( `TimePicker`
                  )->a( n = `value`         v = client->_bind( mv_time_to )
                  )->a( n = `valueFormat`   v = `HHmmss`
                  )->a( n = `displayFormat` v = `HH:mm`
                  )->a( n = `tooltip`       v = `Up to this time on the last day`
                  )->a( n = `width`         v = `7rem`
                  )->a( n = `class`         v = `sapUiSmallMarginEnd`
          )->end(
          )->tag( `Button`
              )->a( n = `text`  t = lv_button_text
              )->a( n = `icon`  v = `sap-icon://search`
              )->a( n = `type`  v = `Emphasized`
              )->a( n = `press` v = client->_event( lv_button_event ) ).

      mo_filter->set_output( client = client
                             view   = content ).

      IF mv_mode = cs_mode-condensed.
        view_condensed( content ).
      ELSE.

      " bal_search fills the number of messages on Standard ABAP; ABAP Cloud
      " reads the headers only - there the column stays hidden
      LOOP AT mt_log INTO ls_log WHERE msg_count > 0.
        lv_counted = abap_true.
        EXIT.
      ENDLOOP.

      list = content->ele( `Table`
          )->a( n = `headerText` v = `Logs`
          )->a( n = `noDataText` v = `No logs - choose a selection and press Search`
          )->a( n = `growing`    b = abap_true
          )->a( n = `items`      v = client->_bind( mt_log ) ).

      list->ele( `columns`
          )->ele( `Column`
              )->a( n = `width` v = `7rem`
              )->tag( `Text`
                  )->a( n = `text` v = `Date`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `6rem`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Time`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `8rem`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `User`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `12rem`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Object`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `12rem`
              )->a( n = `minScreenWidth` v = `Desktop`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Subobject`
          )->end(
          )->ele( `Column`
              )->tag( `Text`
                  )->a( n = `text` v = `External ID`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `6rem`
              )->a( n = `hAlign`         v = `End`
              )->a( n = `visible`        b = lv_counted
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Messages` ).

      list->ele( `items`
          )->ele( `ColumnListItem`
              )->a( n = `type`  v = `Active`
              )->a( n = `press` v = client->_event( val = `LOG_SELECT`
                                                    arg = `${LOG_HANDLE}` )
              )->ele( `cells`
                  )->tag( `Text`
                      )->a( n = `text` v = `{LOG_DATE}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{LOG_TIME}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{USER}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{OBJECT}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{SUBOBJECT}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{EXTERNAL_ID}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{MSG_COUNT}` ).

      IF mo_log IS BOUND.
        panel = content->ele( `Panel`
            )->a( n = `class` v = `sapUiSmallMarginTop` ).
        panel->ele( `headerToolbar`
            )->ele( `Toolbar`
                )->tag( `Title`
                    )->a( n = `text` t = mv_log_title
                )->tag( `ToolbarSpacer`
                )->tag( `Button`
                    )->a( n = `icon`    v = `sap-icon://decline`
                    )->a( n = `tooltip` v = `Close the messages`
                    )->a( n = `type`    v = `Transparent`
                    )->a( n = `press`   v = client->_event( `LOG_CLOSE_MESSAGES` ) ).
        " the message list of ui-toolkit, embedded: it renders into the panel
        mo_log->mo_parent_view = panel->ele( `content` ).
        mo_log->zabap2ui5_if_app~main( client ).
        " the node is this roundtrip's only - never kept in the draft
        CLEAR: mo_log->mv_view_display, mo_log->mo_parent_view.
      ENDIF.

      ENDIF.

    ENDIF.

    IF mo_parent_view IS BOUND.
      mv_view_display = abap_true.
    ELSE.
      client->view_display( view->stringify( ) ).
    ENDIF.

  ENDMETHOD.

ENDCLASS.
