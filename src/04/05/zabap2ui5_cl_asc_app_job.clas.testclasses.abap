CLASS ltcl_job DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS status_as_text FOR TESTING.
    METHODS status_colour FOR TESTING.
    METHODS no_status_reads_all FOR TESTING.
    METHODS active_takes_put_active FOR TESTING.
    METHODS job_log_as_messages FOR TESTING.
    METHODS cancel_while_not_final FOR TESTING.
    METHODS period_in_words FOR TESTING.
    METHODS timestamp_as_text FOR TESTING.
    METHODS history_row_running FOR TESTING.
    METHODS history_row_finished FOR TESTING.
    METHODS history_row_failed FOR TESTING.
    METHODS history_row_unknown FOR TESTING.
ENDCLASS.


CLASS ltcl_job IMPLEMENTATION.

  METHOD status_as_text.

    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_job=>status_text( `F` )
                                        exp = `Finished` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_job=>status_text( `A` )
                                        exp = `Cancelled` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_job=>status_text( `P` )
                                        exp = `Scheduled` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_job=>status_text( `Q` )
                                        exp = `Q` ).

  ENDMETHOD.

  METHOD status_colour.

    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_job=>status_state( `F` )
                                        exp = `Success` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_job=>status_state( `A` )
                                        exp = `Error` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_job=>status_state( `S` )
                                        exp = `None` ).

  ENDMETHOD.

  METHOD no_status_reads_all.

    DATA ls_status TYPE zabap2ui5_cl_asc_app_job=>ty_s_status.

    cl_abap_unit_assert=>assert_initial( zabap2ui5_cl_asc_app_job=>status_range( ls_status ) ).

  ENDMETHOD.

  METHOD active_takes_put_active.

    DATA ls_status TYPE zabap2ui5_cl_asc_app_job=>ty_s_status.
    DATA lt_range TYPE zabap2ui5_cl_utk_util_context=>ty_t_range.

    ls_status-active   = abap_true.
    ls_status-finished = abap_true.
    lt_range = zabap2ui5_cl_asc_app_job=>status_range( ls_status ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_range )
                                        exp = 3 ).
    READ TABLE lt_range WITH KEY low = `Z` TRANSPORTING NO FIELDS.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).

  ENDMETHOD.

  METHOD job_log_as_messages.

    DATA lt_log TYPE zabap2ui5_cl_utk_util_context=>ty_t_job_log.
    DATA ls_log TYPE zabap2ui5_cl_utk_util_context=>ty_s_job_log.
    DATA lt_msg TYPE zabap2ui5_cl_utk_util_context=>ty_t_msg.
    DATA ls_msg TYPE zabap2ui5_cl_utk_util_context=>ty_s_msg.

    ls_log-date    = '20261129'.
    ls_log-time    = '101500'.
    ls_log-msgtype = `E`.
    ls_log-msgid   = `00`.
    ls_log-msgno   = `516`.
    ls_log-text    = `Job cancelled`.
    INSERT ls_log INTO TABLE lt_log.
    CLEAR ls_log.
    ls_log-text = `Step 001 started`.
    INSERT ls_log INTO TABLE lt_log.

    lt_msg = zabap2ui5_cl_asc_app_job=>msg_by_job_log( lt_log ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_msg )
                                        exp = 2 ).
    READ TABLE lt_msg INTO ls_msg INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_msg-type
                                        exp = `E` ).
    cl_abap_unit_assert=>assert_equals( act = ls_msg-id
                                        exp = `00` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls_msg-text
                                         exp = `*Job cancelled` ).
    READ TABLE lt_msg INTO ls_msg INDEX 2.
    " an entry without a type is information
    cl_abap_unit_assert=>assert_equals( act = ls_msg-type
                                        exp = `I` ).

  ENDMETHOD.

  METHOD cancel_while_not_final.

    " a job that waits or runs can be cancelled
    cl_abap_unit_assert=>assert_true( zabap2ui5_cl_asc_app_job=>check_cancellable( `S` ) ).
    cl_abap_unit_assert=>assert_true( zabap2ui5_cl_asc_app_job=>check_cancellable( `R` ) ).
    cl_abap_unit_assert=>assert_true( zabap2ui5_cl_asc_app_job=>check_cancellable( `P` ) ).
    " one that is through cannot, nor one that does not exist
    cl_abap_unit_assert=>assert_false( zabap2ui5_cl_asc_app_job=>check_cancellable( `F` ) ).
    cl_abap_unit_assert=>assert_false( zabap2ui5_cl_asc_app_job=>check_cancellable( `A` ) ).
    cl_abap_unit_assert=>assert_false( zabap2ui5_cl_asc_app_job=>check_cancellable( `` ) ).

  ENDMETHOD.

  METHOD period_in_words.

    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_job=>period_text( zabap2ui5_cl_utk_pop_job=>cs_period-none )
                                        exp = `Once` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_job=>period_text( zabap2ui5_cl_utk_pop_job=>cs_period-weekly )
                                        exp = `Weekly` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_job=>period_text( `OTHER` )
                                        exp = `OTHER` ).

  ENDMETHOD.

  METHOD timestamp_as_text.

    DATA lv_stamp TYPE timestamp.

    cl_abap_unit_assert=>assert_initial( zabap2ui5_cl_asc_app_job=>timestamp_text( lv_stamp ) ).
    lv_stamp = '20261202101500'.
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_job=>timestamp_text( lv_stamp )
                                        exp = `2026-12-02 10:15:00 UTC` ).

  ENDMETHOD.

  METHOD history_row_running.

    DATA ls_entry TYPE zabap2ui5_cl_utk_pop_job=>ty_s_history.
    DATA ls_row TYPE zabap2ui5_cl_asc_app_job=>ty_s_hist.

    ls_entry-jobname  = `ZJOB`.
    ls_entry-jobcount = `12345678`.
    ls_entry-template = `ZTEMPLATE`.
    ls_entry-job_text = `Recalculate`.
    ls_entry-period   = zabap2ui5_cl_utk_pop_job=>cs_period-daily.

    ls_row = zabap2ui5_cl_asc_app_job=>row_by_history( entry  = ls_entry
                                                   status = `R` ).

    cl_abap_unit_assert=>assert_equals( act = ls_row-jobname
                                        exp = `ZJOB` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-template
                                        exp = `ZTEMPLATE` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-period_text
                                        exp = `Daily` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-status_text
                                        exp = `Active` ).
    cl_abap_unit_assert=>assert_false( ls_row-finished ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-finished_text
                                        exp = `No` ).
    cl_abap_unit_assert=>assert_true( ls_row-cancellable ).

  ENDMETHOD.

  METHOD history_row_finished.

    DATA ls_entry TYPE zabap2ui5_cl_utk_pop_job=>ty_s_history.
    DATA ls_row TYPE zabap2ui5_cl_asc_app_job=>ty_s_hist.

    " a Standard ABAP job of the history has a report, no template
    ls_entry-jobname = `ZJOB`.
    ls_entry-report  = `ZREPORT`.

    ls_row = zabap2ui5_cl_asc_app_job=>row_by_history( entry  = ls_entry
                                                   status = `F` ).

    cl_abap_unit_assert=>assert_equals( act = ls_row-template
                                        exp = `ZREPORT` ).
    cl_abap_unit_assert=>assert_true( ls_row-finished ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-finished_text
                                        exp = `Yes` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-state
                                        exp = `Success` ).
    cl_abap_unit_assert=>assert_false( ls_row-cancellable ).

  ENDMETHOD.

  METHOD history_row_failed.

    DATA ls_entry TYPE zabap2ui5_cl_utk_pop_job=>ty_s_history.
    DATA ls_row TYPE zabap2ui5_cl_asc_app_job=>ty_s_hist.

    ls_entry-jobname = `ZJOB`.

    ls_row = zabap2ui5_cl_asc_app_job=>row_by_history( entry  = ls_entry
                                                   status = `A` ).
    cl_abap_unit_assert=>assert_true( ls_row-finished ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-state
                                        exp = `Error` ).

    " a letter TBTCO does not have: final, and not finished successfully
    ls_row = zabap2ui5_cl_asc_app_job=>row_by_history( entry  = ls_entry
                                                   status = `K` ).
    cl_abap_unit_assert=>assert_true( ls_row-finished ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-state
                                        exp = `Error` ).
    cl_abap_unit_assert=>assert_false( ls_row-cancellable ).

  ENDMETHOD.

  METHOD history_row_unknown.

    DATA ls_entry TYPE zabap2ui5_cl_utk_pop_job=>ty_s_history.
    DATA ls_row TYPE zabap2ui5_cl_asc_app_job=>ty_s_hist.

    ls_entry-jobname = `ZJOB`.

    " no status: the job is gone or cannot be read - nothing to cancel
    ls_row = zabap2ui5_cl_asc_app_job=>row_by_history( entry  = ls_entry
                                                   status = `` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-status_text
                                        exp = `Unknown` ).
    cl_abap_unit_assert=>assert_false( ls_row-finished ).
    cl_abap_unit_assert=>assert_false( ls_row-cancellable ).

  ENDMETHOD.

ENDCLASS.
