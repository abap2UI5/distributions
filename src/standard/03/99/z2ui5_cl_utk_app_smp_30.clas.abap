"! Sample: z2ui5_cl_utk_pop_job - Execute in Background. On Standard ABAP
"! the report is scheduled, on ABAP Cloud the application job of the job
"! template - the popup takes both and uses what the system can run. The
"! list shows the jobs the popup remembers for the user, with the status
"! z2ui5_cl_utk_util_context=>job_get_status answers.
CLASS z2ui5_cl_utk_app_smp_30 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES z2ui5_if_app.

    TYPES:
      BEGIN OF ty_s_job,
        jobname  TYPE string,
        jobcount TYPE string,
        what     TYPE string,
        status   TYPE string,
      END OF ty_s_job.
    TYPES ty_t_job TYPE STANDARD TABLE OF ty_s_job WITH DEFAULT KEY.

    DATA mv_report   TYPE string.
    DATA mv_template TYPE string.
    DATA mv_job_text TYPE string.
    DATA mt_job      TYPE ty_t_job.

  PROTECTED SECTION.
    DATA client TYPE REF TO z2ui5_if_client.

    METHODS view_display.
    METHODS on_event.
    METHODS on_navigation.

    "! the jobs the popup remembers, each with its status
    METHODS jobs_read.

  PRIVATE SECTION.
ENDCLASS.


CLASS z2ui5_cl_utk_app_smp_30 IMPLEMENTATION.

  METHOD z2ui5_if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      mv_report = `SHOWCOLO`.
      jobs_read( ).
      view_display( ).
      RETURN.
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      " true only on the way back from the popup - not on the first start
      " or on a restore, where get_app_prev( ) is no popup
      IF client->check_on_nav_back( ) IS NOT INITIAL.
        on_navigation( ).
      ENDIF.
      view_display( ).
      RETURN.
    ENDIF.

    on_event( ).

  ENDMETHOD.


  METHOD on_event.

    DATA lt_arg TYPE string_table.
          FIELD-SYMBOLS <temp1> LIKE LINE OF lt_arg.
          DATA temp2 LIKE sy-tabix.
          FIELD-SYMBOLS <temp2> LIKE LINE OF lt_arg.
          DATA temp3 LIKE sy-tabix.

    CASE client->get( )-event.

      WHEN `POPUP`.
        " the report for Standard ABAP, the job template for ABAP Cloud
        client->nav_app_call( z2ui5_cl_utk_pop_job=>factory( i_report   = mv_report
                                                             i_template = mv_template
                                                             i_job_text = mv_job_text ) ).

      WHEN `REFRESH`.
        jobs_read( ).

      WHEN `FORGET`.
        " the job stays - only the popup's memory of it goes
        lt_arg = client->get( )-t_event_arg.
        IF lines( lt_arg ) = 2.
          temp2 = sy-tabix.
          READ TABLE lt_arg INDEX 1 ASSIGNING <temp1>.
          sy-tabix = temp2.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          temp3 = sy-tabix.
          READ TABLE lt_arg INDEX 2 ASSIGNING <temp2>.
          sy-tabix = temp3.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          z2ui5_cl_utk_pop_job=>history_drop( jobname  = <temp1>
                                              jobcount = <temp2> ).
        ENDIF.
        jobs_read( ).

    ENDCASE.

  ENDMETHOD.


  METHOD on_navigation.

    DATA popup TYPE REF TO z2ui5_cl_utk_pop_job.

    popup ?= client->get_app_prev( ).
    IF popup->check_confirmed( ) = abap_false.
      client->message_toast_display( `Cancelled` ).
      RETURN.
    ENDIF.
    client->message_toast_display( |Job scheduled: { popup->value_string( ) }| ).
    jobs_read( ).

  ENDMETHOD.


  METHOD jobs_read.

    DATA ls_job     TYPE ty_s_job.
    DATA lt_history TYPE z2ui5_cl_utk_pop_job=>ty_t_history.
    DATA ls_history TYPE z2ui5_cl_utk_pop_job=>ty_s_history.
      DATA temp3 TYPE z2ui5_cl_utk_app_smp_30=>ty_s_job-what.

    CLEAR mt_job.
    lt_history = z2ui5_cl_utk_pop_job=>history_read( ).
    LOOP AT lt_history INTO ls_history.
      CLEAR ls_job.
      ls_job-jobname  = ls_history-jobname.
      ls_job-jobcount = ls_history-jobcount.
      IF ls_history-template IS NOT INITIAL.
        temp3 = |{ ls_history-template } - { ls_history-job_text }|.
      ELSE.
        temp3 = ls_history-report.
      ENDIF.
      ls_job-what     = temp3.
      TRY.
          ls_job-status = z2ui5_cl_utk_util_context=>job_get_status( jobname  = ls_history-jobname
                                                                     jobcount = ls_history-jobcount ).
        CATCH cx_root.
          ls_job-status = `?`.
      ENDTRY.
      INSERT ls_job INTO TABLE mt_job.
    ENDLOOP.

  ENDMETHOD.


  METHOD view_display.

    DATA view TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA page TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA temp4 TYPE string_table.

    view = z2ui5_cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%` ).

    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Popup Execute in Background`
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( )
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).

    page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin`
        )->tag( `Label`
            )->a( n = `text` v = `Report (Standard ABAP)`
        )->tag( `Input`
            )->a( n = `value` v = client->_bind( mv_report )
            )->a( n = `width` v = `20rem`
        )->tag( `Label`
            )->a( n = `text` v = `Job template (ABAP Cloud)`
        )->tag( `Input`
            )->a( n = `value` v = client->_bind( mv_template )
            )->a( n = `width` v = `20rem`
        )->tag( `Label`
            )->a( n = `text` v = `Description (ABAP Cloud)`
        )->tag( `Input`
            )->a( n = `value` v = client->_bind( mv_job_text )
            )->a( n = `width` v = `20rem`
        )->tag( `Button`
            )->a( n = `text`  v = `Open Popup...`
            )->a( n = `press` v = client->_event( `POPUP` ) ).

    CLEAR temp4.
    INSERT `${JOBNAME}` INTO TABLE temp4.
    INSERT `${JOBCOUNT}` INTO TABLE temp4.
    page->ele( `Table`
        )->a( n = `items`      v = client->_bind( mt_job )
        )->a( n = `noDataText` v = `The popup has scheduled no job for you yet`
        )->ele( `headerToolbar`
            )->ele( `Toolbar`
                )->tag( `Title`
                    )->a( n = `text` v = `Jobs scheduled with the popup`
                )->tag( `ToolbarSpacer`
                )->tag( `Button`
                    )->a( n = `icon`    v = `sap-icon://refresh`
                    )->a( n = `tooltip` v = `Refresh`
                    )->a( n = `press`   v = client->_event( `REFRESH` )
            )->end(
        )->end(
        )->ele( `columns`
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Job`
            )->end(
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Count`
            )->end(
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Template / Report`
            )->end(
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Status`
            )->end(
            )->ele( `Column`
                )->a( n = `width` v = `6rem`
            )->end(
        )->end(
        )->ele( `items`
            )->ele( `ColumnListItem`
                )->ele( `cells`
                    )->tag( `Text`
                        )->a( n = `text` v = `{JOBNAME}`
                    )->tag( `Text`
                        )->a( n = `text` v = `{JOBCOUNT}`
                    )->tag( `Text`
                        )->a( n = `text` v = `{WHAT}`
                    )->tag( `Text`
                        )->a( n = `text` v = `{STATUS}`
                    )->tag( `Button`
                        )->a( n = `text`  v = `Forget`
                        )->a( n = `press` v = client->_event( val   = `FORGET`
                                                              t_arg = temp4 ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
