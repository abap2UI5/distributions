CLASS ltcl_test DEFINITION DEFERRED.
CLASS z2ui5_cl_utk_pop_job DEFINITION LOCAL FRIENDS ltcl_test.
CLASS ltcl_test DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS roundtrip
      IMPORTING
        io_app   TYPE REF TO z2ui5_if_app
        iv_event TYPE string.

    METHODS defaults          FOR TESTING RAISING cx_static_check.
    METHODS no_job_name       FOR TESTING RAISING cx_static_check.
    METHODS at_without_date   FOR TESTING RAISING cx_static_check.
    METHODS schedule_fails    FOR TESTING RAISING cx_static_check.
    METHODS cancel            FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_test IMPLEMENTATION.

  METHOD roundtrip.

    DATA lo_handler TYPE REF TO z2ui5_cl_ui5_handler.
    DATA lo_client  TYPE REF TO z2ui5_cl_ui5_client.
    DATA lo_action  TYPE REF TO z2ui5_cl_ui5_action.

    CREATE OBJECT lo_handler
      EXPORTING
        val = ``.
    CREATE OBJECT lo_action
      EXPORTING
        val = lo_handler.
    lo_action->mo_app->mo_app = io_app.
    lo_action->mo_app->mv_check_initialized = abap_true.
    lo_action->ms_actual-event = iv_event.

    CREATE OBJECT lo_client
      EXPORTING
        action = lo_action.
    io_app->main( lo_client ).

  ENDMETHOD.

  METHOD defaults.

    " the report is the job name, the start is now, once
    DATA lo_pop TYPE REF TO z2ui5_cl_utk_pop_job.
    lo_pop = z2ui5_cl_utk_pop_job=>factory( `zmy_report` ).
    cl_abap_unit_assert=>assert_equals( exp = `ZMY_REPORT`
                                        act = lo_pop->mv_job_name ).
    cl_abap_unit_assert=>assert_equals( exp = z2ui5_cl_utk_pop_job=>cs_start-now
                                        act = lo_pop->mv_start ).
    cl_abap_unit_assert=>assert_initial( lo_pop->mv_period ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).

  ENDMETHOD.

  METHOD no_job_name.

    DATA lo_pop TYPE REF TO z2ui5_cl_utk_pop_job.
    lo_pop = z2ui5_cl_utk_pop_job=>factory( `ZMY_REPORT` ).
    CLEAR lo_pop->mv_job_name.
    lo_pop->mv_cloud = abap_false.
    roundtrip( io_app   = lo_pop
               iv_event = z2ui5_cl_utk_pop_job=>cs_event-schedule ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Warning`
                                        act = lo_pop->mv_info_type ).

  ENDMETHOD.

  METHOD at_without_date.

    DATA lo_pop TYPE REF TO z2ui5_cl_utk_pop_job.
    lo_pop = z2ui5_cl_utk_pop_job=>factory( `ZMY_REPORT` ).
    lo_pop->mv_cloud = abap_false.
    lo_pop->mv_start = z2ui5_cl_utk_pop_job=>cs_start-at.
    CLEAR lo_pop->mv_date.
    roundtrip( io_app   = lo_pop
               iv_event = z2ui5_cl_utk_pop_job=>cs_event-schedule ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).
    cl_abap_unit_assert=>assert_char_cp( act = lo_pop->mv_info
                                         exp = `*date*` ).

  ENDMETHOD.

  METHOD schedule_fails.

    " where the job functions are not there the popup shows why - no dump
    DATA lo_pop TYPE REF TO z2ui5_cl_utk_pop_job.
    lo_pop = z2ui5_cl_utk_pop_job=>factory( `ZUTK_NO_SUCH_REPORT` ).
    lo_pop->mv_cloud = abap_false.
    lo_pop->mv_period = z2ui5_cl_utk_pop_job=>cs_period-daily.
    roundtrip( io_app   = lo_pop
               iv_event = z2ui5_cl_utk_pop_job=>cs_event-schedule ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Error`
                                        act = lo_pop->mv_info_type ).

  ENDMETHOD.

  METHOD cancel.

    DATA lo_pop TYPE REF TO z2ui5_cl_utk_pop_job.
    lo_pop = z2ui5_cl_utk_pop_job=>factory( `ZMY_REPORT` ).
    roundtrip( io_app   = lo_pop
               iv_event = z2ui5_cl_utk_pop_job=>cs_event-cancel ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).

  ENDMETHOD.

ENDCLASS.
