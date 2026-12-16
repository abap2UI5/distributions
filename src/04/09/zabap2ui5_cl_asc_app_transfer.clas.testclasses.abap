CLASS ltcl_transfer_app DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS result_of_a_plan FOR TESTING.
    METHODS result_names_skipped_rows FOR TESTING.
    METHODS result_empty_for_an_error FOR TESTING.
    METHODS totals_over_the_tables FOR TESTING.
    METHODS variant_keeps_the_lines FOR TESTING.
    METHODS variant_skips_empty_lines FOR TESTING.
    METHODS variant_of_another_selection FOR TESTING.
ENDCLASS.


CLASS ltcl_transfer_app IMPLEMENTATION.

  METHOD result_of_a_plan.

    DATA ls_plan TYPE zabap2ui5_cl_asc_transfer=>ty_s_plan.

    ls_plan-to_insert = 3.
    ls_plan-to_update = 2.
    ls_plan-to_delete = 1.
    ls_plan-unchanged = 10.

    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_transfer=>get_result_text( ls_plan )
                                        exp = `3 new, 2 changed, 1 deleted, 10 unchanged` ).

  ENDMETHOD.

  METHOD result_names_skipped_rows.

    DATA ls_plan TYPE zabap2ui5_cl_asc_transfer=>ty_s_plan.

    ls_plan-to_insert = 1.
    ls_plan-skipped   = 4.

    cl_abap_unit_assert=>assert_char_cp( act = zabap2ui5_cl_asc_app_transfer=>get_result_text( ls_plan )
                                         exp = `1 new, 0 changed, 0 deleted, 0 unchanged, 4 existing*` ).

  ENDMETHOD.

  METHOD result_empty_for_an_error.

    DATA ls_plan TYPE zabap2ui5_cl_asc_transfer=>ty_s_plan.

    " a table that cannot be imported has no counts to show
    ls_plan-to_insert   = 3.
    ls_plan-check_error = abap_true.

    cl_abap_unit_assert=>assert_initial( zabap2ui5_cl_asc_app_transfer=>get_result_text( ls_plan ) ).

  ENDMETHOD.

  METHOD totals_over_the_tables.

    DATA lt_plan TYPE STANDARD TABLE OF zabap2ui5_cl_asc_transfer=>ty_s_plan WITH DEFAULT KEY.
    DATA ls_plan TYPE zabap2ui5_cl_asc_transfer=>ty_s_plan.

    ls_plan-to_insert = 3.
    ls_plan-to_update = 2.
    INSERT ls_plan INTO TABLE lt_plan.
    CLEAR ls_plan.
    ls_plan-to_insert = 4.
    ls_plan-to_delete = 5.
    ls_plan-unchanged = 9.
    INSERT ls_plan INTO TABLE lt_plan.

    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_transfer=>get_totals_text( lt_plan )
                                        exp = `7 rows inserted, 2 updated, 5 deleted` ).

  ENDMETHOD.

  METHOD variant_keeps_the_lines.

    DATA lv_tables TYPE string.
    DATA lt_filter TYPE zabap2ui5_cl_utk_util_context=>ty_t_filter_multi.

    lv_tables = |ZTAB1\nZTAB2 WHERE LAND1 = 'D  E'|.
    lt_filter = zabap2ui5_cl_asc_app_transfer=>get_variant_filter( lv_tables ).

    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_transfer=>get_variant_tables( lt_filter )
                                        exp = lv_tables ).

  ENDMETHOD.

  METHOD variant_skips_empty_lines.

    DATA lt_filter TYPE zabap2ui5_cl_utk_util_context=>ty_t_filter_multi.
    DATA ls_filter TYPE zabap2ui5_cl_utk_util_context=>ty_s_filter_multi.

    lt_filter = zabap2ui5_cl_asc_app_transfer=>get_variant_filter( |ZTAB1\r\n\r\n  \r\nZTAB2\r\n| ).
    READ TABLE lt_filter INDEX 1 INTO ls_filter.

    cl_abap_unit_assert=>assert_equals( act = lines( ls_filter-t_range )
                                        exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_transfer=>get_variant_tables( lt_filter )
                                        exp = |ZTAB1\nZTAB2| ).

  ENDMETHOD.

  METHOD variant_of_another_selection.

    DATA lt_filter TYPE zabap2ui5_cl_utk_util_context=>ty_t_filter_multi.
    DATA ls_filter TYPE zabap2ui5_cl_utk_util_context=>ty_s_filter_multi.

    ls_filter-name = `OTHER`.
    INSERT ls_filter INTO TABLE lt_filter.

    cl_abap_unit_assert=>assert_initial( zabap2ui5_cl_asc_app_transfer=>get_variant_tables( lt_filter ) ).

  ENDMETHOD.

ENDCLASS.
