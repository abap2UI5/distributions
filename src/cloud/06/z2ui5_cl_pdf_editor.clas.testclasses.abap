CLASS ltcl_editor DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    " the editor driven through the real framework, one roundtrip per call
    DATA mo_test TYPE REF TO z2ui5_cl_ui5_test.

    METHODS setup RAISING cx_static_check.

    METHODS starts_with_the_sample    FOR TESTING RAISING cx_static_check.
    METHODS preview_is_a_pdf          FOR TESTING RAISING cx_static_check.
    METHODS select_shows_properties   FOR TESTING RAISING cx_static_check.
    METHODS edit_changes_the_element  FOR TESTING RAISING cx_static_check.
    METHODS edit_survives_a_selection FOR TESTING RAISING cx_static_check.
    METHODS add_behind_the_selection  FOR TESTING RAISING cx_static_check.
    METHODS add_every_type            FOR TESTING RAISING cx_static_check.
    METHODS delete_selected           FOR TESTING RAISING cx_static_check.
    METHODS move_up_and_down          FOR TESTING RAISING cx_static_check.
    METHODS columns_of_a_table        FOR TESTING RAISING cx_static_check.
    METHODS form_properties           FOR TESTING RAISING cx_static_check.
    METHODS new_form_is_empty         FOR TESTING RAISING cx_static_check.
    METHODS wrong_colour_keeps_pdf    FOR TESTING RAISING cx_static_check.
    METHODS download_hands_over_pdf   FOR TESTING RAISING cx_static_check.
    METHODS code_is_the_method_get    FOR TESTING RAISING cx_static_check.
    METHODS code_reads_as_the_form    FOR TESTING RAISING cx_static_check.
    METHODS code_in_statements        FOR TESTING RAISING cx_static_check.
    METHODS code_is_copied            FOR TESTING RAISING cx_static_check.
    METHODS class_in_class_out        FOR TESTING RAISING cx_static_check.
    METHODS class_without_a_form      FOR TESTING RAISING cx_static_check.
    METHODS class_for_a_form_alone    FOR TESTING RAISING cx_static_check.
    METHODS every_sample_opens        FOR TESTING RAISING cx_static_check.
    METHODS export_warns_of_interface FOR TESTING RAISING cx_static_check.
    METHODS import_keeps_other_methods FOR TESTING RAISING cx_static_check.

    "! The source of a class the system does not have
    METHODS a_class
      RETURNING
        VALUE(result) TYPE string.
    METHODS paste_opens_a_form        FOR TESTING RAISING cx_static_check.
    METHODS paste_that_is_no_form     FOR TESTING RAISING cx_static_check.
    METHODS data_class_offers_fields  FOR TESTING RAISING cx_static_check.
    METHODS data_class_fills_preview  FOR TESTING RAISING cx_static_check.
    METHODS data_class_that_is_none   FOR TESTING RAISING cx_static_check.
    METHODS field_into_a_text         FOR TESTING RAISING cx_static_check.
    METHODS field_table_and_column    FOR TESTING RAISING cx_static_check.
    METHODS absolute_shows_the_canvas FOR TESTING RAISING cx_static_check.
    METHODS canvas_rows_of_the_form   FOR TESTING RAISING cx_static_check.
    METHODS canvas_moves_an_element   FOR TESTING RAISING cx_static_check.
    METHODS canvas_removes_and_adds   FOR TESTING RAISING cx_static_check.
    METHODS canvas_columns            FOR TESTING RAISING cx_static_check.
    METHODS canvas_and_properties     FOR TESTING RAISING cx_static_check.
    METHODS canvas_before_any_event   FOR TESTING RAISING cx_static_check.
    METHODS printout_instead_of_canvas FOR TESTING RAISING cx_static_check.
    METHODS view_stays_with_the_sample FOR TESTING RAISING cx_static_check.
    METHODS layout_is_a_form_property FOR TESTING RAISING cx_static_check.
    METHODS add_on_the_canvas         FOR TESTING RAISING cx_static_check.
    METHODS barcode_and_image         FOR TESTING RAISING cx_static_check.
    METHODS image_upload              FOR TESTING RAISING cx_static_check.
    METHODS image_upload_refused      FOR TESTING RAISING cx_static_check.
    METHODS unknown_placeholder       FOR TESTING RAISING cx_static_check.
    METHODS flow_to_canvas_places     FOR TESTING RAISING cx_static_check.
    METHODS definition_is_checked     FOR TESTING RAISING cx_static_check.
    METHODS export_for_702            FOR TESTING RAISING cx_static_check.
    METHODS draft_is_stored           FOR TESTING RAISING cx_static_check.
    METHODS draft_comes_back          FOR TESTING RAISING cx_static_check.
    METHODS text_conditions_and_more  FOR TESTING RAISING cx_static_check.
    METHODS barcode_symbology         FOR TESTING RAISING cx_static_check.
    METHODS table_sums_and_lines      FOR TESTING RAISING cx_static_check.
    METHODS block_per_row             FOR TESTING RAISING cx_static_check.
    METHODS header_footer_areas       FOR TESTING RAISING cx_static_check.
    METHODS field_with_a_format       FOR TESTING RAISING cx_static_check.
    METHODS background_and_font       FOR TESTING RAISING cx_static_check.
    METHODS archive_and_e_invoice     FOR TESTING RAISING cx_static_check.
    METHODS canvas_symbology_and_block FOR TESTING RAISING cx_static_check.
    METHODS column_barcode            FOR TESTING RAISING cx_static_check.

    "! The position of a field in the list of the data fields, 0 for none
    METHODS field_index
      IMPORTING
        path          TYPE string
        kind          TYPE string
      RETURNING
        VALUE(result) TYPE i.

    "! The form the editor holds after the last roundtrip
    METHODS form
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.

    "! The position of the first element of a type, 0 for none
    METHODS first_of
      IMPORTING
        type          TYPE string
      RETURNING
        VALUE(result) TYPE i.

ENDCLASS.

CLASS ltcl_editor IMPLEMENTATION.

  METHOD setup.
    " the editor opens on the class; the tests work on the elements of the
    " form, so that is the tab they start on
    DATA temp1 TYPE REF TO z2ui5_cl_pdf_editor.
    CREATE OBJECT temp1 TYPE z2ui5_cl_pdf_editor.
    mo_test = z2ui5_cl_ui5_test=>start( temp1 ).
    mo_test->set_model( path = `/MV_TAB`
                        val  = `ELEMENTS` ).
    mo_test->event( `TAB` ).
  ENDMETHOD.

  METHOD form.
    " the instance of the last roundtrip - an older reference is a dead one
    DATA temp2 TYPE REF TO z2ui5_cl_pdf_editor.
    temp2 ?= mo_test->app( ).
    result = temp2->form( ).
  ENDMETHOD.

  METHOD first_of.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <element> LIKE LINE OF ls_form-t_element.
    ls_form = form( ).
    LOOP AT ls_form-t_element ASSIGNING <element>.
      IF <element>-type = type.
        result = sy-tabix.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD column_barcode.
    DATA lt_arg     TYPE string_table.
    DATA lv_table   TYPE i.
    DATA lv_columns TYPE string.
    DATA ls_form    TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA ls_element TYPE z2ui5_cl_utk_pdf_form=>ty_s_element.
    DATA ls_column  TYPE z2ui5_cl_utk_pdf_form=>ty_s_column.

    INSERT `DELIVERY_CANVAS` INTO TABLE lt_arg.
    mo_test->event( val   = `SAMPLE`
                    t_arg = lt_arg ).
    lv_table = first_of( z2ui5_cl_utk_pdf_form=>cs_type-table ).
    CLEAR lt_arg.
    INSERT |{ lv_table - 1 }| INTO TABLE lt_arg.
    mo_test->event( val   = `SELECT`
                    t_arg = lt_arg ).
    cl_abap_unit_assert=>assert_true( boolc( mo_test->view_xml( ) CS `{SYMBOLOGY}` ) ).

    " the first column becomes a QR code of 12 mm
    mo_test->set_model( path = `/MT_COLUMN/0/SYMBOLOGY`
                        val  = `QR` ).
    mo_test->set_model( path = `/MT_COLUMN/0/HEIGHT`
                        val  = `12` ).
    mo_test->event( `APPLY` ).
    ls_form = form( ).
    READ TABLE ls_form-t_element INDEX lv_table INTO ls_element.
    READ TABLE ls_element-t_column INDEX 1 INTO ls_column.
    cl_abap_unit_assert=>assert_equals( exp = `QR` act = ls_column-symbology ).
    cl_abap_unit_assert=>assert_equals( exp = `12.00` act = |{ ls_column-height }| ).

    " the canvas does not carry it: a row coming back keeps it
    lv_columns = mo_test->model( |/MT_DESIGN/{ lv_table - 1 }/COLUMNS| ).
    cl_abap_unit_assert=>assert_char_cp( exp = `*|*|*|*` act = lv_columns ).
    mo_test->set_model( path = |/MT_DESIGN/{ lv_table - 1 }/COLUMNS|
                        val  = lv_columns ).
    mo_test->event( `DESIGN` ).
    ls_form = form( ).
    READ TABLE ls_form-t_element INDEX lv_table INTO ls_element.
    READ TABLE ls_element-t_column INDEX 1 INTO ls_column.
    cl_abap_unit_assert=>assert_equals( exp = `QR` act = ls_column-symbology ).
    cl_abap_unit_assert=>assert_equals( exp = `12.00` act = |{ ls_column-height }| ).
  ENDMETHOD.

  METHOD starts_with_the_sample.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA temp3 TYPE REF TO z2ui5_cl_pdf_editor.
    DATA lv_definition LIKE temp3->mv_definition.
    DATA lo_fresh TYPE REF TO z2ui5_cl_ui5_test.
    DATA temp1 TYPE REF TO z2ui5_cl_pdf_editor.
    DATA temp2 TYPE xsdboolean.
    DATA temp4 TYPE xsdboolean.
    DATA lv_view TYPE string.
    DATA temp5 TYPE xsdboolean.
    DATA temp6 TYPE xsdboolean.
    DATA temp7 TYPE xsdboolean.
    DATA temp8 TYPE xsdboolean.
    ls_form = form( ).
    cl_abap_unit_assert=>assert_equals( exp = 11 act = lines( ls_form-t_element ) ).
    " the form is the one the demo class returns, and the class is named
    cl_abap_unit_assert=>assert_equals( exp = `ZCL_DELIVERY_NOTE` act = ls_form-data_class ).
    cl_abap_unit_assert=>assert_equals( exp = `PDF Form Editor: zcl_delivery_note` act = mo_test->model( `/MV_TITLE` ) ).
    " the class of the form is on screen as source, in the first tab
    temp3 ?= mo_test->app( ).
    lv_definition = temp3->mv_definition.
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = find( val = lv_definition
                                                    sub = `CLASS zcl_delivery_note DEFINITION` ) ).
    CREATE OBJECT temp1 TYPE z2ui5_cl_pdf_editor.
    lo_fresh = z2ui5_cl_ui5_test=>start( temp1 ).
    cl_abap_unit_assert=>assert_equals( exp = `CLASS` act = lo_fresh->model( `/MV_TAB` ) ).
    temp2 = boolc( lo_fresh->view_xml( ) CS `<code:CodeEditor` ).
    cl_abap_unit_assert=>assert_true( temp2 ).
    temp4 = boolc( lo_fresh->view_xml( ) CS `ADD_TABLE` ).
    cl_abap_unit_assert=>assert_false( temp4 ).

    " three panes: the elements, the properties, the printout
    lv_view = mo_test->view_xml( ).
    temp5 = boolc( lv_view CS `<l:Splitter` ).
    cl_abap_unit_assert=>assert_true( temp5 ).
    temp6 = boolc( lv_view CS `ADD_TABLE` ).
    cl_abap_unit_assert=>assert_true( temp6 ).
    temp7 = boolc( lv_view CS `<SegmentedButton` ).
    cl_abap_unit_assert=>assert_true( temp7 ).
    cl_abap_unit_assert=>assert_equals( exp = 18 act = count( val = lv_view sub = `<MenuItem` ) ).
    temp8 = boolc( lv_view CS `<core:HTML` ).
    cl_abap_unit_assert=>assert_true( temp8 ).


    " the first element is selected and its properties are on screen
    cl_abap_unit_assert=>assert_equals( exp = `Address window` act = mo_test->model( `/MS_EDIT/NAME` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Information` act = mo_test->model( `/MT_LIST/0/HIGHLIGHT` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `None` act = mo_test->model( `/MT_LIST/1/HIGHLIGHT` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Address window` act = mo_test->model( `/MT_LIST/0/TITLE` ) ).
  ENDMETHOD.

  METHOD preview_is_a_pdf.
    " an iframe with the file as a data URI: %PDF-1.4 in base64 starts with
    " JVBERi0x
    DATA lv_preview TYPE string.
    DATA temp9 TYPE xsdboolean.
    DATA temp10 TYPE xsdboolean.
    DATA temp11 TYPE xsdboolean.
    lv_preview = mo_test->model( `/MV_PREVIEW` ).
    temp9 = boolc( lv_preview CS `<iframe ` ).
    cl_abap_unit_assert=>assert_true( temp9 ).
    temp10 = boolc( lv_preview CS `src="data:application/pdf;base64,JVBERi0x` ).
    cl_abap_unit_assert=>assert_true( temp10 ).
    temp11 = boolc( strlen( lv_preview ) > 1000 ).
    cl_abap_unit_assert=>assert_true( temp11 ).
  ENDMETHOD.

  METHOD select_shows_properties.
    " the position in the list counts from 0: the second element is the address
    DATA temp4 TYPE string_table.
    CLEAR temp4.
    INSERT `1` INTO TABLE temp4.
    mo_test->event( val   = `SELECT`
                    t_arg = temp4 ).
    cl_abap_unit_assert=>assert_equals( exp = `Address` act = mo_test->model( `/MS_EDIT/NAME` ) ).
    cl_abap_unit_assert=>assert_equals( exp = |\{NAME\}\n\{ADDRESS-STREET\}\n\{ADDRESS-POSTCODE\} \{ADDRESS-CITY\}|
                                        act = mo_test->model( `/MS_EDIT/TEXT` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Information` act = mo_test->model( `/MT_LIST/1/HIGHLIGHT` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `None` act = mo_test->model( `/MT_LIST/0/HIGHLIGHT` ) ).
    " a fixed text has a font, a position and a width, but no fill colour
    cl_abap_unit_assert=>assert_equals( exp = `true` act = mo_test->model( `/MS_SHOW/FONT` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `true` act = mo_test->model( `/MS_SHOW/POSITION` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `true` act = mo_test->model( `/MS_SHOW/WIDTH` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `false` act = mo_test->model( `/MS_SHOW/FILL` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `false` act = mo_test->model( `/MS_SHOW/TABLE` ) ).
  ENDMETHOD.

  METHOD edit_changes_the_element.
    DATA lv_before TYPE string.
    DATA lv_index TYPE i.
    DATA temp6 TYPE string_table.
    DATA temp2 LIKE LINE OF temp6.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp8> LIKE LINE OF ls_form-t_element.
    DATA temp9 LIKE sy-tabix.
    FIELD-SYMBOLS <temp10> LIKE LINE OF ls_form-t_element.
    DATA temp11 LIKE sy-tabix.
    lv_before = mo_test->model( `/MV_PREVIEW` ).
    lv_index = first_of( z2ui5_cl_utk_pdf_form=>cs_type-text ).
    CLEAR temp6.
    temp2 = |{ lv_index - 1 }|.
    INSERT temp2 INTO TABLE temp6.
    mo_test->event( val   = `SELECT`
                    t_arg = temp6 ).
    mo_test->set_model( path = `/MS_EDIT/TEXT`
                        val  = `Changed text` ).
    mo_test->set_model( path = `/MS_EDIT/SIZE`
                        val  = 14 ).
    mo_test->event( `APPLY` ).

    ls_form = form( ).
    temp9 = sy-tabix.
    READ TABLE ls_form-t_element INDEX lv_index ASSIGNING <temp8>.
    sy-tabix = temp9.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Changed text` act = <temp8>-text ).
    temp11 = sy-tabix.
    READ TABLE ls_form-t_element INDEX lv_index ASSIGNING <temp10>.
    sy-tabix = temp11.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 14 act = <temp10>-size ).
    " the list shows the new text and the printout is another one
    cl_abap_unit_assert=>assert_equals( exp = `Changed text (fixed)`
                                        act = mo_test->model( |/MT_LIST/{ lv_index - 1 }/INFO| ) ).
    cl_abap_unit_assert=>assert_differs( exp = lv_before act = mo_test->model( `/MV_PREVIEW` ) ).
  ENDMETHOD.

  METHOD edit_survives_a_selection.
    DATA temp12 TYPE string_table.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp14> LIKE LINE OF ls_form-t_element.
    DATA temp15 LIKE sy-tabix.
    " no APPLY in between: what was typed goes into the element it was
    " typed for when another one is selected
    mo_test->set_model( path = `/MS_EDIT/NAME`
                        val  = `Renamed` ).
    CLEAR temp12.
    INSERT `3` INTO TABLE temp12.
    mo_test->event( val   = `SELECT`
                    t_arg = temp12 ).
    ls_form = form( ).
    temp15 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp14>.
    sy-tabix = temp15.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Renamed` act = <temp14>-name ).
    cl_abap_unit_assert=>assert_equals( exp = `Below the address` act = mo_test->model( `/MS_EDIT/NAME` ) ).
  ENDMETHOD.

  METHOD add_behind_the_selection.
    DATA temp16 TYPE string_table.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp18> LIKE LINE OF ls_form-t_element.
    DATA temp19 LIKE sy-tabix.
    FIELD-SYMBOLS <temp20> LIKE LINE OF ls_form-t_element.
    DATA temp21 LIKE sy-tabix.
    DATA temp22 TYPE string_table.
    FIELD-SYMBOLS <temp24> LIKE LINE OF ls_form-t_element.
    DATA temp25 LIKE sy-tabix.
    CLEAR temp16.
    INSERT `1` INTO TABLE temp16.
    mo_test->event( val   = `SELECT`
                    t_arg = temp16 ).
    mo_test->event( `ADD_TEXT` ).
    ls_form = form( ).
    cl_abap_unit_assert=>assert_equals( exp = 12 act = lines( ls_form-t_element ) ).
    temp19 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 3 ASSIGNING <temp18>.
    sy-tabix = temp19.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Text` act = <temp18>-text ).
    temp21 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 2 ASSIGNING <temp20>.
    sy-tabix = temp21.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Address` act = <temp20>-name ).
    " and the new element is the selected one
    cl_abap_unit_assert=>assert_equals( exp = `Information` act = mo_test->model( `/MT_LIST/2/HIGHLIGHT` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Text` act = mo_test->model( `/MS_EDIT/TEXT` ) ).

    " with the last element selected it goes to the end
    CLEAR temp22.
    INSERT `11` INTO TABLE temp22.
    mo_test->event( val   = `SELECT`
                    t_arg = temp22 ).
    mo_test->event( `ADD_SPACE` ).
    ls_form = form( ).
    temp25 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 13 ASSIGNING <temp24>.
    sy-tabix = temp25.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = z2ui5_cl_utk_pdf_form=>cs_type-spacer act = <temp24>-type ).
  ENDMETHOD.

  METHOD add_every_type.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp26> LIKE LINE OF ls_form-t_element.
    DATA temp27 LIKE sy-tabix.
    FIELD-SYMBOLS <temp28> LIKE LINE OF ls_form-t_element.
    DATA temp29 LIKE sy-tabix.
    FIELD-SYMBOLS <temp30> LIKE LINE OF ls_form-t_element.
    DATA temp31 LIKE sy-tabix.
    FIELD-SYMBOLS <temp32> LIKE LINE OF ls_form-t_element.
    DATA temp33 LIKE sy-tabix.
    FIELD-SYMBOLS <temp34> LIKE LINE OF ls_form-t_element.
    DATA temp35 LIKE sy-tabix.
    FIELD-SYMBOLS <temp36> LIKE LINE OF ls_form-t_element.
    DATA temp37 LIKE sy-tabix.
    FIELD-SYMBOLS <temp38> LIKE LINE OF ls_form-t_element.
    DATA temp39 LIKE sy-tabix.
    FIELD-SYMBOLS <temp40> LIKE LINE OF ls_form-t_element.
    DATA temp41 LIKE sy-tabix.
    DATA temp12 TYPE xsdboolean.
    mo_test->event( `NEW` ).
    mo_test->event( `ADD_TEXT` ).
    mo_test->event( `ADD_TABLE` ).
    mo_test->event( `ADD_LINE` ).
    mo_test->event( `ADD_RECT` ).
    mo_test->event( `ADD_SPACE` ).
    mo_test->event( `ADD_PAGE_BREAK` ).
    ls_form = form( ).
    cl_abap_unit_assert=>assert_equals( exp = 6 act = lines( ls_form-t_element ) ).
    temp27 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp26>.
    sy-tabix = temp27.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `TEXT` act = <temp26>-type ).
    temp29 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 2 ASSIGNING <temp28>.
    sy-tabix = temp29.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `TABLE` act = <temp28>-type ).
    temp31 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 2 ASSIGNING <temp30>.
    sy-tabix = temp31.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( <temp30>-t_column ) ).
    temp33 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 3 ASSIGNING <temp32>.
    sy-tabix = temp33.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `LINE` act = <temp32>-type ).
    temp35 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 4 ASSIGNING <temp34>.
    sy-tabix = temp35.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `RECT` act = <temp34>-type ).
    temp37 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 4 ASSIGNING <temp36>.
    sy-tabix = temp37.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_true( <temp36>-fixed ).
    temp39 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 5 ASSIGNING <temp38>.
    sy-tabix = temp39.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `SPACE` act = <temp38>-type ).
    temp41 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 6 ASSIGNING <temp40>.
    sy-tabix = temp41.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `PAGE_BREAK` act = <temp40>-type ).
    " a page break has nothing to set but its name
    cl_abap_unit_assert=>assert_equals( exp = `true` act = mo_test->model( `/MS_SHOW/ELEMENT` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `false` act = mo_test->model( `/MS_SHOW/TEXT` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `false` act = mo_test->model( `/MS_SHOW/HEIGHT` ) ).
    " and the form still prints
    temp12 = boolc( mo_test->model( `/MV_PREVIEW` ) CS `data:application/pdf;base64,` ).
    cl_abap_unit_assert=>assert_true( temp12 ).
  ENDMETHOD.

  METHOD delete_selected.
    DATA temp42 TYPE string_table.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    CLEAR temp42.
    INSERT `10` INTO TABLE temp42.
    mo_test->event( val   = `SELECT`
                    t_arg = temp42 ).
    mo_test->event( `DELETE` ).
    ls_form = form( ).
    cl_abap_unit_assert=>assert_equals( exp = 10 act = lines( ls_form-t_element ) ).
    " the last one was deleted: the one before it is selected now
    cl_abap_unit_assert=>assert_equals( exp = `Information` act = mo_test->model( `/MT_LIST/9/HIGHLIGHT` ) ).

    DO 10 TIMES.
      mo_test->event( `DELETE` ).
    ENDDO.
    ls_form = form( ).
    cl_abap_unit_assert=>assert_initial( ls_form-t_element ).
    cl_abap_unit_assert=>assert_equals( exp = `false` act = mo_test->model( `/MS_SHOW/ELEMENT` ) ).
    " nothing left to delete
    mo_test->event( `DELETE` ).
    cl_abap_unit_assert=>assert_initial( form( )-t_element ).
  ENDMETHOD.

  METHOD move_up_and_down.
    DATA temp44 TYPE string_table.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp46> LIKE LINE OF ls_form-t_element.
    DATA temp47 LIKE sy-tabix.
    FIELD-SYMBOLS <temp48> LIKE LINE OF ls_form-t_element.
    DATA temp49 LIKE sy-tabix.
    FIELD-SYMBOLS <temp50> LIKE LINE OF ls_form-t_element.
    DATA temp51 LIKE sy-tabix.
    FIELD-SYMBOLS <temp52> LIKE LINE OF ls_form-t_element.
    DATA temp53 LIKE sy-tabix.
    CLEAR temp44.
    INSERT `1` INTO TABLE temp44.
    mo_test->event( val   = `SELECT`
                    t_arg = temp44 ).
    mo_test->event( `UP` ).
    ls_form = form( ).
    temp47 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp46>.
    sy-tabix = temp47.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Address` act = <temp46>-name ).
    temp49 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 2 ASSIGNING <temp48>.
    sy-tabix = temp49.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Address window` act = <temp48>-name ).
    cl_abap_unit_assert=>assert_equals( exp = `Information` act = mo_test->model( `/MT_LIST/0/HIGHLIGHT` ) ).
    " it is the first one now: up does nothing
    mo_test->event( `UP` ).
    ls_form = form( ).
    temp51 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp50>.
    sy-tabix = temp51.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Address` act = <temp50>-name ).

    mo_test->event( `DOWN` ).
    mo_test->event( `DOWN` ).
    ls_form = form( ).
    temp53 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 3 ASSIGNING <temp52>.
    sy-tabix = temp53.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Address` act = <temp52>-name ).
    cl_abap_unit_assert=>assert_equals( exp = 11 act = lines( ls_form-t_element ) ).
  ENDMETHOD.

  METHOD columns_of_a_table.
    DATA lv_index TYPE i.
    DATA temp54 TYPE string_table.
    DATA temp3 LIKE LINE OF temp54.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp56> LIKE LINE OF ls_form-t_element.
    DATA temp57 LIKE sy-tabix.
    DATA temp58 TYPE string_table.
    FIELD-SYMBOLS <temp60> LIKE LINE OF ls_form-t_element.
    DATA temp61 LIKE sy-tabix.
    FIELD-SYMBOLS <temp62> LIKE LINE OF ls_form-t_element.
    DATA temp63 LIKE sy-tabix.
    FIELD-SYMBOLS <temp4> LIKE LINE OF <temp62>-t_column.
    DATA temp5 LIKE sy-tabix.
    FIELD-SYMBOLS <temp64> LIKE LINE OF ls_form-t_element.
    DATA temp65 LIKE sy-tabix.
    FIELD-SYMBOLS <temp6> LIKE LINE OF <temp64>-t_column.
    DATA temp7 LIKE sy-tabix.
    lv_index = first_of( z2ui5_cl_utk_pdf_form=>cs_type-table ).
    CLEAR temp54.
    temp3 = |{ lv_index - 1 }|.
    INSERT temp3 INTO TABLE temp54.
    mo_test->event( val   = `SELECT`
                    t_arg = temp54 ).
    cl_abap_unit_assert=>assert_equals( exp = `true` act = mo_test->model( `/MS_SHOW/TABLE` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `MATNR` act = mo_test->model( `/MT_COLUMN/1/NAME` ) ).

    mo_test->event( `COLUMN_ADD` ).
    ls_form = form( ).
    temp57 = sy-tabix.
    READ TABLE ls_form-t_element INDEX lv_index ASSIGNING <temp56>.
    sy-tabix = temp57.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 6 act = lines( <temp56>-t_column ) ).

    " the new column gets its component, the first one goes
    mo_test->set_model( path = `/MT_COLUMN/5/NAME`
                        val  = `EXTRA` ).
    CLEAR temp58.
    INSERT `0` INTO TABLE temp58.
    mo_test->event( val   = `COLUMN_DELETE`
                    t_arg = temp58 ).
    ls_form = form( ).
    temp61 = sy-tabix.
    READ TABLE ls_form-t_element INDEX lv_index ASSIGNING <temp60>.
    sy-tabix = temp61.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 5 act = lines( <temp60>-t_column ) ).
    temp63 = sy-tabix.
    READ TABLE ls_form-t_element INDEX lv_index ASSIGNING <temp62>.
    sy-tabix = temp63.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp5 = sy-tabix.
    READ TABLE <temp62>-t_column INDEX 1 ASSIGNING <temp4>.
    sy-tabix = temp5.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `MATNR` act = <temp4>-name ).
    temp65 = sy-tabix.
    READ TABLE ls_form-t_element INDEX lv_index ASSIGNING <temp64>.
    sy-tabix = temp65.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp7 = sy-tabix.
    READ TABLE <temp64>-t_column INDEX 5 ASSIGNING <temp6>.
    sy-tabix = temp7.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `EXTRA` act = <temp6>-name ).
    cl_abap_unit_assert=>assert_equals( exp = `5 columns from T_ITEMS`
                                        act = mo_test->model( |/MT_LIST/{ lv_index - 1 }/INFO| ) ).
  ENDMETHOD.

  METHOD form_properties.
    DATA lv_before TYPE string.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    lv_before = mo_test->model( `/MV_PREVIEW` ).
    mo_test->set_model( path = `/MS_HEAD/ORIENTATION`
                        val  = `L` ).
    mo_test->set_model( path = `/MS_HEAD/MARGIN_LEFT`
                        val  = 30 ).
    mo_test->set_model( path = `/MS_HEAD/FOOTER`
                        val  = `Footer` ).
    mo_test->event( `APPLY` ).
    ls_form = form( ).
    cl_abap_unit_assert=>assert_equals( exp = `L` act = ls_form-orientation ).
    cl_abap_unit_assert=>assert_equals( exp = 30 act = ls_form-margin_left ).
    cl_abap_unit_assert=>assert_equals( exp = `Footer` act = ls_form-footer ).
    cl_abap_unit_assert=>assert_differs( exp = lv_before act = mo_test->model( `/MV_PREVIEW` ) ).
  ENDMETHOD.

  METHOD new_form_is_empty.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA temp13 TYPE xsdboolean.
    mo_test->event( `NEW` ).
    ls_form = form( ).
    cl_abap_unit_assert=>assert_initial( ls_form-name ).
    cl_abap_unit_assert=>assert_initial( ls_form-t_element ).
    cl_abap_unit_assert=>assert_equals( exp = `A4` act = ls_form-format ).
    cl_abap_unit_assert=>assert_equals( exp = 20 act = ls_form-margin_top ).
    cl_abap_unit_assert=>assert_equals( exp = `[]` act = mo_test->model( `/MT_LIST` ) ).
    " an empty form is one empty page
    temp13 = boolc( mo_test->model( `/MV_PREVIEW` ) CS `data:application/pdf;base64,` ).
    cl_abap_unit_assert=>assert_true( temp13 ).

    mo_test->event( `SAMPLE` ).
    cl_abap_unit_assert=>assert_equals( exp = 11 act = lines( form( )-t_element ) ).
  ENDMETHOD.

  METHOD wrong_colour_keeps_pdf.
    " a colour that is none: the form does not print, the user is told and
    " the last printout stays
    DATA lv_before TYPE string.
    DATA lt_message TYPE z2ui5_cl_ui5_test=>ty_t_message.
    FIELD-SYMBOLS <temp66> LIKE LINE OF lt_message.
    DATA temp67 LIKE sy-tabix.
    DATA temp14 TYPE xsdboolean.
    lv_before = mo_test->model( `/MV_PREVIEW` ).
    mo_test->set_model( path = `/MS_EDIT/COLOR`
                        val  = `red` ).
    mo_test->event( `APPLY` ).
    cl_abap_unit_assert=>assert_equals( exp = lv_before act = mo_test->model( `/MV_PREVIEW` ) ).
    lt_message = mo_test->messages( ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( lt_message ) ).
    temp67 = sy-tabix.
    READ TABLE lt_message INDEX 1 ASSIGNING <temp66>.
    sy-tabix = temp67.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp14 = boolc( <temp66>-text CS `red` ).
    cl_abap_unit_assert=>assert_true( temp14 ).

    mo_test->set_model( path = `/MS_EDIT/COLOR`
                        val  = `FF0000` ).
    mo_test->event( `APPLY` ).
    cl_abap_unit_assert=>assert_differs( exp = lv_before act = mo_test->model( `/MV_PREVIEW` ) ).
    cl_abap_unit_assert=>assert_initial( mo_test->messages( ) ).
  ENDMETHOD.

  METHOD download_hands_over_pdf.
    DATA lt_action TYPE z2ui5_cl_ui5_test=>ty_t_action.
    DATA lv_response TYPE string.
    DATA temp15 TYPE xsdboolean.
    DATA temp16 TYPE xsdboolean.
    mo_test->event( `DOWNLOAD` ).
    lt_action = mo_test->actions( ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( lt_action ) ).
    lv_response = mo_test->response( ).
    temp15 = boolc( lv_response CS `DOWNLOAD_B64_FILE` ).
    cl_abap_unit_assert=>assert_true( temp15 ).
    temp16 = boolc( lv_response CS `zcl_delivery_note.pdf` ).
    cl_abap_unit_assert=>assert_true( temp16 ).
  ENDMETHOD.

  METHOD field_index.
    DATA temp68 TYPE REF TO z2ui5_cl_pdf_editor.
    DATA lo_app LIKE temp68.
    FIELD-SYMBOLS <field> LIKE LINE OF lo_app->mt_field.
    temp68 ?= mo_test->app( ).
    lo_app = temp68.
    LOOP AT lo_app->mt_field ASSIGNING <field>.
      IF <field>-path = path AND <field>-kind = kind.
        result = sy-tabix.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD data_class_offers_fields.
    " the fields are what the definition declares: its public attributes,
    " a structure as a level of the path, a table with its columns
    DATA temp17 TYPE xsdboolean.
    DATA temp18 TYPE xsdboolean.
    DATA temp19 TYPE xsdboolean.
    DATA temp20 TYPE xsdboolean.
    DATA lv_view TYPE string.
    DATA temp21 TYPE xsdboolean.
    DATA temp22 TYPE xsdboolean.
    DATA temp23 TYPE xsdboolean.
    DATA temp24 TYPE xsdboolean.
    temp17 = boolc( field_index( path = `VBELN` kind = `VALUE` ) > 0 ).
    cl_abap_unit_assert=>assert_true( temp17 ).
    temp18 = boolc( field_index( path = `ADDRESS-CITY` kind = `VALUE` ) > 0 ).
    cl_abap_unit_assert=>assert_true( temp18 ).
    temp19 = boolc( field_index( path = `T_ITEMS` kind = `TABLE` ) > 0 ).
    cl_abap_unit_assert=>assert_true( temp19 ).
    temp20 = boolc( field_index( path = `MATNR` kind = `COLUMN` ) > 0 ).
    cl_abap_unit_assert=>assert_true( temp20 ).
    " in the order they are declared; a value shows how a text names it
    " the left pane shows one of three: the class, the elements, the fields
    mo_test->set_model( path = `/MV_TAB`
                        val  = `FIELDS` ).
    mo_test->event( `TAB` ).
    lv_view = mo_test->view_xml( ).
    temp21 = boolc( lv_view CS `{PATH}` ).
    cl_abap_unit_assert=>assert_true( temp21 ).
    temp22 = boolc( lv_view CS `ADD_TABLE` ).
    cl_abap_unit_assert=>assert_false( temp22 ).
    temp23 = boolc( lv_view CS `<code:CodeEditor` ).
    cl_abap_unit_assert=>assert_false( temp23 ).
    cl_abap_unit_assert=>assert_equals( exp = `VBELN` act = mo_test->model( `/MT_FIELD/0/PATH` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `{VBELN}` act = mo_test->model( `/MT_FIELD/0/INFO` ) ).
    mo_test->set_model( path = `/MV_TAB`
                        val  = `CLASS` ).
    mo_test->event( `TAB` ).
    temp24 = boolc( mo_test->view_xml( ) CS `<code:CodeEditor` ).
    cl_abap_unit_assert=>assert_true( temp24 ).
  ENDMETHOD.

  METHOD data_class_fills_preview.
    " the definition is the model: an attribute typed into it is a field
    " of the form at once, and the printout has a value for it
    DATA temp69 TYPE REF TO z2ui5_cl_pdf_editor.
    DATA lo_app LIKE temp69.
    DATA lv_before LIKE lo_app->mv_preview.
    DATA lv_definition TYPE string.
    DATA temp25 TYPE xsdboolean.
    DATA lv_text TYPE i.
    DATA temp70 TYPE string_table.
    DATA temp8 LIKE LINE OF temp70.
    DATA temp72 TYPE string_table.
    DATA temp9 LIKE LINE OF temp72.
    DATA temp74 TYPE REF TO z2ui5_cl_pdf_editor.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp75> LIKE LINE OF ls_form-t_element.
    DATA temp76 LIKE sy-tabix.
    DATA temp26 TYPE xsdboolean.
    temp69 ?= mo_test->app( ).
    lo_app = temp69.
    lv_before = lo_app->mv_preview.
    lv_definition = replace( val  = lo_app->mv_definition
                                   sub  = |    DATA vbeln   TYPE string.\n|
                                   with = |    DATA vbeln   TYPE string.\n    DATA route   TYPE string.\n| ).
    cl_abap_unit_assert=>assert_differs( exp = lo_app->mv_definition act = lv_definition ).
    mo_test->set_model( path = `/MV_DEFINITION`
                        val  = lv_definition ).
    mo_test->event( `MODEL` ).
    temp25 = boolc( field_index( path = `ROUTE` kind = `VALUE` ) > 0 ).
    cl_abap_unit_assert=>assert_true( temp25 ).
    cl_abap_unit_assert=>assert_initial( mo_test->messages( ) ).

    " used in a text, it prints with its sample value: another file
    lv_text = first_of( z2ui5_cl_utk_pdf_form=>cs_type-text ).
    CLEAR temp70.
    temp8 = |{ lv_text - 1 }|.
    INSERT temp8 INTO TABLE temp70.
    mo_test->event( val   = `SELECT`
                    t_arg = temp70 ).
    CLEAR temp72.
    temp9 = |{ field_index( path = `ROUTE`
kind = `VALUE` ) - 1 }|.
    INSERT temp9 INTO TABLE temp72.
    mo_test->event( val   = `FIELD`
                    t_arg = temp72 ).
    temp74 ?= mo_test->app( ).
    lo_app = temp74.
    cl_abap_unit_assert=>assert_differs( exp = lv_before act = lo_app->mv_preview ).
    ls_form = lo_app->form( ).
    temp76 = sy-tabix.
    READ TABLE ls_form-t_element INDEX lv_text ASSIGNING <temp75>.
    sy-tabix = temp76.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp26 = boolc( <temp75>-text CS `{ROUTE}` ).
    cl_abap_unit_assert=>assert_true( temp26 ).

    " renamed in the source, the class has another name everywhere
    lv_definition = replace( val  = lv_definition
                             sub  = `zcl_delivery_note`
                             with = `zcl_renamed` ).
    mo_test->set_model( path = `/MV_DEFINITION`
                        val  = lv_definition ).
    mo_test->event( `MODEL` ).
    cl_abap_unit_assert=>assert_equals( exp = `PDF Form Editor: zcl_renamed` act = mo_test->model( `/MV_TITLE` ) ).
    ls_form = form( ).
    cl_abap_unit_assert=>assert_equals( exp = `ZCL_RENAMED` act = ls_form-data_class ).
  ENDMETHOD.

  METHOD data_class_that_is_none.
    " a source somebody is in the middle of, and no source at all: no
    " complaint, the fields that can be read, and the form still prints -
    " with its placeholders where there is no class
    DATA lt_source TYPE string_table.
    DATA temp77 TYPE string_table.
    DATA temp10 LIKE LINE OF temp77.
    DATA lv_source LIKE LINE OF lt_source.
      DATA temp79 TYPE REF TO z2ui5_cl_pdf_editor.
      DATA temp27 TYPE xsdboolean.
    DATA temp80 TYPE REF TO z2ui5_cl_pdf_editor.
    CLEAR temp77.
    temp10 = |CLASS zcl_half DEFINITION.\n  PUBLIC SECTION.\n    DATA ok TYPE string.\n    DATA half TYPE |.
    INSERT temp10 INTO TABLE temp77.
    INSERT `this is no class` INTO TABLE temp77.
    INSERT `` INTO TABLE temp77.
    lt_source = temp77.
    LOOP AT lt_source INTO lv_source.
      mo_test->set_model( path = `/MV_DEFINITION`
                          val  = lv_source ).
      mo_test->event( `MODEL` ).
      cl_abap_unit_assert=>assert_initial( mo_test->messages( ) ).
      temp79 ?= mo_test->app( ).
      temp27 = boolc( temp79->mv_preview CS `data:application/pdf;base64,` ).
      cl_abap_unit_assert=>assert_true(
          temp27 ).
    ENDLOOP.
    temp80 ?= mo_test->app( ).
    cl_abap_unit_assert=>assert_initial( temp80->mt_field ).
    cl_abap_unit_assert=>assert_equals( exp = `PDF Form Editor` act = mo_test->model( `/MV_TITLE` ) ).
  ENDMETHOD.

  METHOD field_into_a_text.
    DATA lv_text TYPE i.
    DATA temp81 TYPE string_table.
    DATA temp11 LIKE LINE OF temp81.
    DATA lv_field TYPE i.
    DATA temp83 TYPE string_table.
    DATA temp12 LIKE LINE OF temp83.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp85> LIKE LINE OF ls_form-t_element.
    DATA temp86 LIKE sy-tabix.
    DATA temp87 TYPE string_table.
    DATA ls_before TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA temp89 TYPE string_table.
    DATA temp13 LIKE LINE OF temp89.
    lv_text = first_of( z2ui5_cl_utk_pdf_form=>cs_type-text ).
    CLEAR temp81.
    temp11 = |{ lv_text - 1 }|.
    INSERT temp11 INTO TABLE temp81.
    mo_test->event( val   = `SELECT`
                    t_arg = temp81 ).
    mo_test->set_model( path = `/MS_EDIT/TEXT`
                        val  = `To: ` ).
    lv_field = field_index( path = `ADDRESS-CITY`
                                  kind = `VALUE` ).
    CLEAR temp83.
    temp12 = |{ lv_field - 1 }|.
    INSERT temp12 INTO TABLE temp83.
    mo_test->event( val   = `FIELD`
                    t_arg = temp83 ).
    " behind what was typed in the same roundtrip
    ls_form = form( ).
    temp86 = sy-tabix.
    READ TABLE ls_form-t_element INDEX lv_text ASSIGNING <temp85>.
    sy-tabix = temp86.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `To: {ADDRESS-CITY}` act = <temp85>-text ).
    cl_abap_unit_assert=>assert_equals( exp = `To: {ADDRESS-CITY}` act = mo_test->model( `/MS_EDIT/TEXT` ) ).

    " a value is no property of a box: a hint, nothing changes
    CLEAR temp87.
    INSERT `0` INTO TABLE temp87.
    mo_test->event( val   = `SELECT`
                    t_arg = temp87 ).
    ls_before = form( ).
    CLEAR temp89.
    temp13 = |{ lv_field - 1 }|.
    INSERT temp13 INTO TABLE temp89.
    mo_test->event( val   = `FIELD`
                    t_arg = temp89 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( mo_test->messages( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = ls_before act = form( ) ).
  ENDMETHOD.

  METHOD field_table_and_column.
    DATA lv_table TYPE i.
    DATA temp91 TYPE string_table.
    DATA temp14 LIKE LINE OF temp91.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp93> LIKE LINE OF ls_form-t_element.
    DATA temp94 LIKE sy-tabix.
    FIELD-SYMBOLS <temp95> LIKE LINE OF ls_form-t_element.
    DATA temp96 LIKE sy-tabix.
    FIELD-SYMBOLS <temp97> LIKE LINE OF ls_form-t_element.
    DATA temp98 LIKE sy-tabix.
    FIELD-SYMBOLS <temp99> LIKE LINE OF ls_form-t_element.
    DATA temp100 LIKE sy-tabix.
    FIELD-SYMBOLS <temp15> LIKE LINE OF <temp99>-t_column.
    DATA temp16 LIKE sy-tabix.
    DATA lv_column TYPE i.
    DATA temp101 TYPE string_table.
    DATA temp17 LIKE LINE OF temp101.
    FIELD-SYMBOLS <temp103> LIKE LINE OF ls_form-t_element.
    DATA temp104 LIKE sy-tabix.
    FIELD-SYMBOLS <temp105> LIKE LINE OF ls_form-t_element.
    DATA temp106 LIKE sy-tabix.
    FIELD-SYMBOLS <temp18> LIKE LINE OF <temp105>-t_column.
    DATA temp19 LIKE sy-tabix.
    DATA temp107 TYPE string_table.
    " with no table selected a click on a table adds one, with its columns
    mo_test->event( `NEW` ).
    mo_test->set_model( path = `/MS_HEAD/DATA_CLASS`
                        val  = `Z2UI5_CL_UTK_PDF_DEMO` ).
    mo_test->event( `APPLY` ).
    lv_table = field_index( path = `T_ITEMS`
                                  kind = `TABLE` ).
    CLEAR temp91.
    temp14 = |{ lv_table - 1 }|.
    INSERT temp14 INTO TABLE temp91.
    mo_test->event( val   = `FIELD`
                    t_arg = temp91 ).
    ls_form = form( ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( ls_form-t_element ) ).
    temp94 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp93>.
    sy-tabix = temp94.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `TABLE` act = <temp93>-type ).
    temp96 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp95>.
    sy-tabix = temp96.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `T_ITEMS` act = <temp95>-source ).
    temp98 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp97>.
    sy-tabix = temp98.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 5 act = lines( <temp97>-t_column ) ).
    temp100 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp99>.
    sy-tabix = temp100.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp16 = sy-tabix.
    READ TABLE <temp99>-t_column INDEX 1 ASSIGNING <temp15>.
    sy-tabix = temp16.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `POSNR` act = <temp15>-name ).
    cl_abap_unit_assert=>assert_equals( exp = `true` act = mo_test->model( `/MS_SHOW/TABLE` ) ).

    " a column goes into the selected table once more
    lv_column = field_index( path = `MATNR`
                                   kind = `COLUMN` ).
    CLEAR temp101.
    temp17 = |{ lv_column - 1 }|.
    INSERT temp17 INTO TABLE temp101.
    mo_test->event( val   = `FIELD`
                    t_arg = temp101 ).
    ls_form = form( ).
    temp104 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp103>.
    sy-tabix = temp104.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 6 act = lines( <temp103>-t_column ) ).
    temp106 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp105>.
    sy-tabix = temp106.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp19 = sy-tabix.
    READ TABLE <temp105>-t_column INDEX 6 ASSIGNING <temp18>.
    sy-tabix = temp19.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `MATNR` act = <temp18>-name ).

    " a position that is no field is ignored
    CLEAR temp107.
    INSERT `99` INTO TABLE temp107.
    mo_test->event( val   = `FIELD`
                    t_arg = temp107 ).
    cl_abap_unit_assert=>assert_equals( exp = ls_form act = form( ) ).
  ENDMETHOD.

  METHOD absolute_shows_the_canvas.
    " the sample has a flow: its third pane is the printout
    DATA temp28 TYPE xsdboolean.
    DATA temp109 TYPE string_table.
    DATA ls_absolute TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA lv_view TYPE string.
    DATA temp29 TYPE xsdboolean.
    DATA temp30 TYPE xsdboolean.
    DATA temp31 TYPE xsdboolean.
    DATA ls_flow TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA temp32 TYPE xsdboolean.
    temp28 = boolc( mo_test->view_xml( ) CS `<z2ui5_cci:PdfDesigner` ).
    cl_abap_unit_assert=>assert_false( temp28 ).

    CLEAR temp109.
    INSERT `DELIVERY_CANVAS` INTO TABLE temp109.
    mo_test->event( val   = `SAMPLE`
                    t_arg = temp109 ).
    ls_absolute = form( ).
    cl_abap_unit_assert=>assert_true( ls_absolute-absolute ).
    lv_view = mo_test->view_xml( ).
    temp29 = boolc( lv_view CS `xmlns:z2ui5_cci="z2ui5_cci.cc"` ).
    cl_abap_unit_assert=>assert_true( temp29 ).
    temp30 = boolc( lv_view CS `<z2ui5_cci:PdfDesigner` ).
    cl_abap_unit_assert=>assert_true( temp30 ).
    temp31 = boolc( lv_view CS `<core:HTML` ).
    cl_abap_unit_assert=>assert_false( temp31 ).

    " and back
    mo_test->event( `SAMPLE` ).
    ls_flow = form( ).
    cl_abap_unit_assert=>assert_false( ls_flow-absolute ).
    temp32 = boolc( mo_test->view_xml( ) CS `<z2ui5_cci:PdfDesigner` ).
    cl_abap_unit_assert=>assert_false( temp32 ).
    cl_abap_unit_assert=>assert_equals( exp = `[]` act = mo_test->model( `/MT_DESIGN` ) ).
  ENDMETHOD.

  METHOD canvas_rows_of_the_form.
    DATA temp111 TYPE string_table.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA lv_table TYPE i.
    DATA temp113 TYPE REF TO z2ui5_cl_pdf_editor.
    DATA temp114 TYPE REF TO z2ui5_cl_pdf_editor.
    DATA lt_value LIKE temp114->mt_value.
    FIELD-SYMBOLS <temp115> LIKE LINE OF lt_value.
    DATA temp116 LIKE sy-tabix.
    FIELD-SYMBOLS <temp117> LIKE LINE OF lt_value.
    DATA temp118 LIKE sy-tabix.
    CLEAR temp111.
    INSERT `DELIVERY_CANVAS` INTO TABLE temp111.
    mo_test->event( val   = `SAMPLE`
                    t_arg = temp111 ).
    ls_form = form( ).
    " one row per element, found again by its position
    cl_abap_unit_assert=>assert_equals( exp = `2` act = mo_test->model( `/MT_DESIGN/1/ID` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `RECT` act = mo_test->model( `/MT_DESIGN/1/TYPE` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Address window` act = mo_test->model( `/MT_DESIGN/1/NAME` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `45.00` act = mo_test->model( `/MT_DESIGN/1/Y` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `true` act = mo_test->model( `/MT_DESIGN/0/EVERY_PAGE` ) ).
    lv_table = first_of( z2ui5_cl_utk_pdf_form=>cs_type-table ).
    cl_abap_unit_assert=>assert_equals(
        exp = |POSNR\|Item\|15.00\|R\nMATNR\|Material\|35.00\|L\nARKTX\|Description\|0.00\|L\n| &&
              |LFIMG\|Quantity\|25.00\|R\nMEINS\|Unit\|15.00\|L|
        act = mo_test->model( |/MT_DESIGN/{ lv_table - 1 }/COLUMNS| ) ).
    temp113 ?= mo_test->app( ).
    cl_abap_unit_assert=>assert_equals( exp = lines( ls_form-t_element )
                                        act = lines( temp113->mt_design ) ).
    " what the placeholders show on the canvas
    temp114 ?= mo_test->app( ).
    lt_value = temp114->mt_value.
    " - the sample values: the class sets none, so a text shows its name
    temp116 = sy-tabix.
    READ TABLE lt_value WITH KEY path = `VBELN` ASSIGNING <temp115>.
    sy-tabix = temp116.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `VBELN` act = <temp115>-value ).
    temp118 = sy-tabix.
    READ TABLE lt_value WITH KEY path = `ADDRESS-CITY` ASSIGNING <temp117>.
    sy-tabix = temp118.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `CITY` act = <temp117>-value ).
  ENDMETHOD.

  METHOD canvas_moves_an_element.
    DATA temp119 TYPE string_table.
    DATA temp121 TYPE REF TO z2ui5_cl_pdf_editor.
    DATA lv_before LIKE temp121->mv_preview.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp122> LIKE LINE OF ls_form-t_element.
    DATA temp123 LIKE sy-tabix.
    FIELD-SYMBOLS <temp124> LIKE LINE OF ls_form-t_element.
    DATA temp125 LIKE sy-tabix.
    FIELD-SYMBOLS <temp126> LIKE LINE OF ls_form-t_element.
    DATA temp127 LIKE sy-tabix.
    FIELD-SYMBOLS <temp128> LIKE LINE OF ls_form-t_element.
    DATA temp129 LIKE sy-tabix.
    FIELD-SYMBOLS <temp130> LIKE LINE OF ls_form-t_element.
    DATA temp131 LIKE sy-tabix.
    DATA temp132 TYPE REF TO z2ui5_cl_pdf_editor.
    CLEAR temp119.
    INSERT `DELIVERY_CANVAS` INTO TABLE temp119.
    mo_test->event( val   = `SAMPLE`
                    t_arg = temp119 ).
    temp121 ?= mo_test->app( ).
    lv_before = temp121->mv_preview.
    mo_test->set_model( path = `/MT_DESIGN/7/X`
                        val  = 35 ).
    mo_test->set_model( path = `/MT_DESIGN/7/Y`
                        val  = `183.25` ).
    mo_test->event( `DESIGN` ).
    ls_form = form( ).
    temp123 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 8 ASSIGNING <temp122>.
    sy-tabix = temp123.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Closing` act = <temp122>-name ).
    temp125 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 8 ASSIGNING <temp124>.
    sy-tabix = temp125.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 35 act = <temp124>-x ).
    temp127 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 8 ASSIGNING <temp126>.
    sy-tabix = temp127.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `183.25` act = |{ <temp126>-y }| ).
    " everything the canvas does not draw is still there
    temp129 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 8 ASSIGNING <temp128>.
    sy-tabix = temp129.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Helvetica` act = <temp128>-font ).
    temp131 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 6 ASSIGNING <temp130>.
    sy-tabix = temp131.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 5 act = lines( <temp130>-t_column ) ).
    " and the printout is another one
    temp132 ?= mo_test->app( ).
    cl_abap_unit_assert=>assert_differs( exp = lv_before
                                         act = temp132->mv_preview ).
  ENDMETHOD.

  METHOD canvas_removes_and_adds.
    DATA temp133 TYPE string_table.
    DATA temp135 TYPE string_table.
    DATA temp137 TYPE REF TO z2ui5_cl_pdf_editor.
    DATA lt_design LIKE temp137->mt_design.
    DATA temp138 TYPE z2ui5_cl_cci_pdf_designer=>ty_s_element.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp139> LIKE LINE OF ls_form-t_element.
    DATA temp140 LIKE sy-tabix.
    FIELD-SYMBOLS <temp141> LIKE LINE OF ls_form-t_element.
    DATA temp142 LIKE sy-tabix.
    FIELD-SYMBOLS <temp143> LIKE LINE OF ls_form-t_element.
    DATA temp144 LIKE sy-tabix.
    CLEAR temp133.
    INSERT `DELIVERY_CANVAS` INTO TABLE temp133.
    mo_test->event( val   = `SAMPLE`
                    t_arg = temp133 ).
    " the headline is selected, the canvas removes the box before it and
    " draws a new text
    CLEAR temp135.
    INSERT `3` INTO TABLE temp135.
    mo_test->event( val   = `SELECT`
                    t_arg = temp135 ).
    temp137 ?= mo_test->app( ).
    lt_design = temp137->mt_design.
    DELETE lt_design INDEX 2.
    CLEAR temp138.
    temp138-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp138-name = `field1`.
    temp138-x = 30.
    temp138-y = 200.
    temp138-w = 45.
    temp138-h = 10.
    temp138-text = `Drawn`.
    temp138-size = 13.
    INSERT temp138 INTO TABLE lt_design.
    mo_test->set_model( path = `/MT_DESIGN`
                        val  = lt_design ).
    mo_test->event( `DESIGN` ).

    ls_form = form( ).
    cl_abap_unit_assert=>assert_equals( exp = 8 act = lines( ls_form-t_element ) ).
    temp140 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 2 ASSIGNING <temp139>.
    sy-tabix = temp140.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Address` act = <temp139>-name ).
    temp142 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 8 ASSIGNING <temp141>.
    sy-tabix = temp142.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Drawn` act = <temp141>-text ).
    temp144 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 8 ASSIGNING <temp143>.
    sy-tabix = temp144.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 200 act = <temp143>-y ).
    " the selection followed its element one row up
    cl_abap_unit_assert=>assert_equals( exp = `Headline` act = mo_test->model( `/MS_EDIT/NAME` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Information` act = mo_test->model( `/MT_LIST/2/HIGHLIGHT` ) ).
    " and the rows are numbered again
    cl_abap_unit_assert=>assert_equals( exp = `8` act = mo_test->model( `/MT_DESIGN/7/ID` ) ).
  ENDMETHOD.

  METHOD canvas_columns.
    DATA temp145 TYPE string_table.
    DATA lv_table TYPE i.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA lt_column TYPE z2ui5_cl_utk_pdf_form=>ty_t_column.
    FIELD-SYMBOLS <temp20> LIKE LINE OF ls_form-t_element.
    DATA temp21 LIKE sy-tabix.
    FIELD-SYMBOLS <temp147> LIKE LINE OF lt_column.
    DATA temp148 LIKE sy-tabix.
    FIELD-SYMBOLS <temp149> LIKE LINE OF lt_column.
    DATA temp150 LIKE sy-tabix.
    FIELD-SYMBOLS <temp151> LIKE LINE OF lt_column.
    DATA temp152 LIKE sy-tabix.
    FIELD-SYMBOLS <temp153> LIKE LINE OF lt_column.
    DATA temp154 LIKE sy-tabix.
    FIELD-SYMBOLS <temp155> LIKE LINE OF lt_column.
    DATA temp156 LIKE sy-tabix.
    FIELD-SYMBOLS <temp157> LIKE LINE OF lt_column.
    DATA temp158 LIKE sy-tabix.
    FIELD-SYMBOLS <temp159> LIKE LINE OF lt_column.
    DATA temp160 LIKE sy-tabix.
    CLEAR temp145.
    INSERT `DELIVERY_CANVAS` INTO TABLE temp145.
    mo_test->event( val   = `SAMPLE`
                    t_arg = temp145 ).
    lv_table = first_of( z2ui5_cl_utk_pdf_form=>cs_type-table ).
    mo_test->set_model( path = |/MT_DESIGN/{ lv_table - 1 }/COLUMNS|
                        val  = |POSNR\|Pos\|20\|R\nARKTX\|Text\|wide\|\n\n\|New\|12.5\|C| ).
    mo_test->event( `DESIGN` ).
    ls_form = form( ).
    temp21 = sy-tabix.
    READ TABLE ls_form-t_element INDEX lv_table ASSIGNING <temp20>.
    sy-tabix = temp21.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lt_column = <temp20>-t_column.
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lines( lt_column ) ).
    temp148 = sy-tabix.
    READ TABLE lt_column INDEX 1 ASSIGNING <temp147>.
    sy-tabix = temp148.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Pos` act = <temp147>-title ).
    temp150 = sy-tabix.
    READ TABLE lt_column INDEX 1 ASSIGNING <temp149>.
    sy-tabix = temp150.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 20 act = <temp149>-width ).
    " a width that is no number is none, an alignment that is missing is left
    temp152 = sy-tabix.
    READ TABLE lt_column INDEX 2 ASSIGNING <temp151>.
    sy-tabix = temp152.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 0 act = <temp151>-width ).
    temp154 = sy-tabix.
    READ TABLE lt_column INDEX 2 ASSIGNING <temp153>.
    sy-tabix = temp154.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `L` act = <temp153>-align ).
    temp156 = sy-tabix.
    READ TABLE lt_column INDEX 3 ASSIGNING <temp155>.
    sy-tabix = temp156.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_initial( <temp155>-name ).
    temp158 = sy-tabix.
    READ TABLE lt_column INDEX 3 ASSIGNING <temp157>.
    sy-tabix = temp158.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `12.50` act = |{ <temp157>-width }| ).
    temp160 = sy-tabix.
    READ TABLE lt_column INDEX 3 ASSIGNING <temp159>.
    sy-tabix = temp160.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `C` act = <temp159>-align ).
  ENDMETHOD.

  METHOD canvas_and_properties.
    " the closing line is selected and dragged; its properties on screen
    " still say where it was - they do not put it back
    DATA temp161 TYPE string_table.
    DATA temp163 TYPE string_table.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp165> LIKE LINE OF ls_form-t_element.
    DATA temp166 LIKE sy-tabix.
    FIELD-SYMBOLS <temp167> LIKE LINE OF ls_form-t_element.
    DATA temp168 LIKE sy-tabix.
    FIELD-SYMBOLS <temp169> LIKE LINE OF ls_form-t_element.
    DATA temp170 LIKE sy-tabix.
    FIELD-SYMBOLS <temp171> LIKE LINE OF ls_form-t_element.
    DATA temp172 LIKE sy-tabix.
    FIELD-SYMBOLS <temp173> LIKE LINE OF ls_form-t_element.
    DATA temp174 LIKE sy-tabix.
    CLEAR temp161.
    INSERT `DELIVERY_CANVAS` INTO TABLE temp161.
    mo_test->event( val   = `SAMPLE`
                    t_arg = temp161 ).
    CLEAR temp163.
    INSERT `7` INTO TABLE temp163.
    mo_test->event( val   = `SELECT`
                    t_arg = temp163 ).
    cl_abap_unit_assert=>assert_equals( exp = `156.00` act = mo_test->model( `/MS_EDIT/Y` ) ).
    mo_test->set_model( path = `/MT_DESIGN/7/Y`
                        val  = 200 ).
    mo_test->event( `DESIGN` ).
    ls_form = form( ).
    temp166 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 8 ASSIGNING <temp165>.
    sy-tabix = temp166.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 200 act = <temp165>-y ).
    cl_abap_unit_assert=>assert_equals( exp = `200.00` act = mo_test->model( `/MS_EDIT/Y` ) ).

    " typed and drawn in one roundtrip: both arrive
    mo_test->set_model( path = `/MS_EDIT/TEXT`
                        val  = `Typed` ).
    mo_test->set_model( path = `/MT_DESIGN/7/X`
                        val  = 40 ).
    mo_test->event( `APPLY` ).
    ls_form = form( ).
    temp168 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 8 ASSIGNING <temp167>.
    sy-tabix = temp168.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Typed` act = <temp167>-text ).
    temp170 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 8 ASSIGNING <temp169>.
    sy-tabix = temp170.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 40 act = <temp169>-x ).
    temp172 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 8 ASSIGNING <temp171>.
    sy-tabix = temp172.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 200 act = <temp171>-y ).

    " a position typed into the properties moves the element on the canvas
    mo_test->set_model( path = `/MS_EDIT/Y`
                        val  = 210 ).
    mo_test->event( `APPLY` ).
    ls_form = form( ).
    temp174 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 8 ASSIGNING <temp173>.
    sy-tabix = temp174.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 210 act = <temp173>-y ).
    cl_abap_unit_assert=>assert_equals( exp = `210.00` act = mo_test->model( `/MT_DESIGN/7/Y` ) ).
  ENDMETHOD.

  METHOD canvas_before_any_event.
    " a button pressed before the canvas raised its own event: what was
    " drawn is not lost
    DATA temp175 TYPE string_table.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp177> LIKE LINE OF ls_form-t_element.
    DATA temp178 LIKE sy-tabix.
    CLEAR temp175.
    INSERT `DELIVERY_CANVAS` INTO TABLE temp175.
    mo_test->event( val   = `SAMPLE`
                    t_arg = temp175 ).
    mo_test->set_model( path = `/MT_DESIGN/1/W`
                        val  = 90 ).
    mo_test->event( `ADD_LINE` ).
    " the new line went in behind the selected element, before the box
    ls_form = form( ).
    cl_abap_unit_assert=>assert_equals( exp = 9 act = lines( ls_form-t_element ) ).
    temp178 = sy-tabix.
    READ TABLE ls_form-t_element WITH KEY name = `Address window` ASSIGNING <temp177>.
    sy-tabix = temp178.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 90 act = <temp177>-w ).
  ENDMETHOD.

  METHOD printout_instead_of_canvas.
    DATA temp179 TYPE string_table.
    DATA lv_view TYPE string.
    DATA temp33 TYPE xsdboolean.
    DATA temp34 TYPE xsdboolean.
    DATA temp181 TYPE REF TO z2ui5_cl_pdf_editor.
    DATA temp35 TYPE xsdboolean.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp182> LIKE LINE OF ls_form-t_element.
    DATA temp183 LIKE sy-tabix.
    DATA temp36 TYPE xsdboolean.
    CLEAR temp179.
    INSERT `DELIVERY_CANVAS` INTO TABLE temp179.
    mo_test->event( val   = `SAMPLE`
                    t_arg = temp179 ).
    mo_test->set_model( path = `/MV_VIEW`
                        val  = `PDF` ).
    mo_test->event( `VIEW` ).
    lv_view = mo_test->view_xml( ).
    temp33 = boolc( lv_view CS `<core:HTML` ).
    cl_abap_unit_assert=>assert_true( temp33 ).
    temp34 = boolc( lv_view CS `<z2ui5_cci:PdfDesigner` ).
    cl_abap_unit_assert=>assert_false( temp34 ).
    temp181 ?= mo_test->app( ).
    temp35 = boolc( temp181->mv_preview CS `data:application/pdf;base64,` ).
    cl_abap_unit_assert=>assert_true(
        temp35 ).

    " there is no canvas on screen: its rows are nobody's to change
    mo_test->set_model( path = `/MT_DESIGN/1/W`
                        val  = 90 ).
    mo_test->event( `APPLY` ).
    ls_form = form( ).
    temp183 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 2 ASSIGNING <temp182>.
    sy-tabix = temp183.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 85 act = <temp182>-w ).

    mo_test->set_model( path = `/MV_VIEW`
                        val  = `CANVAS` ).
    mo_test->event( `VIEW` ).
    temp36 = boolc( mo_test->view_xml( ) CS `<z2ui5_cci:PdfDesigner` ).
    cl_abap_unit_assert=>assert_true( temp36 ).
  ENDMETHOD.

  METHOD view_stays_with_the_sample.
    DATA temp_arg TYPE string_table.
    DATA lv_view TYPE string.
    DATA lo_app TYPE REF TO z2ui5_cl_pdf_editor.
    DATA temp_bool TYPE xsdboolean.

    " the printout of a drawn form, chosen with the switch
    CLEAR temp_arg.
    INSERT `DELIVERY_CANVAS` INTO TABLE temp_arg.
    mo_test->event( val   = `SAMPLE`
                    t_arg = temp_arg ).
    lo_app ?= mo_test->app( ).
    cl_abap_unit_assert=>assert_equals( exp = `CANVAS` act = lo_app->mv_view ).
    mo_test->set_model( path = `/MV_VIEW`
                        val  = `PDF` ).
    mo_test->event( `VIEW` ).
    lv_view = mo_test->view_xml( ).
    temp_bool = boolc( lv_view CS `<z2ui5_cci:PdfDesigner` ).
    cl_abap_unit_assert=>assert_false( temp_bool ).

    " a form of the flow has the printout only, and the switch says so
    CLEAR temp_arg.
    INSERT `PAYMENT_ADVICE` INTO TABLE temp_arg.
    mo_test->event( val   = `SAMPLE`
                    t_arg = temp_arg ).
    lo_app ?= mo_test->app( ).
    cl_abap_unit_assert=>assert_equals( exp = `PDF` act = lo_app->mv_view ).
    temp_bool = boolc( mo_test->view_xml( ) CS `<SegmentedButton` ).
    cl_abap_unit_assert=>assert_true( temp_bool ).

    " the next drawn form opens as the printout still - the choice stays
    CLEAR temp_arg.
    INSERT `STATEMENT` INTO TABLE temp_arg.
    mo_test->event( val   = `SAMPLE`
                    t_arg = temp_arg ).
    lv_view = mo_test->view_xml( ).
    temp_bool = boolc( lv_view CS `<z2ui5_cci:PdfDesigner` ).
    cl_abap_unit_assert=>assert_false( temp_bool ).
    lo_app ?= mo_test->app( ).
    cl_abap_unit_assert=>assert_equals( exp = `PDF` act = lo_app->mv_view ).

    " and back to the canvas
    mo_test->set_model( path = `/MV_VIEW`
                        val  = `CANVAS` ).
    mo_test->event( `VIEW` ).
    temp_bool = boolc( mo_test->view_xml( ) CS `<z2ui5_cci:PdfDesigner` ).
    cl_abap_unit_assert=>assert_true( temp_bool ).
  ENDMETHOD.

  METHOD layout_is_a_form_property.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA temp37 TYPE xsdboolean.
    DATA temp184 TYPE REF TO z2ui5_cl_pdf_editor.
    mo_test->set_model( path = `/MS_HEAD/ABSOLUTE`
                        val  = abap_true ).
    mo_test->event( `LAYOUT` ).
    ls_form = form( ).
    cl_abap_unit_assert=>assert_true( ls_form-absolute ).
    temp37 = boolc( mo_test->view_xml( ) CS `<z2ui5_cci:PdfDesigner` ).
    cl_abap_unit_assert=>assert_true( temp37 ).
    temp184 ?= mo_test->app( ).
    cl_abap_unit_assert=>assert_equals( exp = lines( ls_form-t_element )
                                        act = lines( temp184->mt_design ) ).
    " a new form keeps the layout
    mo_test->event( `NEW` ).
    ls_form = form( ).
    cl_abap_unit_assert=>assert_true( ls_form-absolute ).
  ENDMETHOD.

  METHOD add_on_the_canvas.
    " a new element of an absolute form has a place and a size
    DATA temp185 TYPE string_table.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp187> LIKE LINE OF ls_form-t_element.
    DATA temp188 LIKE sy-tabix.
    FIELD-SYMBOLS <temp189> LIKE LINE OF ls_form-t_element.
    DATA temp190 LIKE sy-tabix.
    FIELD-SYMBOLS <temp191> LIKE LINE OF ls_form-t_element.
    DATA temp192 LIKE sy-tabix.
    FIELD-SYMBOLS <temp193> LIKE LINE OF ls_form-t_element.
    DATA temp194 LIKE sy-tabix.
    FIELD-SYMBOLS <temp195> LIKE LINE OF ls_form-t_element.
    DATA temp196 LIKE sy-tabix.
    CLEAR temp185.
    INSERT `DELIVERY_CANVAS` INTO TABLE temp185.
    mo_test->event( val   = `SAMPLE`
                    t_arg = temp185 ).
    mo_test->event( `NEW` ).
    mo_test->event( `ADD_TEXT` ).
    mo_test->event( `ADD_LINE` ).
    mo_test->event( `ADD_TABLE` ).
    ls_form = form( ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lines( ls_form-t_element ) ).
    temp188 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp187>.
    sy-tabix = temp188.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 20 act = <temp187>-x ).
    temp190 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp189>.
    sy-tabix = temp190.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 20 act = <temp189>-y ).
    temp192 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp191>.
    sy-tabix = temp192.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 80 act = <temp191>-w ).
    temp194 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 2 ASSIGNING <temp193>.
    sy-tabix = temp194.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 100 act = <temp193>-w ).
    temp196 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 3 ASSIGNING <temp195>.
    sy-tabix = temp196.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 20 act = <temp195>-h ).
    " and position and width are among its properties
    cl_abap_unit_assert=>assert_equals( exp = `true` act = mo_test->model( `/MS_SHOW/POSITION` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `false` act = mo_test->model( `/MS_SHOW/FIXED` ) ).
  ENDMETHOD.

  METHOD code_is_the_method_get.
    DATA temp197 TYPE REF TO z2ui5_cl_pdf_editor.
    DATA lo_app LIKE temp197.
    DATA lv_code LIKE lo_app->mv_code.
    DATA temp38 TYPE xsdboolean.
    DATA temp39 TYPE xsdboolean.
    DATA temp40 TYPE xsdboolean.
    DATA lv_line_feed TYPE string.
    TYPES temp1 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_line TYPE temp1.
    DATA lv_line LIKE LINE OF lt_line.
      DATA temp41 TYPE xsdboolean.
    DATA lv_call LIKE lo_app->mv_call.
    DATA temp42 TYPE xsdboolean.
    DATA temp43 TYPE xsdboolean.
    DATA temp44 TYPE xsdboolean.
    DATA temp45 TYPE xsdboolean.
    DATA temp46 TYPE xsdboolean.
    DATA lv_popup TYPE string.
    DATA temp47 TYPE xsdboolean.
    DATA temp48 TYPE xsdboolean.
    DATA temp49 TYPE xsdboolean.
    " Export shows the whole class: the definition as it is in the editor,
    " and an implementation with the form in its get( ) - and how to print
    mo_test->event( `CODE` ).
    temp197 ?= mo_test->app( ).
    lo_app = temp197.
    lv_code = lo_app->mv_code.
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = find( val = lv_code
                                                    sub = lo_app->mv_definition ) ).
    temp38 = boolc( lv_code CS |ENDCLASS.\n\nCLASS zcl_delivery_note IMPLEMENTATION.\n\n| ).
    cl_abap_unit_assert=>assert_true( temp38 ).
    temp39 = boolc( lv_code CS |  METHOD z2ui5_if_utk_pdf_data~get.\n\n    result = `<form version="1">| ).
    cl_abap_unit_assert=>assert_true( temp39 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = count( val = lv_code sub = `~get.` ) ).
    " the class names the form: the text carries neither name
    temp40 = boolc( lv_code CS `DATA_CLASS` ).
    cl_abap_unit_assert=>assert_false( temp40 ).
    " nothing a line of source could not hold, nothing a system would trim
    lv_line_feed = |\n|.
    SPLIT lv_code AT lv_line_feed INTO TABLE lt_line.
    LOOP AT lt_line INTO lv_line.
      temp41 = boolc( strlen( lv_line ) <= 130 ).
      cl_abap_unit_assert=>assert_true( temp41 ).
      cl_abap_unit_assert=>assert_differs( exp = ` ` act = substring( val = lv_line && `.` off = strlen( lv_line ) ) ).
    ENDLOOP.

    " the call: an instance, a value for every attribute, one call
    lv_call = lo_app->mv_call.
    temp42 = boolc( lv_call CS |DATA(lo_form) = NEW zcl_delivery_note( ).\n| ).
    cl_abap_unit_assert=>assert_true( temp42 ).
    temp43 = boolc( lv_call CS |lo_form->vbeln = `...`.\n| ).
    cl_abap_unit_assert=>assert_true( temp43 ).
    temp44 = boolc( lv_call CS |lo_form->address-city = `...`.\n| ).
    cl_abap_unit_assert=>assert_true( temp44 ).
    temp45 = boolc( lv_call CS |INSERT VALUE #( posnr = 1\n| ).
    cl_abap_unit_assert=>assert_true( temp45 ).
    temp46 = boolc( lv_call CS |DATA(lv_pdf) = z2ui5_cl_utk_pdf_form=>print( lo_form ).\n| ).
    cl_abap_unit_assert=>assert_true( temp46 ).

    " on screen as source, each with its copy button - the call also for
    " a release before 7.40
    lv_popup = mo_test->popup_xml( ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = count( val = lv_popup sub = `<code:CodeEditor` ) ).
    temp47 = boolc( lv_popup CS `CODE_COPY` ).
    cl_abap_unit_assert=>assert_true( temp47 ).
    temp48 = boolc( lv_popup CS `CALL_COPY` ).
    cl_abap_unit_assert=>assert_true( temp48 ).
    temp49 = boolc( lv_popup CS `type="Information"` ).
    cl_abap_unit_assert=>assert_true( temp49 ).
  ENDMETHOD.

  METHOD code_reads_as_the_form.
    DATA temp198 TYPE REF TO z2ui5_cl_pdf_editor.
    DATA lo_app LIKE temp198.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA ls_read TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    " a text with everything a literal and XML have a meaning for
    mo_test->set_model( path = `/MS_EDIT/TEXT`
                        val  = |a `tick` and ``two``, <b> & "c" 'd'\nnext line \{VBELN\} `| ).
    mo_test->event( `APPLY` ).
    temp198 ?= mo_test->app( ).
    lo_app = temp198.
    ls_form = lo_app->form( ).
    ls_read = z2ui5_cl_utk_pdf_form=>parse( z2ui5_cl_utk_pdf_source=>form_text( lo_app->code( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = ls_form-t_element act = ls_read-t_element ).
    cl_abap_unit_assert=>assert_equals( exp = ls_form-footer act = ls_read-footer ).
    cl_abap_unit_assert=>assert_initial( ls_read-data_class ).
  ENDMETHOD.

  METHOD code_in_statements.
    DATA temp199 TYPE REF TO z2ui5_cl_pdf_editor.
    DATA lo_app LIKE temp199.
    DATA lv_code TYPE string.
    DATA temp50 TYPE xsdboolean.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA ls_read TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    " a long form - one with an image - is more literals than one
    " expression should chain: a statement per hundred
    mo_test->set_model( path = `/MS_EDIT/TEXT`
                        val  = repeat( val = `0123456789 `
                                       occ = 2500 ) ).
    mo_test->event( `APPLY` ).
    temp199 ?= mo_test->app( ).
    lo_app = temp199.
    lv_code = lo_app->code( ).
    temp50 = boolc( count( val = lv_code sub = `result = result &&` ) >= 2 ).
    cl_abap_unit_assert=>assert_true( temp50 ).
    ls_form = lo_app->form( ).
    ls_read = z2ui5_cl_utk_pdf_form=>parse( z2ui5_cl_utk_pdf_source=>form_text( lv_code ) ).
    cl_abap_unit_assert=>assert_equals( exp = ls_form-t_element act = ls_read-t_element ).
  ENDMETHOD.

  METHOD code_is_copied.
    DATA lv_response TYPE string.
    DATA temp51 TYPE xsdboolean.
    DATA temp52 TYPE xsdboolean.
    DATA temp53 TYPE xsdboolean.
    DATA temp54 TYPE xsdboolean.
    mo_test->event( `CODE` ).
    mo_test->event( `CODE_COPY` ).
    lv_response = mo_test->response( ).
    temp51 = boolc( lv_response CS `CLIPBOARD_COPY` ).
    cl_abap_unit_assert=>assert_true( temp51 ).
    temp52 = boolc( lv_response CS `zcl_delivery_note IMPLEMENTATION` ).
    cl_abap_unit_assert=>assert_true( temp52 ).
    mo_test->event( `CALL_COPY` ).
    lv_response = mo_test->response( ).
    temp53 = boolc( lv_response CS `CLIPBOARD_COPY` ).
    cl_abap_unit_assert=>assert_true( temp53 ).
    temp54 = boolc( lv_response CS `=>print( lo_form )` ).
    cl_abap_unit_assert=>assert_true( temp54 ).
  ENDMETHOD.

  METHOD paste_opens_a_form.
    DATA temp55 TYPE xsdboolean.
    DATA lv_source TYPE string.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp200> LIKE LINE OF ls_form-t_element.
    DATA temp201 LIKE sy-tabix.
    FIELD-SYMBOLS <temp202> LIKE LINE OF ls_form-t_element.
    DATA temp203 LIKE sy-tabix.
    DATA temp56 TYPE xsdboolean.
    mo_test->event( `PASTE` ).
    temp55 = boolc( mo_test->popup_xml( ) CS `PASTE_OPEN` ).
    cl_abap_unit_assert=>assert_true( temp55 ).
    " the method of another form, as it was copied out of a class
    lv_source = |  METHOD zif_any~get.\n\n    result = `<form version="1"><FORMAT>A5</FORMAT><ABSOLUTE>X</ABSO` &&\n| &&
                      |             `LUTE><T_ELEMENT><item><TYPE>TEXT</TYPE><TEXT>Pasted</TEXT><X>10.00</X></item>` &&\n| &&
                      |             `</T_ELEMENT></form>`.\n\n  ENDMETHOD.\n|.
    mo_test->set_model( path = `/MV_PASTE`
                        val  = lv_source ).
    mo_test->event( `PASTE_OPEN` ).
    ls_form = form( ).
    cl_abap_unit_assert=>assert_equals( exp = `A5` act = ls_form-format ).
    cl_abap_unit_assert=>assert_true( ls_form-absolute ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( ls_form-t_element ) ).
    temp201 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp200>.
    sy-tabix = temp201.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Pasted` act = <temp200>-text ).
    temp203 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp202>.
    sy-tabix = temp203.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 10 act = <temp202>-x ).
    " a method alone: the class in the editor is still the class of the form
    cl_abap_unit_assert=>assert_equals( exp = `ZCL_DELIVERY_NOTE` act = ls_form-data_class ).
    " an absolute form: the canvas
    temp56 = boolc( mo_test->view_xml( ) CS `<z2ui5_cci:PdfDesigner` ).
    cl_abap_unit_assert=>assert_true( temp56 ).
    cl_abap_unit_assert=>assert_initial( mo_test->messages( ) ).
  ENDMETHOD.

  METHOD paste_that_is_no_form.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    mo_test->event( `PASTE` ).
    mo_test->set_model( path = `/MV_PASTE`
                        val  = `result = 'something else'.` ).
    mo_test->event( `PASTE_OPEN` ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( mo_test->messages( ) ) ).
    " what was on screen is still there
    ls_form = form( ).
    cl_abap_unit_assert=>assert_equals( exp = 11 act = lines( ls_form-t_element ) ).
  ENDMETHOD.

  METHOD a_class.
    result =
      |CLASS zcl_not_here DEFINITION PUBLIC FINAL CREATE PUBLIC.\n\n  PUBLIC SECTION.\n\n| &&
      |    INTERFACES zmy_if_pdf_data.\n\n| &&
      |    TYPES:\n      BEGIN OF ty_s_item,\n        posnr TYPE i,\n        arktx TYPE string,\n      END OF ty_s_item.\n| &&
      |    TYPES ty_t_item TYPE STANDARD TABLE OF ty_s_item WITH EMPTY KEY.\n\n| &&
      |    DATA vbeln   TYPE string.\n    DATA t_items TYPE ty_t_item.\n\n| &&
      |    METHODS read.\n\nENDCLASS.\n\n| &&
      |CLASS zcl_not_here IMPLEMENTATION.\n\n  METHOD read.\n    vbeln = `1`.\n  ENDMETHOD.\n\n| &&
      |  METHOD zmy_if_pdf_data~get.\n\n| &&
      |    result = `<form version="1"><FORMAT>A5</FORMAT><T_ELEMENT><item><TYPE>TEXT</TYPE><TEXT>No. \{VBELN\}</TEXT>` &&\n| &&
      |             `</item></T_ELEMENT></form>`.\n\n  ENDMETHOD.\n\nENDCLASS.\n|.
  ENDMETHOD.

  METHOD class_in_class_out.
    DATA temp204 TYPE REF TO z2ui5_cl_pdf_editor.
    DATA lv_definition LIKE temp204->mv_definition.
    DATA temp57 TYPE xsdboolean.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp205> LIKE LINE OF ls_form-t_element.
    DATA temp206 LIKE sy-tabix.
    DATA temp58 TYPE xsdboolean.
    DATA temp59 TYPE xsdboolean.
    DATA temp60 TYPE xsdboolean.
    DATA temp207 TYPE REF TO z2ui5_cl_pdf_editor.
    DATA temp61 TYPE xsdboolean.
    DATA temp208 TYPE string_table.
    DATA temp210 TYPE REF TO z2ui5_cl_pdf_editor.
    DATA lo_app LIKE temp210.
    DATA lv_code LIKE lo_app->mv_code.
    DATA temp62 TYPE xsdboolean.
    DATA temp63 TYPE xsdboolean.
    DATA temp64 TYPE xsdboolean.
    DATA temp65 TYPE xsdboolean.
    DATA ls_read TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp211> LIKE LINE OF ls_read-t_element.
    DATA temp212 LIKE sy-tabix.
    DATA temp66 TYPE xsdboolean.
    FIELD-SYMBOLS <temp213> LIKE LINE OF ls_form-t_element.
    DATA temp214 LIKE sy-tabix.
    " a class the system does not have is pasted: its name, its form, and
    " its fields from its declarations - without a word of complaint
    mo_test->event( `PASTE` ).
    mo_test->set_model( path = `/MV_PASTE`
                        val  = a_class( ) ).
    mo_test->event( `PASTE_OPEN` ).
    cl_abap_unit_assert=>assert_initial( mo_test->messages( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `PDF Form Editor: zcl_not_here` act = mo_test->model( `/MV_TITLE` ) ).
    " its definition is the model in the editor - without the implementation
    temp204 ?= mo_test->app( ).
    lv_definition = temp204->mv_definition.
    cl_abap_unit_assert=>assert_equals( exp = z2ui5_cl_utk_pdf_source=>definition( a_class( ) ) act = lv_definition ).
    temp57 = boolc( lv_definition CS `IMPLEMENTATION` ).
    cl_abap_unit_assert=>assert_false( temp57 ).
    ls_form = form( ).
    cl_abap_unit_assert=>assert_equals( exp = `A5` act = ls_form-format ).
    temp206 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp205>.
    sy-tabix = temp206.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `No. {VBELN}` act = <temp205>-text ).
    temp58 = boolc( field_index( path = `VBELN` kind = `VALUE` ) > 0 ).
    cl_abap_unit_assert=>assert_true( temp58 ).
    temp59 = boolc( field_index( path = `T_ITEMS` kind = `TABLE` ) > 0 ).
    cl_abap_unit_assert=>assert_true( temp59 ).
    temp60 = boolc( field_index( path = `ARKTX` kind = `COLUMN` ) > 0 ).
    cl_abap_unit_assert=>assert_true( temp60 ).
    " nothing can be created of it: the printout shows the placeholders
    temp207 ?= mo_test->app( ).
    temp61 = boolc( temp207->mv_preview CS `data:application/pdf;base64,` ).
    cl_abap_unit_assert=>assert_true(
        temp61 ).

    " the form is changed - a field of the class into the text - and Code
    " hands the class back: all of it, with the form of now in its get( )
    CLEAR temp208.
    INSERT `0` INTO TABLE temp208.
    mo_test->event( val   = `SELECT`
                    t_arg = temp208 ).
    mo_test->set_model( path = `/MS_EDIT/TEXT`
                        val  = `Delivery {VBELN}` ).
    mo_test->event( `CODE` ).
    cl_abap_unit_assert=>assert_initial( mo_test->messages( ) ).
    temp210 ?= mo_test->app( ).
    lo_app = temp210.
    lv_code = lo_app->mv_code.
    temp62 = boolc( lv_code CS `CLASS zcl_not_here DEFINITION PUBLIC FINAL CREATE PUBLIC.` ).
    cl_abap_unit_assert=>assert_true( temp62 ).
    temp63 = boolc( lv_code CS `    DATA t_items TYPE ty_t_item.` ).
    cl_abap_unit_assert=>assert_true( temp63 ).
    temp64 = boolc( lv_code CS |  METHOD read.\n    vbeln = `1`.\n  ENDMETHOD.| ).
    cl_abap_unit_assert=>assert_true( temp64 ).
    " the method of the class's own interface, once
    cl_abap_unit_assert=>assert_equals( exp = 1 act = count( val = lv_code sub = `METHOD zmy_if_pdf_data~get.` ) ).
    temp65 = boolc( lv_code CS `No. {VBELN}` ).
    cl_abap_unit_assert=>assert_false( temp65 ).
    ls_read = z2ui5_cl_utk_pdf_form=>parse( z2ui5_cl_utk_pdf_source=>form_text( lv_code ) ).
    ls_form = lo_app->form( ).
    temp212 = sy-tabix.
    READ TABLE ls_read-t_element INDEX 1 ASSIGNING <temp211>.
    sy-tabix = temp212.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Delivery {VBELN}` act = <temp211>-text ).
    cl_abap_unit_assert=>assert_equals( exp = ls_form-t_element act = ls_read-t_element ).
    " the call of this class
    temp66 = boolc( lo_app->mv_call CS |DATA(lo_form) = NEW zcl_not_here( ).\n| ).
    cl_abap_unit_assert=>assert_true( temp66 ).

    " what comes out goes in again
    mo_test->event( `PASTE` ).
    mo_test->set_model( path = `/MV_PASTE`
                        val  = lv_code ).
    mo_test->event( `PASTE_OPEN` ).
    ls_form = form( ).
    temp214 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp213>.
    sy-tabix = temp214.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Delivery {VBELN}` act = <temp213>-text ).
    cl_abap_unit_assert=>assert_initial( mo_test->messages( ) ).
  ENDMETHOD.

  METHOD class_without_a_form.
    " a class that is nothing but its attributes yet: an empty form to
    " start on, its fields to click, and a class with a get( ) at the end
    DATA lv_class TYPE string.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA temp215 TYPE REF TO z2ui5_cl_pdf_editor.
    DATA lt_field LIKE temp215->mt_field.
    FIELD-SYMBOLS <temp216> LIKE LINE OF lt_field.
    DATA temp217 LIKE sy-tabix.
    DATA temp218 TYPE REF TO z2ui5_cl_pdf_editor.
    DATA lv_code TYPE string.
    DATA temp67 TYPE xsdboolean.
    DATA ls_read TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    lv_class = |class zcl_new_form definition public.\n  public section.\n| &&
                     |    interfaces zmy_if_pdf_data.\n    data name type string.\nendclass.\n|.
    mo_test->event( `PASTE` ).
    mo_test->set_model( path = `/MV_PASTE`
                        val  = lv_class ).
    mo_test->event( `PASTE_OPEN` ).
    cl_abap_unit_assert=>assert_initial( mo_test->messages( ) ).
    ls_form = form( ).
    cl_abap_unit_assert=>assert_initial( ls_form-t_element ).
    cl_abap_unit_assert=>assert_equals( exp = `A4` act = ls_form-format ).
    temp215 ?= mo_test->app( ).
    lt_field = temp215->mt_field.
    temp217 = sy-tabix.
    READ TABLE lt_field INDEX 1 ASSIGNING <temp216>.
    sy-tabix = temp217.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `NAME` act = <temp216>-path ).

    mo_test->event( `ADD_TEXT` ).
    temp218 ?= mo_test->app( ).
    lv_code = temp218->code( ).
    temp67 = boolc( lv_code CS |endclass.\n\nCLASS zcl_new_form IMPLEMENTATION.\n\n  METHOD zmy_if_pdf_data~get.| ).
    cl_abap_unit_assert=>assert_true( temp67 ).
    ls_read = z2ui5_cl_utk_pdf_form=>parse( z2ui5_cl_utk_pdf_source=>form_text( lv_code ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( ls_read-t_element ) ).
  ENDMETHOD.

  METHOD class_for_a_form_alone.
    DATA temp219 TYPE REF TO z2ui5_cl_pdf_editor.
    DATA lo_app LIKE temp219.
    DATA lv_code LIKE lo_app->mv_code.
    DATA temp68 TYPE xsdboolean.
    DATA temp69 TYPE xsdboolean.
    DATA temp70 TYPE xsdboolean.
    DATA temp71 TYPE xsdboolean.
    DATA temp72 TYPE xsdboolean.
    DATA temp73 TYPE xsdboolean.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp220> LIKE LINE OF ls_form-t_element.
    DATA temp221 LIKE sy-tabix.
    " no class in the editor: Export makes one whose attributes are the
    " fields the form names - and Import reads it back with those fields
    mo_test->set_model( path = `/MV_DEFINITION`
                        val  = `` ).
    mo_test->event( `NEW` ).
    mo_test->event( `ADD_TEXT` ).
    mo_test->set_model( path = `/MS_EDIT/TEXT`
                        val  = `Order {ORDER_ID} for {CUSTOMER-NAME}` ).
    mo_test->event( `CODE` ).
    temp219 ?= mo_test->app( ).
    lo_app = temp219.
    lv_code = lo_app->mv_code.
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = find( val = lv_code
                                                    sub = `CLASS zcl_my_form DEFINITION` ) ).
    temp68 = boolc( lv_code CS |    DATA order_id TYPE string.\n| ).
    cl_abap_unit_assert=>assert_true( temp68 ).
    temp69 = boolc( lv_code CS |    DATA customer TYPE ty_s_customer.\n| ).
    cl_abap_unit_assert=>assert_true( temp69 ).
    temp70 = boolc( lo_app->mv_call CS |lo_form->customer-name = `...`.\n| ).
    cl_abap_unit_assert=>assert_true( temp70 ).
    temp71 = boolc( mo_test->popup_xml( ) CS `There is no class in the editor` ).
    cl_abap_unit_assert=>assert_true( temp71 ).

    mo_test->event( `PASTE` ).
    mo_test->set_model( path = `/MV_PASTE`
                        val  = lv_code ).
    mo_test->event( `PASTE_OPEN` ).
    cl_abap_unit_assert=>assert_equals( exp = `PDF Form Editor: zcl_my_form` act = mo_test->model( `/MV_TITLE` ) ).
    temp72 = boolc( field_index( path = `ORDER_ID` kind = `VALUE` ) > 0 ).
    cl_abap_unit_assert=>assert_true( temp72 ).
    temp73 = boolc( field_index( path = `CUSTOMER-NAME` kind = `VALUE` ) > 0 ).
    cl_abap_unit_assert=>assert_true( temp73 ).
    ls_form = form( ).
    temp221 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp220>.
    sy-tabix = temp221.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Order {ORDER_ID} for {CUSTOMER-NAME}` act = <temp220>-text ).
  ENDMETHOD.

  METHOD every_sample_opens.
    " each sample of the menu: its class into the editor, its form on
    " screen, a printout, and a class to export that reads as the form
    DATA temp222 TYPE z2ui5_cl_pdf_samples=>ty_t_sample.
    DATA ls_sample LIKE LINE OF temp222.
      DATA temp223 TYPE string_table.
      DATA temp225 TYPE REF TO z2ui5_cl_pdf_editor.
      DATA lo_app LIKE temp225.
      DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
      DATA ls_sample_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
      DATA temp74 TYPE xsdboolean.
      DATA lv_view TYPE string.
      DATA temp75 TYPE xsdboolean.
      DATA ls_read TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    temp222 = z2ui5_cl_pdf_samples=>list( ).
    LOOP AT temp222 INTO ls_sample.
      CLEAR temp223.
      INSERT ls_sample-id INTO TABLE temp223.
      mo_test->event( val   = `SAMPLE`
                      t_arg = temp223 ).
      cl_abap_unit_assert=>assert_initial( act = mo_test->messages( )
                                           msg = ls_sample-id ).
      temp225 ?= mo_test->app( ).
      lo_app = temp225.
      cl_abap_unit_assert=>assert_equals( exp = z2ui5_cl_pdf_samples=>definition( ls_sample-id )
                                          act = lo_app->mv_definition
                                          msg = ls_sample-id ).
      ls_form = lo_app->form( ).
      ls_sample_form = z2ui5_cl_pdf_samples=>form( ls_sample-id ).
      cl_abap_unit_assert=>assert_equals( exp = ls_sample_form-t_element
                                          act = ls_form-t_element
                                          msg = ls_sample-id ).
      cl_abap_unit_assert=>assert_not_initial( act = lo_app->mt_field
                                               msg = ls_sample-id ).
      temp74 = boolc( lo_app->mv_preview CS `data:application/pdf;base64,` ).
      cl_abap_unit_assert=>assert_true( act = temp74
                                        msg = ls_sample-id ).
      " a drawn form is on the canvas, one that flows shows its printout
      lv_view = mo_test->view_xml( ).
      temp75 = boolc( lv_view CS `<z2ui5_cci:PdfDesigner` ).
      cl_abap_unit_assert=>assert_equals( exp = ls_sample_form-absolute
                                          act = temp75
                                          msg = ls_sample-id ).
      ls_read = z2ui5_cl_utk_pdf_form=>parse( z2ui5_cl_utk_pdf_source=>form_text( lo_app->code( ) ) ).
      cl_abap_unit_assert=>assert_equals( exp = ls_form-t_element
                                          act = ls_read-t_element
                                          msg = ls_sample-id ).
    ENDLOOP.
  ENDMETHOD.

  METHOD export_warns_of_interface.
    " a class that does not name the interface of a form would not compile
    " with a get( ) of it: Export says so
    DATA temp226 TYPE REF TO z2ui5_cl_pdf_editor.
    DATA lo_app LIKE temp226.
    DATA lv_popup TYPE string.
    DATA temp76 TYPE xsdboolean.
    DATA temp77 TYPE xsdboolean.
    temp226 ?= mo_test->app( ).
    lo_app = temp226.
    mo_test->set_model( path = `/MV_DEFINITION`
                        val  = replace( val  = lo_app->mv_definition
                                        sub  = |    INTERFACES z2ui5_if_utk_pdf_data.\n|
                                        with = `` ) ).
    mo_test->event( `CODE` ).
    lv_popup = mo_test->popup_xml( ).
    temp76 = boolc( lv_popup CS `type="Warning"` ).
    cl_abap_unit_assert=>assert_true( temp76 ).
    temp77 = boolc( lv_popup CS `INTERFACES z2ui5_if_utk_pdf_data.` ).
    cl_abap_unit_assert=>assert_true( temp77 ).
  ENDMETHOD.

  METHOD import_keeps_other_methods.
    DATA temp227 TYPE REF TO z2ui5_cl_pdf_editor.
    DATA lo_app LIKE temp227.
    DATA temp228 TYPE REF TO z2ui5_cl_pdf_editor.
    DATA lv_code TYPE string.
    DATA temp78 TYPE xsdboolean.
    DATA temp79 TYPE xsdboolean.
    DATA temp80 TYPE xsdboolean.
    DATA temp229 TYPE string_table.
    DATA temp231 TYPE REF TO z2ui5_cl_pdf_editor.
    DATA temp81 TYPE xsdboolean.
    DATA temp82 TYPE xsdboolean.
    " the implementation of an imported class is not on screen, and comes
    " back with the export: its other methods, around the new form - also
    " after the definition was changed in the editor
    mo_test->event( `PASTE` ).
    mo_test->set_model( path = `/MV_PASTE`
                        val  = a_class( ) ).
    mo_test->event( `PASTE_OPEN` ).
    temp227 ?= mo_test->app( ).
    lo_app = temp227.
    mo_test->set_model( path = `/MV_DEFINITION`
                        val  = replace( val  = lo_app->mv_definition
                                        sub  = |    DATA vbeln   TYPE string.\n|
                                        with = |    DATA vbeln   TYPE string.\n    DATA added   TYPE i.\n| ) ).
    mo_test->event( `MODEL` ).
    temp228 ?= mo_test->app( ).
    lo_app = temp228.
    lv_code = lo_app->code( ).
    temp78 = boolc( lv_code CS |    DATA added   TYPE i.\n| ).
    cl_abap_unit_assert=>assert_true( temp78 ).
    temp79 = boolc( lv_code CS |  METHOD read.\n    vbeln = `1`.\n  ENDMETHOD.| ).
    cl_abap_unit_assert=>assert_true( temp79 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = count( val = lv_code sub = `CLASS zcl_not_here IMPLEMENTATION.` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = count( val = lv_code sub = `METHOD zmy_if_pdf_data~get.` ) ).
    temp80 = boolc( lo_app->call( ) CS |lo_form->added = 1.\n| ).
    cl_abap_unit_assert=>assert_true( temp80 ).

    " a sample afterwards is a class of its own: nothing of the import is left
    CLEAR temp229.
    INSERT `LETTER` INTO TABLE temp229.
    mo_test->event( val   = `SAMPLE`
                    t_arg = temp229 ).
    temp231 ?= mo_test->app( ).
    lv_code = temp231->code( ).
    temp81 = boolc( lv_code CS `METHOD read.` ).
    cl_abap_unit_assert=>assert_false( temp81 ).
    temp82 = boolc( lv_code CS `CLASS zcl_letter IMPLEMENTATION.` ).
    cl_abap_unit_assert=>assert_true( temp82 ).
  ENDMETHOD.


  METHOD barcode_and_image.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp232> LIKE LINE OF ls_form-t_element.
    DATA temp233 LIKE sy-tabix.
    FIELD-SYMBOLS <temp234> LIKE LINE OF ls_form-t_element.
    DATA temp235 LIKE sy-tabix.
    FIELD-SYMBOLS <temp236> LIKE LINE OF ls_form-t_element.
    DATA temp237 LIKE sy-tabix.
    DATA temp83 TYPE xsdboolean.
    DATA temp84 TYPE xsdboolean.
    " the two kinds of element a warehouse document needs
    mo_test->event( `NEW` ).
    mo_test->event( `ADD_BARCODE` ).
    ls_form = form( ).
    temp233 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp232>.
    sy-tabix = temp233.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `BARCODE` act = <temp232>-type ).
    " the first value of the class is what it encodes
    temp235 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp234>.
    sy-tabix = temp235.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `{VBELN}` act = <temp234>-text ).
    cl_abap_unit_assert=>assert_equals( exp = `true` act = mo_test->model( `/MS_SHOW/BARCODE` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `false` act = mo_test->model( `/MS_SHOW/TEXT` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `true` act = mo_test->model( `/MS_SHOW/HEIGHT` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `sap-icon://bar-code` act = mo_test->model( `/MT_LIST/0/ICON` ) ).

    mo_test->event( `ADD_IMAGE` ).
    ls_form = form( ).
    temp237 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 2 ASSIGNING <temp236>.
    sy-tabix = temp237.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `IMAGE` act = <temp236>-type ).
    cl_abap_unit_assert=>assert_equals( exp = `true` act = mo_test->model( `/MS_SHOW/IMAGE` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `false` act = mo_test->model( `/MS_SHOW/BYTES` ) ).
    " the view has the picker of a file
    temp83 = boolc( mo_test->view_xml( ) CS `<z2ui5:FileUploader` ).
    cl_abap_unit_assert=>assert_true( temp83 ).
    " and the form prints: an image without bytes is left out
    cl_abap_unit_assert=>assert_initial( mo_test->messages( ) ).
    temp84 = boolc( mo_test->model( `/MV_PREVIEW` ) CS `data:application/pdf;base64,` ).
    cl_abap_unit_assert=>assert_true( temp84 ).
  ENDMETHOD.

  METHOD image_upload.
    " a PNG picked in the browser: its bytes into the form, a size that
    " keeps its proportions
    DATA lv_logo TYPE xstring.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA ls_image TYPE z2ui5_cl_utk_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp22> LIKE LINE OF ls_form-t_element.
    DATA temp23 LIKE sy-tabix.
    DATA temp85 TYPE xsdboolean.
    FIELD-SYMBOLS <temp238> LIKE LINE OF ls_form-t_element.
    DATA temp239 LIKE sy-tabix.
    lv_logo = z2ui5_cl_pdf_samples=>logo( ).
    mo_test->event( `NEW` ).
    mo_test->event( `ADD_IMAGE` ).
    mo_test->set_model( path = `/MV_UPLOAD`
                        val  = |data:image/png;base64,{ z2ui5_cl_utk_util_context=>conv_encode_x_base64( lv_logo ) }| ).
    mo_test->set_model( path = `/MV_UPLOAD_NAME`
                        val  = `logo.png` ).
    mo_test->event( `IMAGE_UPLOAD` ).
    cl_abap_unit_assert=>assert_initial( mo_test->messages( ) ).
    ls_form = form( ).
    temp23 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp22>.
    sy-tabix = temp23.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_image = <temp22>.
    cl_abap_unit_assert=>assert_equals( exp = lv_logo act = ls_image-image ).
    cl_abap_unit_assert=>assert_equals( exp = `logo.png` act = ls_image-name ).
    " 160 pixels at 96 per inch
    cl_abap_unit_assert=>assert_equals( exp = `42.33` act = |{ ls_image-w }| ).
    cl_abap_unit_assert=>assert_equals( exp = ls_image-w act = ls_image-h ).
    cl_abap_unit_assert=>assert_equals( exp = `true` act = mo_test->model( `/MS_SHOW/BYTES` ) ).
    temp85 = boolc( mo_test->model( `/MS_EDIT/IMAGE_INFO` ) CS `PNG, 160 x 160 pixels` ).
    cl_abap_unit_assert=>assert_true( temp85 ).

    mo_test->event( `IMAGE_CLEAR` ).
    ls_form = form( ).
    temp239 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp238>.
    sy-tabix = temp239.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_initial( <temp238>-image ).
  ENDMETHOD.

  METHOD image_upload_refused.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp240> LIKE LINE OF ls_form-t_element.
    DATA temp241 LIKE sy-tabix.
    DATA temp86 TYPE xsdboolean.
    " a file that is no image: the user is told, the element stays as it was
    mo_test->event( `NEW` ).
    mo_test->event( `ADD_IMAGE` ).
    mo_test->set_model( path = `/MV_UPLOAD`
                        val  = `data:image/gif;base64,R0lGODlhAQABAAAAACw=` ).
    mo_test->set_model( path = `/MV_UPLOAD_NAME`
                        val  = `anim.gif` ).
    mo_test->event( `IMAGE_UPLOAD` ).
    ls_form = form( ).
    temp241 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp240>.
    sy-tabix = temp241.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_initial( <temp240>-image ).
    temp86 = boolc( mo_test->response( ) CS `anim.gif` ).
    cl_abap_unit_assert=>assert_true( temp86 ).
  ENDMETHOD.

  METHOD unknown_placeholder.
    " a name the class does not have is marked in the list, in the
    " properties and in the export - and still prints as it is written
    DATA lv_index TYPE i.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA ls_element LIKE LINE OF ls_form-t_element.
    DATA temp242 TYPE string_table.
    DATA temp24 LIKE LINE OF temp242.
    DATA temp87 TYPE xsdboolean.
    DATA temp88 TYPE xsdboolean.
    lv_index = 0.
    ls_form = form( ).
    LOOP AT ls_form-t_element INTO ls_element.
      IF ls_element-name = `Headline`.
        lv_index = sy-tabix - 1.
      ENDIF.
    ENDLOOP.
    CLEAR temp242.
    temp24 = |{ lv_index }|.
    INSERT temp24 INTO TABLE temp242.
    mo_test->event( val   = `SELECT`
                    t_arg = temp242 ).
    mo_test->set_model( path = `/MS_EDIT/TEXT`
                        val  = `Delivery note {VBELNX}` ).
    mo_test->event( `APPLY` ).
    cl_abap_unit_assert=>assert_equals( exp = `Warning` act = mo_test->model( |/MT_LIST/{ lv_index }/STATE| ) ).
    cl_abap_unit_assert=>assert_equals( exp = `VBELNX` act = mo_test->model( |/MT_LIST/{ lv_index }/STATUS| ) ).
    cl_abap_unit_assert=>assert_equals( exp = `true` act = mo_test->model( `/MS_SHOW/UNKNOWN` ) ).
    temp87 = boolc( mo_test->model( `/MV_UNKNOWN` ) CS `VBELNX` ).
    cl_abap_unit_assert=>assert_true( temp87 ).
    cl_abap_unit_assert=>assert_equals( exp = `None` act = mo_test->model( `/MT_LIST/0/STATE` ) ).
    mo_test->event( `CODE` ).
    temp88 = boolc( mo_test->model( `/MV_UNKNOWN_ALL` ) CS `{VBELNX}` ).
    cl_abap_unit_assert=>assert_true( temp88 ).
  ENDMETHOD.

  METHOD flow_to_canvas_places.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA ls_headline TYPE z2ui5_cl_utk_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp25> LIKE LINE OF ls_form-t_element.
    DATA temp26 LIKE sy-tabix.
    DATA ls_table TYPE z2ui5_cl_utk_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp27> LIKE LINE OF ls_form-t_element.
    DATA temp28 LIKE sy-tabix.
    DATA temp89 TYPE xsdboolean.
    DATA temp90 TYPE xsdboolean.
    " the flow sample on the canvas: every element where the flow put it,
    " the spaces gone - the headline below the address window, the table
    " below the headline
    mo_test->set_model( path = `/MS_HEAD/ABSOLUTE`
                        val  = abap_true ).
    mo_test->event( `LAYOUT` ).
    ls_form = form( ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = first_of( z2ui5_cl_utk_pdf_form=>cs_type-spacer ) ).
    temp26 = sy-tabix.
    READ TABLE ls_form-t_element WITH KEY name = `Headline` ASSIGNING <temp25>.
    sy-tabix = temp26.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_headline = <temp25>.
    temp28 = sy-tabix.
    READ TABLE ls_form-t_element INDEX first_of( z2ui5_cl_utk_pdf_form=>cs_type-table ) ASSIGNING <temp27>.
    sy-tabix = temp28.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_table = <temp27>.
    temp89 = boolc( ls_headline-y > 85 ).
    cl_abap_unit_assert=>assert_true( temp89 ).
    temp90 = boolc( ls_table-y > ls_headline-y + ls_headline-h ).
    cl_abap_unit_assert=>assert_true( temp90 ).
    cl_abap_unit_assert=>assert_equals( exp = 170 act = ls_table-w ).
    " and back: the flow follows the page from the top
    mo_test->set_model( path = `/MS_HEAD/ABSOLUTE`
                        val  = abap_false ).
    mo_test->event( `LAYOUT` ).
    ls_form = form( ).
    cl_abap_unit_assert=>assert_false( ls_form-absolute ).
  ENDMETHOD.

  METHOD definition_is_checked.
    " a definition that is not closed is said so above the code
    DATA temp244 TYPE REF TO z2ui5_cl_pdf_editor.
    DATA lv_definition LIKE temp244->mv_definition.
    DATA temp91 TYPE xsdboolean.
    DATA temp92 TYPE xsdboolean.
    DATA temp93 TYPE xsdboolean.
    temp244 ?= mo_test->app( ).
    lv_definition = temp244->mv_definition.
    mo_test->set_model( path = `/MV_TAB`
                        val  = `CLASS` ).
    mo_test->event( `TAB` ).
    temp91 = boolc( mo_test->view_xml( ) CS `type="Error"` ).
    cl_abap_unit_assert=>assert_false( temp91 ).
    mo_test->set_model( path = `/MV_DEFINITION`
                        val  = replace( val  = lv_definition
                                        sub  = `ENDCLASS.`
                                        with = `` ) ).
    mo_test->event( `MODEL` ).
    " the strip is drawn again with the view, as an error
    temp92 = boolc( mo_test->view_xml( ) CS `ENDCLASS. is missing` ).
    cl_abap_unit_assert=>assert_true( temp92 ).
    temp93 = boolc( mo_test->view_xml( ) CS `type="Error"` ).
    cl_abap_unit_assert=>assert_true( temp93 ).
  ENDMETHOD.

  METHOD export_for_702.
    DATA temp245 TYPE REF TO z2ui5_cl_pdf_editor.
    DATA lv_call LIKE temp245->mv_call_classic.
    DATA temp94 TYPE xsdboolean.
    DATA temp95 TYPE xsdboolean.
    DATA temp96 TYPE xsdboolean.
    DATA temp97 TYPE xsdboolean.
    DATA temp98 TYPE xsdboolean.
    DATA temp99 TYPE xsdboolean.
    DATA temp100 TYPE xsdboolean.
    DATA temp101 TYPE xsdboolean.
    " the call for a release before 7.40: no NEW, no VALUE, a work area
    mo_test->event( `CODE` ).
    temp245 ?= mo_test->app( ).
    lv_call = temp245->mv_call_classic.
    temp94 = boolc( lv_call CS `CREATE OBJECT lo_form.` ).
    cl_abap_unit_assert=>assert_true( temp94 ).
    temp95 = boolc( lv_call CS `DATA ls_t_items LIKE LINE OF lo_form->t_items.` ).
    cl_abap_unit_assert=>assert_true( temp95 ).
    temp96 = boolc( lv_call CS `APPEND ls_t_items TO lo_form->t_items.` ).
    cl_abap_unit_assert=>assert_true( temp96 ).
    temp97 = boolc( lv_call CS `NEW ` ).
    cl_abap_unit_assert=>assert_false( temp97 ).
    temp98 = boolc( lv_call CS `VALUE #` ).
    cl_abap_unit_assert=>assert_false( temp98 ).
    temp99 = boolc( lv_call CS `DATA(` ).
    cl_abap_unit_assert=>assert_false( temp99 ).
    temp100 = boolc( mo_test->popup_xml( ) CS `CALL_COPY_CLASSIC` ).
    cl_abap_unit_assert=>assert_true( temp100 ).
    mo_test->event( `CALL_COPY_CLASSIC` ).
    temp101 = boolc( mo_test->response( ) CS `CREATE OBJECT lo_form` ).
    cl_abap_unit_assert=>assert_true( temp101 ).
  ENDMETHOD.

  METHOD draft_is_stored.
    DATA temp102 TYPE xsdboolean.
    DATA temp246 TYPE REF TO z2ui5_cl_pdf_editor.
    DATA lo_app LIKE temp246.
    DATA lo_fresh TYPE REF TO z2ui5_cl_ui5_test.
    DATA temp29 TYPE REF TO z2ui5_cl_pdf_editor.
    DATA temp103 TYPE xsdboolean.
    DATA temp104 TYPE xsdboolean.
    " after a change the class goes into the storage of the browser
    mo_test->event( `ADD_TEXT` ).
    temp102 = boolc( mo_test->response( ) CS `STORE_DATA` ).
    cl_abap_unit_assert=>assert_true( temp102 ).
    temp246 ?= mo_test->app( ).
    lo_app = temp246.
    cl_abap_unit_assert=>assert_equals( exp = lo_app->code( ) act = lo_app->ms_draft-value ).
    cl_abap_unit_assert=>assert_equals( exp = `local` act = lo_app->ms_draft-type ).
    " the first view reads the draft, a view drawn again does not
    CREATE OBJECT temp29 TYPE z2ui5_cl_pdf_editor.
    lo_fresh = z2ui5_cl_ui5_test=>start( temp29 ).
    temp103 = boolc( lo_fresh->view_xml( ) CS `<z2ui5:Storage` ).
    cl_abap_unit_assert=>assert_true( temp103 ).
    temp104 = boolc( mo_test->view_xml( ) CS `<z2ui5:Storage` ).
    cl_abap_unit_assert=>assert_false( temp104 ).
  ENDMETHOD.

  METHOD draft_comes_back.
    " the storage hands the class of the last session over: it is opened
    DATA temp247 TYPE string_table.
    DATA temp249 TYPE string_table.
    CLEAR temp247.
    INSERT a_class( ) INTO TABLE temp247.
    mo_test->event( val   = `DRAFT`
                    t_arg = temp247 ).
    cl_abap_unit_assert=>assert_equals( exp = `PDF Form Editor: zcl_not_here` act = mo_test->model( `/MV_TITLE` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( mo_test->messages( ) ) ).
    " what is no form changes nothing
    CLEAR temp249.
    INSERT `no class at all` INTO TABLE temp249.
    mo_test->event( val   = `DRAFT`
                    t_arg = temp249 ).
    cl_abap_unit_assert=>assert_equals( exp = `PDF Form Editor: zcl_not_here` act = mo_test->model( `/MV_TITLE` ) ).
  ENDMETHOD.

  METHOD text_conditions_and_more.
    " a text printed only with a field filled, with markup, a bookmark
    DATA lv_text TYPE i.
    DATA temp251 TYPE string_table.
    DATA temp30 LIKE LINE OF temp251.
    DATA ls_now1 TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA ls_element TYPE z2ui5_cl_utk_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp31> LIKE LINE OF ls_now1-t_element.
    DATA temp32 LIKE sy-tabix.
    DATA temp105 TYPE xsdboolean.
    DATA temp106 TYPE xsdboolean.
    lv_text = first_of( z2ui5_cl_utk_pdf_form=>cs_type-text ).
    CLEAR temp251.
    temp30 = |{ lv_text - 1 }|.
    INSERT temp30 INTO TABLE temp251.
    mo_test->event( val   = `SELECT`
                    t_arg = temp251 ).
    cl_abap_unit_assert=>assert_equals( exp = `true` act = mo_test->model( `/MS_SHOW/CONDITION` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `true` act = mo_test->model( `/MS_SHOW/MARKUP` ) ).
    mo_test->set_model( path = `/MS_EDIT/CONDITION`
                        val  = ` VBELN ` ).
    mo_test->set_model( path = `/MS_EDIT/MARKUP`
                        val  = abap_true ).
    mo_test->set_model( path = `/MS_EDIT/BOOKMARK`
                        val  = 1 ).
    mo_test->set_model( path = `/MS_EDIT/ALIGN`
                        val  = `J` ).
    mo_test->event( `APPLY` ).
    ls_now1 = form( ).
    temp32 = sy-tabix.
    READ TABLE ls_now1-t_element INDEX lv_text ASSIGNING <temp31>.
    sy-tabix = temp32.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_element = <temp31>.
    cl_abap_unit_assert=>assert_equals( exp = `VBELN` act = ls_element-condition ).
    cl_abap_unit_assert=>assert_true( ls_element-markup ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = ls_element-bookmark ).
    cl_abap_unit_assert=>assert_equals( exp = `J` act = ls_element-align ).
    temp105 = boolc( mo_test->model( |/MT_LIST/{ lv_text - 1 }/INFO| ) CS `if VBELN` ).
    cl_abap_unit_assert=>assert_true( temp105 ).
    cl_abap_unit_assert=>assert_equals( exp = `None` act = mo_test->model( |/MT_LIST/{ lv_text - 1 }/STATE| ) ).

    " a field the class does not have is marked as the placeholders are
    mo_test->set_model( path = `/MS_EDIT/CONDITION`
                        val  = `!NOPE` ).
    mo_test->event( `APPLY` ).
    cl_abap_unit_assert=>assert_equals( exp = `Warning` act = mo_test->model( |/MT_LIST/{ lv_text - 1 }/STATE| ) ).
    temp106 = boolc( mo_test->model( |/MT_LIST/{ lv_text - 1 }/STATUS| ) CS `condition !NOPE` ).
    cl_abap_unit_assert=>assert_true( temp106 ).
    cl_abap_unit_assert=>assert_initial( mo_test->messages( ) ).
  ENDMETHOD.

  METHOD barcode_symbology.
    DATA ls_now2 TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp253> LIKE LINE OF ls_now2-t_element.
    DATA temp254 LIKE sy-tabix.
    DATA temp107 TYPE xsdboolean.
    DATA temp108 TYPE xsdboolean.
    DATA ls_now3 TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp255> LIKE LINE OF ls_now3-t_element.
    DATA temp256 LIKE sy-tabix.
    mo_test->event( `NEW` ).
    mo_test->event( `ADD_BARCODE` ).
    " Code 128 is what a barcode without a symbology is
    cl_abap_unit_assert=>assert_equals( exp = `CODE128` act = mo_test->model( `/MS_EDIT/SYMBOLOGY` ) ).
    mo_test->set_model( path = `/MS_EDIT/SYMBOLOGY`
                        val  = `QR` ).
    mo_test->set_model( path = `/MS_EDIT/TEXT`
                        val  = `https://abap2ui5.github.io` ).
    mo_test->event( `APPLY` ).
    ls_now2 = form( ).
    temp254 = sy-tabix.
    READ TABLE ls_now2-t_element INDEX 1 ASSIGNING <temp253>.
    sy-tabix = temp254.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `QR` act = <temp253>-symbology ).
    temp107 = boolc( mo_test->model( `/MT_LIST/0/INFO` ) CS `QR` ).
    cl_abap_unit_assert=>assert_true( temp107 ).
    cl_abap_unit_assert=>assert_initial( mo_test->messages( ) ).
    temp108 = boolc( mo_test->model( `/MV_PREVIEW` ) CS `data:application/pdf;base64,` ).
    cl_abap_unit_assert=>assert_true( temp108 ).
    mo_test->set_model( path = `/MS_EDIT/SYMBOLOGY`
                        val  = `CODE128` ).
    mo_test->event( `APPLY` ).
    ls_now3 = form( ).
    temp256 = sy-tabix.
    READ TABLE ls_now3-t_element INDEX 1 ASSIGNING <temp255>.
    sy-tabix = temp256.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_initial( <temp255>-symbology ).
  ENDMETHOD.

  METHOD table_sums_and_lines.
    DATA lv_table TYPE i.
    DATA temp257 TYPE string_table.
    DATA temp33 LIKE LINE OF temp257.
    DATA ls_now4 TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA ls_options TYPE z2ui5_cl_utk_pdf_layout=>ty_s_table_options.
    FIELD-SYMBOLS <temp34> LIKE LINE OF ls_now4-t_element.
    DATA temp35 LIKE sy-tabix.
    DATA temp259 TYPE string_table.
    lv_table = first_of( z2ui5_cl_utk_pdf_form=>cs_type-table ).
    CLEAR temp257.
    temp33 = |{ lv_table - 1 }|.
    INSERT temp33 INTO TABLE temp257.
    mo_test->event( val   = `SELECT`
                    t_arg = temp257 ).
    cl_abap_unit_assert=>assert_equals( exp = `GRID` act = mo_test->model( `/MS_EDIT/BORDER` ) ).
    mo_test->set_model( path = `/MS_EDIT/SUM`
                        val  = `lfimg, lfimg posnr` ).
    mo_test->set_model( path = `/MS_EDIT/BORDER`
                        val  = `ROWS` ).
    mo_test->set_model( path = `/MS_EDIT/ZEBRA`
                        val  = `F2F2F2` ).
    mo_test->set_model( path = `/MS_EDIT/CARRY`
                        val  = abap_true ).
    mo_test->event( `APPLY` ).
    ls_now4 = form( ).
    temp35 = sy-tabix.
    READ TABLE ls_now4-t_element INDEX lv_table ASSIGNING <temp34>.
    sy-tabix = temp35.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_options = <temp34>-options.
    CLEAR temp259.
    INSERT `LFIMG` INTO TABLE temp259.
    INSERT `POSNR` INTO TABLE temp259.
    cl_abap_unit_assert=>assert_equals( exp = temp259 act = ls_options-t_sum ).
    cl_abap_unit_assert=>assert_equals( exp = `ROWS` act = ls_options-border ).
    cl_abap_unit_assert=>assert_equals( exp = `F2F2F2` act = ls_options-zebra ).
    cl_abap_unit_assert=>assert_true( ls_options-carry ).
    cl_abap_unit_assert=>assert_equals( exp = `LFIMG, POSNR` act = mo_test->model( `/MS_EDIT/SUM` ) ).
    cl_abap_unit_assert=>assert_initial( mo_test->messages( ) ).
  ENDMETHOD.

  METHOD block_per_row.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp261> LIKE LINE OF ls_form-t_element.
    DATA temp262 LIKE sy-tabix.
    FIELD-SYMBOLS <temp263> LIKE LINE OF ls_form-t_element.
    DATA temp264 LIKE sy-tabix.
    FIELD-SYMBOLS <temp265> LIKE LINE OF ls_form-t_element.
    DATA temp266 LIKE sy-tabix.
    " a block element takes the first table of the class; a text in it
    " names the components of a row
    mo_test->event( `NEW` ).
    mo_test->event( `ADD_REPEAT` ).
    ls_form = form( ).
    temp262 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp261>.
    sy-tabix = temp262.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `REPEAT` act = <temp261>-type ).
    temp264 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp263>.
    sy-tabix = temp264.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `T_ITEMS` act = <temp263>-source ).
    cl_abap_unit_assert=>assert_equals( exp = `true` act = mo_test->model( `/MS_SHOW/ROWS` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `false` act = mo_test->model( `/MS_SHOW/BLOCK` ) ).
    mo_test->event( `ADD_TEXT` ).
    mo_test->set_model( path = `/MS_EDIT/TEXT`
                        val  = `{POSNR} {ARKTX}` ).
    temp266 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp265>.
    sy-tabix = temp266.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    mo_test->set_model( path = `/MS_EDIT/BLOCK`
                        val  = <temp265>-name ).
    mo_test->event( `APPLY` ).
    " the components of the row are no unknown names
    cl_abap_unit_assert=>assert_equals( exp = `None` act = mo_test->model( `/MT_LIST/1/STATE` ) ).
    cl_abap_unit_assert=>assert_initial( mo_test->messages( ) ).
    " a block nobody repeats is
    mo_test->set_model( path = `/MS_EDIT/BLOCK`
                        val  = `NOWHERE` ).
    mo_test->event( `APPLY` ).
    cl_abap_unit_assert=>assert_equals( exp = `Warning` act = mo_test->model( `/MT_LIST/1/STATE` ) ).
  ENDMETHOD.

  METHOD header_footer_areas.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA temp267 TYPE REF TO z2ui5_cl_pdf_editor.
    DATA ls_read TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    mo_test->set_model( path = `/MS_HEAD/HEADER_LEFT`
                        val  = `{NAME}` ).
    mo_test->set_model( path = `/MS_HEAD/FOOTER_RIGHT`
                        val  = `{page} / {pages}` ).
    mo_test->set_model( path = `/MS_HEAD/FIRST_PAGE`
                        val  = abap_true ).
    mo_test->set_model( path = `/MS_HEAD/FIRST_HEADER_CENTER`
                        val  = `Delivery` ).
    mo_test->set_model( path = `/MS_HEAD/SPACE_AFTER`
                        val  = `2` ).
    mo_test->set_model( path = `/MS_HEAD/KEEP_LINES`
                        val  = 2 ).
    mo_test->event( `APPLY` ).
    ls_form = form( ).
    cl_abap_unit_assert=>assert_equals( exp = `{NAME}` act = ls_form-header_area-left ).
    cl_abap_unit_assert=>assert_equals( exp = `{page} / {pages}` act = ls_form-footer_area-right ).
    cl_abap_unit_assert=>assert_true( ls_form-first_page ).
    cl_abap_unit_assert=>assert_equals( exp = `Delivery` act = ls_form-header_first-center ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = ls_form-space_after ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = ls_form-keep_lines ).
    cl_abap_unit_assert=>assert_initial( mo_test->messages( ) ).
    " the export reads them again
    temp267 ?= mo_test->app( ).
    ls_read = z2ui5_cl_utk_pdf_form=>parse( z2ui5_cl_utk_pdf_source=>form_text(
                        temp267->code( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Delivery` act = ls_read-header_first-center ).
  ENDMETHOD.

  METHOD field_with_a_format.
    DATA lv_text TYPE i.
    DATA temp268 TYPE string_table.
    DATA temp36 LIKE LINE OF temp268.
    DATA lv_field TYPE i.
    DATA temp270 TYPE string_table.
    DATA temp37 LIKE LINE OF temp270.
    DATA ls_now5 TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp272> LIKE LINE OF ls_now5-t_element.
    DATA temp273 LIKE sy-tabix.
    lv_text = first_of( z2ui5_cl_utk_pdf_form=>cs_type-text ).
    CLEAR temp268.
    temp36 = |{ lv_text - 1 }|.
    INSERT temp36 INTO TABLE temp268.
    mo_test->event( val   = `SELECT`
                    t_arg = temp268 ).
    mo_test->set_model( path = `/MS_EDIT/TEXT`
                        val  = `Shipped: ` ).
    mo_test->event( `APPLY` ).
    " the format is chosen above the list of the fields
    mo_test->set_model( path = `/MV_TAB`
                        val  = `FIELDS` ).
    mo_test->event( `TAB` ).
    mo_test->set_model( path = `/MV_FIELD_FORMAT`
                        val  = `date` ).
    lv_field = field_index( path = `VBELN`
                                  kind = `VALUE` ).
    CLEAR temp270.
    temp37 = |{ lv_field - 1 }|.
    INSERT temp37 INTO TABLE temp270.
    mo_test->event( val   = `FIELD`
                    t_arg = temp270 ).
    ls_now5 = form( ).
    temp273 = sy-tabix.
    READ TABLE ls_now5-t_element INDEX lv_text ASSIGNING <temp272>.
    sy-tabix = temp273.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Shipped: {VBELN:date}` act = <temp272>-text ).
  ENDMETHOD.

  METHOD background_and_font.
    " a PDF as the background of every page; a file that is none is refused
    DATA lv_letterhead TYPE xstring.
    DATA ls_now6 TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA temp109 TYPE xsdboolean.
    DATA ls_now7 TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA ls_now8 TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA ls_now9 TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    lv_letterhead = z2ui5_cl_utk_pdf_form=>render( z2ui5_cl_utk_pdf_form=>new_form( ) ).
    mo_test->set_model( path = `/MV_UPLOAD`
                        val  = |data:application/pdf;base64,{ z2ui5_cl_utk_util_context=>conv_encode_x_base64( lv_letterhead ) }| ).
    mo_test->set_model( path = `/MV_UPLOAD_NAME`
                        val  = `letterhead.pdf` ).
    mo_test->event( `BACKGROUND_UPLOAD` ).
    cl_abap_unit_assert=>assert_initial( mo_test->messages( ) ).
    ls_now6 = form( ).
    cl_abap_unit_assert=>assert_equals( exp = lv_letterhead act = ls_now6-background ).
    cl_abap_unit_assert=>assert_equals( exp = `true` act = mo_test->model( `/MS_HEAD/HAS_BACKGROUND` ) ).
    temp109 = boolc( mo_test->model( `/MV_PREVIEW` ) CS `data:application/pdf;base64,` ).
    cl_abap_unit_assert=>assert_true( temp109 ).

    mo_test->set_model( path = `/MV_UPLOAD`
                        val  = `data:font/ttf;base64,AAEC` ).
    mo_test->set_model( path = `/MV_UPLOAD_NAME`
                        val  = `broken.ttf` ).
    mo_test->event( `FONT_UPLOAD` ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( mo_test->messages( ) ) ).
    ls_now7 = form( ).
    cl_abap_unit_assert=>assert_initial( ls_now7-fallback_font ).

    mo_test->event( `BACKGROUND_CLEAR` ).
    ls_now8 = form( ).
    cl_abap_unit_assert=>assert_initial( ls_now8-background ).
    " and what is not on screen survives a roundtrip of something else
    mo_test->event( `APPLY` ).
    ls_now9 = form( ).
    cl_abap_unit_assert=>assert_initial( ls_now9-background ).
  ENDMETHOD.

  METHOD archive_and_e_invoice.
    DATA ls_now10 TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA temp110 TYPE xsdboolean.
    DATA temp111 TYPE xsdboolean.
    " PDF/A without a font of its own is refused when it prints, and the
    " export shows how an e-invoice is attached
    mo_test->set_model( path = `/MS_HEAD/PDFA`
                        val  = abap_true ).
    mo_test->event( `APPLY` ).
    ls_now10 = form( ).
    cl_abap_unit_assert=>assert_true( ls_now10-pdfa ).
    mo_test->event( `CODE` ).
    temp110 = boolc( mo_test->model( `/MV_CALL` ) CS `attach_invoice( lv_invoice_xml )` ).
    cl_abap_unit_assert=>assert_true( temp110 ).
    temp111 = boolc( mo_test->model( `/MV_CALL_CLASSIC` ) CS `attach_invoice` ).
    cl_abap_unit_assert=>assert_false( temp111 ).
  ENDMETHOD.

  METHOD canvas_symbology_and_block.
    " what the canvas draws a QR code and a block with, and what it moves
    DATA temp274 TYPE string_table.
    DATA lv_row TYPE i.
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA ls_barcode TYPE z2ui5_cl_utk_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp38> LIKE LINE OF ls_form-t_element.
    DATA temp39 LIKE sy-tabix.
    CLEAR temp274.
    INSERT `DELIVERY_CANVAS` INTO TABLE temp274.
    mo_test->event( val   = `SAMPLE`
                    t_arg = temp274 ).
    mo_test->event( `ADD_BARCODE` ).
    mo_test->set_model( path = `/MS_EDIT/SYMBOLOGY`
                        val  = `QR` ).
    mo_test->set_model( path = `/MS_EDIT/BLOCK`
                        val  = `ROW` ).
    mo_test->set_model( path = `/MS_EDIT/ANGLE`
                        val  = `30` ).
    mo_test->event( `APPLY` ).
    lv_row = first_of( z2ui5_cl_utk_pdf_form=>cs_type-barcode ) - 1.
    cl_abap_unit_assert=>assert_equals( exp = `QR` act = mo_test->model( |/MT_DESIGN/{ lv_row }/SYMBOLOGY| ) ).
    cl_abap_unit_assert=>assert_equals( exp = `ROW` act = mo_test->model( |/MT_DESIGN/{ lv_row }/BLOCK| ) ).
    cl_abap_unit_assert=>assert_equals( exp = `30.00` act = mo_test->model( |/MT_DESIGN/{ lv_row }/ANGLE| ) ).

    " moved on the canvas: the place changes, the symbology stays
    mo_test->set_model( path = |/MT_DESIGN/{ lv_row }/X|
                        val  = `120` ).
    mo_test->event( `DESIGN` ).
    ls_form = form( ).
    temp39 = sy-tabix.
    READ TABLE ls_form-t_element INDEX lv_row + 1 ASSIGNING <temp38>.
    sy-tabix = temp39.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_barcode = <temp38>.
    cl_abap_unit_assert=>assert_equals( exp = 120 act = ls_barcode-x ).
    cl_abap_unit_assert=>assert_equals( exp = `QR` act = ls_barcode-symbology ).
    cl_abap_unit_assert=>assert_equals( exp = `ROW` act = ls_barcode-block ).
    cl_abap_unit_assert=>assert_equals( exp = 30 act = ls_barcode-angle ).
  ENDMETHOD.

ENDCLASS.
