CLASS ltd_allow_all DEFINITION FINAL FOR TESTING.
  PUBLIC SECTION.
    INTERFACES zabap2ui5_if_asc_auth.
    DATA mv_last_action TYPE string.
    DATA mv_last_object TYPE string.
ENDCLASS.


CLASS ltd_allow_all IMPLEMENTATION.

  METHOD zabap2ui5_if_asc_auth~check_authorized.
    mv_last_action = action.
    mv_last_object = object.
    result = abap_true.
  ENDMETHOD.

ENDCLASS.


CLASS ltcl_default DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    DATA mi_cut TYPE REF TO zabap2ui5_if_asc_auth.

    METHODS setup.
    METHODS teardown.
    METHODS tcode_per_tool FOR TESTING.
    METHODS tcode_none_for_tables FOR TESTING.
    METHODS cloud_tools FOR TESTING.
    METHODS unknown_action_denied FOR TESTING.
    METHODS no_plain_table_name_denied FOR TESTING.
    METHODS cloud_hides_standard_tools FOR TESTING.
    METHODS injected_instance_decides FOR TESTING.
    METHODS unset_restores_default FOR TESTING.
    METHODS customer_table_by_name FOR TESTING.
    METHODS customer_table_by_origin FOR TESTING.
    METHODS import_no_plain_name_denied FOR TESTING.
    METHODS import_into_production_denied FOR TESTING.
ENDCLASS.


CLASS ltcl_default IMPLEMENTATION.

  METHOD setup.
    CREATE OBJECT mi_cut TYPE zabap2ui5_cl_asc_auth.
  ENDMETHOD.

  METHOD teardown.
    zabap2ui5_cl_asc_auth=>set_instance( ).
  ENDMETHOD.

  METHOD tcode_per_tool.

    cl_abap_unit_assert=>assert_equals(
      act = zabap2ui5_cl_asc_auth=>get_tcode( zabap2ui5_if_asc_auth=>cs_action-log_display )
      exp = `SLG1` ).
    cl_abap_unit_assert=>assert_equals(
      act = zabap2ui5_cl_asc_auth=>get_tcode( zabap2ui5_if_asc_auth=>cs_action-toc_display )
      exp = `SE01` ).
    cl_abap_unit_assert=>assert_equals(
      act = zabap2ui5_cl_asc_auth=>get_tcode( zabap2ui5_if_asc_auth=>cs_action-toc_create )
      exp = `SE01` ).
    cl_abap_unit_assert=>assert_equals(
      act = zabap2ui5_cl_asc_auth=>get_tcode( zabap2ui5_if_asc_auth=>cs_action-job_display )
      exp = `SM37` ).
    cl_abap_unit_assert=>assert_equals(
      act = zabap2ui5_cl_asc_auth=>get_tcode( zabap2ui5_if_asc_auth=>cs_action-job_cancel )
      exp = `SM37` ).
    cl_abap_unit_assert=>assert_equals(
      act = zabap2ui5_cl_asc_auth=>get_tcode( zabap2ui5_if_asc_auth=>cs_action-job_schedule )
      exp = `SM36` ).
    cl_abap_unit_assert=>assert_equals(
      act = zabap2ui5_cl_asc_auth=>get_tcode( zabap2ui5_if_asc_auth=>cs_action-rfc_display )
      exp = `SM58` ).
    cl_abap_unit_assert=>assert_equals(
      act = zabap2ui5_cl_asc_auth=>get_tcode( zabap2ui5_if_asc_auth=>cs_action-idoc_display )
      exp = `WE02` ).
    cl_abap_unit_assert=>assert_equals(
      act = zabap2ui5_cl_asc_auth=>get_tcode( zabap2ui5_if_asc_auth=>cs_action-dump_display )
      exp = `ST22` ).
    cl_abap_unit_assert=>assert_equals(
      act = zabap2ui5_cl_asc_auth=>get_tcode( zabap2ui5_if_asc_auth=>cs_action-inbox_display )
      exp = `SBWP` ).
    cl_abap_unit_assert=>assert_equals(
      act = zabap2ui5_cl_asc_auth=>get_tcode( zabap2ui5_if_asc_auth=>cs_action-inbox_decide )
      exp = `SBWP` ).
    cl_abap_unit_assert=>assert_equals(
      act = zabap2ui5_cl_asc_auth=>get_tcode( zabap2ui5_if_asc_auth=>cs_action-inbox_reserve )
      exp = `SBWP` ).
    cl_abap_unit_assert=>assert_equals(
      act = zabap2ui5_cl_asc_auth=>get_tcode( zabap2ui5_if_asc_auth=>cs_action-inbox_forward )
      exp = `SBWP` ).
    " no transaction: the default refuses the inbox of another user
    cl_abap_unit_assert=>assert_initial(
      zabap2ui5_cl_asc_auth=>get_tcode( zabap2ui5_if_asc_auth=>cs_action-inbox_other_user ) ).
    cl_abap_unit_assert=>assert_equals(
      act = zabap2ui5_cl_asc_auth=>get_tcode( zabap2ui5_if_asc_auth=>cs_action-chdoc_display )
      exp = `SCDO` ).
    cl_abap_unit_assert=>assert_equals(
      act = zabap2ui5_cl_asc_auth=>get_tcode( zabap2ui5_if_asc_auth=>cs_action-numrange_display )
      exp = `SNRO` ).
    cl_abap_unit_assert=>assert_equals(
      act = zabap2ui5_cl_asc_auth=>get_tcode( zabap2ui5_if_asc_auth=>cs_action-lock_display )
      exp = `SM12` ).
    cl_abap_unit_assert=>assert_equals(
      act = zabap2ui5_cl_asc_auth=>get_tcode( zabap2ui5_if_asc_auth=>cs_action-lock_delete )
      exp = `SM12` ).
    cl_abap_unit_assert=>assert_equals(
      act = zabap2ui5_cl_asc_auth=>get_tcode( zabap2ui5_if_asc_auth=>cs_action-table_transport )
      exp = `SE09` ).
    cl_abap_unit_assert=>assert_equals(
      act = zabap2ui5_cl_asc_auth=>get_tcode( zabap2ui5_if_asc_auth=>cs_action-bds_display )
      exp = `OAOR` ).
    cl_abap_unit_assert=>assert_equals(
      act = zabap2ui5_cl_asc_auth=>get_tcode( zabap2ui5_if_asc_auth=>cs_action-bds_delete )
      exp = `OAOR` ).

  ENDMETHOD.

  METHOD tcode_none_for_tables.

    cl_abap_unit_assert=>assert_initial(
      zabap2ui5_cl_asc_auth=>get_tcode( zabap2ui5_if_asc_auth=>cs_action-table_display ) ).
    cl_abap_unit_assert=>assert_initial(
      zabap2ui5_cl_asc_auth=>get_tcode( zabap2ui5_if_asc_auth=>cs_action-table_maintain ) ).
    cl_abap_unit_assert=>assert_initial(
      zabap2ui5_cl_asc_auth=>get_tcode( zabap2ui5_if_asc_auth=>cs_action-table_export ) ).
    cl_abap_unit_assert=>assert_initial(
      zabap2ui5_cl_asc_auth=>get_tcode( zabap2ui5_if_asc_auth=>cs_action-table_import ) ).
    cl_abap_unit_assert=>assert_initial(
      zabap2ui5_cl_asc_auth=>get_tcode( `ANYTHING` ) ).

  ENDMETHOD.

  METHOD cloud_tools.

    cl_abap_unit_assert=>assert_true(
      zabap2ui5_cl_asc_auth=>cloud_supported( zabap2ui5_if_asc_auth=>cs_action-table_display ) ).
    cl_abap_unit_assert=>assert_true(
      zabap2ui5_cl_asc_auth=>cloud_supported( zabap2ui5_if_asc_auth=>cs_action-table_maintain ) ).
    cl_abap_unit_assert=>assert_true(
      zabap2ui5_cl_asc_auth=>cloud_supported( zabap2ui5_if_asc_auth=>cs_action-table_export ) ).
    cl_abap_unit_assert=>assert_true(
      zabap2ui5_cl_asc_auth=>cloud_supported( zabap2ui5_if_asc_auth=>cs_action-table_import ) ).
    cl_abap_unit_assert=>assert_true(
      zabap2ui5_cl_asc_auth=>cloud_supported( zabap2ui5_if_asc_auth=>cs_action-log_display ) ).
    cl_abap_unit_assert=>assert_true(
      zabap2ui5_cl_asc_auth=>cloud_supported( zabap2ui5_if_asc_auth=>cs_action-chdoc_display ) ).
    " the jobs: the application jobs of the job popup's history
    cl_abap_unit_assert=>assert_true(
      zabap2ui5_cl_asc_auth=>cloud_supported( zabap2ui5_if_asc_auth=>cs_action-job_display ) ).
    cl_abap_unit_assert=>assert_true(
      zabap2ui5_cl_asc_auth=>cloud_supported( zabap2ui5_if_asc_auth=>cs_action-job_cancel ) ).
    cl_abap_unit_assert=>assert_true(
      zabap2ui5_cl_asc_auth=>cloud_supported( zabap2ui5_if_asc_auth=>cs_action-job_schedule ) ).

    cl_abap_unit_assert=>assert_false(
      zabap2ui5_cl_asc_auth=>cloud_supported( zabap2ui5_if_asc_auth=>cs_action-rfc_display ) ).
    cl_abap_unit_assert=>assert_false(
      zabap2ui5_cl_asc_auth=>cloud_supported( zabap2ui5_if_asc_auth=>cs_action-idoc_display ) ).
    cl_abap_unit_assert=>assert_false(
      zabap2ui5_cl_asc_auth=>cloud_supported( zabap2ui5_if_asc_auth=>cs_action-dump_display ) ).
    cl_abap_unit_assert=>assert_false(
      zabap2ui5_cl_asc_auth=>cloud_supported( zabap2ui5_if_asc_auth=>cs_action-inbox_display ) ).
    cl_abap_unit_assert=>assert_false(
      zabap2ui5_cl_asc_auth=>cloud_supported( zabap2ui5_if_asc_auth=>cs_action-inbox_decide ) ).
    cl_abap_unit_assert=>assert_false(
      zabap2ui5_cl_asc_auth=>cloud_supported( zabap2ui5_if_asc_auth=>cs_action-toc_display ) ).
    cl_abap_unit_assert=>assert_false(
      zabap2ui5_cl_asc_auth=>cloud_supported( zabap2ui5_if_asc_auth=>cs_action-toc_create ) ).
    cl_abap_unit_assert=>assert_false(
      zabap2ui5_cl_asc_auth=>cloud_supported( zabap2ui5_if_asc_auth=>cs_action-numrange_display ) ).
    cl_abap_unit_assert=>assert_false(
      zabap2ui5_cl_asc_auth=>cloud_supported( zabap2ui5_if_asc_auth=>cs_action-lock_display ) ).
    cl_abap_unit_assert=>assert_false(
      zabap2ui5_cl_asc_auth=>cloud_supported( zabap2ui5_if_asc_auth=>cs_action-lock_delete ) ).
    cl_abap_unit_assert=>assert_false(
      zabap2ui5_cl_asc_auth=>cloud_supported( zabap2ui5_if_asc_auth=>cs_action-table_import_prod ) ).
    cl_abap_unit_assert=>assert_false(
      zabap2ui5_cl_asc_auth=>cloud_supported( zabap2ui5_if_asc_auth=>cs_action-table_transport ) ).
    cl_abap_unit_assert=>assert_false(
      zabap2ui5_cl_asc_auth=>cloud_supported( zabap2ui5_if_asc_auth=>cs_action-bds_display ) ).
    cl_abap_unit_assert=>assert_false(
      zabap2ui5_cl_asc_auth=>cloud_supported( zabap2ui5_if_asc_auth=>cs_action-bds_delete ) ).
    cl_abap_unit_assert=>assert_false(
      zabap2ui5_cl_asc_auth=>cloud_supported( `ANYTHING` ) ).

  ENDMETHOD.

  METHOD unknown_action_denied.

    cl_abap_unit_assert=>assert_false(
      mi_cut->check_authorized( action = `ANYTHING` ) ).
    cl_abap_unit_assert=>assert_false(
      mi_cut->check_authorized( action = `` ) ).

  ENDMETHOD.

  METHOD no_plain_table_name_denied.

    " a join or a subquery put into FROM is refused before any check - on
    " Standard ABAP and on ABAP Cloud
    cl_abap_unit_assert=>assert_false(
      mi_cut->check_authorized( action = zabap2ui5_if_asc_auth=>cs_action-table_display
                                object = `T000 AS A INNER JOIN USR02` ) ).
    cl_abap_unit_assert=>assert_false(
      mi_cut->check_authorized( action = zabap2ui5_if_asc_auth=>cs_action-table_maintain
                                object = `T000;` ) ).

  ENDMETHOD.

  METHOD cloud_hides_standard_tools.

    " on ABAP Cloud a tool that cannot run there is never available, however
    " a system's hook answers
    DATA lo_allow TYPE REF TO ltd_allow_all.

    IF zabap2ui5_cl_utk_util_context=>check_abap_cloud( ) = abap_false.
      RETURN.
    ENDIF.

    CREATE OBJECT lo_allow TYPE ltd_allow_all.
    zabap2ui5_cl_asc_auth=>set_instance( lo_allow ).

    cl_abap_unit_assert=>assert_false(
      zabap2ui5_cl_asc_auth=>check_available( zabap2ui5_if_asc_auth=>cs_action-inbox_display ) ).
    cl_abap_unit_assert=>assert_true(
      zabap2ui5_cl_asc_auth=>check_available( zabap2ui5_if_asc_auth=>cs_action-log_display ) ).
    cl_abap_unit_assert=>assert_true(
      zabap2ui5_cl_asc_auth=>check_available( zabap2ui5_if_asc_auth=>cs_action-job_display ) ).

  ENDMETHOD.

  METHOD injected_instance_decides.

    DATA lo_allow TYPE REF TO ltd_allow_all.
    CREATE OBJECT lo_allow TYPE ltd_allow_all.
    zabap2ui5_cl_asc_auth=>set_instance( lo_allow ).

    cl_abap_unit_assert=>assert_true(
      zabap2ui5_cl_asc_auth=>check( action = zabap2ui5_if_asc_auth=>cs_action-lock_delete
                                object = `MARA` ) ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_allow->mv_last_action
      exp = zabap2ui5_if_asc_auth=>cs_action-lock_delete ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_allow->mv_last_object
      exp = `MARA` ).

  ENDMETHOD.

  METHOD unset_restores_default.

    DATA lo_allow TYPE REF TO ltd_allow_all.
    DATA li_auth TYPE REF TO zabap2ui5_if_asc_auth.
    DATA lv_other TYPE abap_bool.

    CREATE OBJECT lo_allow TYPE ltd_allow_all.
    zabap2ui5_cl_asc_auth=>set_instance( lo_allow ).
    zabap2ui5_cl_asc_auth=>set_instance( ).

    " the default again - either the shipped class or a system's own
    " implementation
    li_auth = zabap2ui5_cl_asc_auth=>get_instance( ).
    cl_abap_unit_assert=>assert_bound( li_auth ).
    lv_other = boolc( li_auth <> lo_allow ).
    cl_abap_unit_assert=>assert_true( lv_other ).

  ENDMETHOD.

  METHOD customer_table_by_name.

    cl_abap_unit_assert=>assert_true( zabap2ui5_cl_asc_auth=>check_customer_table( `ZTAB` ) ).
    cl_abap_unit_assert=>assert_true( zabap2ui5_cl_asc_auth=>check_customer_table( ` ytab ` ) ).
    " Z or Y decides whatever the origin says
    cl_abap_unit_assert=>assert_true( zabap2ui5_cl_asc_auth=>check_customer_table( tabname   = `ZTAB`
                                                                               srcsystem = `SAP` ) ).

    cl_abap_unit_assert=>assert_false( zabap2ui5_cl_asc_auth=>check_customer_table( `MARA` ) ).
    cl_abap_unit_assert=>assert_false( zabap2ui5_cl_asc_auth=>check_customer_table( tabname   = `T001`
                                                                                srcsystem = `DEV` ) ).
    cl_abap_unit_assert=>assert_false( zabap2ui5_cl_asc_auth=>check_customer_table( `` ) ).

  ENDMETHOD.

  METHOD customer_table_by_origin.

    " a namespace: the customer's and a partner's, not SAP's - and not one
    " whose origin is not known
    cl_abap_unit_assert=>assert_true( zabap2ui5_cl_asc_auth=>check_customer_table( tabname   = `/ABC/TAB`
                                                                               srcsystem = `DEV` ) ).
    cl_abap_unit_assert=>assert_false( zabap2ui5_cl_asc_auth=>check_customer_table( tabname   = `/SCWM/LAGP`
                                                                                srcsystem = `SAP` ) ).
    cl_abap_unit_assert=>assert_false( zabap2ui5_cl_asc_auth=>check_customer_table( tabname   = `/ABC/TAB`
                                                                                srcsystem = `` ) ).

  ENDMETHOD.

  METHOD import_no_plain_name_denied.

    cl_abap_unit_assert=>assert_false(
      mi_cut->check_authorized( action = zabap2ui5_if_asc_auth=>cs_action-table_import
                                object = `ZTAB AS A INNER JOIN USR02` ) ).
    cl_abap_unit_assert=>assert_false(
      mi_cut->check_authorized( action = zabap2ui5_if_asc_auth=>cs_action-table_export
                                object = `ZTAB;` ) ).
    cl_abap_unit_assert=>assert_false(
      mi_cut->check_authorized( action = zabap2ui5_if_asc_auth=>cs_action-table_transport
                                object = `ZTAB AS A INNER JOIN USR02` ) ).

  ENDMETHOD.

  METHOD import_into_production_denied.

    cl_abap_unit_assert=>assert_false(
      mi_cut->check_authorized( action = zabap2ui5_if_asc_auth=>cs_action-table_import_prod ) ).

  ENDMETHOD.

ENDCLASS.
