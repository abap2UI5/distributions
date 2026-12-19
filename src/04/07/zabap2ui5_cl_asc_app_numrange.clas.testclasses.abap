CLASS ltcl_numrange DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS share_of_interval FOR TESTING.
    METHODS nearly_full_is_error FOR TESTING.
    METHODS nothing_given_yet FOR TESTING.
    METHODS external_has_no_share FOR TESTING.
    METHODS alphanumeric_has_no_share FOR TESTING.
ENDCLASS.


CLASS ltcl_numrange IMPLEMENTATION.

  METHOD share_of_interval.

    DATA ls_interval TYPE zabap2ui5_cl_utk_util_context=>ty_s_numrange_interval.
    DATA ls_row TYPE zabap2ui5_cl_asc_app_numrange=>ty_s_row.

    ls_interval-object      = `ZOBJ`.
    ls_interval-interval    = `01`.
    ls_interval-from_number = `00000000000000000000`.
    ls_interval-to_number   = `00000000000000000100`.
    ls_interval-current     = `00000000000000000025`.

    ls_row = zabap2ui5_cl_asc_app_numrange=>row_by_interval( ls_interval ).

    cl_abap_unit_assert=>assert_equals( act = ls_row-used
                                        exp = 25 ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-state
                                        exp = `Success` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-object
                                        exp = `ZOBJ` ).

  ENDMETHOD.

  METHOD nearly_full_is_error.

    DATA ls_interval TYPE zabap2ui5_cl_utk_util_context=>ty_s_numrange_interval.
    DATA ls_row TYPE zabap2ui5_cl_asc_app_numrange=>ty_s_row.

    ls_interval-from_number = `1000000000`.
    ls_interval-to_number   = `1999999999`.
    ls_interval-current     = `1950000000`.

    ls_row = zabap2ui5_cl_asc_app_numrange=>row_by_interval( ls_interval ).

    cl_abap_unit_assert=>assert_equals( act = ls_row-used
                                        exp = 95 ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-state
                                        exp = `Error` ).

  ENDMETHOD.

  METHOD nothing_given_yet.

    DATA ls_interval TYPE zabap2ui5_cl_utk_util_context=>ty_s_numrange_interval.
    DATA ls_row TYPE zabap2ui5_cl_asc_app_numrange=>ty_s_row.

    ls_interval-from_number = `1`.
    ls_interval-to_number   = `999`.

    ls_row = zabap2ui5_cl_asc_app_numrange=>row_by_interval( ls_interval ).

    cl_abap_unit_assert=>assert_equals( act = ls_row-used
                                        exp = 0 ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-used_text
                                        exp = `0 %` ).

  ENDMETHOD.

  METHOD external_has_no_share.

    DATA ls_interval TYPE zabap2ui5_cl_utk_util_context=>ty_s_numrange_interval.
    DATA ls_row TYPE zabap2ui5_cl_asc_app_numrange=>ty_s_row.

    ls_interval-from_number = `1`.
    ls_interval-to_number   = `999`.
    ls_interval-external    = abap_true.

    ls_row = zabap2ui5_cl_asc_app_numrange=>row_by_interval( ls_interval ).

    cl_abap_unit_assert=>assert_equals( act = ls_row-external
                                        exp = `X` ).
    cl_abap_unit_assert=>assert_initial( ls_row-used_text ).

  ENDMETHOD.

  METHOD alphanumeric_has_no_share.

    DATA ls_interval TYPE zabap2ui5_cl_utk_util_context=>ty_s_numrange_interval.
    DATA ls_row TYPE zabap2ui5_cl_asc_app_numrange=>ty_s_row.

    ls_interval-from_number = `A000`.
    ls_interval-to_number   = `Z999`.

    ls_row = zabap2ui5_cl_asc_app_numrange=>row_by_interval( ls_interval ).

    cl_abap_unit_assert=>assert_initial( ls_row-used_text ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-state
                                        exp = `None` ).

  ENDMETHOD.

ENDCLASS.
