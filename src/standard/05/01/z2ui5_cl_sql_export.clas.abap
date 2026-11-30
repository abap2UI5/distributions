"! The export of a query result: a workbook of one sheet, written in the
"! backend by z2ui5_cl_utk_util_xlsx (the abap-util copy - plain ABAP, so on
"! ABAP Cloud and on 7.02 as on Standard ABAP) and handed to the browser
"! as a download. The rows are the ones the console shows - after the
"! search and the filter.
CLASS z2ui5_cl_sql_export DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    "! the workbook: the rows as an Excel table with filter buttons under a
    "! frozen header row of the column names
    CLASS-METHODS get_xlsx
      IMPORTING
        val           TYPE ANY TABLE
      RETURNING
        VALUE(result) TYPE xstring.

    "! the workbook of val as a download named name (.xlsx added)
    CLASS-METHODS download_xlsx
      IMPORTING
        client TYPE REF TO z2ui5_if_client
        val    TYPE ANY TABLE
        name   TYPE clike DEFAULT `export`.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS z2ui5_cl_sql_export IMPLEMENTATION.


  METHOD get_xlsx.

    " an Excel table needs a row below its header - an empty result is a
    " plain sheet with the header row only
    DATA temp3 TYPE z2ui5_cl_utk_util_xlsx=>ty_s_layout.
    DATA temp1 TYPE z2ui5_cl_utk_util_xlsx=>ty_s_layout-table_style.
    DATA ls_layout LIKE temp3.
    CLEAR temp3.
    temp3-freeze_header = abap_true.
    temp3-auto_filter = abap_true.
    IF lines( val ) > 0.
      temp1 = `TableStyleMedium2`.
    ELSE.
      CLEAR temp1.
    ENDIF.
    temp3-table_style = temp1.
    ls_layout = temp3.

    result = z2ui5_cl_utk_util_xlsx=>xlsx_by_itab( val    = val
                                              layout = ls_layout ).

  ENDMETHOD.


  METHOD download_xlsx.

    DATA lv_base64 TYPE string.
    DATA temp4 TYPE string_table.
    DATA temp2 LIKE LINE OF temp4.
    DATA temp3 LIKE LINE OF temp4.
    lv_base64 = z2ui5_cl_utk_util_context=>conv_encode_x_base64( get_xlsx( val ) ).

    CLEAR temp4.
    temp2 = |data:{ z2ui5_cl_utk_util_xlsx=>mime_type };base64,{ lv_base64 }|.
    INSERT temp2 INTO TABLE temp4.
    temp3 = |{ name }.xlsx|.
    INSERT temp3 INTO TABLE temp4.
    client->follow_up_action(
        val   = z2ui5_if_client=>cs_event-download_b64_file
        t_arg = temp4 ).

  ENDMETHOD.

ENDCLASS.
