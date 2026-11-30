CLASS ltcl_test DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    TYPES:
      BEGIN OF ty_s_row,
        carrid TYPE string,
        seats  TYPE i,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH EMPTY KEY.

    METHODS rows_read_back FOR TESTING RAISING cx_static_check.
    METHODS empty_result FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_test IMPLEMENTATION.

  METHOD rows_read_back.

    DATA lt_back TYPE ty_t_row.
    DATA(lt_rows) = VALUE ty_t_row( ( carrid = `AA` seats = 10 )
                                    ( carrid = `LH` seats = 20 ) ).

    DATA(lv_xlsx) = z2ui5_cl_sql_export=>get_xlsx( lt_rows ).

    z2ui5_cl_utk_util_xlsx=>itab_by_xlsx( EXPORTING val    = lv_xlsx
                                     IMPORTING result = lt_back ).
    cl_abap_unit_assert=>assert_equals( exp = lt_rows
                                        act = lt_back ).

  ENDMETHOD.

  METHOD empty_result.

    DATA lt_back TYPE ty_t_row.
    DATA lt_rows TYPE ty_t_row.

    DATA(lv_xlsx) = z2ui5_cl_sql_export=>get_xlsx( lt_rows ).

    cl_abap_unit_assert=>assert_not_initial( lv_xlsx ).
    z2ui5_cl_utk_util_xlsx=>itab_by_xlsx( EXPORTING val    = lv_xlsx
                                     IMPORTING result = lt_back ).
    cl_abap_unit_assert=>assert_initial( lt_back ).

  ENDMETHOD.

ENDCLASS.
