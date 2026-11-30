CLASS ltcl_test DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    TYPES:
      BEGIN OF ty_s_row,
        carrid TYPE string,
        seats  TYPE i,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

    METHODS rows_read_back FOR TESTING RAISING cx_static_check.
    METHODS empty_result FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_test IMPLEMENTATION.

  METHOD rows_read_back.

    DATA lt_back TYPE ty_t_row.
    DATA temp1 TYPE ty_t_row.
    DATA temp2 LIKE LINE OF temp1.
    DATA lt_rows LIKE temp1.
    DATA lv_xlsx TYPE xstring.
    CLEAR temp1.
    temp2-carrid = `AA`.
    temp2-seats = 10.
    INSERT temp2 INTO TABLE temp1.
    temp2-carrid = `LH`.
    temp2-seats = 20.
    INSERT temp2 INTO TABLE temp1.
    lt_rows = temp1.

    lv_xlsx = z2ui5_cl_sql_export=>get_xlsx( lt_rows ).

    z2ui5_cl_utk_util_xlsx=>itab_by_xlsx( EXPORTING val    = lv_xlsx
                                     IMPORTING result = lt_back ).
    cl_abap_unit_assert=>assert_equals( exp = lt_rows
                                        act = lt_back ).

  ENDMETHOD.

  METHOD empty_result.

    DATA lt_back TYPE ty_t_row.
    DATA lt_rows TYPE ty_t_row.

    DATA lv_xlsx TYPE xstring.
    lv_xlsx = z2ui5_cl_sql_export=>get_xlsx( lt_rows ).

    cl_abap_unit_assert=>assert_not_initial( lv_xlsx ).
    z2ui5_cl_utk_util_xlsx=>itab_by_xlsx( EXPORTING val    = lv_xlsx
                                     IMPORTING result = lt_back ).
    cl_abap_unit_assert=>assert_initial( lt_back ).

  ENDMETHOD.

ENDCLASS.
