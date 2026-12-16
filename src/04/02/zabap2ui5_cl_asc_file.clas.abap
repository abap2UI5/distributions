"! Export and import of table rows as a file - JSON, CSV or XLSX. The table
"! display (z2ui5_cl_asc_app_display) and the maintenance (z2ui5_cl_asc_app_maint)
"! write a file with get_file( ) and hand it to the browser with download( );
"! the maintenance reads one back with get_rows( ).
"!
"! A file written here reads back into the same table: JSON and CSV name
"! every column after its component, XLSX writes the medium text of the data
"! element as the header and get_rows( ) maps that text back to the
"! component.
CLASS zabap2ui5_cl_asc_file DEFINITION
  PUBLIC FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    CONSTANTS:
      BEGIN OF cs_format,
        json TYPE string VALUE `JSON`,
        csv  TYPE string VALUE `CSV`,
        xlsx TYPE string VALUE `XLSX`,
      END OF cs_format.

    TYPES:
      BEGIN OF ty_s_file,
        name     TYPE string,
        mimetype TYPE string,
        content  TYPE xstring,
      END OF ty_s_file.

    "! The rows of val as a file.
    "! @parameter val    | the rows
    "! @parameter format | one of cs_format
    "! @parameter name   | the file name without its extension
    "! @parameter fields | the columns in their order - empty: every
    "!                     elementary component
    CLASS-METHODS get_file
      IMPORTING
        val           TYPE STANDARD TABLE
        format        TYPE clike
        name          TYPE clike
        fields        TYPE string_table OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_s_file.

    "! The columns a layout shows: the visible ones, in the order of their
    "! sequence.
    CLASS-METHODS get_fields_by_layout
      IMPORTING
        layout        TYPE REF TO zabap2ui5_cl_utk_layo_manager
      RETURNING
        VALUE(result) TYPE string_table.

    "! One of cs_format by the extension of a file name - empty for any other.
    CLASS-METHODS get_format_by_name
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! The rows of a file into result. A column goes to the component of its
    "! name (XLSX: or of its header text), every value converted to the type
    "! of the component; a value that does not fit raises z2ui5_cx_utk_util_error
    "! with its row and column.
    "! @parameter content | the bytes of the file
    "! @parameter format  | one of cs_format
    "! @parameter result  | a standard table of the row type to fill - its
    "!                      rows are replaced
    CLASS-METHODS get_rows
      IMPORTING
        content TYPE xstring
        format  TYPE clike
      CHANGING
        result  TYPE STANDARD TABLE.

    "! The browser saves the file - in the same roundtrip, without a popup.
    CLASS-METHODS download
      IMPORTING
        client TYPE REF TO zabap2ui5_if_client
        file   TYPE ty_s_file.

  PROTECTED SECTION.

  PRIVATE SECTION.

    "! val with the columns of fields only, in that order
    CLASS-METHODS get_projection
      IMPORTING
        val           TYPE STANDARD TABLE
        fields        TYPE string_table
      RETURNING
        VALUE(result) TYPE REF TO data.

    "! the text of a CSV cell into a typed component: a date as YYYYMMDD,
    "! YYYY-MM-DD or DD.MM.YYYY, a time as HHMMSS or HH:MM:SS
    CLASS-METHODS set_value
      IMPORTING
        val    TYPE string
        row    TYPE i
        column TYPE string
      CHANGING
        !field TYPE any.

    CLASS-METHODS get_rows_by_csv
      IMPORTING
        val    TYPE string
      CHANGING
        result TYPE STANDARD TABLE.

ENDCLASS.


CLASS zabap2ui5_cl_asc_file IMPLEMENTATION.

  METHOD get_file.

    FIELD-SYMBOLS <rows> TYPE STANDARD TABLE.

    DATA lv_format TYPE string.
        DATA lt_catalog TYPE zabap2ui5_cl_asc_file_xlsx=>ty_t_xlsx.
          DATA temp17 LIKE LINE OF lt_catalog.
          DATA lr_column LIKE REF TO temp17.
            DATA temp18 LIKE sy-subrc.
            DATA temp1 TYPE xsdboolean.
        DATA lr_rows TYPE REF TO data.
    lv_format = to_upper( format ).
    result-name = |{ name }.{ to_lower( lv_format ) }|.

    CASE lv_format.

      WHEN cs_format-xlsx.

        lt_catalog = zabap2ui5_cl_asc_file_xlsx=>get_fieldcatalog( val ).
        IF fields IS NOT INITIAL.


          LOOP AT lt_catalog REFERENCE INTO lr_column.

            " sy-tabix is not defined when the field is not found - 0 then
            READ TABLE fields WITH KEY table_line = lr_column->name TRANSPORTING NO FIELDS.
            IF sy-subrc = 0.
              temp18 = sy-tabix.
            ELSE.
              temp18 = 0.
            ENDIF.
            lr_column->position = temp18.

            temp1 = boolc( lr_column->position > 0 ).
            lr_column->visible = temp1.
          ENDLOOP.
        ENDIF.
        result-content = zabap2ui5_cl_asc_file_xlsx=>get_xlsx_by_table( val          = val
                                                                  title        = name
                                                                  fieldcatalog = lt_catalog ).
        result-mimetype = `application/vnd.openxmlformats-officedocument.spreadsheetml.sheet`.

      WHEN cs_format-csv OR cs_format-json.

        lr_rows = get_projection( val    = val
                                        fields = fields ).
        ASSIGN lr_rows->* TO <rows>.
        IF lv_format = cs_format-csv.
          result-content = zabap2ui5_cl_utk_util_context=>conv_get_xstring_by_string(
                               zabap2ui5_cl_utk_util_context=>itab_get_csv_by_itab( <rows> ) ).
          result-mimetype = `text/csv`.
        ELSE.
          result-content = zabap2ui5_cl_utk_util_context=>conv_get_xstring_by_string(
                               zabap2ui5_cl_utk_util_context=>json_stringify( <rows> ) ).
          result-mimetype = `application/json`.
        ENDIF.

      WHEN OTHERS.
        RAISE EXCEPTION TYPE zabap2ui5_cx_utk_util_error
          EXPORTING
            val = |No file format { format } - JSON, CSV or XLSX|.

    ENDCASE.

  ENDMETHOD.

  METHOD get_fields_by_layout.
    DATA lt_layout LIKE layout->ms_layout-t_layout.
    DATA temp19 LIKE LINE OF lt_layout.
    DATA lr_layout LIKE REF TO temp19.
      DATA temp20 LIKE LINE OF result.

    IF layout IS NOT BOUND.
      RETURN.
    ENDIF.


    lt_layout = layout->ms_layout-t_layout.
    " STABLE: a layout without sequences keeps the order of its rows
    SORT lt_layout STABLE BY sequence.


    LOOP AT lt_layout REFERENCE INTO lr_layout WHERE visible = abap_true.

      temp20 = lr_layout->fname.
      INSERT temp20 INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD get_format_by_name.

    DATA lv_name TYPE string.
    lv_name = to_upper( val ).
    IF lv_name CP `*.JSON`.
      result = cs_format-json.
    ELSEIF lv_name CP `*.CSV`.
      result = cs_format-csv.
    ELSEIF lv_name CP `*.XLSX`.
      result = cs_format-xlsx.
    ENDIF.

  ENDMETHOD.

  METHOD get_rows.
    DATA lv_format TYPE string.
        DATA lt_column TYPE zabap2ui5_cl_utk_util_xlsx=>ty_t_column.
        DATA temp21 TYPE zabap2ui5_cl_asc_file_xlsx=>ty_t_xlsx.
        DATA temp1 LIKE LINE OF temp21.
        DATA lr_field LIKE REF TO temp1.
          DATA temp22 TYPE zabap2ui5_cl_utk_util_xlsx=>ty_s_column.
        DATA temp2 TYPE REF TO zabap2ui5_cl_utk_util_xlsx.

    CLEAR result.

    " a variable, not to_upper( ) itself: 7.02 takes no built-in function
    " as the operand of CASE

    lv_format = to_upper( format ).
    CASE lv_format.

      WHEN cs_format-json.
        zabap2ui5_cl_utk_util_context=>json_parse( EXPORTING val  = zabap2ui5_cl_utk_util_context=>conv_get_string_by_xstring( content )
                                         CHANGING  data = result ).

      WHEN cs_format-csv.
        get_rows_by_csv( EXPORTING val    = zabap2ui5_cl_utk_util_context=>conv_get_string_by_xstring( content )
                         CHANGING  result = result ).

      WHEN cs_format-xlsx.
        " the header texts get_file( ) writes, mapped back to the components


        temp21 = zabap2ui5_cl_asc_file_xlsx=>get_fieldcatalog( result ).


        LOOP AT temp21 REFERENCE INTO lr_field.

          CLEAR temp22.
          temp22-name = lr_field->name.
          temp22-header = lr_field->header.
          INSERT temp22 INTO TABLE lt_column.
        ENDLOOP.

        temp2 = zabap2ui5_cl_utk_util_xlsx=>factory_by_xlsx( content ).
        temp2->get_table( EXPORTING t_column = lt_column
                                                                 IMPORTING result   = result ).

      WHEN OTHERS.
        RAISE EXCEPTION TYPE zabap2ui5_cx_utk_util_error
          EXPORTING
            val = |No file format { format } - JSON, CSV or XLSX|.

    ENDCASE.

  ENDMETHOD.

  METHOD get_rows_by_csv.

    FIELD-SYMBOLS <csv>    TYPE STANDARD TABLE.
    FIELD-SYMBOLS <target> TYPE any.

    DATA lr_csv TYPE REF TO data.
    DATA lt_comp TYPE abap_component_tab.
    FIELD-SYMBOLS <csv_row> TYPE ANY.
      DATA lv_row LIKE sy-tabix.
      FIELD-SYMBOLS <row> TYPE any.
      DATA temp23 LIKE LINE OF lt_comp.
      DATA lr_comp LIKE REF TO temp23.
        FIELD-SYMBOLS <cell> TYPE any.
    lr_csv = zabap2ui5_cl_utk_util_context=>itab_get_itab_by_csv( val ).
    IF lr_csv IS NOT BOUND.
      RETURN.
    ENDIF.
    ASSIGN lr_csv->* TO <csv>.


    lt_comp = zabap2ui5_cl_utk_util_context=>rtti_get_t_attri_by_any( result ).


    LOOP AT <csv> ASSIGNING <csv_row>.

      lv_row = sy-tabix.

      INSERT INITIAL LINE INTO TABLE result ASSIGNING <row>.


      LOOP AT lt_comp REFERENCE INTO lr_comp.

        ASSIGN COMPONENT lr_comp->name OF STRUCTURE <csv_row> TO <cell>.
        IF sy-subrc <> 0.
          CONTINUE.
        ENDIF.
        UNASSIGN <target>.
        ASSIGN COMPONENT lr_comp->name OF STRUCTURE <row> TO <target>.
        IF <target> IS NOT ASSIGNED.
          CONTINUE.
        ENDIF.
        set_value( EXPORTING val    = <cell>
                             row    = lv_row
                             column = lr_comp->name
                   CHANGING  field  = <target> ).
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD set_value.

    DATA lv_value LIKE val.
    DATA lv_kind TYPE abap_typekind.
        DATA lx_conversion TYPE REF TO cx_sy_conversion_error.
    lv_value = val.

    lv_kind = zabap2ui5_cl_utk_util_context=>rtti_get_type_kind( field ).

    IF lv_kind = zabap2ui5_cl_utk_util_context=>cv_typedescr_typekind_date AND strlen( lv_value ) = 10.
      IF lv_value+4(1) = `-`.
        lv_value = |{ lv_value(4) }{ lv_value+5(2) }{ lv_value+8(2) }|.
      ELSEIF lv_value+2(1) = `.`.
        lv_value = |{ lv_value+6(4) }{ lv_value+3(2) }{ lv_value(2) }|.
      ENDIF.
    ELSEIF lv_kind = zabap2ui5_cl_utk_util_context=>cv_typedescr_typekind_time AND strlen( lv_value ) = 8 AND lv_value+2(1) = `:`.
      lv_value = |{ lv_value(2) }{ lv_value+3(2) }{ lv_value+6(2) }|.
    ENDIF.

    TRY.
        field = lv_value.

      CATCH cx_sy_conversion_error INTO lx_conversion.
        RAISE EXCEPTION TYPE zabap2ui5_cx_utk_util_error
          EXPORTING
            val      = |Row { row }, column { column }: "{ val }" does not fit the column|
            previous = lx_conversion.
    ENDTRY.

  ENDMETHOD.

  METHOD get_projection.

    FIELD-SYMBOLS <result> TYPE STANDARD TABLE.

    DATA lt_all TYPE abap_component_tab.
    DATA lt_comp TYPE abap_component_tab.
      DATA temp24 LIKE LINE OF lt_all.
      DATA lr_all LIKE REF TO temp24.
      DATA lv_field LIKE LINE OF fields.
        DATA lv_name TYPE string.
        DATA temp25 LIKE sy-subrc.
          FIELD-SYMBOLS <temp26> LIKE LINE OF lt_all.
          DATA temp27 LIKE sy-tabix.
    FIELD-SYMBOLS <line> TYPE ANY.
      FIELD-SYMBOLS <target> TYPE any.
    lt_all = zabap2ui5_cl_utk_util_context=>rtti_get_t_attri_by_any( val ).


    IF fields IS INITIAL.
      " every elementary component - no table or reference in a cell


      LOOP AT lt_all REFERENCE INTO lr_all.
        IF lr_all->type->kind = zabap2ui5_cl_utk_util_context=>cv_typedescr_kind_elem.
          INSERT lr_all->* INTO TABLE lt_comp.
        ENDIF.
      ENDLOOP.
    ELSE.

      LOOP AT fields INTO lv_field.

        lv_name = to_upper( lv_field ).

        READ TABLE lt_all WITH KEY name = lv_name TRANSPORTING NO FIELDS.
        temp25 = sy-subrc.
        IF temp25 = 0.


          temp27 = sy-tabix.
          READ TABLE lt_all WITH KEY name = lv_name ASSIGNING <temp26>.
          sy-tabix = temp27.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          INSERT <temp26> INTO TABLE lt_comp.
        ENDIF.
      ENDLOOP.
    ENDIF.

    IF lt_comp IS INITIAL.
      RAISE EXCEPTION TYPE zabap2ui5_cx_utk_util_error
        EXPORTING
          val = `The file would have no column`.
    ENDIF.


    result = zabap2ui5_cl_utk_util_context=>rtti_create_tab_by_comps( lt_comp ).
    ASSIGN result->* TO <result>.


    LOOP AT val ASSIGNING <line>.

      INSERT INITIAL LINE INTO TABLE <result> ASSIGNING <target>.
      MOVE-CORRESPONDING <line> TO <target>.
    ENDLOOP.

  ENDMETHOD.

  METHOD download.

    DATA temp28 TYPE string_table.
    DATA temp2 LIKE LINE OF temp28.
    CLEAR temp28.

    temp2 = |data:{ file-mimetype };base64,{ zabap2ui5_cl_utk_util_context=>conv_encode_x_base64( file-content ) }|.
    INSERT temp2 INTO TABLE temp28.
    INSERT file-name INTO TABLE temp28.
    client->follow_up_action(
        val   = zabap2ui5_if_client=>cs_event-download_b64_file
        t_arg = temp28 ).

  ENDMETHOD.

ENDCLASS.
