CLASS ltcl_dump DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS dump_as_row FOR TESTING.
    METHODS detail_of_a_dump FOR TESTING.
ENDCLASS.


CLASS ltcl_dump IMPLEMENTATION.

  METHOD dump_as_row.

    DATA ls_dump TYPE zabap2ui5_cl_utk_util_context=>ty_s_dump.
    DATA ls_row TYPE zabap2ui5_cl_asc_app_dump=>ty_s_row.

    ls_dump-date          = '20261202'.
    ls_dump-time          = '101500'.
    ls_dump-host          = `apphost01`.
    ls_dump-user          = `DEVELOPER`.
    ls_dump-client        = `100`.
    ls_dump-modno         = `3`.
    ls_dump-runtime_error = `MESSAGE_TYPE_X`.
    ls_dump-program       = `ZREPORT`.

    ls_row = zabap2ui5_cl_asc_app_dump=>row_by_dump( val    = ls_dump
                                                 row_id = `2` ).

    cl_abap_unit_assert=>assert_equals( act = ls_row-row_id
                                        exp = `2` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-occurred
                                        exp = `2026-12-02 10:15:00` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-runtime_error
                                        exp = `MESSAGE_TYPE_X` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-program
                                        exp = `ZREPORT` ).

  ENDMETHOD.

  METHOD detail_of_a_dump.

    DATA ls_row TYPE zabap2ui5_cl_asc_app_dump=>ty_s_row.
    DATA lt_detail TYPE zabap2ui5_cl_utk_util_context=>ty_t_name_value.
    DATA ls_detail TYPE zabap2ui5_cl_utk_util_context=>ty_s_name_value.

    ls_row-runtime_error = `TIME_OUT`.
    ls_row-host          = `apphost01`.
    ls_row-modno         = `3`.

    lt_detail = zabap2ui5_cl_asc_app_dump=>detail_by_row( ls_row ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_detail )
                                        exp = 7 ).
    READ TABLE lt_detail INTO ls_detail INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_detail-v
                                        exp = `TIME_OUT` ).
    READ TABLE lt_detail INTO ls_detail WITH KEY n = `Work process`.
    cl_abap_unit_assert=>assert_equals( act = ls_detail-v
                                        exp = `3` ).

  ENDMETHOD.

ENDCLASS.
