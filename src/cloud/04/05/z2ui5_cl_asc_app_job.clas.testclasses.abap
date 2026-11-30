CLASS ltcl_job DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS status_as_text FOR TESTING.
    METHODS status_colour FOR TESTING.
    METHODS no_status_reads_all FOR TESTING.
    METHODS active_takes_put_active FOR TESTING.
    METHODS job_log_as_messages FOR TESTING.
ENDCLASS.


CLASS ltcl_job IMPLEMENTATION.

  METHOD status_as_text.

    cl_abap_unit_assert=>assert_equals( act = z2ui5_cl_asc_app_job=>status_text( `F` )
                                        exp = `Finished` ).
    cl_abap_unit_assert=>assert_equals( act = z2ui5_cl_asc_app_job=>status_text( `A` )
                                        exp = `Cancelled` ).
    cl_abap_unit_assert=>assert_equals( act = z2ui5_cl_asc_app_job=>status_text( `P` )
                                        exp = `Scheduled` ).
    cl_abap_unit_assert=>assert_equals( act = z2ui5_cl_asc_app_job=>status_text( `Q` )
                                        exp = `Q` ).

  ENDMETHOD.

  METHOD status_colour.

    cl_abap_unit_assert=>assert_equals( act = z2ui5_cl_asc_app_job=>status_state( `F` )
                                        exp = `Success` ).
    cl_abap_unit_assert=>assert_equals( act = z2ui5_cl_asc_app_job=>status_state( `A` )
                                        exp = `Error` ).
    cl_abap_unit_assert=>assert_equals( act = z2ui5_cl_asc_app_job=>status_state( `S` )
                                        exp = `None` ).

  ENDMETHOD.

  METHOD no_status_reads_all.

    DATA ls_status TYPE z2ui5_cl_asc_app_job=>ty_s_status.

    cl_abap_unit_assert=>assert_initial( z2ui5_cl_asc_app_job=>status_range( ls_status ) ).

  ENDMETHOD.

  METHOD active_takes_put_active.

    DATA ls_status TYPE z2ui5_cl_asc_app_job=>ty_s_status.
    DATA lt_range TYPE z2ui5_cl_utk_util_context=>ty_t_range.

    ls_status-active   = abap_true.
    ls_status-finished = abap_true.
    lt_range = z2ui5_cl_asc_app_job=>status_range( ls_status ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_range )
                                        exp = 3 ).
    READ TABLE lt_range WITH KEY low = `Z` TRANSPORTING NO FIELDS.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).

  ENDMETHOD.

  METHOD job_log_as_messages.

    DATA lt_log TYPE z2ui5_cl_utk_util_context=>ty_t_job_log.
    DATA ls_log TYPE z2ui5_cl_utk_util_context=>ty_s_job_log.
    DATA lt_msg TYPE z2ui5_cl_utk_util_context=>ty_t_msg.
    DATA ls_msg TYPE z2ui5_cl_utk_util_context=>ty_s_msg.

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

    lt_msg = z2ui5_cl_asc_app_job=>msg_by_job_log( lt_log ).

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

ENDCLASS.
