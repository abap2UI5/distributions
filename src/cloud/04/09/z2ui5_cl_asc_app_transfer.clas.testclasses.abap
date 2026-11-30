CLASS ltcl_transfer_app DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS result_of_a_plan FOR TESTING.
    METHODS result_names_skipped_rows FOR TESTING.
    METHODS result_empty_for_an_error FOR TESTING.
    METHODS totals_over_the_tables FOR TESTING.
ENDCLASS.


CLASS ltcl_transfer_app IMPLEMENTATION.

  METHOD result_of_a_plan.

    DATA ls_plan TYPE z2ui5_cl_asc_transfer=>ty_s_plan.

    ls_plan-to_insert = 3.
    ls_plan-to_update = 2.
    ls_plan-to_delete = 1.
    ls_plan-unchanged = 10.

    cl_abap_unit_assert=>assert_equals( act = z2ui5_cl_asc_app_transfer=>get_result_text( ls_plan )
                                        exp = `3 new, 2 changed, 1 deleted, 10 unchanged` ).

  ENDMETHOD.

  METHOD result_names_skipped_rows.

    DATA ls_plan TYPE z2ui5_cl_asc_transfer=>ty_s_plan.

    ls_plan-to_insert = 1.
    ls_plan-skipped   = 4.

    cl_abap_unit_assert=>assert_char_cp( act = z2ui5_cl_asc_app_transfer=>get_result_text( ls_plan )
                                         exp = `1 new, 0 changed, 0 deleted, 0 unchanged, 4 existing*` ).

  ENDMETHOD.

  METHOD result_empty_for_an_error.

    DATA ls_plan TYPE z2ui5_cl_asc_transfer=>ty_s_plan.

    " a table that cannot be imported has no counts to show
    ls_plan-to_insert   = 3.
    ls_plan-check_error = abap_true.

    cl_abap_unit_assert=>assert_initial( z2ui5_cl_asc_app_transfer=>get_result_text( ls_plan ) ).

  ENDMETHOD.

  METHOD totals_over_the_tables.

    DATA lt_plan TYPE STANDARD TABLE OF z2ui5_cl_asc_transfer=>ty_s_plan WITH DEFAULT KEY.
    DATA ls_plan TYPE z2ui5_cl_asc_transfer=>ty_s_plan.

    ls_plan-to_insert = 3.
    ls_plan-to_update = 2.
    INSERT ls_plan INTO TABLE lt_plan.
    CLEAR ls_plan.
    ls_plan-to_insert = 4.
    ls_plan-to_delete = 5.
    ls_plan-unchanged = 9.
    INSERT ls_plan INTO TABLE lt_plan.

    cl_abap_unit_assert=>assert_equals( act = z2ui5_cl_asc_app_transfer=>get_totals_text( lt_plan )
                                        exp = `7 rows inserted, 2 updated, 5 deleted` ).

  ENDMETHOD.

ENDCLASS.
