"! Background jobs - what SM37 shows in SAP GUI: the jobs of a name, user,
"! status and time span, newest first, the job log of the job chosen
"! (z2ui5_cl_utk_pop_log), Cancel for a job that waits or runs and Schedule
"! Job, which asks for a report and opens the job popup of ui-toolkit
"! (z2ui5_cl_utk_pop_job).
"!
"! ABAP Cloud has application jobs and no released API that lists them:
"! there the list is the jobs the user scheduled through the job popup
"! (z2ui5_cl_utk_pop_job=&gt;history_read( )), each with its current status
"! (job_get_status), with Refresh, Cancel Job, Forget (the entry of the
"! list, the job is not touched) and Schedule Job, which asks for a job
"! template.
"!
"! The hook is asked for the list (job_display) and again for each job
"! cancelled (job_cancel, the job name) and each job scheduled
"! (job_schedule, the report or the job template). A job cancelled is taken
"! from the server-side copy of the list, never from what the browser
"! sends back.
"!
"! Start with ?app_start=z2ui5_cl_asc_app_job. Embedded like
"! z2ui5_cl_asc_app_maint (mo_parent_view, mv_view_display).
CLASS zabap2ui5_cl_asc_app_job DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zabap2ui5_if_app.

    TYPES:
      "! the select-options - job_search takes them as ranges
      BEGIN OF ty_s_sel,
        jobname TYPE string,
        user    TYPE string,
      END OF ty_s_sel.

    TYPES:
      "! the status check boxes of SM37
      BEGIN OF ty_s_status,
        scheduled TYPE abap_bool,
        released  TYPE abap_bool,
        ready     TYPE abap_bool,
        active    TYPE abap_bool,
        finished  TYPE abap_bool,
        cancelled TYPE abap_bool,
      END OF ty_s_status.

    TYPES:
      BEGIN OF ty_s_row,
        jobname     TYPE string,
        jobcount    TYPE string,
        status      TYPE string,
        status_text TYPE string,
        "! the ValueState of the status
        state       TYPE string,
        user        TYPE string,
        start_date  TYPE d,
        start_time  TYPE t,
        end_date    TYPE d,
        end_time    TYPE t,
        "! the job waits or runs: Cancel is offered
        cancellable TYPE abap_bool,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

    TYPES:
      "! ABAP Cloud: a job the user scheduled through the job popup
      BEGIN OF ty_s_hist,
        jobname       TYPE string,
        jobcount      TYPE string,
        "! the job template, on Standard ABAP the report
        template      TYPE string,
        job_text      TYPE string,
        "! when it was scheduled, UTC, as a text
        scheduled     TYPE string,
        period_text   TYPE string,
        status        TYPE string,
        status_text   TYPE string,
        state         TYPE string,
        "! nothing happens to the job any more (job_status_is_final)
        finished      TYPE abap_bool,
        finished_text TYPE string,
        cancellable   TYPE abap_bool,
      END OF ty_s_hist.
    TYPES ty_t_hist TYPE STANDARD TABLE OF ty_s_hist WITH DEFAULT KEY.

    "! the embedding: set by the app, the embedder displays its view again
    "! and clears it
    DATA mv_view_display TYPE abap_bool. " abap2ui5lint-disable-line unbound-public-attribute -- the embedding contract: read by an embedder
    "! the embedding: the node this app renders into - set by the embedder
    "! before every main( ); unbound, the app displays a view of its own
    DATA mo_parent_view TYPE REF TO zabap2ui5_cl_ui5_view_builder. " abap2ui5lint-disable-line nonserializable-attribute -- set by the embedder each roundtrip

    DATA mo_filter    TYPE REF TO zabap2ui5_cl_utk_var_filter.
    DATA ms_status    TYPE ty_s_status.
    "! the time span of the start, as the DatePicker writes it (yyyyMMdd)
    DATA mv_date_from TYPE string.
    DATA mv_date_to   TYPE string.
    DATA mt_row       TYPE ty_t_row.
    "! ABAP Cloud: the jobs of the job popup's history
    DATA mt_hist      TYPE ty_t_hist.

    "! the status of a job (TBTCO-STATUS) as SM37 names it
    CLASS-METHODS status_text
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! the ValueState that colours a status: finished Success, cancelled
    "! Error, active Information, the others None
    CLASS-METHODS status_state
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! the range of TBTCO-STATUS the check boxes stand for - empty for none
    "! checked, which reads every status
    CLASS-METHODS status_range
      IMPORTING
        val           TYPE ty_s_status
      RETURNING
        VALUE(result) TYPE zabap2ui5_cl_utk_util_context=>ty_t_range.

    "! the entries of a job log as messages, for z2ui5_cl_utk_pop_log
    CLASS-METHODS msg_by_job_log
      IMPORTING
        val           TYPE zabap2ui5_cl_utk_util_context=>ty_t_job_log
      RETURNING
        VALUE(result) TYPE zabap2ui5_cl_utk_util_context=>ty_t_msg.

    "! abap_true for a status of a job that waits or runs - what Cancel is
    "! offered for; an empty status (no such job) and a final one are not
    CLASS-METHODS check_cancellable
      IMPORTING
        status        TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! how often a job of the job popup repeats (z2ui5_cl_utk_pop_job=&gt;cs_period)
    CLASS-METHODS period_text
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! a UTC time stamp as `yyyy-mm-dd hh:mm:ss UTC` - empty for an initial one
    CLASS-METHODS timestamp_text
      IMPORTING
        val           TYPE timestamp
      RETURNING
        VALUE(result) TYPE string.

    "! the row of the ABAP Cloud list: an entry of the job popup's history
    "! with the status job_get_status gave for it (empty: not known)
    CLASS-METHODS row_by_history
      IMPORTING
        entry         TYPE zabap2ui5_cl_utk_pop_job=>ty_s_history
        status        TYPE clike
      RETURNING
        VALUE(result) TYPE ty_s_hist.

  PROTECTED SECTION.
    CONSTANTS mc_max_rows TYPE i VALUE 500.

    TYPES:
      BEGIN OF ty_s_job_key,
        jobname  TYPE string,
        jobcount TYPE string,
      END OF ty_s_job_key.

    DATA client TYPE REF TO zabap2ui5_if_client.
    DATA mv_check_authorized TYPE abap_bool.
    DATA mv_check_cloud TYPE abap_bool.
    "! Standard ABAP: the jobs of the last search as they were read, never
    "! bound - a job cancelled comes from here, not from the browser
    DATA mt_row_read TYPE ty_t_row.
    "! the job the confirmation asks about
    DATA ms_cancel TYPE ty_s_job_key.
    "! the input popup open asks for the report or job template to schedule
    DATA mv_ask_schedule TYPE abap_bool.

    METHODS on_init.
    METHODS on_event.
    METHODS on_navigated.
    METHODS on_search.
    METHODS on_log.
    METHODS read_history.
    METHODS on_refresh.
    METHODS on_cancel_ask.
    METHODS on_cancel.
    METHODS on_forget.
    METHODS on_schedule_ask.
    METHODS on_schedule
      IMPORTING
        !name TYPE string.
    METHODS view_display.
    METHODS view_cloud
      IMPORTING
        content TYPE REF TO zabap2ui5_cl_ui5_view_builder.

  PRIVATE SECTION.
ENDCLASS.


CLASS zabap2ui5_cl_asc_app_job IMPLEMENTATION.

  METHOD status_text.

    CASE val.
      WHEN `P`.
        result = `Scheduled`.
      WHEN `S`.
        result = `Released`.
      WHEN `Y`.
        result = `Ready`.
      WHEN `R`.
        result = `Active`.
      WHEN `F`.
        result = `Finished`.
      WHEN `A`.
        result = `Cancelled`.
      WHEN `Z`.
        result = `Put Active`.
      WHEN OTHERS.
        result = val.
    ENDCASE.

  ENDMETHOD.

  METHOD status_state.

    CASE val.
      WHEN `F`.
        result = `Success`.
      WHEN `A`.
        result = `Error`.
      WHEN `R` OR `Z`.
        result = `Information`.
      WHEN OTHERS.
        result = `None`.
    ENDCASE.

  ENDMETHOD.

  METHOD status_range.

    DATA ls_range TYPE zabap2ui5_cl_utk_util_context=>ty_s_range.

    ls_range-sign   = `I`.
    ls_range-option = `EQ`.
    IF val-scheduled = abap_true.
      ls_range-low = `P`.
      INSERT ls_range INTO TABLE result.
    ENDIF.
    IF val-released = abap_true.
      ls_range-low = `S`.
      INSERT ls_range INTO TABLE result.
    ENDIF.
    IF val-ready = abap_true.
      ls_range-low = `Y`.
      INSERT ls_range INTO TABLE result.
    ENDIF.
    IF val-active = abap_true.
      ls_range-low = `R`.
      INSERT ls_range INTO TABLE result.
      " put active is active as well, as SM37 counts it
      ls_range-low = `Z`.
      INSERT ls_range INTO TABLE result.
    ENDIF.
    IF val-finished = abap_true.
      ls_range-low = `F`.
      INSERT ls_range INTO TABLE result.
    ENDIF.
    IF val-cancelled = abap_true.
      ls_range-low = `A`.
      INSERT ls_range INTO TABLE result.
    ENDIF.

  ENDMETHOD.

  METHOD check_cancellable.

    DATA lv_status TYPE string.

    lv_status = status.
    CONDENSE lv_status.
    IF lv_status IS INITIAL.
      RETURN.
    ENDIF.
    result = boolc( zabap2ui5_cl_utk_util_context=>job_status_is_final( lv_status ) = abap_false ).

  ENDMETHOD.

  METHOD period_text.

    CASE val.
      WHEN zabap2ui5_cl_utk_pop_job=>cs_period-none.
        result = `Once`.
      WHEN zabap2ui5_cl_utk_pop_job=>cs_period-hourly.
        result = `Hourly`.
      WHEN zabap2ui5_cl_utk_pop_job=>cs_period-daily.
        result = `Daily`.
      WHEN zabap2ui5_cl_utk_pop_job=>cs_period-weekly.
        result = `Weekly`.
      WHEN zabap2ui5_cl_utk_pop_job=>cs_period-monthly.
        result = `Monthly`.
      WHEN OTHERS.
        result = val.
    ENDCASE.

  ENDMETHOD.

  METHOD timestamp_text.

    DATA lv_text TYPE string.

    IF val IS INITIAL.
      RETURN.
    ENDIF.
    lv_text = |{ val }|.
    CONDENSE lv_text NO-GAPS.
    IF strlen( lv_text ) <> 14.
      result = lv_text.
      RETURN.
    ENDIF.
    result = |{ lv_text(4) }-{ lv_text+4(2) }-{ lv_text+6(2) } { lv_text+8(2) }:{ lv_text+10(2) }:{ lv_text+12(2) } UTC|.

  ENDMETHOD.

  METHOD row_by_history.

    result-jobname     = entry-jobname.
    result-jobcount    = entry-jobcount.
    result-template    = entry-template.
    IF result-template IS INITIAL.
      result-template = entry-report.
    ENDIF.
    result-job_text    = entry-job_text.
    result-scheduled   = timestamp_text( entry-scheduled_at ).
    result-period_text = period_text( entry-period ).
    result-status      = status.
    CONDENSE result-status.

    IF result-status IS INITIAL.
      " no such job any more, or one the system does not answer for
      result-status_text   = `Unknown`.
      result-state         = `None`.
      result-finished_text = `-`.
      RETURN.
    ENDIF.

    result-status_text = status_text( result-status ).
    result-state       = status_state( result-status ).
    result-cancellable = check_cancellable( result-status ).
    result-finished    = boolc( result-cancellable = abap_false ).
    IF result-finished = abap_true.
      result-finished_text = `Yes`.
      " a final status that is not F did not end well - a letter of the
      " application job framework included (job_get_status)
      IF result-status <> `F`.
        result-state = `Error`.
      ENDIF.
    ELSE.
      result-finished_text = `No`.
    ENDIF.

  ENDMETHOD.

  METHOD msg_by_job_log.

    DATA ls_log TYPE zabap2ui5_cl_utk_util_context=>ty_s_job_log.
    DATA ls_msg TYPE zabap2ui5_cl_utk_util_context=>ty_s_msg.
    DATA ls_meta TYPE zabap2ui5_cl_utk_util_context=>ty_s_name_value.

    LOOP AT val INTO ls_log.
      CLEAR ls_msg.
      ls_msg-type = ls_log-msgtype.
      IF ls_msg-type IS INITIAL.
        ls_msg-type = `I`.
      ENDIF.
      ls_msg-id   = ls_log-msgid.
      ls_msg-no   = ls_log-msgno.
      ls_msg-text = |{ ls_log-date DATE = ISO } { ls_log-time TIME = ISO }  { ls_log-text }|.
      ls_meta-n = `DATE`.
      ls_meta-v = ls_log-date.
      INSERT ls_meta INTO TABLE ls_msg-t_meta.
      ls_meta-n = `TIME`.
      ls_meta-v = ls_log-time.
      INSERT ls_meta INTO TABLE ls_msg-t_meta.
      INSERT ls_msg INTO TABLE result.
    ENDLOOP.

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
          " back from the job log, a confirmation or the job popup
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
    mv_check_authorized = zabap2ui5_cl_asc_auth=>check( zabap2ui5_if_asc_auth=>cs_action-job_display ).

    ls_variant-handle01 = `ZASC_JOB`.
    " the Name column of the select-options: a label, the field under it
    CLEAR temp1.
    temp2-name = `JOBNAME`.
    temp2-label = `Job Name`.
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `USER`.
    temp2-label = `User`.
    INSERT temp2 INTO TABLE temp1.
    mo_filter = zabap2ui5_cl_utk_var_filter=>factory_by_data( val       = ls_sel
                                                          s_variant = ls_variant
                                                          t_label   = temp1 ).
    mo_filter->ms_result-tab_name = `Jobs`.

    " the defaults of SM37: the own jobs of today, every status but scheduled
    READ TABLE mo_filter->ms_result-t_filter WITH KEY name = `USER` ASSIGNING <filter>.
    IF sy-subrc = 0 AND <filter>-t_range IS INITIAL.
      <filter>-t_range = zabap2ui5_cl_asc_sel=>range_by_input( zabap2ui5_cl_utk_util_context=>sy_get( )-uname ).
      <filter>-t_token = zabap2ui5_cl_utk_util_context=>filter_get_token_t_by_range_t( <filter>-t_range ).
    ENDIF.
    ms_status-released  = abap_true.
    ms_status-ready     = abap_true.
    ms_status-active    = abap_true.
    ms_status-finished  = abap_true.
    ms_status-cancelled = abap_true.
    mv_date_from = zabap2ui5_cl_utk_util_context=>sy_get( )-datum.
    mv_date_to   = mv_date_from.

    IF mv_check_cloud = abap_true AND mv_check_authorized = abap_true.
      read_history( ).
    ENDIF.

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

      WHEN `JOB_SEARCH`.
        on_search( ).
        view_display( ).

      WHEN `JOB_LOG`.
        on_log( ).

      WHEN `JOB_REFRESH`.
        on_refresh( ).
        view_display( ).

      WHEN `JOB_CANCEL`.
        on_cancel_ask( ).

      WHEN `JOB_FORGET`.
        on_forget( ).
        view_display( ).

      WHEN `JOB_SCHEDULE`.
        on_schedule_ask( ).

      WHEN `BACK`.
        client->nav_app_leave( ).

    ENDCASE.

  ENDMETHOD.

  METHOD on_search.

    DATA lt_filter TYPE zabap2ui5_cl_utk_util_context=>ty_t_filter_multi.
    DATA lt_job TYPE zabap2ui5_cl_utk_util_context=>ty_t_job_info.
    DATA ls_job TYPE zabap2ui5_cl_utk_util_context=>ty_s_job_info.
    DATA ls_row TYPE ty_s_row.

    lt_filter = mo_filter->ms_result-t_filter.
    CLEAR: mt_row, mt_row_read.

    " one row more than shown: only then are there more
    lt_job = zabap2ui5_cl_utk_util_context=>job_search(
                 t_name    = zabap2ui5_cl_asc_sel=>range( filter = lt_filter
                                                      name   = `JOBNAME` )
                 t_user    = zabap2ui5_cl_asc_sel=>range( filter = lt_filter
                                                      name   = `USER` )
                 t_status  = status_range( ms_status )
                 date_from = zabap2ui5_cl_asc_sel=>date( mv_date_from )
                 date_to   = zabap2ui5_cl_asc_sel=>date( mv_date_to )
                 max_rows  = mc_max_rows + 1 ).

    LOOP AT lt_job INTO ls_job TO mc_max_rows.
      CLEAR ls_row.
      ls_row-jobname     = ls_job-jobname.
      ls_row-jobcount    = ls_job-jobcount.
      ls_row-status      = ls_job-status.
      ls_row-status_text = status_text( ls_job-status ).
      ls_row-state       = status_state( ls_job-status ).
      ls_row-user        = ls_job-user.
      ls_row-start_date  = ls_job-start_date.
      ls_row-start_time  = ls_job-start_time.
      ls_row-end_date    = ls_job-end_date.
      ls_row-end_time    = ls_job-end_time.
      ls_row-cancellable = check_cancellable( ls_job-status ).
      INSERT ls_row INTO TABLE mt_row.
    ENDLOOP.
    mt_row_read = mt_row.

    IF lines( lt_job ) > mc_max_rows.
      client->message_toast_display( |Only the newest { mc_max_rows } jobs are shown| ).
    ELSEIF mt_row IS INITIAL.
      client->message_toast_display( `No jobs match the selection` ).
    ENDIF.

  ENDMETHOD.

  METHOD on_log.

    DATA ls_row TYPE ty_s_row.
    DATA lt_log TYPE zabap2ui5_cl_utk_util_context=>ty_t_job_log.
    DATA lv_jobname TYPE string.
    DATA lv_jobcount TYPE string.

    " the browser names the row (name and count), the job comes from the
    " list read here - mt_row_read, not the bound mt_row the browser sends
    lv_jobname  = client->get_event_arg( ).
    lv_jobcount = client->get_event_arg( 2 ).
    READ TABLE mt_row_read INTO ls_row WITH KEY jobname  = lv_jobname
                                                jobcount = lv_jobcount.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    lt_log = zabap2ui5_cl_utk_util_context=>job_get_log( jobname  = ls_row-jobname
                                                     jobcount = ls_row-jobcount ).
    IF lt_log IS INITIAL.
      client->message_toast_display( |No job log for { ls_row-jobname }| ).
      RETURN.
    ENDIF.

    client->nav_app_call( zabap2ui5_cl_utk_pop_log=>factory_by_msg(
        i_messages = msg_by_job_log( lt_log )
        i_title    = |Job Log - { ls_row-jobname } ({ ls_row-jobcount })| ) ).

  ENDMETHOD.

  METHOD on_navigated.

    DATA lo_prev TYPE REF TO zabap2ui5_if_app.
    DATA lo_confirm TYPE REF TO zabap2ui5_cl_utk_pop_confirm.
    DATA lo_input TYPE REF TO zabap2ui5_cl_utk_pop_input.
    DATA lo_job TYPE REF TO zabap2ui5_cl_utk_pop_job.
    DATA lv_name TYPE string.

    IF mv_check_authorized = abap_false.
      view_display( ).
      RETURN.
    ENDIF.

    lo_prev = client->get_app_prev( ).

    TRY.
        lo_confirm ?= lo_prev.
      CATCH cx_sy_move_cast_error.
        CLEAR lo_confirm.
    ENDTRY.
    IF lo_confirm IS BOUND AND ms_cancel IS NOT INITIAL.
      IF lo_confirm->check_confirmed( ) = abap_true.
        on_cancel( ).
      ENDIF.
      CLEAR ms_cancel.
      view_display( ).
      RETURN.
    ENDIF.

    TRY.
        lo_input ?= lo_prev.
      CATCH cx_sy_move_cast_error.
        CLEAR lo_input.
    ENDTRY.
    IF lo_input IS BOUND AND mv_ask_schedule = abap_true.
      mv_ask_schedule = abap_false.
      IF lo_input->check_confirmed( ) = abap_true.
        lv_name = to_upper( condense( lo_input->value_string( ) ) ).
        IF lv_name IS NOT INITIAL.
          " the job popup comes next - the view stays as it is
          on_schedule( lv_name ).
          RETURN.
        ENDIF.
      ENDIF.
      view_display( ).
      RETURN.
    ENDIF.

    TRY.
        lo_job ?= lo_prev.
      CATCH cx_sy_move_cast_error.
        CLEAR lo_job.
    ENDTRY.
    IF lo_job IS BOUND AND lo_job->check_confirmed( ) = abap_true.
      client->message_toast_display( |Job { lo_job->value_string( ) } scheduled| ).
      IF mv_check_cloud = abap_true.
        read_history( ).
      ENDIF.
    ENDIF.

    view_display( ).

  ENDMETHOD.

  METHOD read_history.

    DATA lt_history TYPE zabap2ui5_cl_utk_pop_job=>ty_t_history.
    DATA ls_history TYPE zabap2ui5_cl_utk_pop_job=>ty_s_history.
    DATA lv_status TYPE string.

    CLEAR mt_hist.
    lt_history = zabap2ui5_cl_utk_pop_job=>history_read( ).
    LOOP AT lt_history INTO ls_history.
      " a job whose status cannot be read stays in the list as unknown
      TRY.
          lv_status = zabap2ui5_cl_utk_util_context=>job_get_status( jobname  = ls_history-jobname
                                                                 jobcount = ls_history-jobcount ).
        CATCH cx_root.
          CLEAR lv_status.
      ENDTRY.
      INSERT row_by_history( entry  = ls_history
                             status = lv_status ) INTO TABLE mt_hist.
    ENDLOOP.

  ENDMETHOD.

  METHOD on_refresh.

    IF mv_check_cloud = abap_true.
      read_history( ).
      client->message_toast_display( |{ lines( mt_hist ) } job(s)| ).
    ELSE.
      on_search( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_cancel_ask.

    DATA ls_key TYPE ty_s_job_key.
    DATA lt_history TYPE zabap2ui5_cl_utk_pop_job=>ty_t_history.

    " the browser names the job - it is one of the list read on the server
    ls_key-jobname  = client->get_event_arg( ).
    ls_key-jobcount = client->get_event_arg( 2 ).
    IF mv_check_cloud = abap_true.
      lt_history = zabap2ui5_cl_utk_pop_job=>history_read( ).
      READ TABLE lt_history WITH KEY jobname  = ls_key-jobname
                                     jobcount = ls_key-jobcount TRANSPORTING NO FIELDS.
    ELSE.
      READ TABLE mt_row_read WITH KEY jobname  = ls_key-jobname
                                      jobcount = ls_key-jobcount TRANSPORTING NO FIELDS.
    ENDIF.
    IF sy-subrc <> 0.
      client->message_box_display( text = `The job is not in the list any more - refresh the list.`
                                   type = `error` ).
      RETURN.
    ENDIF.

    IF zabap2ui5_cl_asc_auth=>check( action = zabap2ui5_if_asc_auth=>cs_action-job_cancel
                                 object = ls_key-jobname ) = abap_false.
      client->message_box_display( text = |You are not authorized to cancel the job { ls_key-jobname }.|
                                   type = `error` ).
      RETURN.
    ENDIF.

    ms_cancel = ls_key.
    client->nav_app_call( zabap2ui5_cl_utk_pop_confirm=>factory(
        i_question_text       = |Cancel the job { ls_key-jobname } ({ ls_key-jobcount })? A job that runs is aborted, one that waits is deleted - a periodic job with its repetitions.|
        i_title               = `Cancel Job`
        i_icon                = `sap-icon://warning`
        i_button_text_confirm = `Cancel Job`
        i_button_text_cancel  = `Keep` ) ).

  ENDMETHOD.

  METHOD on_cancel.

    DATA lx_error TYPE REF TO cx_root.

    " asked again: the confirmation is a roundtrip of its own
    IF zabap2ui5_cl_asc_auth=>check( action = zabap2ui5_if_asc_auth=>cs_action-job_cancel
                                 object = ms_cancel-jobname ) = abap_false.
      client->message_box_display( text = |You are not authorized to cancel the job { ms_cancel-jobname }.|
                                   type = `error` ).
      RETURN.
    ENDIF.

    TRY.
        zabap2ui5_cl_utk_util_context=>job_cancel( jobname  = ms_cancel-jobname
                                               jobcount = ms_cancel-jobcount ).
        client->message_toast_display( |Job { ms_cancel-jobname } cancelled| ).
      CATCH cx_root INTO lx_error.
        client->message_box_display( text = lx_error->get_text( )
                                     type = `error` ).
    ENDTRY.

    " the list again, whatever happened to the job
    IF mv_check_cloud = abap_true.
      read_history( ).
    ELSE.
      on_search( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_forget.

    " only the entry of the user's own list goes - the job is not touched
    zabap2ui5_cl_utk_pop_job=>history_drop( jobname  = client->get_event_arg( )
                                        jobcount = client->get_event_arg( 2 ) ).
    read_history( ).

  ENDMETHOD.

  METHOD on_schedule_ask.

    IF zabap2ui5_cl_asc_auth=>check( zabap2ui5_if_asc_auth=>cs_action-job_schedule ) = abap_false.
      client->message_box_display( text = `You are not authorized to schedule jobs.`
                                   type = `error` ).
      RETURN.
    ENDIF.

    mv_ask_schedule = abap_true.
    IF mv_check_cloud = abap_true.
      client->nav_app_call( zabap2ui5_cl_utk_pop_input=>factory( text                = `Job template`
                                                             title               = `Schedule Job`
                                                             button_text_confirm = `Continue` ) ).
    ELSE.
      client->nav_app_call( zabap2ui5_cl_utk_pop_input=>factory( text                = `Report`
                                                             title               = `Schedule Job`
                                                             button_text_confirm = `Continue` ) ).
    ENDIF.

  ENDMETHOD.

  METHOD on_schedule.

    " the hook again, now for the report or the job template named
    IF zabap2ui5_cl_asc_auth=>check( action = zabap2ui5_if_asc_auth=>cs_action-job_schedule
                                 object = name ) = abap_false.
      client->message_box_display( text = |You are not authorized to schedule { name } as a job.|
                                   type = `error` ).
      view_display( ).
      RETURN.
    ENDIF.

    IF mv_check_cloud = abap_true.
      client->nav_app_call( zabap2ui5_cl_utk_pop_job=>factory( i_template = name
                                                           i_title    = `Schedule Job` ) ).
    ELSE.
      client->nav_app_call( zabap2ui5_cl_utk_pop_job=>factory( i_report = name
                                                           i_title  = `Schedule Job` ) ).
    ENDIF.

  ENDMETHOD.

  METHOD view_cloud.

    DATA list TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA lt_arg TYPE string_table.

    INSERT `${JOBNAME}` INTO TABLE lt_arg.
    INSERT `${JOBCOUNT}` INTO TABLE lt_arg.

    content->tag( `MessageStrip`
        )->a( n = `text`     v = `ABAP Cloud has no released API that lists application jobs - the list shows the jobs you scheduled through the job popup, with their current status.`
        )->a( n = `type`     v = `Information`
        )->a( n = `showIcon` b = abap_true ).

    list = content->ele( `Table`
        )->a( n = `class`      v = `sapUiSmallMarginTop`
        )->a( n = `noDataText` v = `No jobs scheduled through the job popup yet`
        )->a( n = `growing`    b = abap_true
        )->a( n = `items`      v = client->_bind( mt_hist ) ).

    list->ele( `headerToolbar`
        )->ele( `OverflowToolbar`
            )->tag( `Title`
                )->a( n = `text` v = `My Scheduled Jobs`
            )->tag( `ToolbarSpacer`
            )->tag( `Button`
                )->a( n = `icon`  v = `sap-icon://refresh`
                )->a( n = `text`  v = `Refresh`
                )->a( n = `press` v = client->_event( `JOB_REFRESH` )
            )->tag( `Button`
                )->a( n = `icon`  v = `sap-icon://add`
                )->a( n = `text`  v = `Schedule Job`
                )->a( n = `type`  v = `Emphasized`
                )->a( n = `press` v = client->_event( `JOB_SCHEDULE` ) ).

    list->ele( `columns`
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text` v = `Job`
        )->end(
        )->ele( `Column`
            )->a( n = `width`          v = `14rem`
            )->a( n = `minScreenWidth` v = `Tablet`
            )->a( n = `demandPopin`    b = abap_true
            )->tag( `Text`
                )->a( n = `text` v = `Template`
        )->end(
        )->ele( `Column`
            )->a( n = `width`          v = `11rem`
            )->a( n = `minScreenWidth` v = `Tablet`
            )->a( n = `demandPopin`    b = abap_true
            )->tag( `Text`
                )->a( n = `text` v = `Scheduled`
        )->end(
        )->ele( `Column`
            )->a( n = `width`          v = `8rem`
            )->a( n = `minScreenWidth` v = `Desktop`
            )->a( n = `demandPopin`    b = abap_true
            )->tag( `Text`
                )->a( n = `text` v = `Repeats`
        )->end(
        )->ele( `Column`
            )->a( n = `width`          v = `7rem`
            )->a( n = `minScreenWidth` v = `Tablet`
            )->a( n = `demandPopin`    b = abap_true
            )->tag( `Text`
                )->a( n = `text` v = `Status`
        )->end(
        )->ele( `Column`
            )->a( n = `width`          v = `11rem`
            )->a( n = `minScreenWidth` v = `Desktop`
            )->a( n = `demandPopin`    b = abap_true
            )->tag( `Text`
                )->a( n = `text` v = `Finished`
        )->end(
        )->ele( `Column`
            )->a( n = `width`          v = `8rem`
            )->a( n = `hAlign`         v = `End`
            )->a( n = `minScreenWidth` v = `Tablet`
            )->a( n = `demandPopin`    b = abap_true
            )->tag( `Text`
                )->a( n = `text` v = `Actions` ).

    list->ele( `items`
        )->ele( `ColumnListItem`
            )->ele( `cells`
                )->tag( `ObjectIdentifier`
                    )->a( n = `title` v = `{JOBNAME}`
                    )->a( n = `text`  v = `{JOBCOUNT}`
                )->tag( `ObjectIdentifier`
                    )->a( n = `title` v = `{TEMPLATE}`
                    )->a( n = `text`  v = `{JOB_TEXT}`
                )->tag( `Text`
                    )->a( n = `text` v = `{SCHEDULED}`
                )->tag( `Text`
                    )->a( n = `text` v = `{PERIOD_TEXT}`
                )->tag( `ObjectStatus`
                    )->a( n = `text`  v = `{STATUS_TEXT}`
                    )->a( n = `state` v = `{STATE}`
                )->tag( `Text`
                    )->a( n = `text` v = `{FINISHED_TEXT}`
                )->ele( `HBox`
                    )->a( n = `justifyContent` v = `End`
                    )->tag( `Button`
                        )->a( n = `text`    v = `Cancel Job`
                        )->a( n = `type`    v = `Reject`
                        )->a( n = `visible` v = `{CANCELLABLE}`
                        )->a( n = `class`   v = `sapUiTinyMarginEnd`
                        )->a( n = `press`   v = client->_event( val   = `JOB_CANCEL`
                                                               t_arg = lt_arg )
                    )->tag( `Button`
                        )->a( n = `text`    v = `Forget`
                        )->a( n = `tooltip` v = `Remove the entry from this list - the job is not touched`
                        )->a( n = `press`   v = client->_event( val   = `JOB_FORGET`
                                                               t_arg = lt_arg ) ).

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
              )->a( n = `title`          v = `Background Jobs`
              )->a( n = `navButtonPress` v = client->_event( `BACK` )
              )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).
    ENDIF.

    content = page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin` ).

    IF mv_check_authorized = abap_false.
      content->tag( `MessageStrip`
          )->a( n = `text`     v = `You are not authorized to display background jobs (transaction SM37).`
          )->a( n = `type`     v = `Error`
          )->a( n = `showIcon` b = abap_true ).
    ELSEIF mv_check_cloud = abap_true.
      view_cloud( content ).
    ELSE.

      content->ele( `HBox`
          )->a( n = `wrap` v = `Wrap`
          )->tag( `CheckBox`
              )->a( n = `text`     v = `Scheduled`
              )->a( n = `selected` v = client->_bind( ms_status-scheduled )
          )->tag( `CheckBox`
              )->a( n = `text`     v = `Released`
              )->a( n = `selected` v = client->_bind( ms_status-released )
          )->tag( `CheckBox`
              )->a( n = `text`     v = `Ready`
              )->a( n = `selected` v = client->_bind( ms_status-ready )
          )->tag( `CheckBox`
              )->a( n = `text`     v = `Active`
              )->a( n = `selected` v = client->_bind( ms_status-active )
          )->tag( `CheckBox`
              )->a( n = `text`     v = `Finished`
              )->a( n = `selected` v = client->_bind( ms_status-finished )
          )->tag( `CheckBox`
              )->a( n = `text`     v = `Cancelled`
              )->a( n = `selected` v = client->_bind( ms_status-cancelled ) ).

      " a label and its pickers wrap together on a narrow page
      content->ele( `HBox`
          )->a( n = `alignItems` v = `Center`
          )->a( n = `wrap`       v = `Wrap`
          )->ele( `HBox`
              )->a( n = `alignItems` v = `Center`
              )->a( n = `wrap`       v = `Wrap`
              )->tag( `Label`
                  )->a( n = `text`  v = `Start from`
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
              )->a( n = `class` v = `sapUiTinyMarginEnd`
              )->a( n = `press` v = client->_event( `JOB_SEARCH` )
          )->tag( `Button`
              )->a( n = `text`  v = `Schedule Job`
              )->a( n = `icon`  v = `sap-icon://add`
              )->a( n = `press` v = client->_event( `JOB_SCHEDULE` ) ).

      mo_filter->set_output( client = client
                             view   = content ).

      INSERT `${JOBNAME}` INTO TABLE lt_arg.
      INSERT `${JOBCOUNT}` INTO TABLE lt_arg.

      " the hint in a text of its own, which wraps - in the header of the
      " list it was cut on a phone
      content->tag( `Text`
          )->a( n = `text`  v = `Choose a job for its job log.`
          )->a( n = `class` v = `sapUiSmallMarginTop` ).

      list = content->ele( `Table`
          )->a( n = `headerText` v = `Jobs Found`
          )->a( n = `noDataText` v = `No jobs - choose a selection and press Search`
          )->a( n = `growing`    b = abap_true
          )->a( n = `items`      v = client->_bind( mt_row ) ).

      list->ele( `columns`
          )->ele( `Column`
              )->tag( `Text`
                  )->a( n = `text` v = `Job`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `7rem`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Status`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `8rem`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `User`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `11rem`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Start`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `11rem`
              )->a( n = `minScreenWidth` v = `Desktop`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `End`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `8rem`
              )->a( n = `hAlign`         v = `End`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Actions` ).

      list->ele( `items`
          )->ele( `ColumnListItem`
              )->a( n = `type`  v = `Active`
              )->a( n = `press` v = client->_event( val   = `JOB_LOG`
                                                    t_arg = lt_arg )
              )->ele( `cells`
                  )->tag( `ObjectIdentifier`
                      )->a( n = `title` v = `{JOBNAME}`
                      )->a( n = `text`  v = `{JOBCOUNT}`
                  )->tag( `ObjectStatus`
                      )->a( n = `text`  v = `{STATUS_TEXT}`
                      )->a( n = `state` v = `{STATE}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{USER}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{START_DATE} {START_TIME}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{END_DATE} {END_TIME}`
                  )->tag( `Button`
                      )->a( n = `text`    v = `Cancel Job`
                      )->a( n = `type`    v = `Reject`
                      )->a( n = `visible` v = `{CANCELLABLE}`
                      )->a( n = `press`   v = client->_event( val   = `JOB_CANCEL`
                                                             t_arg = lt_arg ) ).

    ENDIF.

    IF mo_parent_view IS BOUND.
      mv_view_display = abap_true.
    ELSE.
      client->view_display( view->stringify( ) ).
    ENDIF.

  ENDMETHOD.

ENDCLASS.
