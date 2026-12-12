CLASS ltcl_mass_tr_app DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS totals_count_ready_tables FOR TESTING.
    METHODS row_of_an_error FOR TESTING.
    METHODS row_of_a_warning FOR TESTING.
ENDCLASS.


CLASS ltcl_mass_tr_app IMPLEMENTATION.

  METHOD totals_count_ready_tables.

    DATA lt_plan TYPE zabap2ui5_cl_asc_app_mass_tr=>ty_t_plan.
    DATA ls_plan TYPE zabap2ui5_cl_asc_app_mass_tr=>ty_s_plan.

    ls_plan-tabname = `ZA`.
    ls_plan-entries = 3.
    INSERT ls_plan INTO TABLE lt_plan.
    ls_plan-tabname = `ZB`.
    ls_plan-entries = 4.
    INSERT ls_plan INTO TABLE lt_plan.
    ls_plan-tabname     = `ZC`.
    ls_plan-entries     = 0.
    ls_plan-check_error = abap_true.
    INSERT ls_plan INTO TABLE lt_plan.

    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_mass_tr=>get_totals_text( lt_plan )
                                        exp = `2 tables with 7 entries, 1 not possible` ).

  ENDMETHOD.

  METHOD row_of_an_error.

    DATA ls_plan TYPE zabap2ui5_cl_asc_app_mass_tr=>ty_s_plan.
    DATA ls_row TYPE zabap2ui5_cl_asc_app_mass_tr=>ty_s_row.

    ls_plan-tabname     = `ZTAB`.
    ls_plan-check_error = abap_true.
    ls_plan-message     = `No transparent table of this system`.

    ls_row = zabap2ui5_cl_asc_app_mass_tr=>get_row( ls_plan ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-state
                                        exp = `Error` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-message
                                        exp = ls_plan-message ).
    " no count for a table that cannot be recorded
    cl_abap_unit_assert=>assert_initial( ls_row-entries ).

  ENDMETHOD.

  METHOD row_of_a_warning.

    DATA ls_plan TYPE zabap2ui5_cl_asc_app_mass_tr=>ty_s_plan.
    DATA ls_row TYPE zabap2ui5_cl_asc_app_mass_tr=>ty_s_row.

    ls_plan-tabname       = `ZTAB`.
    ls_plan-entries       = 12.
    ls_plan-check_warning = abap_true.

    ls_row = zabap2ui5_cl_asc_app_mass_tr=>get_row( ls_plan ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-state
                                        exp = `Warning` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-entries
                                        exp = `12` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-info
                                        exp = `Cross-client` ).

  ENDMETHOD.

ENDCLASS.
