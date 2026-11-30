"! Run in background: start a report as a background job - at once, at a
"! date and time, once or again and again - as SAP GUI offers it with
"! "Execute in Background".
"!   client->nav_app_call( z2ui5_cl_utk_pop_job=>factory( i_report  = `ZMY_REPORT`
"!                                                       i_variant = `DEFAULT` ) ).
"! The job is scheduled through z2ui5_cl_utk_util_context=>job_submit
"! (JOB_OPEN, JOB_SUBMIT, JOB_CLOSE) as the current user. Standard ABAP
"! only: ABAP Cloud has application jobs from a catalog - the popup shows that.
CLASS z2ui5_cl_utk_pop_job DEFINITION PUBLIC.

  PUBLIC SECTION.
    " abap2ui5lint-disable unbound-public-attribute -- a popup's attributes are its interface to the app that called it, which reads them once the popup returns
    INTERFACES z2ui5_if_app.
    " check_confirmed( ) - the job was scheduled; value( ) - REF TO
    " z2ui5_cl_utk_util_context=>ty_s_job, its name and count (ms_job);
    " value_string( ) - the job name
    "! abap_true when the job was scheduled
    METHODS check_confirmed
      RETURNING
        VALUE(result) TYPE abap_bool.
    "! a reference to the job scheduled, z2ui5_cl_utk_util_context=>ty_s_job
    METHODS value
      RETURNING
        VALUE(result) TYPE REF TO data.
    "! the job name
    METHODS value_string
      RETURNING
        VALUE(result) TYPE string.

    CONSTANTS:
      BEGIN OF cs_event,
        schedule TYPE string VALUE `JOB_SCHEDULE`,
        change   TYPE string VALUE `JOB_CHANGE`,
        cancel   TYPE string VALUE `JOB_CANCEL`,
      END OF cs_event.

    CONSTANTS:
      BEGIN OF cs_start,
        now TYPE string VALUE `NOW`,
        at  TYPE string VALUE `AT`,
      END OF cs_start.

    CONSTANTS:
      BEGIN OF cs_period,
        none    TYPE string VALUE ``,
        hourly  TYPE string VALUE `HOURLY`,
        daily   TYPE string VALUE `DAILY`,
        weekly  TYPE string VALUE `WEEKLY`,
        monthly TYPE string VALUE `MONTHLY`,
      END OF cs_period.

    CLASS-METHODS factory
      IMPORTING
        i_report        TYPE clike
        i_variant       TYPE clike OPTIONAL
        i_job_name      TYPE clike OPTIONAL
        i_title         TYPE string DEFAULT `Execute in Background`
      RETURNING
        VALUE(r_result) TYPE REF TO z2ui5_cl_utk_pop_job.

    "! what the user chooses
    DATA mv_job_name TYPE string.
    DATA mv_start    TYPE string.
    "! the start date and time as the pickers bind them: yyyyMMdd, HHmmss
    DATA mv_date     TYPE string.
    DATA mv_time     TYPE string.
    DATA mv_period   TYPE string.
    "! the job scheduled
    DATA ms_job      TYPE z2ui5_cl_utk_util_context=>ty_s_job.
    "! a message above the fields, and its sap.ui.core.MessageType
    DATA mv_info      TYPE string.
    DATA mv_info_type TYPE string.

  PROTECTED SECTION.
    DATA client   TYPE REF TO z2ui5_if_client.
    DATA title    TYPE string.
    DATA report   TYPE string.
    DATA variant  TYPE string.
    DATA mv_cloud TYPE abap_bool.

    METHODS display.
    METHODS on_schedule.

  PRIVATE SECTION.
ENDCLASS.


CLASS z2ui5_cl_utk_pop_job IMPLEMENTATION.

  METHOD factory.

    CREATE OBJECT r_result.
    r_result->title       = i_title.
    r_result->report      = to_upper( i_report ).
    r_result->variant     = i_variant.
    r_result->mv_job_name = i_job_name.
    IF r_result->mv_job_name IS INITIAL.
      r_result->mv_job_name = r_result->report.
    ENDIF.
    r_result->mv_start = cs_start-now.
    r_result->mv_date  = sy-datum.
    r_result->mv_time  = sy-uzeit.
    r_result->mv_cloud = z2ui5_cl_utk_util_context=>check_abap_cloud( ).
    IF r_result->mv_cloud = abap_true.
      r_result->mv_info      = `Background jobs are scheduled as application jobs on ABAP Cloud - not from here.`.
      r_result->mv_info_type = `Information`.
    ENDIF.

  ENDMETHOD.

  METHOD on_schedule.

    DATA lv_date   TYPE d.
    DATA lv_time   TYPE t.
    DATA lx_error  TYPE REF TO cx_root.
    DATA lv_hours  TYPE i.
    DATA lv_days   TYPE i.
    DATA lv_weeks  TYPE i.
    DATA lv_months TYPE i.
        DATA temp1 TYPE xsdboolean.

    CLEAR mv_info.
    IF mv_job_name IS INITIAL.
      mv_info      = `Enter a job name.`.
      mv_info_type = `Warning`.
      RETURN.
    ENDIF.

    IF mv_start = cs_start-at.
      lv_date = mv_date.
      lv_time = mv_time.
      IF lv_date IS INITIAL.
        mv_info      = `Enter the start date.`.
        mv_info_type = `Warning`.
        RETURN.
      ENDIF.
    ENDIF.
    CASE mv_period.
      WHEN cs_period-hourly.
        lv_hours = 1.
      WHEN cs_period-daily.
        lv_days = 1.
      WHEN cs_period-weekly.
        lv_weeks = 1.
      WHEN cs_period-monthly.
        lv_months = 1.
    ENDCASE.

    TRY.
        temp1 = boolc( mv_start = cs_start-now ).
        ms_job = z2ui5_cl_utk_util_context=>job_submit( report          = report
                                                        variant         = variant
                                                        job_name        = mv_job_name
                                                        start_immediate = temp1
                                                        start_date      = lv_date
                                                        start_time      = lv_time
                                                        period_hours    = lv_hours
                                                        period_days     = lv_days
                                                        period_weeks    = lv_weeks
                                                        period_months   = lv_months ).
      CATCH cx_root INTO lx_error.
        CLEAR ms_job.
        mv_info      = lx_error->get_text( ).
        mv_info_type = `Error`.
    ENDTRY.

  ENDMETHOD.

  METHOD z2ui5_if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      display( ).
      RETURN.
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      display( ).
      RETURN.
    ENDIF.

    CASE client->get( )-event.
      WHEN cs_event-change.
        display( ).
      WHEN cs_event-schedule.
        IF mv_cloud = abap_true.
          RETURN.
        ENDIF.
        on_schedule( ).
        IF ms_job-jobcount IS NOT INITIAL.
          client->popup_destroy( ).
          client->nav_app_leave( ).
        ELSE.
          display( ).
        ENDIF.
      WHEN cs_event-cancel.
        client->popup_destroy( ).
        client->nav_app_leave( ).
    ENDCASE.

  ENDMETHOD.

  METHOD display.

    DATA popup  TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA dialog TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA form   TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA temp1 TYPE string.
    DATA temp2 TYPE xsdboolean.

    popup = z2ui5_cl_ui5_view_builder=>factory(
        )->ele( n = `FragmentDefinition` ns = `core`
            )->a( n = `xmlns`      v = `sap.m`
            )->a( n = `xmlns:core` v = `sap.ui.core` ).

    dialog = popup->ele( `Dialog`
        )->a( n = `title`        t = title
        )->a( n = `icon`         v = `sap-icon://lateness`
        )->a( n = `contentWidth` v = `30rem`
        )->a( n = `afterClose`   v = client->_event( cs_event-cancel ) ).

    form = dialog->ele( `content`
        )->ele( `VBox`
            )->a( n = `class` v = `sapUiSmallMargin` ).

    IF mv_info IS NOT INITIAL.
      form->tag( `MessageStrip`
          )->a( n = `text`     t = mv_info
          )->a( n = `type`     v = mv_info_type
          )->a( n = `showIcon` v = `true`
          )->a( n = `class`    v = `sapUiSmallMarginBottom` ).
    ENDIF.

    IF variant IS INITIAL.
      temp1 = report.
    ELSE.
      temp1 = |{ report } / { variant }|.
    ENDIF.
    form->tag( `Label`
            )->a( n = `text` v = `Report`
        )->tag( `Text`
            )->a( n = `text` t = temp1
        )->tag( `Label`
            )->a( n = `text`     v = `Job name`
            )->a( n = `required` v = `true`
        )->tag( `Input`
            )->a( n = `value`     v = client->_bind( mv_job_name )
            )->a( n = `maxLength` v = `32`
        )->tag( `Label`
            )->a( n = `text` v = `Start`
        )->ele( `SegmentedButton`
            )->a( n = `selectedKey`     v = client->_bind( mv_start )
            )->a( n = `selectionChange` v = client->_event( cs_event-change )
            )->ele( `items`
                )->tag( `SegmentedButtonItem`
                    )->a( n = `key`  v = cs_start-now
                    )->a( n = `text` v = `Immediately`
                )->tag( `SegmentedButtonItem`
                    )->a( n = `key`  v = cs_start-at
                    )->a( n = `text` v = `Date/Time` ).

    IF mv_start = cs_start-at.
      form->tag( `DatePicker`
              )->a( n = `value`       v = client->_bind( mv_date )
              )->a( n = `valueFormat` v = `yyyyMMdd`
          )->tag( `TimePicker`
              )->a( n = `value`       v = client->_bind( mv_time )
              )->a( n = `valueFormat` v = `HHmmss` ).
    ENDIF.

    form->tag( `Label`
            )->a( n = `text` v = `Repeat`
        )->ele( `Select`
            )->a( n = `selectedKey` v = client->_bind( mv_period )
            )->ele( `items`
                )->tag( n = `Item` ns = `core`
                    )->a( n = `key`  v = cs_period-none
                    )->a( n = `text` v = `Once`
                )->tag( n = `Item` ns = `core`
                    )->a( n = `key`  v = cs_period-hourly
                    )->a( n = `text` v = `Every hour`
                )->tag( n = `Item` ns = `core`
                    )->a( n = `key`  v = cs_period-daily
                    )->a( n = `text` v = `Every day`
                )->tag( n = `Item` ns = `core`
                    )->a( n = `key`  v = cs_period-weekly
                    )->a( n = `text` v = `Every week`
                )->tag( n = `Item` ns = `core`
                    )->a( n = `key`  v = cs_period-monthly
                    )->a( n = `text` v = `Every month` ).

    temp2 = boolc( mv_cloud = abap_false ).
    dialog->ele( `buttons`
        )->tag( `Button`
            )->a( n = `text`  v = `Cancel`
            )->a( n = `press` v = client->_event( cs_event-cancel )
        )->tag( `Button`
            )->a( n = `text`    v = `Schedule`
            )->a( n = `type`    v = `Emphasized`
            )->a( n = `enabled` b = temp2
            )->a( n = `press`   v = client->_event( cs_event-schedule ) ).

    client->popup_display( popup->stringify( ) ).

  ENDMETHOD.

  METHOD check_confirmed.

    DATA temp3 TYPE xsdboolean.
    temp3 = boolc( ms_job-jobcount IS NOT INITIAL ).
    result = temp3.

  ENDMETHOD.

  METHOD value.

    GET REFERENCE OF ms_job INTO result.

  ENDMETHOD.

  METHOD value_string.

    result = ms_job-jobname.

  ENDMETHOD.

ENDCLASS.
