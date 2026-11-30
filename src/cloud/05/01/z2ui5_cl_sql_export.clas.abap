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
    DATA(ls_layout) = VALUE z2ui5_cl_utk_util_xlsx=>ty_s_layout(
                          freeze_header = abap_true
                          auto_filter   = abap_true
                          table_style   = COND #( WHEN lines( val ) > 0 THEN `TableStyleMedium2` ) ).

    result = z2ui5_cl_utk_util_xlsx=>xlsx_by_itab( val    = val
                                              layout = ls_layout ).

  ENDMETHOD.


  METHOD download_xlsx.

    DATA(lv_base64) = z2ui5_cl_utk_util_context=>conv_encode_x_base64( get_xlsx( val ) ).

    client->follow_up_action(
        val   = z2ui5_if_client=>cs_event-download_b64_file
        t_arg = VALUE #( ( |data:{ z2ui5_cl_utk_util_xlsx=>mime_type };base64,{ lv_base64 }| )
                         ( |{ name }.xlsx| ) ) ).

  ENDMETHOD.

ENDCLASS.
