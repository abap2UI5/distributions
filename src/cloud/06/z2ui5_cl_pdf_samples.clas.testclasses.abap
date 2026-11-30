CLASS ltcl_samples DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS eighteen_samples        FOR TESTING.
    METHODS what_a_form_can_do      FOR TESTING.
    METHODS sales_and_finance       FOR TESTING.
    METHODS logistics_scan          FOR TESTING.
    METHODS barcode_per_row         FOR TESTING.
    METHODS every_sample_is_a_class FOR TESTING.
    METHODS every_form_fits_its_class FOR TESTING.
    METHODS every_sample_prints     FOR TESTING.
    METHODS unknown_is_the_first    FOR TESTING.

ENDCLASS.

CLASS ltcl_samples IMPLEMENTATION.

  METHOD eighteen_samples.
    DATA lt_sample TYPE z2ui5_cl_pdf_samples=>ty_t_sample.
    DATA ls_sample LIKE LINE OF lt_sample.
      DATA temp1 TYPE xsdboolean.
    DATA ls_flow TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA ls_drawn TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    lt_sample = z2ui5_cl_pdf_samples=>list( ).
    cl_abap_unit_assert=>assert_equals( exp = 18 act = lines( lt_sample ) ).
    LOOP AT lt_sample INTO ls_sample.
      cl_abap_unit_assert=>assert_not_initial( ls_sample-id ).
      cl_abap_unit_assert=>assert_not_initial( ls_sample-title ).
      cl_abap_unit_assert=>assert_not_initial( ls_sample-info ).
      temp1 = boolc( `,Sales,Finance,Logistics,Office,` CS |,{ ls_sample-group },| ).
      cl_abap_unit_assert=>assert_true( act = temp1
                                        msg = ls_sample-group ).
    ENDLOOP.
    " two layouts: forms that flow and forms that are drawn
    ls_flow = z2ui5_cl_pdf_samples=>form( z2ui5_cl_pdf_samples=>cs_id-delivery ).
    ls_drawn = z2ui5_cl_pdf_samples=>form( z2ui5_cl_pdf_samples=>cs_id-invoice ).
    cl_abap_unit_assert=>assert_false( ls_flow-absolute ).
    cl_abap_unit_assert=>assert_true( ls_drawn-absolute ).
  ENDMETHOD.

  METHOD sales_and_finance.
    " the groups follow each other in the menu, each sample once
    DATA lt_group TYPE string_table.
    DATA temp1 TYPE z2ui5_cl_pdf_samples=>ty_t_sample.
    DATA ls_sample LIKE LINE OF temp1.
      FIELD-SYMBOLS <temp2> LIKE LINE OF lt_group.
      DATA temp3 LIKE sy-tabix.
        DATA temp8 TYPE xsdboolean.
        DATA temp11 LIKE sy-subrc.
        DATA temp12 LIKE sy-subrc.
        DATA temp13 LIKE sy-tabix.
    DATA temp4 TYPE string_table.
    DATA ls_dunning TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA ls_items TYPE z2ui5_cl_utk_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp1> LIKE LINE OF ls_dunning-t_element.
    DATA temp2 LIKE sy-tabix.
    DATA ls_due TYPE z2ui5_cl_utk_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp3> LIKE LINE OF ls_dunning-t_element.
    DATA temp5 LIKE sy-tabix.
    DATA temp9 TYPE xsdboolean.
    DATA ls_order TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA ls_barcode TYPE z2ui5_cl_utk_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp6> LIKE LINE OF ls_order-t_element.
    DATA temp7 LIKE sy-tabix.
    DATA temp6 TYPE z2ui5_cl_pdf_samples=>ty_t_sample.
      DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
      DATA temp10 TYPE xsdboolean.
      DATA temp14 LIKE sy-subrc.
    temp1 = z2ui5_cl_pdf_samples=>list( ).
    LOOP AT temp1 INTO ls_sample.
      IF NOT ( lt_group IS INITIAL ).
        temp3 = sy-tabix.
        READ TABLE lt_group INDEX lines( lt_group ) ASSIGNING <temp2>.
        sy-tabix = temp3.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
      ENDIF.
      IF lt_group IS INITIAL OR <temp2> <> ls_sample-group.
        temp12 = sy-subrc.
        temp13 = sy-tabix.
        READ TABLE lt_group WITH KEY table_line = ls_sample-group TRANSPORTING NO FIELDS.
        temp11 = sy-subrc.
        sy-subrc = temp12.
        sy-tabix = temp13.
        temp8 = boolc( temp11 = 0 ).
        cl_abap_unit_assert=>assert_false( act = temp8
                                           msg = ls_sample-group ).
        INSERT ls_sample-group INTO TABLE lt_group.
      ENDIF.
    ENDLOOP.
    CLEAR temp4.
    INSERT `Sales` INTO TABLE temp4.
    INSERT `Finance` INTO TABLE temp4.
    INSERT `Logistics` INTO TABLE temp4.
    INSERT `Office` INTO TABLE temp4.
    cl_abap_unit_assert=>assert_equals(
        exp = temp4
        act = lt_group ).

    " a dunning letter lists the overdue items and says what is due; the
    " order confirmation carries the barcode of the order
    ls_dunning = z2ui5_cl_pdf_samples=>form( z2ui5_cl_pdf_samples=>cs_id-dunning ).
    temp2 = sy-tabix.
    READ TABLE ls_dunning-t_element WITH KEY name = `Overdue items` ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_items = <temp1>.
    temp5 = sy-tabix.
    READ TABLE ls_dunning-t_element WITH KEY name = `Total due` ASSIGNING <temp3>.
    sy-tabix = temp5.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_due = <temp3>.
    cl_abap_unit_assert=>assert_equals( exp = `T_ITEMS`
                                        act = ls_items-source ).
    temp9 = boolc( ls_due-text CS `{TOTAL_DUE}` ).
    cl_abap_unit_assert=>assert_true( temp9 ).
    ls_order = z2ui5_cl_pdf_samples=>form( z2ui5_cl_pdf_samples=>cs_id-order_confirm ).
    temp7 = sy-tabix.
    READ TABLE ls_order-t_element WITH KEY type = z2ui5_cl_utk_pdf_form=>cs_type-barcode ASSIGNING <temp6>.
    sy-tabix = temp7.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_barcode = <temp6>.
    cl_abap_unit_assert=>assert_equals( exp = `{VBELN}`
                                        act = ls_barcode-text ).
    " every sample of sales and finance carries the logo
    temp6 = z2ui5_cl_pdf_samples=>list( ).
    LOOP AT temp6 INTO ls_sample
         WHERE group = z2ui5_cl_pdf_samples=>cs_group-sales OR group = z2ui5_cl_pdf_samples=>cs_group-finance.
      IF ls_sample-id CP `DELIVERY*`.
        CONTINUE.
      ENDIF.
      " as an element, or in the header of the first page
      ls_form = z2ui5_cl_pdf_samples=>form( ls_sample-id ).
      READ TABLE ls_form-t_element WITH KEY name = `Logo` TRANSPORTING NO FIELDS.
      temp14 = sy-subrc.
      temp10 = boolc( temp14 = 0 OR ls_form-header_first-image IS NOT INITIAL ).
      cl_abap_unit_assert=>assert_true( act = temp10
                                        msg = ls_sample-id ).
    ENDLOOP.
  ENDMETHOD.

  METHOD barcode_per_row.
    " the goods receipt: the handling unit and its bin of every row as a
    " barcode to scan, the bars drawn in the printout
    DATA ls_form    TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA ls_element TYPE z2ui5_cl_utk_pdf_form=>ty_s_element.
    DATA ls_column  TYPE z2ui5_cl_utk_pdf_form=>ty_s_column.
    DATA lv_symbols TYPE string.
    DATA lr_data    TYPE REF TO data.
    DATA lv_content TYPE string.
    DATA lv_bars    TYPE i.
    FIELD-SYMBOLS <data>    TYPE data.
    FIELD-SYMBOLS <element> LIKE LINE OF ls_form-t_element.
    FIELD-SYMBOLS <column>  LIKE LINE OF <element>-t_column.

    ls_form = z2ui5_cl_pdf_samples=>form( z2ui5_cl_pdf_samples=>cs_id-goods_receipt ).
    READ TABLE ls_form-t_element WITH KEY type = z2ui5_cl_utk_pdf_form=>cs_type-table INTO ls_element.
    cl_abap_unit_assert=>assert_subrc( ).
    LOOP AT ls_element-t_column INTO ls_column WHERE symbology IS NOT INITIAL.
      lv_symbols = lv_symbols && ls_column-name && ` `.
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals( exp = `HU TO_BIN ` act = lv_symbols ).

    lr_data = z2ui5_cl_utk_pdf_source=>sample_data(
                  z2ui5_cl_pdf_samples=>definition( z2ui5_cl_pdf_samples=>cs_id-goods_receipt ) ).
    ASSIGN lr_data->* TO <data>.
    lv_content = z2ui5_cl_utk_pdf_form=>build( val  = ls_form
                                               data = <data> )->page( 1 )->content( ).
    lv_bars = count( val = lv_content
                     sub = ` re f` ).

    " the same table with texts: only the bars of the receipt are left
    LOOP AT ls_form-t_element ASSIGNING <element> WHERE type = z2ui5_cl_utk_pdf_form=>cs_type-table.
      LOOP AT <element>-t_column ASSIGNING <column>.
        CLEAR <column>-symbology.
      ENDLOOP.
    ENDLOOP.
    lv_content = z2ui5_cl_utk_pdf_form=>build( val  = ls_form
                                               data = <data> )->page( 1 )->content( ).
    cl_abap_unit_assert=>assert_true( boolc( lv_bars > count( val = lv_content
                                                              sub = ` re f` ) ) ).
  ENDMETHOD.

  METHOD logistics_scan.
    " the documents of a warehouse carry barcodes - the pallet label GS1
    " data, its SSCC last - and the logo, as bytes of a PNG
    DATA lv_barcodes TYPE i.
    DATA temp7 TYPE z2ui5_cl_pdf_samples=>ty_t_sample.
    DATA ls_sample LIKE LINE OF temp7.
      DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
      DATA temp11 TYPE xsdboolean.
      DATA temp15 LIKE sy-subrc.
      DATA temp16 LIKE sy-subrc.
      DATA temp17 LIKE sy-tabix.
      DATA temp12 TYPE xsdboolean.
      DATA temp18 LIKE sy-subrc.
      DATA temp19 LIKE sy-subrc.
      DATA temp20 LIKE sy-tabix.
    DATA temp13 TYPE xsdboolean.
    DATA ls_label TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA ls_last TYPE z2ui5_cl_utk_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp8> LIKE LINE OF ls_label-t_element.
    DATA temp9 LIKE sy-tabix.
    DATA lv_logo TYPE xstring.
    DATA lo_logo TYPE REF TO z2ui5_cl_utk_pdf_image.
    temp7 = z2ui5_cl_pdf_samples=>list( ).
    LOOP AT temp7 INTO ls_sample WHERE group = `Logistics`.
      ls_form = z2ui5_cl_pdf_samples=>form( ls_sample-id ).
      temp16 = sy-subrc.
      temp17 = sy-tabix.
      READ TABLE ls_form-t_element WITH KEY type = z2ui5_cl_utk_pdf_form=>cs_type-barcode TRANSPORTING NO FIELDS.
      temp15 = sy-subrc.
      sy-subrc = temp16.
      sy-tabix = temp17.
      temp11 = boolc( temp15 = 0 ).
      cl_abap_unit_assert=>assert_true(
          act = temp11
          msg = ls_sample-id ).
      temp19 = sy-subrc.
      temp20 = sy-tabix.
      READ TABLE ls_form-t_element WITH KEY type = z2ui5_cl_utk_pdf_form=>cs_type-image TRANSPORTING NO FIELDS.
      temp18 = sy-subrc.
      sy-subrc = temp19.
      sy-tabix = temp20.
      temp12 = boolc( temp18 = 0 ).
      cl_abap_unit_assert=>assert_true(
          act = temp12
          msg = ls_sample-id ).
      LOOP AT ls_form-t_element TRANSPORTING NO FIELDS WHERE type = z2ui5_cl_utk_pdf_form=>cs_type-barcode.
        lv_barcodes = lv_barcodes + 1.
      ENDLOOP.
    ENDLOOP.
    temp13 = boolc( lv_barcodes >= 6 ).
    cl_abap_unit_assert=>assert_true( temp13 ).

    ls_label = z2ui5_cl_pdf_samples=>form( z2ui5_cl_pdf_samples=>cs_id-pallet_label ).
    temp9 = sy-tabix.
    READ TABLE ls_label-t_element INDEX lines( ls_label-t_element ) ASSIGNING <temp8>.
    sy-tabix = temp9.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_last = <temp8>.
    cl_abap_unit_assert=>assert_equals( exp = `(00){SSCC}`
                                        act = ls_last-text ).
    cl_abap_unit_assert=>assert_equals( exp = `A5`
                                        act = ls_label-format ).

    lv_logo = z2ui5_cl_pdf_samples=>logo( ).
    cl_abap_unit_assert=>assert_equals( exp = `89504E47`
                                        act = |{ lv_logo(4) }| ).
    CREATE OBJECT lo_logo TYPE z2ui5_cl_utk_pdf_image EXPORTING content = lv_logo resource = `Im1`.
    cl_abap_unit_assert=>assert_equals( exp = 160
                                        act = lo_logo->width( ) ).
  ENDMETHOD.

  METHOD every_sample_is_a_class.
    " a definition somebody can maintain: a class with the interface of a
    " form and fields, each sample its own
    DATA lt_name TYPE string_table.
    DATA temp8 TYPE z2ui5_cl_pdf_samples=>ty_t_sample.
    DATA ls_sample LIKE LINE OF temp8.
      DATA lv_definition TYPE string.
      DATA lv_name TYPE string.
      DATA temp14 TYPE xsdboolean.
      DATA temp21 LIKE sy-subrc.
      DATA lv_line_feed TYPE string.
      TYPES temp1 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_line TYPE temp1.
      DATA lv_line LIKE LINE OF lt_line.
        DATA temp15 TYPE xsdboolean.
    temp8 = z2ui5_cl_pdf_samples=>list( ).
    LOOP AT temp8 INTO ls_sample.
      lv_definition = z2ui5_cl_pdf_samples=>definition( ls_sample-id ).
      lv_name = z2ui5_cl_utk_pdf_source=>class_name( lv_definition ).
      cl_abap_unit_assert=>assert_not_initial( act = lv_name
                                               msg = ls_sample-id ).
      READ TABLE lt_name WITH KEY table_line = lv_name TRANSPORTING NO FIELDS.
      temp21 = sy-subrc.
      temp14 = boolc( temp21 = 0 ).
      cl_abap_unit_assert=>assert_false( act = temp14
                                         msg = lv_name ).
      INSERT lv_name INTO TABLE lt_name.
      cl_abap_unit_assert=>assert_true( act = z2ui5_cl_utk_pdf_source=>has_interface( lv_definition )
                                        msg = ls_sample-id ).
      cl_abap_unit_assert=>assert_not_initial( act = z2ui5_cl_utk_pdf_source=>fields( lv_definition )
                                               msg = ls_sample-id ).
      cl_abap_unit_assert=>assert_equals( exp = lv_definition
                                          act = z2ui5_cl_utk_pdf_source=>definition( lv_definition )
                                          msg = ls_sample-id ).
      " nothing the check of a definition has to say about it
      cl_abap_unit_assert=>assert_initial( act = z2ui5_cl_utk_pdf_source=>check( lv_definition )
                                           msg = ls_sample-id ).
      " no line a source could not hold, nothing a system would trim
      lv_line_feed = |\n|.
      SPLIT lv_definition AT lv_line_feed INTO TABLE lt_line.
      LOOP AT lt_line INTO lv_line.
        temp15 = boolc( strlen( lv_line ) <= 100 ).
        cl_abap_unit_assert=>assert_true( act = temp15
                                          msg = lv_line ).
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD every_form_fits_its_class.
    " what a form names, its class declares: every placeholder a value,
    " every table a table, every column a column of it
    DATA temp9 TYPE z2ui5_cl_pdf_samples=>ty_t_sample.
    DATA ls_sample LIKE LINE OF temp9.
      DATA lv_definition TYPE string.
      DATA lt_field TYPE z2ui5_cl_utk_pdf_form=>ty_t_field.
      DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
      DATA lr_data TYPE REF TO data.
      FIELD-SYMBOLS <data> TYPE data.
      DATA temp10 TYPE string_table.
      DATA lt_text LIKE temp10.
      FIELD-SYMBOLS <element> LIKE LINE OF ls_form-t_element.
        DATA lv_source TYPE string.
        DATA temp16 TYPE xsdboolean.
        DATA temp22 LIKE sy-subrc.
        FIELD-SYMBOLS <column> LIKE LINE OF <element>-t_column.
          DATA temp12 TYPE string.
          DATA temp17 TYPE xsdboolean.
          DATA temp23 LIKE sy-subrc.
      DATA lv_text LIKE LINE OF lt_text.
        DATA lv_resolved TYPE string.
        DATA temp18 TYPE xsdboolean.
    temp9 = z2ui5_cl_pdf_samples=>list( ).
    LOOP AT temp9 INTO ls_sample.
      lv_definition = z2ui5_cl_pdf_samples=>definition( ls_sample-id ).
      lt_field = z2ui5_cl_utk_pdf_source=>fields( lv_definition ).
      ls_form = z2ui5_cl_pdf_samples=>form( ls_sample-id ).
      lr_data = z2ui5_cl_utk_pdf_source=>sample_data( lv_definition ).
      cl_abap_unit_assert=>assert_bound( act = lr_data
                                         msg = ls_sample-id ).
      ASSIGN lr_data->* TO <data>.


      CLEAR temp10.
      INSERT ls_form-header INTO TABLE temp10.
      INSERT ls_form-footer INTO TABLE temp10.
      lt_text = temp10.
      LOOP AT ls_form-t_element ASSIGNING <element>.
        " a block names the components of a row: check( ) judges it
        IF <element>-block IS NOT INITIAL.
          CONTINUE.
        ENDIF.
        INSERT <element>-text INTO TABLE lt_text.
        IF <element>-type <> z2ui5_cl_utk_pdf_form=>cs_type-table.
          CONTINUE.
        ENDIF.
        lv_source = to_upper( <element>-source ).
        READ TABLE lt_field WITH KEY path = lv_source kind = z2ui5_cl_utk_pdf_form=>cs_field_kind-table TRANSPORTING NO FIELDS.
        temp22 = sy-subrc.
        temp16 = boolc( temp22 = 0 ).
        cl_abap_unit_assert=>assert_true(
            act = temp16
            msg = |{ ls_sample-id }: { lv_source }| ).
        LOOP AT <element>-t_column ASSIGNING <column>.
          temp12 = to_upper( <column>-name ).
          READ TABLE lt_field WITH KEY path = temp12 kind = z2ui5_cl_utk_pdf_form=>cs_field_kind-column parent = lv_source TRANSPORTING NO FIELDS.
          temp23 = sy-subrc.
          temp17 = boolc( temp23 = 0 ).
          cl_abap_unit_assert=>assert_true(
              act = temp17
              msg = |{ ls_sample-id }: { lv_source }-{ <column>-name }| ).
        ENDLOOP.
      ENDLOOP.

      " nothing the form names that the class does not declare
      cl_abap_unit_assert=>assert_initial( act = z2ui5_cl_utk_pdf_form=>check( val  = ls_form
                                                                          data = <data> )
                                           msg = ls_sample-id ).

      " a placeholder that is no field stays as it is written
      LOOP AT lt_text INTO lv_text.
        lv_resolved = z2ui5_cl_utk_pdf_form=>resolve( val  = lv_text
                                                        data = <data> ).
        lv_resolved = replace( val = lv_resolved sub = `{page}` with = `` occ = 0 ).
        lv_resolved = replace( val = lv_resolved sub = `{pages}` with = `` occ = 0 ).
        temp18 = boolc( lv_resolved CS `{` ).
        cl_abap_unit_assert=>assert_false( act = temp18
                                           msg = |{ ls_sample-id }: { lv_resolved }| ).
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD every_sample_prints.
    " with the sample values of its class, on one page, and its text reads
    " as the form again
    DATA temp13 TYPE z2ui5_cl_pdf_samples=>ty_t_sample.
    DATA ls_sample LIKE LINE OF temp13.
      DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
      DATA lr_data TYPE REF TO data.
      FIELD-SYMBOLS <data> TYPE data.
      DATA lo_pdf TYPE REF TO z2ui5_cl_utk_pdf.
      DATA lv_file TYPE xstring.
    temp13 = z2ui5_cl_pdf_samples=>list( ).
    LOOP AT temp13 INTO ls_sample.
      ls_form = z2ui5_cl_pdf_samples=>form( ls_sample-id ).
      lr_data = z2ui5_cl_utk_pdf_source=>sample_data( z2ui5_cl_pdf_samples=>definition( ls_sample-id ) ).
      ASSIGN lr_data->* TO <data>.
      lo_pdf = z2ui5_cl_utk_pdf_form=>build( val  = ls_form
                                               data = <data> ).
      cl_abap_unit_assert=>assert_equals( exp = 1
                                          act = lo_pdf->page_count( )
                                          msg = ls_sample-id ).
      lv_file = lo_pdf->render( ).
      cl_abap_unit_assert=>assert_equals( exp = `255044462D`
                                          act = |{ lv_file(5) }|
                                          msg = ls_sample-id ).
      cl_abap_unit_assert=>assert_equals(
          exp = ls_form
          act = z2ui5_cl_utk_pdf_form=>parse( z2ui5_cl_utk_pdf_form=>stringify( ls_form ) )
          msg = ls_sample-id ).
    ENDLOOP.
  ENDMETHOD.

  METHOD what_a_form_can_do.
    " an invoice adds up per order and in total, over a page break, with
    " areas of three parts on every page and a first page of its own
    DATA ls_invoice TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA ls_items TYPE z2ui5_cl_utk_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp10> LIKE LINE OF ls_invoice-t_element.
    DATA temp11 LIKE sy-tabix.
    DATA temp14 TYPE string_table.
    DATA temp20 TYPE xsdboolean.
    DATA ls_discount TYPE z2ui5_cl_utk_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp12> LIKE LINE OF ls_invoice-t_element.
    DATA temp13 LIKE sy-tabix.
    DATA ls_parcel TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA temp21 TYPE xsdboolean.
    DATA temp24 LIKE sy-subrc.
    DATA temp25 LIKE sy-subrc.
    DATA temp26 LIKE sy-tabix.
    DATA temp22 TYPE xsdboolean.
    DATA temp27 LIKE sy-subrc.
    DATA temp28 LIKE sy-subrc.
    DATA temp29 LIKE sy-tabix.
    DATA temp23 TYPE xsdboolean.
    DATA temp30 LIKE sy-subrc.
    DATA temp31 LIKE sy-subrc.
    DATA temp32 LIKE sy-tabix.
    DATA ls_fragile TYPE z2ui5_cl_utk_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp14> LIKE LINE OF ls_parcel-t_element.
    DATA temp15 LIKE sy-tabix.
    DATA ls_packing TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA ls_repeat TYPE z2ui5_cl_utk_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp16> LIKE LINE OF ls_packing-t_element.
    DATA temp17 LIKE sy-tabix.
    DATA lv_in_block TYPE i.
    DATA ls_letter TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA ls_body TYPE z2ui5_cl_utk_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp18> LIKE LINE OF ls_letter-t_element.
    DATA temp19 LIKE sy-tabix.
    ls_invoice = z2ui5_cl_pdf_samples=>form( z2ui5_cl_pdf_samples=>cs_id-invoice_totals ).
    temp11 = sy-tabix.
    READ TABLE ls_invoice-t_element WITH KEY name = `Items` ASSIGNING <temp10>.
    sy-tabix = temp11.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_items = <temp10>.
    CLEAR temp14.
    INSERT `NETWR` INTO TABLE temp14.
    cl_abap_unit_assert=>assert_equals( exp = temp14 act = ls_items-options-t_sum ).
    cl_abap_unit_assert=>assert_equals( exp = `AUBEL` act = ls_items-options-group ).
    cl_abap_unit_assert=>assert_true( ls_items-options-carry ).
    cl_abap_unit_assert=>assert_true( ls_invoice-first_page ).
    temp20 = boolc( ls_invoice-footer_area-right CS `{pages}` ).
    cl_abap_unit_assert=>assert_true( temp20 ).
    temp13 = sy-tabix.
    READ TABLE ls_invoice-t_element WITH KEY name = `Discount` ASSIGNING <temp12>.
    sy-tabix = temp13.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_discount = <temp12>.
    cl_abap_unit_assert=>assert_equals( exp = `DISCOUNT` act = ls_discount-condition ).

    " a parcel: the three symbologies besides Code 128, and a turned
    " warning that is there only when it applies
    ls_parcel = z2ui5_cl_pdf_samples=>form( z2ui5_cl_pdf_samples=>cs_id-shipping_label ).
    temp25 = sy-subrc.
    temp26 = sy-tabix.
    READ TABLE ls_parcel-t_element WITH KEY symbology = `QR` TRANSPORTING NO FIELDS.
    temp24 = sy-subrc.
    sy-subrc = temp25.
    sy-tabix = temp26.
    temp21 = boolc( temp24 = 0 ).
    cl_abap_unit_assert=>assert_true( temp21 ).
    temp28 = sy-subrc.
    temp29 = sy-tabix.
    READ TABLE ls_parcel-t_element WITH KEY symbology = `DATAMATRIX` TRANSPORTING NO FIELDS.
    temp27 = sy-subrc.
    sy-subrc = temp28.
    sy-tabix = temp29.
    temp22 = boolc( temp27 = 0 ).
    cl_abap_unit_assert=>assert_true( temp22 ).
    temp31 = sy-subrc.
    temp32 = sy-tabix.
    READ TABLE ls_parcel-t_element WITH KEY symbology = `EAN13` TRANSPORTING NO FIELDS.
    temp30 = sy-subrc.
    sy-subrc = temp31.
    sy-tabix = temp32.
    temp23 = boolc( temp30 = 0 ).
    cl_abap_unit_assert=>assert_true( temp23 ).
    temp15 = sy-tabix.
    READ TABLE ls_parcel-t_element WITH KEY name = `Fragile` ASSIGNING <temp14>.
    sy-tabix = temp15.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_fragile = <temp14>.
    cl_abap_unit_assert=>assert_equals( exp = 90 act = ls_fragile-angle ).
    cl_abap_unit_assert=>assert_equals( exp = `FRAGILE` act = ls_fragile-condition ).

    " a packing list: a block per package
    ls_packing = z2ui5_cl_pdf_samples=>form( z2ui5_cl_pdf_samples=>cs_id-packing_list ).
    temp17 = sy-tabix.
    READ TABLE ls_packing-t_element WITH KEY type = z2ui5_cl_utk_pdf_form=>cs_type-repeat ASSIGNING <temp16>.
    sy-tabix = temp17.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_repeat = <temp16>.
    cl_abap_unit_assert=>assert_equals( exp = `T_PACKAGES` act = ls_repeat-source ).
    lv_in_block = 0.
    LOOP AT ls_packing-t_element TRANSPORTING NO FIELDS WHERE block = ls_repeat-name.
      lv_in_block = lv_in_block + 1.
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals( exp = 4 act = lv_in_block ).

    " a letter on its paper - a PDF -, with markup and justified paragraphs
    ls_letter = z2ui5_cl_pdf_samples=>form( z2ui5_cl_pdf_samples=>cs_id-letterhead ).
    cl_abap_unit_assert=>assert_equals( exp = `255044462D` act = |{ ls_letter-background(5) }| ).
    temp19 = sy-tabix.
    READ TABLE ls_letter-t_element WITH KEY name = `Body` ASSIGNING <temp18>.
    sy-tabix = temp19.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_body = <temp18>.
    cl_abap_unit_assert=>assert_true( ls_body-markup ).
    cl_abap_unit_assert=>assert_equals( exp = `J` act = ls_body-align ).
  ENDMETHOD.

  METHOD unknown_is_the_first.
    cl_abap_unit_assert=>assert_equals( exp = z2ui5_cl_pdf_samples=>definition( z2ui5_cl_pdf_samples=>cs_id-delivery )
                                        act = z2ui5_cl_pdf_samples=>definition( `no such sample` ) ).
    cl_abap_unit_assert=>assert_equals( exp = z2ui5_cl_pdf_samples=>form( z2ui5_cl_pdf_samples=>cs_id-delivery )
                                        act = z2ui5_cl_pdf_samples=>form( `` ) ).
    " lower case is the same sample
    cl_abap_unit_assert=>assert_equals( exp = z2ui5_cl_pdf_samples=>form( z2ui5_cl_pdf_samples=>cs_id-letter )
                                        act = z2ui5_cl_pdf_samples=>form( `letter` ) ).
  ENDMETHOD.

ENDCLASS.
