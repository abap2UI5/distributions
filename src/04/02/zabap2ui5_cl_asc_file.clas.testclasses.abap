CLASS ltcl_file DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    TYPES:
      BEGIN OF ty_s_row,
        id     TYPE i,
        name   TYPE string,
        datum  TYPE d,
        zeit   TYPE t,
        amount TYPE p LENGTH 10 DECIMALS 2,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

    METHODS rows
      RETURNING
        VALUE(result) TYPE ty_t_row.

    METHODS roundtrip
      IMPORTING
        format        TYPE string
      RETURNING
        VALUE(result) TYPE ty_t_row.

    METHODS csv_roundtrip      FOR TESTING RAISING cx_static_check.
    METHODS json_roundtrip     FOR TESTING RAISING cx_static_check.
    METHODS xlsx_roundtrip     FOR TESTING RAISING cx_static_check.
    METHODS csv_fields         FOR TESTING RAISING cx_static_check.
    METHODS csv_iso_date       FOR TESTING RAISING cx_static_check.
    METHODS csv_value_no_fit   FOR TESTING RAISING cx_static_check.
    METHODS format_by_name     FOR TESTING RAISING cx_static_check.
    METHODS unknown_format     FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_file IMPLEMENTATION.

  METHOD rows.

    DATA temp1 TYPE ltcl_file=>ty_t_row.
    DATA temp2 LIKE LINE OF temp1.
    CLEAR temp1.

    temp2-id = 1.
    temp2-name = `Alpha`.
    temp2-datum = '20240229'.
    temp2-zeit = '235959'.
    temp2-amount = '12.50'.
    INSERT temp2 INTO TABLE temp1.
    temp2-id = 2.
    temp2-name = `Beta; "quoted"`.
    temp2-datum = '20261128'.
    temp2-zeit = '080000'.
    temp2-amount = '-3.00'.
    INSERT temp2 INTO TABLE temp1.
    result = temp1.

  ENDMETHOD.

  METHOD roundtrip.

    DATA ls_file TYPE zabap2ui5_cl_asc_file=>ty_s_file.
    ls_file = zabap2ui5_cl_asc_file=>get_file( val    = rows( )
                                                format = format
                                                name   = `ZROWS` ).
    zabap2ui5_cl_asc_file=>get_rows( EXPORTING content = ls_file-content
                                          format  = format
                                CHANGING  result  = result ).

  ENDMETHOD.

  METHOD csv_roundtrip.

    cl_abap_unit_assert=>assert_equals( exp = rows( )
                                        act = roundtrip( zabap2ui5_cl_asc_file=>cs_format-csv ) ).

  ENDMETHOD.

  METHOD json_roundtrip.

    cl_abap_unit_assert=>assert_equals( exp = rows( )
                                        act = roundtrip( zabap2ui5_cl_asc_file=>cs_format-json ) ).

  ENDMETHOD.

  METHOD xlsx_roundtrip.

    cl_abap_unit_assert=>assert_equals( exp = rows( )
                                        act = roundtrip( zabap2ui5_cl_asc_file=>cs_format-xlsx ) ).

  ENDMETHOD.

  METHOD csv_fields.

    DATA lt_read TYPE ty_t_row.

    DATA temp3 TYPE string_table.
    DATA ls_file TYPE zabap2ui5_cl_asc_file=>ty_s_file.
    FIELD-SYMBOLS <temp5> LIKE LINE OF lt_read.
    DATA temp6 LIKE sy-tabix.
    FIELD-SYMBOLS <temp7> LIKE LINE OF lt_read.
    DATA temp8 LIKE sy-tabix.
    FIELD-SYMBOLS <temp9> LIKE LINE OF lt_read.
    DATA temp10 LIKE sy-tabix.
    CLEAR temp3.
    INSERT `NAME` INTO TABLE temp3.
    INSERT `ID` INTO TABLE temp3.

    ls_file = zabap2ui5_cl_asc_file=>get_file( val    = rows( )
                                                format = zabap2ui5_cl_asc_file=>cs_format-csv
                                                name   = `ZROWS`
                                                fields = temp3 ).
    cl_abap_unit_assert=>assert_equals( exp = `ZROWS.csv`
                                        act = ls_file-name ).

    zabap2ui5_cl_asc_file=>get_rows( EXPORTING content = ls_file-content
                                          format  = zabap2ui5_cl_asc_file=>cs_format-csv
                                CHANGING  result  = lt_read ).


    temp6 = sy-tabix.
    READ TABLE lt_read INDEX 2 ASSIGNING <temp5>.
    sy-tabix = temp6.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = <temp5>-id ).


    temp8 = sy-tabix.
    READ TABLE lt_read INDEX 1 ASSIGNING <temp7>.
    sy-tabix = temp8.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Alpha`
                                        act = <temp7>-name ).


    temp10 = sy-tabix.
    READ TABLE lt_read INDEX 1 ASSIGNING <temp9>.
    sy-tabix = temp10.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_initial( <temp9>-datum ).

  ENDMETHOD.

  METHOD csv_iso_date.

    DATA lt_read TYPE ty_t_row.

    DATA lv_csv TYPE string.
    FIELD-SYMBOLS <temp11> LIKE LINE OF lt_read.
    DATA temp12 LIKE sy-tabix.
    FIELD-SYMBOLS <temp13> LIKE LINE OF lt_read.
    DATA temp14 LIKE sy-tabix.
    FIELD-SYMBOLS <temp15> LIKE LINE OF lt_read.
    DATA temp16 LIKE sy-tabix.
    lv_csv = |ID;DATUM;ZEIT\n7;2026-11-28;10:30:00\n8;28.11.2026;103000|.
    zabap2ui5_cl_asc_file=>get_rows( EXPORTING content = zabap2ui5_cl_utk_util_context=>conv_get_xstring_by_string( lv_csv )
                                          format  = zabap2ui5_cl_asc_file=>cs_format-csv
                                CHANGING  result  = lt_read ).



    temp12 = sy-tabix.
    READ TABLE lt_read INDEX 1 ASSIGNING <temp11>.
    sy-tabix = temp12.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = '20261128'
                                        act = <temp11>-datum ).


    temp14 = sy-tabix.
    READ TABLE lt_read INDEX 1 ASSIGNING <temp13>.
    sy-tabix = temp14.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = '103000'
                                        act = <temp13>-zeit ).


    temp16 = sy-tabix.
    READ TABLE lt_read INDEX 2 ASSIGNING <temp15>.
    sy-tabix = temp16.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = '20261128'
                                        act = <temp15>-datum ).

  ENDMETHOD.

  METHOD csv_value_no_fit.

    DATA lt_read TYPE ty_t_row.
        DATA lx_error TYPE REF TO zabap2ui5_cx_utk_util_error.

    TRY.
        zabap2ui5_cl_asc_file=>get_rows( EXPORTING content = zabap2ui5_cl_utk_util_context=>conv_get_xstring_by_string( |ID;NAME\nabc;x| )
                                              format  = zabap2ui5_cl_asc_file=>cs_format-csv
                                    CHANGING  result  = lt_read ).
        cl_abap_unit_assert=>fail( `a text in a number column must raise` ).

      CATCH zabap2ui5_cx_utk_util_error INTO lx_error.
        cl_abap_unit_assert=>assert_char_cp( exp = `*Row 1, column ID*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD format_by_name.

    cl_abap_unit_assert=>assert_equals( exp = zabap2ui5_cl_asc_file=>cs_format-xlsx
                                        act = zabap2ui5_cl_asc_file=>get_format_by_name( `Export.Xlsx` ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabap2ui5_cl_asc_file=>cs_format-json
                                        act = zabap2ui5_cl_asc_file=>get_format_by_name( `a.b.json` ) ).
    cl_abap_unit_assert=>assert_initial( zabap2ui5_cl_asc_file=>get_format_by_name( `rows.txt` ) ).

  ENDMETHOD.

  METHOD unknown_format.

    TRY.
        zabap2ui5_cl_asc_file=>get_file( val    = rows( )
                                    format = `TXT`
                                    name   = `ZROWS` ).
        cl_abap_unit_assert=>fail( `an unknown format must raise` ).
      CATCH zabap2ui5_cx_utk_util_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
