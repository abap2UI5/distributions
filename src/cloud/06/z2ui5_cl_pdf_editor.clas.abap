CLASS z2ui5_cl_pdf_editor DEFINITION PUBLIC.

  PUBLIC SECTION.

    " The editor of a PDF form (z2ui5_cl_utk_pdf_form=>ty_s_form): the elements
    " of the form on the left, the properties of the selected one in the
    " middle, the printout on the right. Every change renders the form
    " again. A form that names a data class (z2ui5_if_utk_pdf_data) is printed
    " with the sample values of that class, and its fields are offered for
    " a click; without one the placeholders show.
    "
    " A form with the absolute layout (z2ui5_cl_utk_pdf_form=>ty_s_form-absolute)
    " is drawn instead: the third pane is then a canvas, the control
    " z2ui5_cci.cc.PdfDesigner of abap2UI5-addons/custom-controls, on which
    " the elements are moved and resized
    " with the mouse. The canvas works on mt_design, the elements as flat
    " rows; whatever it changed is taken over before an event is handled.
    "
    " A form is a class: one that implements z2ui5_if_utk_pdf_data, with the
    " data as its public attributes and the form as the text its method
    " get( ) returns. The editor works on its source, like a playground:
    "
    " - the definition part of the class is in a code editor on the left,
    "   and is the model: the fields a form can name are read from its
    "   declarations, and the preview prints with sample values for them.
    "   The class need not exist anywhere
    " - Samples starts from one of the forms of z2ui5_cl_pdf_samples,
    "   Import from the source of a class somebody pastes
    " - Export shows the whole class - the definition as it is, and an
    "   implementation with the form in get( ) - and the statements that
    "   print it: z2ui5_cl_utk_pdf_form=>print( NEW zcl_my_form( ) ).
    "
    " Nothing is stored on the system: a form leaves the editor as source
    " and comes back as source. The browser keeps a draft - the class as
    " Export would show it - and the editor takes it up again when it starts.

    INTERFACES z2ui5_if_app.

    " a length in mm or a size in points is written out as the packed number
    " z2ui5_cl_utk_pdf_form=>ty_length is, so that it reads as a number where
    " the view binds it

    TYPES:
      BEGIN OF ty_s_head,
        name          TYPE string,
        title         TYPE string,
        format        TYPE string,
        orientation   TYPE string,
        margin_left   TYPE p LENGTH 8 DECIMALS 2,
        margin_top    TYPE p LENGTH 8 DECIMALS 2,
        margin_right  TYPE p LENGTH 8 DECIMALS 2,
        margin_bottom TYPE p LENGTH 8 DECIMALS 2,
        header        TYPE string,
        footer        TYPE string,
        data_class    TYPE string,
        absolute      TYPE abap_bool,
        "! the three parts of the header and footer areas, and of those of the
        "! first page (first_page)
        header_left   TYPE string,
        header_center TYPE string,
        header_right  TYPE string,
        footer_left   TYPE string,
        footer_center TYPE string,
        footer_right  TYPE string,
        first_page    TYPE abap_bool,
        first_header_left   TYPE string,
        first_header_center TYPE string,
        first_header_right  TYPE string,
        first_footer_left   TYPE string,
        first_footer_center TYPE string,
        first_footer_right  TYPE string,
        "! the space around a paragraph of the flow, in mm, and the lines of
        "! a paragraph kept together at a page break
        space_before  TYPE p LENGTH 8 DECIMALS 2,
        space_after   TYPE p LENGTH 8 DECIMALS 2,
        keep_lines    TYPE i,
        pdfa          TYPE abap_bool,
        "! what the form carries besides its elements, as the editor says it
        font_info       TYPE string,
        background_info TYPE string,
        has_font        TYPE abap_bool,
        has_background  TYPE abap_bool,
      END OF ty_s_head.

    TYPES:
      BEGIN OF ty_s_row,
        title     TYPE string,
        info      TYPE string,
        icon      TYPE string,
        highlight TYPE string,
        "! a placeholder of the element that is no field of the class
        status    TYPE string,
        "! None, or Warning when there is one
        state     TYPE string,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_s_edit,
        type       TYPE string,
        name       TYPE string,
        fixed      TYPE abap_bool,
        every_page TYPE abap_bool,
        x          TYPE p LENGTH 8 DECIMALS 2,
        y          TYPE p LENGTH 8 DECIMALS 2,
        w          TYPE p LENGTH 8 DECIMALS 2,
        h          TYPE p LENGTH 8 DECIMALS 2,
        text       TYPE string,
        font       TYPE string,
        size       TYPE p LENGTH 8 DECIMALS 2,
        color      TYPE string,
        align      TYPE string,
        fill       TYPE string,
        source     TYPE string,
        "! of an image: what the form carries, as the editor says it
        image_info TYPE string,
        condition  TYPE string,
        block      TYPE string,
        markup     TYPE abap_bool,
        angle      TYPE p LENGTH 8 DECIMALS 2,
        opacity    TYPE p LENGTH 8 DECIMALS 2,
        radius     TYPE p LENGTH 8 DECIMALS 2,
        bookmark   TYPE i,
        symbology  TYPE string,
        "! of a table: the components added up, comma separated
        sum        TYPE string,
        total_text TYPE string,
        group      TYPE string,
        carry      TYPE abap_bool,
        zebra      TYPE string,
        border     TYPE string,
        header_fill TYPE string,
      END OF ty_s_edit.

    " which properties the selected element has
    TYPES:
      BEGIN OF ty_s_show,
        element  TYPE abap_bool,
        text     TYPE abap_bool,
        font     TYPE abap_bool,
        fixed    TYPE abap_bool,
        position TYPE abap_bool,
        width    TYPE abap_bool,
        height   TYPE abap_bool,
        fill     TYPE abap_bool,
        table    TYPE abap_bool,
        align    TYPE abap_bool,
        image    TYPE abap_bool,
        "! an image that carries its bytes, which can be removed
        bytes    TYPE abap_bool,
        barcode  TYPE abap_bool,
        "! the element names what the class does not have
        unknown  TYPE abap_bool,
        "! the table a table or a REPEAT element takes its rows from
        rows     TYPE abap_bool,
        "! printed only when a field is filled; part of a repeated block
        condition TYPE abap_bool,
        block    TYPE abap_bool,
        markup   TYPE abap_bool,
        bookmark TYPE abap_bool,
        "! turned and transparent, at a fixed position
        rotate   TYPE abap_bool,
        radius   TYPE abap_bool,
      END OF ty_s_show.

    " a field of the data class, as the list offers it
    TYPES:
      BEGIN OF ty_s_field,
        path   TYPE string,
        kind   TYPE string,
        parent TYPE string,
        info   TYPE string,
        icon   TYPE string,
      END OF ty_s_field.
    TYPES ty_t_field TYPE STANDARD TABLE OF ty_s_field WITH DEFAULT KEY.

    " an element as the canvas has it: one flat row, the columns of a table
    " as name|title|width|align, a line each - and what a placeholder shows
    " there. The types of the control, PdfDesigner of custom-controls
    TYPES ty_s_design TYPE z2ui5_cl_cci_pdf_designer=>ty_s_element.
    TYPES ty_t_design TYPE z2ui5_cl_cci_pdf_designer=>ty_t_element.
    TYPES ty_t_value TYPE z2ui5_cl_cci_pdf_designer=>ty_t_value.

    " the draft in the storage of the browser, as the control z2ui5.cc.Storage
    " reads it and the frontend action STORE_DATA writes it
    TYPES:
      BEGIN OF ty_s_draft,
        type   TYPE string,
        prefix TYPE string,
        key    TYPE string,
        value  TYPE string,
      END OF ty_s_draft.

    " ONLY bound data here
    DATA ms_head   TYPE ty_s_head.
    DATA mt_list   TYPE ty_t_row.
    DATA ms_edit   TYPE ty_s_edit.
    DATA ms_show   TYPE ty_s_show.
    DATA mt_column TYPE z2ui5_cl_utk_pdf_form=>ty_t_column.
    DATA mt_field  TYPE ty_t_field.
    DATA mt_design TYPE ty_t_design.
    DATA mt_value  TYPE ty_t_value.
    "! the printout as the HTML of the preview pane: an iframe whose source is
    "! the file as a data URI
    DATA mv_preview TYPE string.
    "! the definition part of the form's class: the model, edited as source
    DATA mv_definition TYPE string.
    "! what the left pane shows: CLASS, ELEMENTS or FIELDS
    DATA mv_tab     TYPE string.
    "! what the right pane shows: CANVAS or PDF - the key of the switch
    "! above it. A form of the flow has no canvas and always shows PDF
    DATA mv_view    TYPE string.
    "! the title of the page, with the name of the class
    DATA mv_title   TYPE string.
    "! the whole class, as the Export dialog shows it
    DATA mv_code    TYPE string.
    "! how a program prints the form, as the Export dialog shows it
    DATA mv_call    TYPE string.
    "! what was pasted into the Import dialog
    DATA mv_paste   TYPE string.
    "! the statements that print the form on a release before 7.40
    DATA mv_call_classic TYPE string.
    "! the placeholders of the selected element that are no field of the class
    DATA mv_unknown TYPE string.
    "! of the whole form, as the Export dialog says it
    DATA mv_unknown_all TYPE string.
    "! how a field is put into a text: empty for the value as it is, date,
    "! time, number, number:2
    DATA mv_field_format TYPE string.
    "! a file the user picked, as a data URI, and its name
    DATA mv_upload      TYPE string.
    DATA mv_upload_name TYPE string.
    DATA ms_draft       TYPE ty_s_draft.

    "! The form as the editor holds it now, as ABAP source: the whole class
    "! - the definition as it is on screen, and an implementation with the
    "! form in its get( ). Without a definition, a class for the fields the
    "! form names
    METHODS code
      RETURNING
        VALUE(result) TYPE string.

    "! The statements that print the form on a system
    "! @parameter classic | for a release before 7.40
    METHODS call
      IMPORTING
        classic       TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE string.

    "! The form as the editor holds it now
    METHODS form
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.

  PROTECTED SECTION.

    DATA client      TYPE REF TO z2ui5_if_client.
    "! the printout as a data URI, what the download hands to the browser
    DATA mv_pdf      TYPE string.
    DATA mt_element  TYPE z2ui5_cl_utk_pdf_form=>ty_t_element.
    "! the row of mt_element the properties show, 0 for none
    DATA mv_selected TYPE i.
    "! the properties as they were put on screen: what differs was typed
    DATA ms_edit_sent   TYPE ty_s_edit.
    DATA mt_column_sent TYPE z2ui5_cl_utk_pdf_form=>ty_t_column.
    "! the rows as they were handed to the canvas: what differs was drawn
    DATA mt_design_sent TYPE ty_t_design.
    "! an absolute form shows its printout instead of the canvas. The user's
    "! choice: it stays when another form is opened, a sample or New
    DATA mv_show_pdf    TYPE abap_bool.
    "! the implementation part of a class that was imported: what Export
    "! hands back around the form, so that its other methods stay
    DATA mv_implementation TYPE string.
    "! the name of a class for a form that has none
    CONSTANTS c_class TYPE string VALUE `ZCL_MY_FORM`.
    "! what keeps the definition from being the model of a form, and how
    "! many messages there were when the class was put on screen - the strip
    "! above the code is drawn with the view
    DATA mt_check       TYPE z2ui5_cl_utk_pdf_source=>ty_t_message.
    DATA mv_check_count TYPE i.
    "! what the form names and the class does not declare: check( ) of the
    "! form with the sample data of the definition
    DATA mt_unknown     TYPE z2ui5_cl_utk_pdf_form=>ty_t_unknown.
    "! the first view, which reads the draft, is drawn
    DATA mv_draft_read  TYPE abap_bool.
    "! what of the form is not on screen: the size and images of the header
    "! and footer areas, the fallback font, the background pages
    DATA ms_form_rest   TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    " where the draft is kept: the storage of this browser, for good
    CONSTANTS:
      BEGIN OF cs_draft,
        type   TYPE string VALUE `local`,
        prefix TYPE string VALUE `z2ui5_pdf_editor`,
        key    TYPE string VALUE `form`,
      END OF cs_draft.

    METHODS view_display.
    METHODS view_elements
      IMPORTING
        parent TYPE REF TO z2ui5_cl_ui5_view_builder.
    METHODS view_properties
      IMPORTING
        parent TYPE REF TO z2ui5_cl_ui5_view_builder.
    METHODS view_form_properties
      IMPORTING
        parent TYPE REF TO z2ui5_cl_ui5_view_builder.
    METHODS view_columns
      IMPORTING
        parent TYPE REF TO z2ui5_cl_ui5_view_builder.
    METHODS view_class
      IMPORTING
        parent TYPE REF TO z2ui5_cl_ui5_view_builder.
    METHODS view_fields
      IMPORTING
        parent TYPE REF TO z2ui5_cl_ui5_view_builder.
    METHODS popup_code.
    METHODS popup_paste.

    METHODS on_event.
    METHODS on_event_element.
    METHODS on_event_form.

    "! The element list, the properties of the selected element and the printout
    METHODS refresh.
    METHODS preview
      IMPORTING
        data TYPE REF TO data.
    "! What was typed into the properties, into the selected element
    METHODS edit_store.
    "! The elements as the rows of the canvas
    METHODS design_load.
    "! What was drawn on the canvas, into the elements
    METHODS design_store.
    METHODS design_columns
      IMPORTING
        val           TYPE string
        old           TYPE z2ui5_cl_utk_pdf_form=>ty_t_column OPTIONAL
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_pdf_form=>ty_t_column.
    "! The selected element into the properties on screen
    METHODS edit_load.

    METHODS element_add
      IMPORTING
        type TYPE string.
    METHODS element_move
      IMPORTING
        offset TYPE i.
    "! The file the user picked, as the image of the selected element
    METHODS image_upload.
    "! The file the user picked as a file of the form: the fallback font
    "! (FONT), the background of every page (BACKGROUND) or of the first one
    "! (BACKGROUND_FIRST)
    METHODS form_upload
      IMPORTING
        kind TYPE string.
    "! A list of names - T_SUM of a table - as one text and back
    METHODS names_text
      IMPORTING
        val           TYPE string_table
      RETURNING
        VALUE(result) TYPE string.
    METHODS text_names
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string_table.
    "! The other layout: the elements of the flow where the flow puts them,
    "! or the drawn ones in the order they stand on the page
    METHODS layout_switch.
    "! What of an element the class does not declare, as check( ) of the
    "! form found it: a placeholder, a table or a column, the component of an
    "! image, a condition, a block no REPEAT element has - and a table
    "! element without a table
    "! @parameter index | the element in mt_element; 0 for the header and the footer
    METHODS unknown_of
      IMPORTING
        index         TYPE i
      RETURNING
        VALUE(result) TYPE string_table.
    "! The class as it is now into the storage of the browser
    METHODS draft_store.
    "! The class of the last session, from the storage of the browser
    METHODS draft_restore
      IMPORTING
        val TYPE string.

    "! A click on a field of the data class: a value goes into the selected
    "! text, a table becomes the source of a table element, a column is added
    METHODS field_use
      IMPORTING
        val TYPE i.
    "! The fields the definition declares, and what the canvas shows for them
    "! @parameter data | a structure with sample values; unbound without one
    METHODS field_list
      IMPORTING
        data TYPE REF TO data.

    METHODS form_set
      IMPORTING
        val TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    "! The class and the form of what is in the Import dialog
    METHODS form_paste.
    "! The class and the form of a source
    "! @parameter val    | the source of a class, or of its method get( )
    "! @parameter result | false when the text is no form
    METHODS form_source
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.
    "! One of the forms of z2ui5_cl_pdf_samples, with its class
    METHODS sample_set
      IMPORTING
        id TYPE clike.

    METHODS model_init.

  PRIVATE SECTION.
ENDCLASS.


CLASS z2ui5_cl_pdf_editor IMPLEMENTATION.

  METHOD z2ui5_if_app~main.

    me->client = client.
    IF client->check_on_init( ) IS NOT INITIAL.
      model_init( ).
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA lv_canvas TYPE abap_bool.
    DATA temp1 TYPE xsdboolean.
    DATA page TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA bar TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA menu TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA lv_group TYPE string.
    DATA temp276 TYPE z2ui5_cl_pdf_samples=>ty_t_sample.
    DATA ls_sample LIKE LINE OF temp276.
      DATA temp2 TYPE xsdboolean.
    DATA lv_view_tip TYPE string.
    DATA splitter TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA left TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA content TYPE REF TO z2ui5_cl_ui5_view_builder.
    view = z2ui5_cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `xmlns:core`   v = `sap.ui.core`
            )->a( n = `xmlns:l`      v = `sap.ui.layout`
            )->a( n = `xmlns:f`      v = `sap.ui.layout.form`
            )->a( n = `xmlns:code`   v = `sap.ui.codeeditor`
            )->a( n = `xmlns:z2ui5`  v = `z2ui5.cc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%` ).

    " the canvas of an absolute form, unless its printout is asked for
    temp1 = boolc( ms_head-absolute = abap_true AND mv_show_pdf = abap_false ).
    lv_canvas = temp1.
    IF lv_canvas = abap_true.
      " the namespace of the controls of custom-controls - only on a view
      " that has the canvas, so that a system without them still shows every
      " other form
      z2ui5_cl_cci=>xmlns( view ).
    ENDIF.

    page = view->ele( `Page`
        )->a( n = `title`           v = client->_bind( mv_title )
        )->a( n = `enableScrolling` v = `false`
        )->a( n = `showNavButton`   b = client->check_app_prev_stack( )
        )->a( n = `navButtonPress`  v = client->_event_nav_app_leave( ) ).

    bar = page->ele( `subHeader`
        )->ele( `OverflowToolbar` ).

    " the forms to start from, as a menu
    menu = bar->ele( `MenuButton`
        )->a( n = `text` v = `Samples`
        )->a( n = `icon` v = `sap-icon://example`
        )->ele( `menu`
            )->ele( `Menu` ).
    lv_group = ``.
    temp276 = z2ui5_cl_pdf_samples=>list( ).
    LOOP AT temp276 INTO ls_sample.
      " a line between the office forms and the documents of a warehouse
      temp2 = boolc( lv_group IS NOT INITIAL AND ls_sample-group <> lv_group ).
      menu->tag( `MenuItem`
          )->a( n = `text`          t = ls_sample-title
          )->a( n = `startsSection` b = temp2
          )->a( n = `press`         v = client->_event( val = `SAMPLE`
                                                        arg = ls_sample-id ) ).
      lv_group = ls_sample-group.
    ENDLOOP.

    " the switch shows what the right pane has; a form of the flow has no
    " canvas to switch to
    IF lv_canvas = abap_true.
      mv_view = `CANVAS`.
    ELSE.
      mv_view = `PDF`.
    ENDIF.
    IF ms_head-absolute = abap_true.
      lv_view_tip = `Placed on a canvas: drag the elements there, or see the printout`.
    ELSE.
      lv_view_tip = `A form of the flow has no canvas - the Layout of the form switches it over`.
    ENDIF.
    bar->tag( `Button`
        )->a( n = `text`    v = `New`
        )->a( n = `icon`    v = `sap-icon://document`
        )->a( n = `tooltip` v = `An empty form for the class on the left`
        )->a( n = `press`   v = client->_event( `NEW` )
        )->tag( `Button`
            )->a( n = `text`    v = `Import`
            )->a( n = `icon`    v = `sap-icon://upload`
            )->a( n = `tooltip` v = `Paste the source of a class: its definition and its form`
            )->a( n = `press`   v = client->_event( `PASTE` )
        )->tag( `ToolbarSpacer` ).
    " canvas or printout: always there, at the same place - only the canvas
    " is off for a form of the flow
    bar->ele( `SegmentedButton`
        )->a( n = `selectedKey`     v = client->_bind( mv_view )
        )->a( n = `selectionChange` v = client->_event( `VIEW` )
        )->a( n = `tooltip`         t = lv_view_tip
        )->ele( `items`
            )->tag( `SegmentedButtonItem`
                )->a( n = `key`     v = `CANVAS`
                )->a( n = `text`    v = `Canvas`
                )->a( n = `icon`    v = `sap-icon://edit`
                )->a( n = `enabled` b = ms_head-absolute
            )->tag( `SegmentedButtonItem`
                )->a( n = `key`  v = `PDF`
                )->a( n = `text` v = `Printout`
                )->a( n = `icon` v = `sap-icon://pdf-attachment` ).
    bar->tag( `Button`
        )->a( n = `text`    v = `Export`
        )->a( n = `icon`    v = `sap-icon://syntax`
        )->a( n = `type`    v = `Emphasized`
        )->a( n = `tooltip` v = `The whole class with the form, and how to print it`
        )->a( n = `press`   v = client->_event( `CODE` )
        )->tag( `Button`
            )->a( n = `text`  v = `Download PDF`
            )->a( n = `icon`  v = `sap-icon://download`
            )->a( n = `press` v = client->_event( `DOWNLOAD` ) ).

    " the draft of the last session: read when the first view is drawn, and
    " handed over as the argument of the event. Only then - a view drawn
    " again would read the draft before the one the event just stored has
    " arrived, and put the form of the last event back
    IF mv_draft_read = abap_false.
      mv_draft_read = abap_true.
      page->tag( n = `Storage` ns = `z2ui5`
          )->a( n = `type`     v = cs_draft-type
          )->a( n = `prefix`   v = cs_draft-prefix
          )->a( n = `key`      v = cs_draft-key
          )->a( n = `value`    v = client->_bind( ms_draft-value )
          )->a( n = `finished` v = client->_event( val = `DRAFT`
                                                   arg = `${$parameters>/value}` ) ).
    ENDIF.

    splitter = page->ele( n = `Splitter` ns = `l`
        )->a( n = `height` v = `100%` ).

    " left: the class, the elements of the form or the fields of the class -
    " one at a time, in a page of its own so that each has the whole height
    left = splitter->ele( `Page`
        )->a( n = `showHeader`      v = `false`
        )->a( n = `enableScrolling` v = `false` ).
    left->ele( `layoutData`
        )->tag( n = `SplitterLayoutData` ns = `l`
            )->a( n = `size`    v = `27rem`
            )->a( n = `minSize` v = `260` ).
    left->ele( `subHeader`
        )->ele( `Toolbar`
            )->ele( `SegmentedButton`
                )->a( n = `selectedKey`     v = client->_bind( mv_tab )
                )->a( n = `selectionChange` v = client->_event( `TAB` )
                )->a( n = `width`           v = `100%`
                )->ele( `items`
                    )->tag( `SegmentedButtonItem`
                        )->a( n = `key`  v = `CLASS`
                        )->a( n = `text` v = `Class`
                        )->a( n = `icon` v = `sap-icon://source-code`
                    )->tag( `SegmentedButtonItem`
                        )->a( n = `key`  v = `ELEMENTS`
                        )->a( n = `text` v = `Elements`
                        )->a( n = `icon` v = `sap-icon://list`
                    )->tag( `SegmentedButtonItem`
                        )->a( n = `key`  v = `FIELDS`
                        )->a( n = `text` v = `Fields`
                        )->a( n = `icon` v = `sap-icon://tag` ).
    content = left->ele( `content` ).
    CASE mv_tab.
      WHEN `ELEMENTS`.
        view_elements( content ).
      WHEN `FIELDS`.
        view_fields( content ).
      WHEN OTHERS.
        view_class( content ).
    ENDCASE.

    view_properties( splitter ).

    IF lv_canvas = abap_true.
      " the canvas draws mt_design and writes what the user made of it back
      " into it before it raises its event
      z2ui5_cl_cci_pdf_designer=>render( view     = splitter
                                         page     = client->_bind( ms_head )
                                         elements = client->_bind( mt_design )
                                         values   = client->_bind( mt_value )
                                         change   = client->_event( `DESIGN` ) ).
    ELSE.
      " the browser's own PDF viewer in an iframe. Not sap.m.PDFViewer: from
      " UI5 1.154 on at the latest it takes no data URI (its URL check refuses
      " the scheme and the iframe stays empty)
      splitter->tag( n = `HTML` ns = `core`
          )->a( n = `content` v = client->_bind( mv_preview ) ).
    ENDIF.

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

  METHOD view_class.

    DATA lv_type TYPE string.
    DATA lv_text TYPE string.

    " what the check of the definition found, above the code: the most
    " severe kind of it, and every message
    DATA box TYPE REF TO z2ui5_cl_ui5_view_builder.
      DATA ls_check LIKE LINE OF mt_check.
    box = parent->ele( `FlexBox`
        )->a( n = `direction`  v = `Column`
        )->a( n = `height`     v = `100%`
        )->a( n = `renderType` v = `Bare` ).
    mv_check_count = lines( mt_check ).
    IF mt_check IS NOT INITIAL.
      lv_type = `Information`.
      LOOP AT mt_check INTO ls_check.
        IF ls_check-type = `Error`.
          lv_type = `Error`.
        ELSEIF ls_check-type = `Warning` AND lv_type <> `Error`.
          lv_type = `Warning`.
        ENDIF.
        IF lv_text IS NOT INITIAL.
          lv_text = lv_text && ` `.
        ENDIF.
        lv_text = lv_text && ls_check-text.
      ENDLOOP.
      box->ele( `MessageStrip`
          )->a( n = `text`     t = lv_text
          )->a( n = `type`     v = lv_type
          )->a( n = `showIcon` v = `true`
          )->a( n = `class`    v = `sapUiTinyMargin`
          )->ele( `layoutData`
              )->tag( `FlexItemData`
                  )->a( n = `shrinkFactor` v = `0` ).
    ENDIF.

    " the definition part of the class, as source: what is declared here is
    " what the form can print. Taken over when the editor is left
    box->ele( n = `CodeEditor` ns = `code`
        )->a( n = `type`   v = `abap`
        )->a( n = `value`  v = client->_bind( mv_definition )
        )->a( n = `height` v = `100%`
        )->a( n = `change` v = client->_event( `MODEL` )
        )->ele( n = `layoutData` ns = `code`
            )->tag( `FlexItemData`
                )->a( n = `growFactor` v = `1`
                )->a( n = `baseSize`   v = `0` ).

  ENDMETHOD.

  METHOD view_elements.

    DATA area TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA temp4 TYPE xsdboolean.
    DATA temp1 TYPE xsdboolean.
    DATA temp2 TYPE xsdboolean.
    area = parent->ele( `ScrollContainer`
        )->a( n = `height`     v = `100%`
        )->a( n = `vertical`   v = `true`
        )->a( n = `horizontal` v = `false` ).

    area->ele( `OverflowToolbar`
        )->tag( `Title`
            )->a( n = `text` v = `Elements`
        )->tag( `ToolbarSpacer`
        )->tag( `Button`
            )->a( n = `icon`    v = `sap-icon://navigation-up-arrow`
            )->a( n = `tooltip` v = `Move up`
            )->a( n = `enabled` v = client->_bind( ms_show-element )
            )->a( n = `press`   v = client->_event( `UP` )
        )->tag( `Button`
            )->a( n = `icon`    v = `sap-icon://navigation-down-arrow`
            )->a( n = `tooltip` v = `Move down`
            )->a( n = `enabled` v = client->_bind( ms_show-element )
            )->a( n = `press`   v = client->_event( `DOWN` )
        )->tag( `Button`
            )->a( n = `icon`    v = `sap-icon://delete`
            )->a( n = `tooltip` v = `Delete`
            )->a( n = `enabled` v = client->_bind( ms_show-element )
            )->a( n = `press`   v = client->_event( `DELETE` ) ).

    area->ele( `Toolbar`
        )->tag( `Button`
            )->a( n = `text`  v = `Text`
            )->a( n = `icon`  v = `sap-icon://add`
            )->a( n = `press` v = client->_event( `ADD_TEXT` )
        )->tag( `Button`
            )->a( n = `text`  v = `Table`
            )->a( n = `icon`  v = `sap-icon://add`
            )->a( n = `press` v = client->_event( `ADD_TABLE` )
        )->tag( `Button`
            )->a( n = `text`  v = `Line`
            )->a( n = `icon`  v = `sap-icon://add`
            )->a( n = `press` v = client->_event( `ADD_LINE` ) ).

    area->ele( `Toolbar`
        )->tag( `Button`
            )->a( n = `text`  v = `Box`
            )->a( n = `icon`  v = `sap-icon://add`
            )->a( n = `press` v = client->_event( `ADD_RECT` )
        )->tag( `Button`
            )->a( n = `text`  v = `Image`
            )->a( n = `icon`  v = `sap-icon://add`
            )->a( n = `press` v = client->_event( `ADD_IMAGE` )
        )->tag( `Button`
            )->a( n = `text`  v = `Barcode`
            )->a( n = `icon`  v = `sap-icon://add`
            )->a( n = `press` v = client->_event( `ADD_BARCODE` )
        )->tag( `Button`
            )->a( n = `text`    v = `Block`
            )->a( n = `icon`    v = `sap-icon://add`
            )->a( n = `tooltip` v = `Elements printed once per row of a table`
            )->a( n = `press`   v = client->_event( `ADD_REPEAT` ) ).

    temp4 = boolc( ms_head-absolute = abap_false ).
    temp1 = boolc( ms_head-absolute = abap_false ).
    temp2 = boolc( ms_head-absolute = abap_false ).
    area->ele( `Toolbar`
        )->a( n = `visible` b = temp4
        )->tag( `Button`
            )->a( n = `text`    v = `Space`
            )->a( n = `icon`    v = `sap-icon://add`
            )->a( n = `visible` b = temp1
            )->a( n = `press`   v = client->_event( `ADD_SPACE` )
        )->tag( `Button`
            )->a( n = `text`    v = `Page break`
            )->a( n = `icon`    v = `sap-icon://add`
            )->a( n = `visible` b = temp2
            )->a( n = `press`   v = client->_event( `ADD_PAGE_BREAK` ) ).

    area->ele( `List`
        )->a( n = `items`      v = client->_bind( mt_list )
        )->a( n = `noDataText` v = `The form is empty - add an element`

        )->ele( `items`

            )->tag( `StandardListItem`
                )->a( n = `title`       v = `{TITLE}`
                )->a( n = `description` v = `{INFO}`
                )->a( n = `icon`        v = `{ICON}`
                )->a( n = `highlight`   v = `{HIGHLIGHT}`
                )->a( n = `info`        v = `{STATUS}`
                )->a( n = `infoState`   v = `{= ${STATE} || 'None' }`
                )->a( n = `type`        v = `Active`
                )->a( n = `press`       v = client->_event(
                                              val = `SELECT`
                                              arg = `$event.getSource().getBindingContext().getPath().split('/').pop()` ) ).

  ENDMETHOD.

  METHOD view_fields.

    " what the class declares: a click puts a value into the selected text,
    " makes a table the source of the selected table or adds a column
    DATA area TYPE REF TO z2ui5_cl_ui5_view_builder.
    area = parent->ele( `ScrollContainer`
        )->a( n = `height`     v = `100%`
        )->a( n = `vertical`   v = `true`
        )->a( n = `horizontal` v = `false` ).

    " the format a value is printed in, for the user who prints
    area->ele( `Toolbar`
        )->tag( `Label`
            )->a( n = `text` v = `Insert as`
        )->ele( `Select`
            )->a( n = `selectedKey` v = client->_bind( mv_field_format )
            )->a( n = `tooltip`     v = `\{NAME:amount:WAERS\} and \{NAME:quantity:MEINS\} are typed`

            )->tag( n = `Item` ns = `core`
                )->a( n = `key`  v = ``
                )->a( n = `text` v = `the value`
            )->tag( n = `Item` ns = `core`
                )->a( n = `key`  v = `date`
                )->a( n = `text` v = `a date`
            )->tag( n = `Item` ns = `core`
                )->a( n = `key`  v = `time`
                )->a( n = `text` v = `a time`
            )->tag( n = `Item` ns = `core`
                )->a( n = `key`  v = `number`
                )->a( n = `text` v = `a number`
            )->tag( n = `Item` ns = `core`
                )->a( n = `key`  v = `number:2`
                )->a( n = `text` v = `a number, 2 decimals` ).

    area->ele( `List`
        )->a( n = `items`      v = client->_bind( mt_field )
        )->a( n = `noDataText` v = `The class declares no public attribute`

        )->ele( `items`

            )->tag( `StandardListItem`
                )->a( n = `title`       v = `{PATH}`
                )->a( n = `description` v = `{INFO}`
                )->a( n = `icon`        v = `{ICON}`
                )->a( n = `type`        v = `Active`
                )->a( n = `press`       v = client->_event(
                                              val = `FIELD`
                                              arg = `$event.getSource().getBindingContext().getPath().split('/').pop()` ) ).

  ENDMETHOD.

  METHOD view_properties.

    DATA area TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA content TYPE REF TO z2ui5_cl_ui5_view_builder.
    area = parent->ele( `ScrollContainer`
        )->a( n = `height`     v = `100%`
        )->a( n = `vertical`   v = `true`
        )->a( n = `horizontal` v = `false` ).

    area->ele( `layoutData`
        )->tag( n = `SplitterLayoutData` ns = `l`
            )->a( n = `size`    v = `24rem`
            )->a( n = `minSize` v = `240` ).

    content = area->ele( n = `SimpleForm` ns = `f`
        )->a( n = `editable`      v = `true`
        )->a( n = `layout`        v = `ResponsiveGridLayout`
        )->a( n = `labelSpanXL`   v = `4`
        )->a( n = `labelSpanL`    v = `4`
        )->a( n = `labelSpanM`    v = `4`
        )->a( n = `labelSpanS`    v = `4`
        )->a( n = `columnsXL`     v = `1`
        )->a( n = `columnsL`      v = `1`
        )->a( n = `columnsM`      v = `1`

        )->ele( n = `content` ns = `f` ).

    content->tag( n = `Title` ns = `core`
        )->a( n = `text` v = `Element`
        )->tag( `Label`
            )->a( n = `text`    v = `Name`
            )->a( n = `visible` v = client->_bind( ms_show-element )
        )->tag( `Input`
            )->a( n = `value`   v = client->_bind( ms_edit-name )
            )->a( n = `visible` v = client->_bind( ms_show-element )
            )->a( n = `change`  v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text`    v = `Text`
            )->a( n = `visible` v = client->_bind( ms_show-text )
        )->tag( `TextArea`
            )->a( n = `value`   v = client->_bind( ms_edit-text )
            )->a( n = `rows`    v = `4`
            )->a( n = `visible` v = client->_bind( ms_show-text )
            )->a( n = `change`  v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text`    v = `Data`
            )->a( n = `visible` v = client->_bind( ms_show-barcode )
        )->tag( `Input`
            )->a( n = `value`       v = client->_bind( ms_edit-text )
            )->a( n = `placeholder` v = `\{SSCC\}, or GS1 data: (00)\{SSCC\}`
            )->a( n = `tooltip`     v = `The content; for Code 128 (AI)value(AI)value is GS1-128`
            )->a( n = `visible`     v = client->_bind( ms_show-barcode )
            )->a( n = `change`      v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text`    v = `Symbology`
            )->a( n = `visible` v = client->_bind( ms_show-barcode ) ).

    content->ele( `Select`
        )->a( n = `selectedKey` v = client->_bind( ms_edit-symbology )
        )->a( n = `visible`     v = client->_bind( ms_show-barcode )
        )->a( n = `change`      v = client->_event( `APPLY` )

        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `CODE128`
            )->a( n = `text` v = `Code 128 / GS1-128`
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `EAN13`
            )->a( n = `text` v = `EAN-13`
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `QR`
            )->a( n = `text` v = `QR code`
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `DATAMATRIX`
            )->a( n = `text` v = `Data Matrix` ).

    content->tag( `Label`
        )->a( n = `visible` v = client->_bind( ms_show-unknown )
        )->tag( `MessageStrip`
            )->a( n = `text`     v = client->_bind( mv_unknown )
            )->a( n = `type`     v = `Warning`
            )->a( n = `showIcon` v = `true`
            )->a( n = `visible`  v = client->_bind( ms_show-unknown )
        )->tag( `Label`
            )->a( n = `text`    v = `Image`
            )->a( n = `visible` v = client->_bind( ms_show-image )
        )->tag( n = `FileUploader` ns = `z2ui5`
            )->a( n = `value`             v = client->_bind( mv_upload )
            )->a( n = `path`              v = client->_bind( mv_upload_name )
            )->a( n = `buttonText`        v = `PNG or JPEG`
            )->a( n = `fileType`          v = `png,jpg,jpeg`
            )->a( n = `checkDirectUpload` v = `true`
            )->a( n = `visible`           v = client->_bind( ms_show-image )
            )->a( n = `upload`            v = client->_event( `IMAGE_UPLOAD` )
        )->tag( `Label`
            )->a( n = `visible` v = client->_bind( ms_show-image )
        )->tag( `Text`
            )->a( n = `text`    v = client->_bind( ms_edit-image_info )
            )->a( n = `visible` v = client->_bind( ms_show-image )
        )->tag( `Button`
            )->a( n = `text`    v = `Remove the image`
            )->a( n = `icon`    v = `sap-icon://delete`
            )->a( n = `type`    v = `Transparent`
            )->a( n = `visible` v = client->_bind( ms_show-bytes )
            )->a( n = `press`   v = client->_event( `IMAGE_CLEAR` )
        )->tag( `Label`
            )->a( n = `text`    v = `Or the bytes of`
            )->a( n = `visible` v = client->_bind( ms_show-image )
        )->tag( `Input`
            )->a( n = `value`       v = client->_bind( ms_edit-source )
            )->a( n = `placeholder` v = `a field of type xstring: LOGO`
            )->a( n = `visible`     v = client->_bind( ms_show-image )
            )->a( n = `change`      v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text`    v = `Rows from`
            )->a( n = `visible` v = client->_bind( ms_show-rows )
        )->tag( `Input`
            )->a( n = `value`       v = client->_bind( ms_edit-source )
            )->a( n = `placeholder` v = `the table component of the data`
            )->a( n = `visible`     v = client->_bind( ms_show-rows )
            )->a( n = `change`      v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text`    v = `Font`
            )->a( n = `visible` v = client->_bind( ms_show-font ) ).

    content->ele( `Select`
        )->a( n = `selectedKey` v = client->_bind( ms_edit-font )
        )->a( n = `visible`     v = client->_bind( ms_show-font )
        )->a( n = `change`      v = client->_event( `APPLY` )

        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `Helvetica`
            )->a( n = `text` v = `Helvetica`
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `Helvetica-Bold`
            )->a( n = `text` v = `Helvetica Bold`
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `Helvetica-Oblique`
            )->a( n = `text` v = `Helvetica Oblique`
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `Times-Roman`
            )->a( n = `text` v = `Times`
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `Times-Bold`
            )->a( n = `text` v = `Times Bold`
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `Times-Italic`
            )->a( n = `text` v = `Times Italic`
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `Courier`
            )->a( n = `text` v = `Courier`
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `Courier-Bold`
            )->a( n = `text` v = `Courier Bold` ).

    content->tag( `Label`
        )->a( n = `text`    v = `Size (pt)`
        )->a( n = `visible` v = client->_bind( ms_show-font )
        )->tag( `StepInput`
            )->a( n = `value`   v = client->_bind( ms_edit-size )
            )->a( n = `min`     v = `0`
            )->a( n = `max`     v = `200`
            )->a( n = `visible` v = client->_bind( ms_show-font )
            )->a( n = `change`  v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text`    v = `Colour`
            )->a( n = `visible` v = client->_bind( ms_show-element )
        )->tag( `Input`
            )->a( n = `value`       v = client->_bind( ms_edit-color )
            )->a( n = `placeholder` v = `RRGGBB`
            )->a( n = `maxLength`   v = `7`
            )->a( n = `visible`     v = client->_bind( ms_show-element )
            )->a( n = `change`      v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text`    v = `Fill colour`
            )->a( n = `visible` v = client->_bind( ms_show-fill )
        )->tag( `Input`
            )->a( n = `value`       v = client->_bind( ms_edit-fill )
            )->a( n = `placeholder` v = `RRGGBB, empty for none`
            )->a( n = `maxLength`   v = `7`
            )->a( n = `visible`     v = client->_bind( ms_show-fill )
            )->a( n = `change`      v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text`    v = `Align`
            )->a( n = `visible` v = client->_bind( ms_show-align ) ).

    content->ele( `Select`
        )->a( n = `selectedKey` v = client->_bind( ms_edit-align )
        )->a( n = `visible`     v = client->_bind( ms_show-align )
        )->a( n = `change`      v = client->_event( `APPLY` )

        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `L`
            )->a( n = `text` v = `Left`
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `C`
            )->a( n = `text` v = `Centre`
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `R`
            )->a( n = `text` v = `Right`
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `J`
            )->a( n = `text` v = `Justified` ).

    content->tag( `Label`
        )->a( n = `text`    v = `Markup`
        )->a( n = `visible` v = client->_bind( ms_show-markup )
        )->tag( `CheckBox`
            )->a( n = `text`     v = `<b>, <i>, <u>, <color=RRGGBB> in the text`
            )->a( n = `selected` v = client->_bind( ms_edit-markup )
            )->a( n = `visible`  v = client->_bind( ms_show-markup )
            )->a( n = `select`   v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text`    v = `Bookmark level`
            )->a( n = `visible` v = client->_bind( ms_show-bookmark )
        )->tag( `StepInput`
            )->a( n = `value`   v = client->_bind( ms_edit-bookmark )
            )->a( n = `min`     v = `0`
            )->a( n = `max`     v = `6`
            )->a( n = `tooltip` v = `An entry of the outline at this level - 0 for none`
            )->a( n = `visible` v = client->_bind( ms_show-bookmark )
            )->a( n = `change`  v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text`    v = `Printed if`
            )->a( n = `visible` v = client->_bind( ms_show-condition )
        )->tag( `Input`
            )->a( n = `value`       v = client->_bind( ms_edit-condition )
            )->a( n = `placeholder` v = `a field: printed when it is filled, !FIELD when empty`
            )->a( n = `visible`     v = client->_bind( ms_show-condition )
            )->a( n = `change`      v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text`    v = `In block`
            )->a( n = `visible` v = client->_bind( ms_show-block )
        )->tag( `Input`
            )->a( n = `value`       v = client->_bind( ms_edit-block )
            )->a( n = `placeholder` v = `the name of a Block element: once per row`
            )->a( n = `visible`     v = client->_bind( ms_show-block )
            )->a( n = `change`      v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text`    v = `Position`
            )->a( n = `visible` v = client->_bind( ms_show-fixed )
        )->tag( `CheckBox`
            )->a( n = `text`     v = `fixed, not in the flow`
            )->a( n = `selected` v = client->_bind( ms_edit-fixed )
            )->a( n = `visible`  v = client->_bind( ms_show-fixed )
            )->a( n = `select`   v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text`    v = `Pages`
            )->a( n = `visible` v = client->_bind( ms_show-position )
        )->tag( `CheckBox`
            )->a( n = `text`     v = `on every page`
            )->a( n = `selected` v = client->_bind( ms_edit-every_page )
            )->a( n = `visible`  v = client->_bind( ms_show-position )
            )->a( n = `select`   v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text`    v = `X / Y (mm)`
            )->a( n = `visible` v = client->_bind( ms_show-position )
        )->tag( `StepInput`
            )->a( n = `value`   v = client->_bind( ms_edit-x )
            )->a( n = `visible` v = client->_bind( ms_show-position )
            )->a( n = `change`  v = client->_event( `APPLY` )
        )->tag( `StepInput`
            )->a( n = `value`   v = client->_bind( ms_edit-y )
            )->a( n = `visible` v = client->_bind( ms_show-position )
            )->a( n = `change`  v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text`    v = `Width (mm)`
            )->a( n = `visible` v = client->_bind( ms_show-width )
        )->tag( `StepInput`
            )->a( n = `value`   v = client->_bind( ms_edit-w )
            )->a( n = `min`     v = `0`
            )->a( n = `visible` v = client->_bind( ms_show-width )
            )->a( n = `change`  v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text`    v = `Height (mm)`
            )->a( n = `visible` v = client->_bind( ms_show-height )
        )->tag( `StepInput`
            )->a( n = `value`   v = client->_bind( ms_edit-h )
            )->a( n = `min`     v = `0`
            )->a( n = `visible` v = client->_bind( ms_show-height )
            )->a( n = `change`  v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text`    v = `Angle (degrees)`
            )->a( n = `visible` v = client->_bind( ms_show-rotate )
        )->tag( `StepInput`
            )->a( n = `value`   v = client->_bind( ms_edit-angle )
            )->a( n = `min`     v = `-360`
            )->a( n = `max`     v = `360`
            )->a( n = `step`    v = `15`
            )->a( n = `visible` v = client->_bind( ms_show-rotate )
            )->a( n = `change`  v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text`    v = `Opacity`
            )->a( n = `visible` v = client->_bind( ms_show-rotate )
        )->tag( `StepInput`
            )->a( n = `value`        v = client->_bind( ms_edit-opacity )
            )->a( n = `min`          v = `0`
            )->a( n = `max`          v = `1`
            )->a( n = `step`         v = `0.1`
            )->a( n = `displayValuePrecision` v = `2`
            )->a( n = `tooltip`      v = `Between 0 and 1 - 0 for opaque`
            )->a( n = `visible`      v = client->_bind( ms_show-rotate )
            )->a( n = `change`       v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text`    v = `Corner radius (mm)`
            )->a( n = `visible` v = client->_bind( ms_show-radius )
        )->tag( `StepInput`
            )->a( n = `value`   v = client->_bind( ms_edit-radius )
            )->a( n = `min`     v = `0`
            )->a( n = `visible` v = client->_bind( ms_show-radius )
            )->a( n = `change`  v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text`    v = `Table`
            )->a( n = `design`  v = `Bold`
            )->a( n = `visible` v = client->_bind( ms_show-table )
        )->tag( `Text`
            )->a( n = `text`    v = `sums, stripes and lines`
            )->a( n = `visible` v = client->_bind( ms_show-table )
        )->tag( `Label`
            )->a( n = `text`    v = `Sums of`
            )->a( n = `visible` v = client->_bind( ms_show-table )
        )->tag( `Input`
            )->a( n = `value`       v = client->_bind( ms_edit-sum )
            )->a( n = `placeholder` v = `columns added up: NETWR, MENGE`
            )->a( n = `visible`     v = client->_bind( ms_show-table )
            )->a( n = `change`      v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text`    v = `Total row`
            )->a( n = `visible` v = client->_bind( ms_show-table )
        )->tag( `Input`
            )->a( n = `value`       v = client->_bind( ms_edit-total_text )
            )->a( n = `placeholder` v = `Total`
            )->a( n = `visible`     v = client->_bind( ms_show-table )
            )->a( n = `change`      v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text`    v = `Subtotal per`
            )->a( n = `visible` v = client->_bind( ms_show-table )
        )->tag( `Input`
            )->a( n = `value`       v = client->_bind( ms_edit-group )
            )->a( n = `placeholder` v = `a column: a subtotal when it changes`
            )->a( n = `visible`     v = client->_bind( ms_show-table )
            )->a( n = `change`      v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text`    v = `Page break`
            )->a( n = `visible` v = client->_bind( ms_show-table )
        )->tag( `CheckBox`
            )->a( n = `text`     v = `carried forward, brought forward`
            )->a( n = `selected` v = client->_bind( ms_edit-carry )
            )->a( n = `visible`  v = client->_bind( ms_show-table )
            )->a( n = `select`   v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text`    v = `Lines`
            )->a( n = `visible` v = client->_bind( ms_show-table ) ).

    content->ele( `Select`
        )->a( n = `selectedKey` v = client->_bind( ms_edit-border )
        )->a( n = `visible`     v = client->_bind( ms_show-table )
        )->a( n = `change`      v = client->_event( `APPLY` )

        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `GRID`
            )->a( n = `text` v = `Grid`
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `ROWS`
            )->a( n = `text` v = `Between rows`
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `NONE`
            )->a( n = `text` v = `None` ).

    content->tag( `Label`
        )->a( n = `text`    v = `Stripes / header fill`
        )->a( n = `visible` v = client->_bind( ms_show-table )
        )->tag( `Input`
            )->a( n = `value`       v = client->_bind( ms_edit-zebra )
            )->a( n = `placeholder` v = `RRGGBB, every second row`
            )->a( n = `maxLength`   v = `7`
            )->a( n = `visible`     v = client->_bind( ms_show-table )
            )->a( n = `change`      v = client->_event( `APPLY` )
        )->tag( `Input`
            )->a( n = `value`       v = client->_bind( ms_edit-header_fill )
            )->a( n = `placeholder` v = `RRGGBB, E8E8E8`
            )->a( n = `maxLength`   v = `7`
            )->a( n = `visible`     v = client->_bind( ms_show-table )
            )->a( n = `change`      v = client->_event( `APPLY` ) ).

    view_columns( area ).
    view_form_properties( area ).

  ENDMETHOD.

  METHOD view_columns.

    DATA table TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA cells TYPE REF TO z2ui5_cl_ui5_view_builder.
    table = parent->ele( `Table`
        )->a( n = `items`   v = client->_bind( mt_column )
        )->a( n = `visible` v = client->_bind( ms_show-table ) ).

    table->ele( `headerToolbar`
        )->ele( `OverflowToolbar`
            )->tag( `Title`
                )->a( n = `text` v = `Columns`
            )->tag( `ToolbarSpacer`
            )->tag( `Button`
                )->a( n = `icon`    v = `sap-icon://add`
                )->a( n = `tooltip` v = `Add a column`
                )->a( n = `press`   v = client->_event( `COLUMN_ADD` ) ).

    table->ele( `columns`
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text` v = `Field`
        )->end(
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text` v = `Title`
        )->end(
        )->ele( `Column`
            )->a( n = `width` v = `5rem`
            )->tag( `Text`
                )->a( n = `text` v = `mm`
        )->end(
        )->ele( `Column`
            )->a( n = `width` v = `4.5rem`
            )->tag( `Text`
                )->a( n = `text` v = `Align`
        )->end(
        )->ele( `Column`
            )->a( n = `width` v = `7.5rem`
            )->tag( `Text`
                )->a( n = `text` v = `Barcode`
        )->end(
        )->ele( `Column`
            )->a( n = `width` v = `5rem`
            )->tag( `Text`
                )->a( n = `text`    v = `Bar mm`
                )->a( n = `tooltip` v = `The height of the bars; of a QR or Data Matrix code its side`
        )->end(
        )->ele( `Column`
            )->a( n = `width` v = `3rem` ).

    cells = table->ele( `items`
        )->ele( `ColumnListItem`
            )->ele( `cells` ).

    cells->tag( `Input`
        )->a( n = `value`  v = `{NAME}`
        )->a( n = `change` v = client->_event( `APPLY` )
        )->tag( `Input`
            )->a( n = `value`  v = `{TITLE}`
            )->a( n = `change` v = client->_event( `APPLY` )
        )->tag( `Input`
            )->a( n = `value`  v = `{WIDTH}`
            )->a( n = `type`   v = `Number`
            )->a( n = `change` v = client->_event( `APPLY` ) ).

    cells->ele( `Select`
        )->a( n = `selectedKey` v = `{ALIGN}`
        )->a( n = `change`      v = client->_event( `APPLY` )

        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `L`
            )->a( n = `text` v = `L`
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `C`
            )->a( n = `text` v = `C`
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `R`
            )->a( n = `text` v = `R` ).

    " a column of barcodes: the value of every row as its symbol
    cells->ele( `Select`
        )->a( n = `selectedKey` v = `{SYMBOLOGY}`
        )->a( n = `change`      v = client->_event( `APPLY` )

        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = ``
            )->a( n = `text` v = `Text`
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = z2ui5_cl_utk_pdf_barcode=>cs_type-code128
            )->a( n = `text` v = `Code 128`
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = z2ui5_cl_utk_pdf_barcode=>cs_type-ean13
            )->a( n = `text` v = `EAN-13`
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = z2ui5_cl_utk_pdf_barcode=>cs_type-qr
            )->a( n = `text` v = `QR`
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = z2ui5_cl_utk_pdf_barcode=>cs_type-datamatrix
            )->a( n = `text` v = `Data Matrix` ).

    cells->tag( `Input`
        )->a( n = `value`  v = `{HEIGHT}`
        )->a( n = `type`   v = `Number`
        )->a( n = `change` v = client->_event( `APPLY` ) ).

    cells->tag( `Button`
        )->a( n = `icon`    v = `sap-icon://delete`
        )->a( n = `type`    v = `Transparent`
        )->a( n = `tooltip` v = `Delete the column`
        )->a( n = `press`   v = client->_event(
                                  val = `COLUMN_DELETE`
                                  arg = `$event.getSource().getBindingContext().getPath().split('/').pop()` ) ).

  ENDMETHOD.

  METHOD view_form_properties.

    DATA content TYPE REF TO z2ui5_cl_ui5_view_builder.
    content = parent->ele( n = `SimpleForm` ns = `f`
        )->a( n = `editable`      v = `true`
        )->a( n = `layout`        v = `ResponsiveGridLayout`
        )->a( n = `labelSpanXL`   v = `4`
        )->a( n = `labelSpanL`    v = `4`
        )->a( n = `labelSpanM`    v = `4`
        )->a( n = `labelSpanS`    v = `4`
        )->a( n = `columnsXL`     v = `1`
        )->a( n = `columnsL`      v = `1`
        )->a( n = `columnsM`      v = `1`

        )->ele( n = `content` ns = `f` ).

    content->tag( n = `Title` ns = `core`
        )->a( n = `text` v = `Form`
        )->tag( `Label`
            )->a( n = `text` v = `Title`
        )->tag( `Input`
            )->a( n = `value`  v = client->_bind( ms_head-title )
            )->a( n = `change` v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text` v = `Layout`
        )->tag( `CheckBox`
            )->a( n = `text`     v = `Absolute: drawn on a canvas`
            )->a( n = `tooltip`  v = `Switches the form over: the flow onto a canvas, or back into a flow`
            )->a( n = `selected` v = client->_bind( ms_head-absolute )
            )->a( n = `select`   v = client->_event( `LAYOUT` )
        )->tag( `Label`
            )->a( n = `text` v = `Page` ).

    content->ele( `Select`
        )->a( n = `selectedKey` v = client->_bind( ms_head-format )
        )->a( n = `change`      v = client->_event( `APPLY` )

        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `A4`
            )->a( n = `text` v = `A4`
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `A5`
            )->a( n = `text` v = `A5`
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `A3`
            )->a( n = `text` v = `A3`
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `LETTER`
            )->a( n = `text` v = `Letter`
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `LEGAL`
            )->a( n = `text` v = `Legal` ).

    content->ele( `Select`
        )->a( n = `selectedKey` v = client->_bind( ms_head-orientation )
        )->a( n = `change`      v = client->_event( `APPLY` )

        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `P`
            )->a( n = `text` v = `Portrait`
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `L`
            )->a( n = `text` v = `Landscape` ).

    content->tag( `Label`
        )->a( n = `text` v = `Margins left / right (mm)`
        )->tag( `StepInput`
            )->a( n = `value`  v = client->_bind( ms_head-margin_left )
            )->a( n = `min`    v = `0`
            )->a( n = `change` v = client->_event( `APPLY` )
        )->tag( `StepInput`
            )->a( n = `value`  v = client->_bind( ms_head-margin_right )
            )->a( n = `min`    v = `0`
            )->a( n = `change` v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text` v = `Margins top / bottom (mm)`
        )->tag( `StepInput`
            )->a( n = `value`  v = client->_bind( ms_head-margin_top )
            )->a( n = `min`    v = `0`
            )->a( n = `change` v = client->_event( `APPLY` )
        )->tag( `StepInput`
            )->a( n = `value`  v = client->_bind( ms_head-margin_bottom )
            )->a( n = `min`    v = `0`
            )->a( n = `change` v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text` v = `Header`
        )->tag( `Input`
            )->a( n = `value`  v = client->_bind( ms_head-header )
            )->a( n = `change` v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text` v = `Footer`
        )->tag( `Input`
            )->a( n = `value`       v = client->_bind( ms_head-footer )
            )->a( n = `placeholder` v = `Page \{page\} of \{pages\}`
            )->a( n = `change`      v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text` v = `Header left / centre / right`
        )->tag( `Input`
            )->a( n = `value`  v = client->_bind( ms_head-header_left )
            )->a( n = `change` v = client->_event( `APPLY` )
        )->tag( `Input`
            )->a( n = `value`  v = client->_bind( ms_head-header_center )
            )->a( n = `change` v = client->_event( `APPLY` )
        )->tag( `Input`
            )->a( n = `value`  v = client->_bind( ms_head-header_right )
            )->a( n = `change` v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text` v = `Footer left / centre / right`
        )->tag( `Input`
            )->a( n = `value`  v = client->_bind( ms_head-footer_left )
            )->a( n = `change` v = client->_event( `APPLY` )
        )->tag( `Input`
            )->a( n = `value`  v = client->_bind( ms_head-footer_center )
            )->a( n = `change` v = client->_event( `APPLY` )
        )->tag( `Input`
            )->a( n = `value`       v = client->_bind( ms_head-footer_right )
            )->a( n = `placeholder` v = `\{page\} / \{pages\}`
            )->a( n = `change`      v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text` v = `First page`
        )->tag( `CheckBox`
            )->a( n = `text`     v = `a header and a footer of its own`
            )->a( n = `selected` v = client->_bind( ms_head-first_page )
            )->a( n = `select`   v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text`    v = `Its header`
            )->a( n = `visible` v = client->_bind( ms_head-first_page )
        )->tag( `Input`
            )->a( n = `value`   v = client->_bind( ms_head-first_header_left )
            )->a( n = `visible` v = client->_bind( ms_head-first_page )
            )->a( n = `change`  v = client->_event( `APPLY` )
        )->tag( `Input`
            )->a( n = `value`   v = client->_bind( ms_head-first_header_center )
            )->a( n = `visible` v = client->_bind( ms_head-first_page )
            )->a( n = `change`  v = client->_event( `APPLY` )
        )->tag( `Input`
            )->a( n = `value`   v = client->_bind( ms_head-first_header_right )
            )->a( n = `visible` v = client->_bind( ms_head-first_page )
            )->a( n = `change`  v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text`    v = `Its footer`
            )->a( n = `visible` v = client->_bind( ms_head-first_page )
        )->tag( `Input`
            )->a( n = `value`   v = client->_bind( ms_head-first_footer_left )
            )->a( n = `visible` v = client->_bind( ms_head-first_page )
            )->a( n = `change`  v = client->_event( `APPLY` )
        )->tag( `Input`
            )->a( n = `value`   v = client->_bind( ms_head-first_footer_center )
            )->a( n = `visible` v = client->_bind( ms_head-first_page )
            )->a( n = `change`  v = client->_event( `APPLY` )
        )->tag( `Input`
            )->a( n = `value`   v = client->_bind( ms_head-first_footer_right )
            )->a( n = `visible` v = client->_bind( ms_head-first_page )
            )->a( n = `change`  v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text` v = `Paragraph before / after (mm)`
        )->tag( `StepInput`
            )->a( n = `value`  v = client->_bind( ms_head-space_before )
            )->a( n = `min`    v = `0`
            )->a( n = `change` v = client->_event( `APPLY` )
        )->tag( `StepInput`
            )->a( n = `value`  v = client->_bind( ms_head-space_after )
            )->a( n = `min`    v = `0`
            )->a( n = `change` v = client->_event( `APPLY` )
        )->tag( `Label`
            )->a( n = `text` v = `Keep lines together`
        )->tag( `StepInput`
            )->a( n = `value`   v = client->_bind( ms_head-keep_lines )
            )->a( n = `min`     v = `0`
            )->a( n = `max`     v = `10`
            )->a( n = `tooltip` v = `At least this many lines of a paragraph on a page - 0 for any`
            )->a( n = `change`  v = client->_event( `APPLY` )
        )->tag( n = `Title` ns = `core`
            )->a( n = `text` v = `Files`
        )->tag( `Label`
            )->a( n = `text` v = `Font`
        )->tag( `Text`
            )->a( n = `text` v = client->_bind( ms_head-font_info )
        )->tag( `Label`
        )->tag( n = `FileUploader` ns = `z2ui5`
            )->a( n = `value`             v = client->_bind( mv_upload )
            )->a( n = `path`              v = client->_bind( mv_upload_name )
            )->a( n = `buttonText`        v = `TrueType or OpenType`
            )->a( n = `tooltip`           v = `Embedded, for every character the standard fonts do not have - and for PDF/A`
            )->a( n = `fileType`          v = `ttf,otf,ttc`
            )->a( n = `checkDirectUpload` v = `true`
            )->a( n = `upload`            v = client->_event( `FONT_UPLOAD` )
        )->tag( `Button`
            )->a( n = `text`    v = `Remove the font`
            )->a( n = `icon`    v = `sap-icon://delete`
            )->a( n = `type`    v = `Transparent`
            )->a( n = `visible` v = client->_bind( ms_head-has_font )
            )->a( n = `press`   v = client->_event( `FONT_CLEAR` )
        )->tag( `Label`
            )->a( n = `text` v = `Background`
        )->tag( `Text`
            )->a( n = `text` v = client->_bind( ms_head-background_info )
        )->tag( `Label`
        )->tag( n = `FileUploader` ns = `z2ui5`
            )->a( n = `value`             v = client->_bind( mv_upload )
            )->a( n = `path`              v = client->_bind( mv_upload_name )
            )->a( n = `buttonText`        v = `PDF, every page`
            )->a( n = `tooltip`           v = `The first page of the file under every page - a letterhead`
            )->a( n = `fileType`          v = `pdf`
            )->a( n = `checkDirectUpload` v = `true`
            )->a( n = `upload`            v = client->_event( `BACKGROUND_UPLOAD` )
        )->tag( n = `FileUploader` ns = `z2ui5`
            )->a( n = `value`             v = client->_bind( mv_upload )
            )->a( n = `path`              v = client->_bind( mv_upload_name )
            )->a( n = `buttonText`        v = `PDF, first page`
            )->a( n = `fileType`          v = `pdf`
            )->a( n = `checkDirectUpload` v = `true`
            )->a( n = `upload`            v = client->_event( `BACKGROUND_FIRST_UPLOAD` )
        )->tag( `Button`
            )->a( n = `text`    v = `Remove the background`
            )->a( n = `icon`    v = `sap-icon://delete`
            )->a( n = `type`    v = `Transparent`
            )->a( n = `visible` v = client->_bind( ms_head-has_background )
            )->a( n = `press`   v = client->_event( `BACKGROUND_CLEAR` )
        )->tag( `Label`
            )->a( n = `text` v = `Archive`
        )->tag( `CheckBox`
            )->a( n = `text`     v = `PDF/A-3b - needs the font above`
            )->a( n = `selected` v = client->_bind( ms_head-pdfa )
            )->a( n = `select`   v = client->_event( `APPLY` ) ).

  ENDMETHOD.

  METHOD popup_code.

    " what is on screen, and the one thing that would keep it from compiling
    DATA lv_hint TYPE string.
    DATA lv_type TYPE string.
      DATA li_data TYPE REF TO z2ui5_if_utk_pdf_data.
    DATA popup TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA temp5 TYPE xsdboolean.
    lv_hint = `The whole class: the definition as it is in the editor, and its implementation with the form in get( ). Create the class with it, or replace its source.`.
    lv_type = `Information`.
    IF z2ui5_cl_utk_pdf_source=>class_name( mv_definition ) IS INITIAL.
      lv_hint = `There is no class in the editor, so this one is made for the form: its attributes are the fields the form names.`.
    ELSEIF z2ui5_cl_utk_pdf_source=>has_interface( mv_definition ) = abap_false.
      lv_hint = |The definition does not name the interface of a form. Add INTERFACES { to_lower(
                    z2ui5_cl_utk_util_context=>rtti_get_ref_type_name( li_data ) ) }. to its public section, or the class does not compile.|.
      lv_type = `Warning`.
    ENDIF.

    temp5 = boolc( mv_unknown_all IS NOT INITIAL ).
    popup = z2ui5_cl_ui5_view_builder=>factory(
        )->ele( n = `FragmentDefinition` ns = `core`
            )->a( n = `xmlns`      v = `sap.m`
            )->a( n = `xmlns:core` v = `sap.ui.core`
            )->a( n = `xmlns:code` v = `sap.ui.codeeditor`

            )->ele( `Dialog`
                )->a( n = `title`         v = `Export: the form as an ABAP class`
                )->a( n = `contentWidth`  v = `70rem`
                )->a( n = `contentHeight` v = `38rem`

                )->tag( `MessageStrip`
                    )->a( n = `text`     t = lv_hint
                    )->a( n = `type`     v = lv_type
                    )->a( n = `showIcon` v = `true`
                    )->a( n = `class`    v = `sapUiTinyMargin`

                )->tag( `MessageStrip`
                    )->a( n = `text`     v = client->_bind( mv_unknown_all )
                    )->a( n = `type`     v = `Warning`
                    )->a( n = `showIcon` v = `true`
                    )->a( n = `visible`  b = temp5
                    )->a( n = `class`    v = `sapUiTinyMargin`

                )->ele( `IconTabBar`
                    )->a( n = `expandable`          v = `false`
                    )->a( n = `applyContentPadding` v = `false`

                    )->ele( `items`

                        )->ele( `IconTabFilter`
                            )->a( n = `key`  v = `CLASS`
                            )->a( n = `text` v = `Class`
                            )->tag( n = `CodeEditor` ns = `code`
                                )->a( n = `type`     v = `abap`
                                )->a( n = `value`    v = client->_bind( mv_code )
                                )->a( n = `editable` v = `false`
                                )->a( n = `height`   v = `28rem`
                        )->end(

                        )->ele( `IconTabFilter`
                            )->a( n = `key`  v = `CALL`
                            )->a( n = `text` v = `Print it`
                            )->tag( n = `CodeEditor` ns = `code`
                                )->a( n = `type`     v = `abap`
                                )->a( n = `value`    v = client->_bind( mv_call )
                                )->a( n = `editable` v = `false`
                                )->a( n = `height`   v = `28rem`
                        )->end(

                        )->ele( `IconTabFilter`
                            )->a( n = `key`  v = `CALL_702`
                            )->a( n = `text` v = `Print it, 7.02`
                            )->tag( n = `CodeEditor` ns = `code`
                                )->a( n = `type`     v = `abap`
                                )->a( n = `value`    v = client->_bind( mv_call_classic )
                                )->a( n = `editable` v = `false`
                                )->a( n = `height`   v = `28rem`
                        )->end(

                    )->end(
                )->end(

                )->ele( `buttons`
                    )->tag( `Button`
                        )->a( n = `text`  v = `Copy class`
                        )->a( n = `icon`  v = `sap-icon://copy`
                        )->a( n = `type`  v = `Emphasized`
                        )->a( n = `press` v = client->_event( `CODE_COPY` )
                    )->tag( `Button`
                        )->a( n = `text`  v = `Copy call`
                        )->a( n = `icon`  v = `sap-icon://copy`
                        )->a( n = `press` v = client->_event( `CALL_COPY` )
                    )->tag( `Button`
                        )->a( n = `text`    v = `Copy 7.02 call`
                        )->a( n = `icon`    v = `sap-icon://copy`
                        )->a( n = `tooltip` v = `For a release before 7.40: no NEW, no VALUE, no inline declarations`
                        )->a( n = `press`   v = client->_event( `CALL_COPY_CLASSIC` )
                    )->tag( `Button`
                        )->a( n = `text`  v = `Close`
                        )->a( n = `press` v = client->follow_up_action( z2ui5_if_client=>cs_event-popup_close ) ).

    client->popup_display( popup->stringify( ) ).

  ENDMETHOD.

  METHOD popup_paste.

    DATA popup TYPE REF TO z2ui5_cl_ui5_view_builder.
    popup = z2ui5_cl_ui5_view_builder=>factory(
        )->ele( n = `FragmentDefinition` ns = `core`
            )->a( n = `xmlns`      v = `sap.m`
            )->a( n = `xmlns:core` v = `sap.ui.core`

            )->ele( `Dialog`
                )->a( n = `title`        v = `Import: the source of a class`
                )->a( n = `contentWidth` v = `64rem`

                )->tag( `TextArea`
                    )->a( n = `value`       v = client->_bind( mv_paste )
                    )->a( n = `placeholder` v = `The source of a class - with its implementation, or the definition alone`
                    )->a( n = `rows`        v = `22`
                    )->a( n = `width`       v = `100%`
                    )->a( n = `wrapping`    v = `Off`

                )->ele( `beginButton`
                    )->tag( `Button`
                        )->a( n = `text`  v = `Import`
                        )->a( n = `type`  v = `Emphasized`
                        )->a( n = `press` v = client->_event( `PASTE_OPEN` )
                )->end(

                )->ele( `endButton`
                    )->tag( `Button`
                        )->a( n = `text`  v = `Cancel`
                        )->a( n = `press` v = client->follow_up_action( z2ui5_if_client=>cs_event-popup_close ) ).

    client->popup_display( popup->stringify( ) ).

  ENDMETHOD.

  METHOD on_event.
    DATA event TYPE string.

    " what the user drew and typed is in the bound attributes: take it over
    " first, whatever the event is. The canvas before the properties - it may
    " have removed the element they belong to
    design_store( ).
    edit_store( ).

    event = client->get_event( ).
    CASE event.
      WHEN `SELECT` OR `ADD_TEXT` OR `ADD_TABLE` OR `ADD_LINE` OR `ADD_RECT` OR `ADD_SPACE` OR `ADD_PAGE_BREAK`
          OR `ADD_IMAGE` OR `ADD_BARCODE` OR `ADD_REPEAT` OR `IMAGE_UPLOAD` OR `IMAGE_CLEAR`
          OR `FONT_UPLOAD` OR `BACKGROUND_UPLOAD` OR `BACKGROUND_FIRST_UPLOAD` OR `FONT_CLEAR` OR `BACKGROUND_CLEAR`
          OR `DELETE` OR `UP` OR `DOWN` OR `COLUMN_ADD` OR `COLUMN_DELETE` OR `FIELD` OR `APPLY` OR `DESIGN`
          OR `MODEL`.
        on_event_element( ).
        refresh( ).
        " the strip above the code is drawn with the view: a new message
        " draws it again
        IF event = `MODEL` AND mv_tab = `CLASS` AND lines( mt_check ) <> mv_check_count.
          view_display( ).
        ENDIF.
      WHEN OTHERS.
        on_event_form( ).
    ENDCASE.

    " what is on screen now is the draft of this browser - unless the
    " event was the draft itself, or nothing changed
    IF event <> `DRAFT` AND event <> `TAB` AND event <> `VIEW` AND event <> `CODE_COPY` AND event <> `CALL_COPY`
        AND event <> `CALL_COPY_CLASSIC` AND event <> `DOWNLOAD` AND event <> `PASTE`.
      draft_store( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event_element.

    DATA lv_index TYPE i.
          FIELD-SYMBOLS <image> TYPE z2ui5_cl_utk_pdf_form=>ty_s_element.
          FIELD-SYMBOLS <element> TYPE z2ui5_cl_utk_pdf_form=>ty_s_element.
          DATA temp277 TYPE z2ui5_cl_utk_pdf_form=>ty_s_column.

    CASE client->get_event( ).

      WHEN `SELECT`.
        " the position in the list, counted from 0
        lv_index = client->get_event_arg( ).
        mv_selected = lv_index + 1.

      WHEN `ADD_TEXT`.
        element_add( z2ui5_cl_utk_pdf_form=>cs_type-text ).
      WHEN `ADD_TABLE`.
        element_add( z2ui5_cl_utk_pdf_form=>cs_type-table ).
      WHEN `ADD_LINE`.
        element_add( z2ui5_cl_utk_pdf_form=>cs_type-line ).
      WHEN `ADD_RECT`.
        element_add( z2ui5_cl_utk_pdf_form=>cs_type-rect ).
      WHEN `ADD_SPACE`.
        element_add( z2ui5_cl_utk_pdf_form=>cs_type-spacer ).
      WHEN `ADD_PAGE_BREAK`.
        element_add( z2ui5_cl_utk_pdf_form=>cs_type-page_break ).
      WHEN `ADD_IMAGE`.
        element_add( z2ui5_cl_utk_pdf_form=>cs_type-image ).
      WHEN `ADD_BARCODE`.
        element_add( z2ui5_cl_utk_pdf_form=>cs_type-barcode ).
      WHEN `ADD_REPEAT`.
        element_add( z2ui5_cl_utk_pdf_form=>cs_type-repeat ).

      WHEN `IMAGE_UPLOAD`.
        image_upload( ).

      WHEN `FONT_UPLOAD`.
        form_upload( `FONT` ).
      WHEN `BACKGROUND_UPLOAD`.
        form_upload( `BACKGROUND` ).
      WHEN `BACKGROUND_FIRST_UPLOAD`.
        form_upload( `BACKGROUND_FIRST` ).
      WHEN `FONT_CLEAR`.
        CLEAR ms_form_rest-fallback_font.
      WHEN `BACKGROUND_CLEAR`.
        CLEAR ms_form_rest-background.
        CLEAR ms_form_rest-background_first.

      WHEN `IMAGE_CLEAR`.
        IF mv_selected >= 1 AND mv_selected <= lines( mt_element ).
          READ TABLE mt_element INDEX mv_selected ASSIGNING <image>.
          CLEAR <image>-image.
        ENDIF.

      WHEN `DELETE`.
        IF mv_selected >= 1 AND mv_selected <= lines( mt_element ).
          DELETE mt_element INDEX mv_selected.
          IF mv_selected > lines( mt_element ).
            mv_selected = lines( mt_element ).
          ENDIF.
        ENDIF.

      WHEN `FIELD`.
        lv_index = client->get_event_arg( ).
        field_use( lv_index + 1 ).

      WHEN `UP`.
        element_move( -1 ).
      WHEN `DOWN`.
        element_move( 1 ).

      WHEN `COLUMN_ADD`.
        IF mv_selected >= 1 AND mv_selected <= lines( mt_element ).
          READ TABLE mt_element INDEX mv_selected ASSIGNING <element>.
          CLEAR temp277.
          temp277-name = `NAME`.
          temp277-title = `Title`.
          temp277-width = 0.
          temp277-align = `L`.
          INSERT temp277 INTO TABLE <element>-t_column.
        ENDIF.

      WHEN `COLUMN_DELETE`.
        lv_index = client->get_event_arg( ).
        lv_index = lv_index + 1.
        IF mv_selected >= 1 AND mv_selected <= lines( mt_element ).
          READ TABLE mt_element INDEX mv_selected ASSIGNING <element>.
          IF lv_index >= 1 AND lv_index <= lines( <element>-t_column ).
            DELETE <element>-t_column INDEX lv_index.
          ENDIF.
        ENDIF.

    ENDCASE.

    IF mv_selected < 0 OR mv_selected > lines( mt_element ).
      mv_selected = 0.
    ENDIF.

  ENDMETHOD.

  METHOD on_event_form.
        DATA ls_new TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
        DATA temp278 TYPE string_table.
        DATA temp280 TYPE string_table.
        DATA temp282 TYPE string_table.
        DATA lv_file TYPE string.
        DATA temp284 TYPE string_table.
        DATA temp40 LIKE LINE OF temp284.

    CASE client->get_event( ).

      WHEN `NEW`.
        " a new form has the layout of the one it replaces
        ls_new = z2ui5_cl_utk_pdf_form=>new_form( ).
        ls_new-absolute = ms_head-absolute.
        form_set( ls_new ).
        view_display( ).

      WHEN `SAMPLE`.
        sample_set( client->get_event_arg( ) ).
        view_display( ).

      WHEN `TAB`.
        " another content of the left pane; the tab itself is bound
        view_display( ).

      WHEN `LAYOUT`.
        " the other layout is another third pane, and other buttons
        mv_show_pdf = abap_false.
        layout_switch( ).
        refresh( ).
        view_display( ).

      WHEN `DRAFT`.
        draft_restore( client->get_event_arg( ) ).

      WHEN `VIEW`.
        " the switch above the right pane; its key is bound
        mv_show_pdf = boolc( mv_view = `PDF` ).
        refresh( ).
        view_display( ).

      WHEN `CODE`.
        mv_code = code( ).
        mv_call = call( ).
        mv_call_classic = call( abap_true ).
        popup_code( ).

      WHEN `CODE_COPY`.
        CLEAR temp278.
        INSERT mv_code INTO TABLE temp278.
        client->follow_up_action( val   = z2ui5_if_client=>cs_event-clipboard_copy
                                  t_arg = temp278 ).
        client->message_toast_display( `The class is copied` ).

      WHEN `CALL_COPY`.
        CLEAR temp280.
        INSERT mv_call INTO TABLE temp280.
        client->follow_up_action( val   = z2ui5_if_client=>cs_event-clipboard_copy
                                  t_arg = temp280 ).
        client->message_toast_display( `The call is copied` ).

      WHEN `CALL_COPY_CLASSIC`.
        CLEAR temp282.
        INSERT mv_call_classic INTO TABLE temp282.
        client->follow_up_action( val   = z2ui5_if_client=>cs_event-clipboard_copy
                                  t_arg = temp282 ).
        client->message_toast_display( `The 7.02 call is copied` ).

      WHEN `PASTE`.
        CLEAR mv_paste.
        popup_paste( ).

      WHEN `PASTE_OPEN`.
        form_paste( ).

      WHEN `DOWNLOAD`.
        lv_file = to_lower( z2ui5_cl_utk_pdf_source=>class_name( mv_definition ) ).
        IF lv_file IS INITIAL.
          lv_file = `form`.
        ENDIF.
        CLEAR temp284.
        INSERT mv_pdf INTO TABLE temp284.
        temp40 = |{ lv_file }.pdf|.
        INSERT temp40 INTO TABLE temp284.
        client->follow_up_action( val   = z2ui5_if_client=>cs_event-download_b64_file
                                  t_arg = temp284 ).

    ENDCASE.

  ENDMETHOD.

  METHOD refresh.

    DATA ls_row TYPE ty_s_row.
    DATA temp6 TYPE xsdboolean.
    DATA temp286 TYPE z2ui5_cl_pdf_editor=>ty_s_head-font_info.
    DATA temp7 TYPE xsdboolean.
      DATA temp287 TYPE string.
    DATA lr_data TYPE REF TO data.
      FIELD-SYMBOLS <sample> TYPE data.
    FIELD-SYMBOLS <element> LIKE LINE OF mt_element.
      DATA lv_index LIKE sy-tabix.
          DATA temp288 TYPE string.
      DATA lt_unknown TYPE string_table.
    DATA ls_unknown LIKE LINE OF mt_unknown.
      DATA lv_unknown TYPE string.

    " the class as the editor has it: its name, and sample values for what
    " it declares - for the fields the form is offered and for the printout
    ms_head-data_class = z2ui5_cl_utk_pdf_source=>class_name( mv_definition ).
    mv_title = `PDF Form Editor`.
    IF ms_head-data_class IS NOT INITIAL.
      mv_title = |PDF Form Editor: { to_lower( ms_head-data_class ) }|.
    ENDIF.
    mt_check = z2ui5_cl_utk_pdf_source=>check( mv_definition ).

    " the files the form carries
    temp6 = boolc( ms_form_rest-fallback_font IS NOT INITIAL ).
    ms_head-has_font = temp6.
    IF ms_head-has_font = abap_true.
      temp286 = |A TrueType font, { xstrlen( ms_form_rest-fallback_font ) } bytes|.
    ELSE.
      temp286 = `None: the standard fonts, Western European text`.
    ENDIF.
    ms_head-font_info = temp286.
    temp7 = boolc( ms_form_rest-background IS NOT INITIAL OR ms_form_rest-background_first IS NOT INITIAL ).
    ms_head-has_background = temp7.
    ms_head-background_info = `None`.
    IF ms_form_rest-background IS NOT INITIAL.
      ms_head-background_info = |Every page: a PDF of { xstrlen( ms_form_rest-background ) } bytes|.
    ENDIF.
    IF ms_form_rest-background_first IS NOT INITIAL.
      IF ms_form_rest-background IS NOT INITIAL.
        temp287 = |{ ms_head-background_info }; |.
      ELSE.
        CLEAR temp287.
      ENDIF.
      ms_head-background_info = |{ temp287 }| &&
                                |the first page: a PDF of { xstrlen( ms_form_rest-background_first ) } bytes|.
    ENDIF.

    lr_data = z2ui5_cl_utk_pdf_source=>sample_data( mv_definition ).
    field_list( lr_data ).

    " without a class nothing is declared, and there is nothing to say
    CLEAR mt_unknown.
    IF lr_data IS BOUND AND ms_head-data_class IS NOT INITIAL.
      ASSIGN lr_data->* TO <sample>.
      mt_unknown = z2ui5_cl_utk_pdf_form=>check( val  = form( )
                                             data = <sample> ).
    ENDIF.

    CLEAR mt_list.
    CLEAR mv_unknown_all.
    LOOP AT mt_element ASSIGNING <element>.
      lv_index = sy-tabix.
      CLEAR ls_row.
      ls_row-title = <element>-name.
      ls_row-highlight = `None`.
      ls_row-state = `None`.
      IF sy-tabix = mv_selected.
        ls_row-highlight = `Information`.
      ENDIF.

      CASE <element>-type.
        WHEN z2ui5_cl_utk_pdf_form=>cs_type-text.
          ls_row-icon = `sap-icon://text`.
          ls_row-info = <element>-text.
        WHEN z2ui5_cl_utk_pdf_form=>cs_type-table.
          ls_row-icon = `sap-icon://table-view`.
          ls_row-info = |{ lines( <element>-t_column ) } columns from { <element>-source }|.
        WHEN z2ui5_cl_utk_pdf_form=>cs_type-line.
          ls_row-icon = `sap-icon://less`.
          ls_row-info = `Line`.
        WHEN z2ui5_cl_utk_pdf_form=>cs_type-rect.
          ls_row-icon = `sap-icon://border`.
          ls_row-info = |Box { <element>-w } x { <element>-h } mm|.
        WHEN z2ui5_cl_utk_pdf_form=>cs_type-image.
          ls_row-icon = `sap-icon://picture`.
          IF <element>-image IS NOT INITIAL.
            ls_row-info = |Image, { xstrlen( <element>-image ) } bytes|.
          ELSEIF <element>-source IS NOT INITIAL.
            ls_row-info = |Image from { <element>-source }|.
          ELSE.
            ls_row-info = `Image - none yet`.
          ENDIF.
        WHEN z2ui5_cl_utk_pdf_form=>cs_type-barcode.
          ls_row-icon = `sap-icon://bar-code`.
          IF <element>-symbology IS INITIAL.
            temp288 = `Barcode`.
          ELSE.
            temp288 = <element>-symbology.
          ENDIF.
          ls_row-info = |{ temp288 } { <element>-text }|.
        WHEN z2ui5_cl_utk_pdf_form=>cs_type-repeat.
          ls_row-icon = `sap-icon://list`.
          ls_row-info = |Block per row of { <element>-source }|.
        WHEN z2ui5_cl_utk_pdf_form=>cs_type-spacer.
          ls_row-icon = `sap-icon://resize-vertical`.
          ls_row-info = |Space { <element>-h } mm|.
        WHEN z2ui5_cl_utk_pdf_form=>cs_type-page_break.
          ls_row-icon = `sap-icon://paging`.
          ls_row-info = `Page break`.
        WHEN OTHERS.
          ls_row-icon = `sap-icon://question-mark`.
          ls_row-info = <element>-type.
      ENDCASE.

      IF ls_row-title IS INITIAL.
        ls_row-title = ls_row-info.
        CLEAR ls_row-info.
      ENDIF.
      IF <element>-fixed = abap_true AND ls_row-info IS NOT INITIAL.
        ls_row-info = |{ ls_row-info } (fixed)|.
      ENDIF.
      IF <element>-block IS NOT INITIAL.
        ls_row-info = |{ ls_row-info } - in block { <element>-block }|.
      ENDIF.
      IF <element>-condition IS NOT INITIAL.
        ls_row-info = |{ ls_row-info } - if { <element>-condition }|.
      ENDIF.

      " what the element names and the class does not have
      lt_unknown = unknown_of( lv_index ).
      IF lt_unknown IS NOT INITIAL.
        ls_row-state = `Warning`.
        ls_row-status = concat_lines_of( table = lt_unknown
                                         sep   = `, ` ).
      ENDIF.
      INSERT ls_row INTO TABLE mt_list.
    ENDLOOP.
    " what the whole form names, its header and footer too - each once
    LOOP AT mt_unknown INTO ls_unknown.
      IF ls_unknown-name IS INITIAL.
        CONTINUE.
      ENDIF.
      lv_unknown = to_upper( ls_unknown-name ).
      IF ls_unknown-part = z2ui5_cl_utk_pdf_form=>cs_part-text OR ls_unknown-part = z2ui5_cl_utk_pdf_form=>cs_part-header
          OR ls_unknown-part = z2ui5_cl_utk_pdf_form=>cs_part-footer.
        lv_unknown = |\{{ lv_unknown }\}|.
      ENDIF.
      IF mv_unknown_all NS | { lv_unknown }|.
        mv_unknown_all = |{ mv_unknown_all } { lv_unknown }|.
      ENDIF.
    ENDLOOP.
    IF mv_unknown_all IS NOT INITIAL.
      mv_unknown_all = |The form names what the class does not declare:{ mv_unknown_all }. It prints as it is written.|.
    ENDIF.

    edit_load( ).
    design_load( ).
    preview( lr_data ).

  ENDMETHOD.

  METHOD preview.

    FIELD-SYMBOLS <data> TYPE any.
        DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
        DATA lv_file TYPE xstring.
        DATA lx_render TYPE REF TO z2ui5_cx_utk_util_error.

    " the printout of the form as it is: with sample values for the fields
    " of its class, or without data, so that the placeholders show. A form
    " that does not print - a colour that is none - keeps the last printout
    " on screen
    TRY.
        ls_form = form( ).
        IF data IS BOUND.
          ASSIGN data->* TO <data>.
          lv_file = z2ui5_cl_utk_pdf_form=>render( val  = ls_form
                                               data = <data> ).
        ELSE.
          lv_file = z2ui5_cl_utk_pdf_form=>render( ls_form ).
        ENDIF.
        mv_pdf = `data:application/pdf;base64,` && z2ui5_cl_utk_util_context=>conv_encode_x_base64( lv_file ).
        " base64 has no character that would end the attribute
        mv_preview = |<iframe title="Preview" style="width:100%;height:100%;border:none" src="{ mv_pdf }"></iframe>|.
      CATCH z2ui5_cx_utk_util_error INTO lx_render.
        client->message_toast_display( lx_render->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD field_list.

    DATA ls_field TYPE ty_s_field.

    FIELD-SYMBOLS <data> TYPE any.
    DATA lt_field TYPE z2ui5_cl_utk_pdf_form=>ty_t_field.
    FIELD-SYMBOLS <field> LIKE LINE OF lt_field.
            DATA temp289 TYPE z2ui5_cl_cci_pdf_designer=>ty_s_value.

    CLEAR mt_field.
    CLEAR mt_value.
    lt_field = z2ui5_cl_utk_pdf_source=>fields( mv_definition ).
    IF data IS BOUND.
      ASSIGN data->* TO <data>.
    ENDIF.

    LOOP AT lt_field ASSIGNING <field>.
      CLEAR ls_field.
      ls_field-path = <field>-path.
      ls_field-kind = <field>-kind.
      ls_field-parent = <field>-parent.
      CASE <field>-kind.
        WHEN z2ui5_cl_utk_pdf_form=>cs_field_kind-table.
          ls_field-icon = `sap-icon://table-view`.
          ls_field-info = `Table`.
        WHEN z2ui5_cl_utk_pdf_form=>cs_field_kind-column.
          ls_field-icon = `sap-icon://table-column`.
          ls_field-info = |Column of { <field>-parent }|.
        WHEN OTHERS.
          ls_field-icon = `sap-icon://tag`.
          ls_field-info = |\{{ <field>-path }\}|.
          " what the canvas shows in the place of the placeholder - without
          " sample data the placeholder itself
          IF <data> IS ASSIGNED.
            CLEAR temp289.
            temp289-path = <field>-path.
            temp289-value = z2ui5_cl_utk_pdf_form=>resolve( val = ls_field-info data = <data> ).
            INSERT temp289 INTO TABLE mt_value.
          ENDIF.
      ENDCASE.
      INSERT ls_field INTO TABLE mt_field.
    ENDLOOP.

  ENDMETHOD.

  METHOD field_use.

    DATA ls_column TYPE z2ui5_cl_utk_pdf_form=>ty_s_column.
    DATA ls_field LIKE LINE OF mt_field.
    FIELD-SYMBOLS <temp41> LIKE LINE OF mt_field.
    DATA temp42 LIKE sy-tabix.
    DATA lv_type TYPE string.
      FIELD-SYMBOLS <element> TYPE z2ui5_cl_utk_pdf_form=>ty_s_element.
        FIELD-SYMBOLS <column> LIKE LINE OF mt_field.

    IF val < 1 OR val > lines( mt_field ).
      RETURN.
    ENDIF.
    temp42 = sy-tabix.
    READ TABLE mt_field INDEX val ASSIGNING <temp41>.
    sy-tabix = temp42.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_field = <temp41>.

    " the selected element, when there is one
    lv_type = ``.
    IF mv_selected >= 1 AND mv_selected <= lines( mt_element ).
      READ TABLE mt_element INDEX mv_selected ASSIGNING <element>.
      lv_type = <element>-type.
    ENDIF.

    CASE ls_field-kind.

      WHEN z2ui5_cl_utk_pdf_form=>cs_field_kind-value.
        IF lv_type <> z2ui5_cl_utk_pdf_form=>cs_type-text AND lv_type <> z2ui5_cl_utk_pdf_form=>cs_type-barcode.
          client->message_toast_display( `Select a text to put the field into` ).
          RETURN.
        ENDIF.
        " with the format it is printed in, for the user who prints
        IF mv_field_format IS INITIAL OR lv_type = z2ui5_cl_utk_pdf_form=>cs_type-barcode.
          <element>-text = |{ <element>-text }\{{ ls_field-path }\}|.
        ELSE.
          <element>-text = |{ <element>-text }\{{ ls_field-path }:{ mv_field_format }\}|.
        ENDIF.

      WHEN z2ui5_cl_utk_pdf_form=>cs_field_kind-table.
        " the rows of a selected REPEAT element
        IF lv_type = z2ui5_cl_utk_pdf_form=>cs_type-repeat.
          <element>-source = ls_field-path.
          RETURN.
        ENDIF.
        " into the selected table, or into a new one behind the selection
        IF lv_type <> z2ui5_cl_utk_pdf_form=>cs_type-table.
          element_add( z2ui5_cl_utk_pdf_form=>cs_type-table ).
          READ TABLE mt_element INDEX mv_selected ASSIGNING <element>.
        ENDIF.
        <element>-source = ls_field-path.
        CLEAR <element>-t_column.
        LOOP AT mt_field ASSIGNING <column>
             WHERE kind = z2ui5_cl_utk_pdf_form=>cs_field_kind-column AND parent = ls_field-path.
          ls_column-name = <column>-path.
          ls_column-title = <column>-path.
          ls_column-width = 0.
          ls_column-align = `L`.
          INSERT ls_column INTO TABLE <element>-t_column.
        ENDLOOP.

      WHEN z2ui5_cl_utk_pdf_form=>cs_field_kind-column.
        IF lv_type <> z2ui5_cl_utk_pdf_form=>cs_type-table.
          client->message_toast_display( `Select a table to add the column to` ).
          RETURN.
        ENDIF.
        IF <element>-source IS INITIAL.
          <element>-source = ls_field-parent.
        ENDIF.
        ls_column-name = ls_field-path.
        ls_column-title = ls_field-path.
        ls_column-width = 0.
        ls_column-align = `L`.
        INSERT ls_column INTO TABLE <element>-t_column.

    ENDCASE.

  ENDMETHOD.

  METHOD edit_store.
    FIELD-SYMBOLS <element> TYPE z2ui5_cl_utk_pdf_form=>ty_s_element.
      DATA temp290 TYPE z2ui5_cl_utk_pdf_form=>ty_s_element-symbology.
      DATA temp291 TYPE z2ui5_cl_utk_pdf_layout=>ty_s_table_options-border.

    IF mv_selected < 1 OR mv_selected > lines( mt_element ).
      RETURN.
    ENDIF.

    " only what differs from what was put on screen: the canvas may have
    " moved the element since, and a field nobody typed into would put it back
    READ TABLE mt_element INDEX mv_selected ASSIGNING <element>.
    IF ms_edit-name <> ms_edit_sent-name.
      <element>-name = ms_edit-name.
    ENDIF.
    IF ms_edit-fixed <> ms_edit_sent-fixed.
      <element>-fixed = ms_edit-fixed.
    ENDIF.
    IF ms_edit-every_page <> ms_edit_sent-every_page.
      <element>-every_page = ms_edit-every_page.
    ENDIF.
    IF ms_edit-x <> ms_edit_sent-x.
      <element>-x = ms_edit-x.
    ENDIF.
    IF ms_edit-y <> ms_edit_sent-y.
      <element>-y = ms_edit-y.
    ENDIF.
    IF ms_edit-w <> ms_edit_sent-w.
      <element>-w = ms_edit-w.
    ENDIF.
    IF ms_edit-h <> ms_edit_sent-h.
      <element>-h = ms_edit-h.
    ENDIF.
    IF ms_edit-text <> ms_edit_sent-text.
      <element>-text = ms_edit-text.
    ENDIF.
    IF ms_edit-font <> ms_edit_sent-font.
      <element>-font = ms_edit-font.
    ENDIF.
    IF ms_edit-size <> ms_edit_sent-size.
      <element>-size = ms_edit-size.
    ENDIF.
    IF ms_edit-color <> ms_edit_sent-color.
      <element>-color = ms_edit-color.
    ENDIF.
    IF ms_edit-align <> ms_edit_sent-align.
      <element>-align = ms_edit-align.
    ENDIF.
    IF ms_edit-fill <> ms_edit_sent-fill.
      <element>-fill = ms_edit-fill.
    ENDIF.
    IF ms_edit-source <> ms_edit_sent-source.
      <element>-source = ms_edit-source.
    ENDIF.
    IF ms_edit-condition <> ms_edit_sent-condition.
      <element>-condition = condense( ms_edit-condition ).
    ENDIF.
    IF ms_edit-block <> ms_edit_sent-block.
      <element>-block = condense( ms_edit-block ).
    ENDIF.
    IF ms_edit-markup <> ms_edit_sent-markup.
      <element>-markup = ms_edit-markup.
    ENDIF.
    IF ms_edit-angle <> ms_edit_sent-angle.
      <element>-angle = ms_edit-angle.
    ENDIF.
    IF ms_edit-opacity <> ms_edit_sent-opacity.
      <element>-opacity = ms_edit-opacity.
    ENDIF.
    IF ms_edit-radius <> ms_edit_sent-radius.
      <element>-radius = ms_edit-radius.
    ENDIF.
    IF ms_edit-bookmark <> ms_edit_sent-bookmark.
      <element>-bookmark = ms_edit-bookmark.
    ENDIF.
    IF ms_edit-symbology <> ms_edit_sent-symbology.
      IF ms_edit-symbology <> `CODE128`.
        temp290 = ms_edit-symbology.
      ELSE.
        CLEAR temp290.
      ENDIF.
      <element>-symbology = temp290.
    ENDIF.
    IF ms_edit-sum <> ms_edit_sent-sum.
      <element>-options-t_sum = text_names( ms_edit-sum ).
    ENDIF.
    IF ms_edit-total_text <> ms_edit_sent-total_text.
      <element>-options-total_text = ms_edit-total_text.
    ENDIF.
    IF ms_edit-group <> ms_edit_sent-group.
      <element>-options-group = to_upper( condense( ms_edit-group ) ).
    ENDIF.
    IF ms_edit-carry <> ms_edit_sent-carry.
      <element>-options-carry = ms_edit-carry.
    ENDIF.
    IF ms_edit-zebra <> ms_edit_sent-zebra.
      <element>-options-zebra = ms_edit-zebra.
    ENDIF.
    IF ms_edit-border <> ms_edit_sent-border.
      IF ms_edit-border <> `GRID`.
        temp291 = ms_edit-border.
      ELSE.
        CLEAR temp291.
      ENDIF.
      <element>-options-border = temp291.
    ENDIF.
    IF ms_edit-header_fill <> ms_edit_sent-header_fill.
      <element>-options-header_fill = ms_edit-header_fill.
    ENDIF.
    IF mt_column <> mt_column_sent.
      <element>-t_column = mt_column.
    ENDIF.

  ENDMETHOD.

  METHOD design_load.

    DATA ls_row TYPE ty_s_design.
      FIELD-SYMBOLS <element> LIKE LINE OF mt_element.
        FIELD-SYMBOLS <column> LIKE LINE OF <element>-t_column.
          DATA lv_title TYPE string.
          DATA lv_mime TYPE string.

    CLEAR mt_design.
    IF ms_head-absolute = abap_true.
      LOOP AT mt_element ASSIGNING <element>.
        CLEAR ls_row.
        " the row of the element: how it is found again when it comes back
        ls_row-id = |{ sy-tabix }|.
        ls_row-type = <element>-type.
        ls_row-name = <element>-name.
        ls_row-every_page = <element>-every_page.
        ls_row-x = <element>-x.
        ls_row-y = <element>-y.
        ls_row-w = <element>-w.
        ls_row-h = <element>-h.
        ls_row-text = <element>-text.
        ls_row-font = <element>-font.
        ls_row-size = <element>-size.
        ls_row-color = <element>-color.
        ls_row-align = <element>-align.
        ls_row-fill = <element>-fill.
        ls_row-source = <element>-source.
        ls_row-symbology = <element>-symbology.
        ls_row-angle = <element>-angle.
        ls_row-opacity = <element>-opacity.
        ls_row-radius = <element>-radius.
        ls_row-block = <element>-block.
        LOOP AT <element>-t_column ASSIGNING <column>.
          IF ls_row-columns IS NOT INITIAL.
            ls_row-columns = ls_row-columns && |\n|.
          ENDIF.
          " a title cannot hold the two characters the row is written with
          lv_title = translate( val  = <column>-title
                                      from = |\|\n|
                                      to   = `  ` ).
          ls_row-columns = ls_row-columns && |{ <column>-name }\|{ lv_title }\|{ <column>-width }\|{ <column>-align }|.
        ENDLOOP.
        " the canvas draws an image from a data URI
        IF <element>-image IS NOT INITIAL.
          lv_mime = `image/png`.
          IF xstrlen( <element>-image ) >= 2 AND <element>-image(2) = 'FFD8'.
            lv_mime = `image/jpeg`.
          ENDIF.
          ls_row-image = |data:{ lv_mime };base64,{ z2ui5_cl_utk_util_context=>conv_encode_x_base64( <element>-image ) }|.
        ENDIF.
        INSERT ls_row INTO TABLE mt_design.
      ENDLOOP.
    ENDIF.
    mt_design_sent = mt_design.

  ENDMETHOD.

  METHOD design_store.

    DATA lt_element  TYPE z2ui5_cl_utk_pdf_form=>ty_t_element.
    DATA ls_element  TYPE z2ui5_cl_utk_pdf_form=>ty_s_element.
    DATA lv_index    TYPE i.
    DATA lv_selected TYPE i.
    FIELD-SYMBOLS <row> LIKE LINE OF mt_design.
        FIELD-SYMBOLS <temp292> LIKE LINE OF mt_element.
        DATA temp293 LIKE sy-tabix.

    " the rows are the canvas's while it is on screen, and they are news
    " only when they differ from the rows it was given
    IF ms_head-absolute = abap_false OR mv_show_pdf = abap_true OR mt_design = mt_design_sent.
      RETURN.
    ENDIF.

    LOOP AT mt_design ASSIGNING <row>.
      " a row that names an element is that element with what was drawn of
      " it - its image, which the canvas never had, stays. One without is new
      CLEAR ls_element.
      lv_index = 0.
      IF <row>-id IS NOT INITIAL AND <row>-id CO `0123456789`.
        lv_index = <row>-id.
      ENDIF.
      IF lv_index >= 1 AND lv_index <= lines( mt_element ).
        temp293 = sy-tabix.
        READ TABLE mt_element INDEX lv_index ASSIGNING <temp292>.
        sy-tabix = temp293.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        ls_element = <temp292>.
        IF lv_index = mv_selected.
          lv_selected = lines( lt_element ) + 1.
        ENDIF.
      ENDIF.
      ls_element-type = <row>-type.
      ls_element-name = <row>-name.
      ls_element-every_page = <row>-every_page.
      ls_element-x = <row>-x.
      ls_element-y = <row>-y.
      ls_element-w = <row>-w.
      ls_element-h = <row>-h.
      ls_element-text = <row>-text.
      ls_element-font = <row>-font.
      ls_element-size = <row>-size.
      ls_element-color = <row>-color.
      ls_element-align = <row>-align.
      ls_element-fill = <row>-fill.
      ls_element-source = <row>-source.
      ls_element-symbology = <row>-symbology.
      ls_element-angle = <row>-angle.
      ls_element-opacity = <row>-opacity.
      ls_element-radius = <row>-radius.
      ls_element-block = <row>-block.
      ls_element-t_column = design_columns( val = <row>-columns
                                            old = ls_element-t_column ).
      " an image the canvas was given or the user put on it
      IF <row>-image CS `;base64,`.
        ls_element-image = z2ui5_cl_utk_util_context=>conv_decode_x_base64(
                               substring_after( val = <row>-image
                                                sub = `;base64,` ) ).
      ENDIF.
      INSERT ls_element INTO TABLE lt_element.
    ENDLOOP.

    " the properties on screen stay as they are: what was typed into them
    " is taken over next, for the element the selection followed
    mt_element = lt_element.
    mv_selected = lv_selected.

  ENDMETHOD.

  METHOD design_columns.

    DATA ls_column TYPE z2ui5_cl_utk_pdf_form=>ty_s_column.
    DATA ls_old    TYPE z2ui5_cl_utk_pdf_form=>ty_s_column.
    DATA lv_index  TYPE i.
    DATA lv_width  TYPE string.

    DATA lv_line_feed TYPE string.
    TYPES temp1 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_line TYPE temp1.
    DATA lv_line LIKE LINE OF lt_line.
    lv_line_feed = |\n|.
    SPLIT val AT lv_line_feed INTO TABLE lt_line.
    LOOP AT lt_line INTO lv_line.
      IF lv_line IS INITIAL.
        CONTINUE.
      ENDIF.
      CLEAR ls_column.
      CLEAR lv_width.
      SPLIT lv_line AT `|` INTO ls_column-name ls_column-title lv_width ls_column-align.
      TRY.
          ls_column-width = lv_width.
        CATCH cx_sy_conversion_error.
          ls_column-width = 0.
      ENDTRY.
      IF ls_column-align IS INITIAL.
        ls_column-align = `L`.
      ENDIF.
      " what the row does not carry - the barcode of a column - stays as it
      " was, for a column at the same place of the same field
      lv_index = lines( result ) + 1.
      READ TABLE old INDEX lv_index INTO ls_old.
      IF sy-subrc = 0 AND ls_old-name = ls_column-name.
        ls_column-symbology = ls_old-symbology.
        ls_column-height = ls_old-height.
      ENDIF.
      INSERT ls_column INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD edit_load.
    FIELD-SYMBOLS <element> TYPE z2ui5_cl_utk_pdf_form=>ty_s_element.
            DATA lo_image TYPE REF TO z2ui5_cl_utk_pdf_image.
            DATA lx_image TYPE REF TO z2ui5_cx_utk_util_error.
    DATA lt_unknown TYPE string_table.
    DATA lv_absolute LIKE ms_head-absolute.
    DATA lv_fixed TYPE abap_bool.
    DATA temp8 TYPE xsdboolean.
    DATA lv_choice TYPE abap_bool.
    DATA temp9 TYPE xsdboolean.
    DATA temp10 TYPE xsdboolean.
    DATA temp11 TYPE xsdboolean.
        DATA temp12 TYPE xsdboolean.

    CLEAR ms_edit.
    CLEAR ms_show.
    CLEAR mv_unknown.
    CLEAR mt_column.
    CLEAR ms_edit_sent.
    CLEAR mt_column_sent.
    IF mv_selected < 1 OR mv_selected > lines( mt_element ).
      RETURN.
    ENDIF.

    READ TABLE mt_element INDEX mv_selected ASSIGNING <element>.
    ms_edit-type = <element>-type.
    ms_edit-name = <element>-name.
    ms_edit-fixed = <element>-fixed.
    ms_edit-every_page = <element>-every_page.
    ms_edit-x = <element>-x.
    ms_edit-y = <element>-y.
    ms_edit-w = <element>-w.
    ms_edit-h = <element>-h.
    ms_edit-text = <element>-text.
    ms_edit-font = <element>-font.
    ms_edit-size = <element>-size.
    ms_edit-color = <element>-color.
    ms_edit-align = <element>-align.
    ms_edit-fill = <element>-fill.
    ms_edit-source = <element>-source.
    ms_edit-condition = <element>-condition.
    ms_edit-block = <element>-block.
    ms_edit-markup = <element>-markup.
    ms_edit-angle = <element>-angle.
    ms_edit-opacity = <element>-opacity.
    ms_edit-radius = <element>-radius.
    ms_edit-bookmark = <element>-bookmark.
    ms_edit-symbology = <element>-symbology.
    IF ms_edit-symbology IS INITIAL.
      ms_edit-symbology = `CODE128`.
    ENDIF.
    ms_edit-sum = names_text( <element>-options-t_sum ).
    ms_edit-total_text = <element>-options-total_text.
    ms_edit-group = <element>-options-group.
    ms_edit-carry = <element>-options-carry.
    ms_edit-zebra = <element>-options-zebra.
    ms_edit-border = <element>-options-border.
    IF ms_edit-border IS INITIAL.
      ms_edit-border = `GRID`.
    ENDIF.
    ms_edit-header_fill = <element>-options-header_fill.
    mt_column = <element>-t_column.

    " an image says what it is: its file, or the field it comes from
    IF <element>-type = z2ui5_cl_utk_pdf_form=>cs_type-image.
      ms_edit-image_info = `No image yet: upload one, or name a field of the class that holds its bytes.`.
      IF <element>-image IS NOT INITIAL.
        TRY.
            CREATE OBJECT lo_image TYPE z2ui5_cl_utk_pdf_image EXPORTING content = <element>-image resource = `Im1`.
            ms_edit-image_info = |{ lo_image->format( ) }, { lo_image->width( ) } x { lo_image->height( ) } pixels, | &&
                                 |{ xstrlen( <element>-image ) } bytes in the form|.
          CATCH z2ui5_cx_utk_util_error INTO lx_image.
            ms_edit-image_info = lx_image->get_text( ).
        ENDTRY.
      ELSEIF <element>-source IS NOT INITIAL.
        ms_edit-image_info = |The bytes of { <element>-source } - the form carries none|.
      ENDIF.
    ENDIF.
    ms_edit_sent = ms_edit.
    mt_column_sent = mt_column.

    " what it names and the class does not declare
    lt_unknown = unknown_of( mv_selected ).
    IF lt_unknown IS NOT INITIAL.
      ms_show-unknown = abap_true.
      mv_unknown = |{ concat_lines_of( table = lt_unknown
                                       sep   = `, ` ) }: not in the class, printed as written|.
    ENDIF.

    " a box is always at its position; a text or a line may be, and in an
    " absolute form everything is
    lv_absolute = ms_head-absolute.
    temp8 = boolc( <element>-fixed = abap_true OR lv_absolute = abap_true OR <element>-type = z2ui5_cl_utk_pdf_form=>cs_type-rect ).
    lv_fixed = temp8.
    temp9 = boolc( lv_absolute = abap_false ).
    lv_choice = temp9.

    ms_show-element = abap_true.
    " what may depend on the data, and what may be repeated
    temp10 = boolc( <element>-type <> z2ui5_cl_utk_pdf_form=>cs_type-page_break ).
    ms_show-condition = temp10.
    temp11 = boolc( <element>-type <> z2ui5_cl_utk_pdf_form=>cs_type-repeat AND <element>-type <> z2ui5_cl_utk_pdf_form=>cs_type-page_break ).
    ms_show-block = temp11.
    CASE <element>-type.
      WHEN z2ui5_cl_utk_pdf_form=>cs_type-text.
        ms_show-text = abap_true.
        ms_show-align = abap_true.
        ms_show-font = abap_true.
        ms_show-markup = abap_true.
        ms_show-bookmark = abap_true.
        ms_show-fixed = lv_choice.
        ms_show-position = lv_fixed.
        ms_show-width = lv_fixed.
        " the height: what a text of an absolute form is drawn in, and pushes
        ms_show-height = lv_absolute.
        ms_show-rotate = lv_fixed.
      WHEN z2ui5_cl_utk_pdf_form=>cs_type-barcode.
        " the size is that of the text below the bars
        ms_show-barcode = abap_true.
        ms_show-font = abap_true.
        ms_show-fixed = lv_choice.
        ms_show-position = lv_fixed.
        ms_show-width = abap_true.
        ms_show-height = abap_true.
        ms_show-rotate = lv_fixed.
      WHEN z2ui5_cl_utk_pdf_form=>cs_type-image.
        ms_show-image = abap_true.
        temp12 = boolc( <element>-image IS NOT INITIAL ).
        ms_show-bytes = temp12.
        ms_show-fixed = lv_choice.
        ms_show-position = lv_fixed.
        ms_show-width = abap_true.
        ms_show-height = abap_true.
        ms_show-rotate = lv_fixed.
      WHEN z2ui5_cl_utk_pdf_form=>cs_type-table.
        ms_show-font = abap_true.
        ms_show-table = abap_true.
        ms_show-rows = abap_true.
        ms_show-position = lv_absolute.
        ms_show-width = lv_absolute.
      WHEN z2ui5_cl_utk_pdf_form=>cs_type-repeat.
        " in an absolute form a block is h mm high, from y on
        ms_show-rows = abap_true.
        ms_show-position = lv_absolute.
        ms_show-width = lv_absolute.
        ms_show-height = lv_absolute.
      WHEN z2ui5_cl_utk_pdf_form=>cs_type-line.
        ms_show-fixed = lv_choice.
        ms_show-position = lv_fixed.
        ms_show-width = lv_fixed.
        ms_show-height = lv_fixed.
      WHEN z2ui5_cl_utk_pdf_form=>cs_type-rect.
        ms_show-position = abap_true.
        ms_show-width = abap_true.
        ms_show-height = abap_true.
        ms_show-fill = abap_true.
        ms_show-rotate = abap_true.
        ms_show-radius = abap_true.
      WHEN z2ui5_cl_utk_pdf_form=>cs_type-spacer.
        ms_show-height = abap_true.
    ENDCASE.

  ENDMETHOD.

  METHOD element_add.

    DATA ls_element TYPE z2ui5_cl_utk_pdf_form=>ty_s_element.
        DATA temp294 TYPE z2ui5_cl_utk_pdf_form=>ty_t_column.
        DATA temp295 LIKE LINE OF temp294.
        DATA ls_field LIKE LINE OF mt_field.

    ls_element-type = type.
    CASE type.
      WHEN z2ui5_cl_utk_pdf_form=>cs_type-text.
        ls_element-text = `Text`.
        ls_element-font = `Helvetica`.
        ls_element-size = 10.
        ls_element-align = `L`.
      WHEN z2ui5_cl_utk_pdf_form=>cs_type-table.
        ls_element-source = `T_ITEMS`.
        ls_element-font = `Helvetica`.
        ls_element-size = 9.
        CLEAR temp294.
        temp295-name = `POS`.
        temp295-title = `Pos`.
        temp295-width = 15.
        temp295-align = `R`.
        INSERT temp295 INTO TABLE temp294.
        temp295-name = `TEXT`.
        temp295-title = `Text`.
        temp295-width = 0.
        temp295-align = `L`.
        INSERT temp295 INTO TABLE temp294.
        ls_element-t_column = temp294.
      WHEN z2ui5_cl_utk_pdf_form=>cs_type-rect.
        ls_element-fixed = abap_true.
        ls_element-x = 20.
        ls_element-y = 20.
        ls_element-w = 60.
        ls_element-h = 25.
      WHEN z2ui5_cl_utk_pdf_form=>cs_type-spacer.
        ls_element-h = 5.
      WHEN z2ui5_cl_utk_pdf_form=>cs_type-image.
        ls_element-name = `Image`.
        ls_element-w = 40.
      WHEN z2ui5_cl_utk_pdf_form=>cs_type-barcode.
        " the first field of the class, or a number
        ls_element-name = `Barcode`.
        ls_element-text = `4711`.
        LOOP AT mt_field INTO ls_field WHERE kind = z2ui5_cl_utk_pdf_form=>cs_field_kind-value.
          ls_element-text = |\{{ ls_field-path }\}|.
          EXIT.
        ENDLOOP.
        ls_element-font = `Helvetica`.
        ls_element-size = 8.
        ls_element-h = 15.
      WHEN z2ui5_cl_utk_pdf_form=>cs_type-repeat.
        " a block per row of the first table of the class: the elements
        " that name it in their block are printed once per row
        ls_element-name = `Block`.
        ls_element-source = `T_ITEMS`.
        LOOP AT mt_field INTO ls_field WHERE kind = z2ui5_cl_utk_pdf_form=>cs_field_kind-table.
          ls_element-source = ls_field-path.
          EXIT.
        ENDLOOP.
        ls_element-h = 10.
    ENDCASE.

    " on a canvas an element needs a place and a size to be seen: at the
    " top left of the page, to be dragged from there
    IF ms_head-absolute = abap_true.
      ls_element-x = ms_head-margin_left.
      ls_element-y = ms_head-margin_top.
      CASE type.
        WHEN z2ui5_cl_utk_pdf_form=>cs_type-text.
          ls_element-w = 80.
          ls_element-h = 6.
        WHEN z2ui5_cl_utk_pdf_form=>cs_type-table.
          ls_element-h = 20.
        WHEN z2ui5_cl_utk_pdf_form=>cs_type-line.
          ls_element-w = 100.
        WHEN z2ui5_cl_utk_pdf_form=>cs_type-rect.
          ls_element-fixed = abap_false.
        WHEN z2ui5_cl_utk_pdf_form=>cs_type-image.
          ls_element-h = 40.
        WHEN z2ui5_cl_utk_pdf_form=>cs_type-barcode.
          ls_element-w = 50.
        WHEN z2ui5_cl_utk_pdf_form=>cs_type-repeat.
          ls_element-w = 170.
      ENDCASE.
    ENDIF.

    " behind the selected element, or at the end
    IF mv_selected >= 1 AND mv_selected < lines( mt_element ).
      mv_selected = mv_selected + 1.
      INSERT ls_element INTO mt_element INDEX mv_selected.
    ELSE.
      INSERT ls_element INTO TABLE mt_element.
      mv_selected = lines( mt_element ).
    ENDIF.

  ENDMETHOD.

  METHOD element_move.

    DATA lv_target TYPE i.
    DATA ls_element LIKE LINE OF mt_element.
    FIELD-SYMBOLS <temp43> LIKE LINE OF mt_element.
    DATA temp44 LIKE sy-tabix.
    lv_target = mv_selected + offset.
    IF mv_selected < 1 OR mv_selected > lines( mt_element ) OR lv_target < 1 OR lv_target > lines( mt_element ).
      RETURN.
    ENDIF.

    temp44 = sy-tabix.
    READ TABLE mt_element INDEX mv_selected ASSIGNING <temp43>.
    sy-tabix = temp44.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_element = <temp43>.
    DELETE mt_element INDEX mv_selected.
    INSERT ls_element INTO mt_element INDEX lv_target.
    mv_selected = lv_target.

  ENDMETHOD.

  METHOD form.

    " what is not on screen first, then what is
    result = ms_form_rest.
    result-name = ms_head-name.
    result-title = ms_head-title.
    result-format = ms_head-format.
    result-orientation = ms_head-orientation.
    result-margin_left = ms_head-margin_left.
    result-margin_top = ms_head-margin_top.
    result-margin_right = ms_head-margin_right.
    result-margin_bottom = ms_head-margin_bottom.
    result-header = ms_head-header.
    result-footer = ms_head-footer.
    result-data_class = z2ui5_cl_utk_pdf_source=>class_name( mv_definition ).
    result-absolute = ms_head-absolute.
    result-header_area-left = ms_head-header_left.
    result-header_area-center = ms_head-header_center.
    result-header_area-right = ms_head-header_right.
    result-footer_area-left = ms_head-footer_left.
    result-footer_area-center = ms_head-footer_center.
    result-footer_area-right = ms_head-footer_right.
    result-first_page = ms_head-first_page.
    result-header_first-left = ms_head-first_header_left.
    result-header_first-center = ms_head-first_header_center.
    result-header_first-right = ms_head-first_header_right.
    result-footer_first-left = ms_head-first_footer_left.
    result-footer_first-center = ms_head-first_footer_center.
    result-footer_first-right = ms_head-first_footer_right.
    result-space_before = ms_head-space_before.
    result-space_after = ms_head-space_after.
    result-keep_lines = ms_head-keep_lines.
    result-pdfa = ms_head-pdfa.
    result-t_element = mt_element.

  ENDMETHOD.

  METHOD form_set.

    ms_head-name = val-name.
    ms_head-title = val-title.
    ms_head-format = val-format.
    ms_head-orientation = val-orientation.
    ms_head-margin_left = val-margin_left.
    ms_head-margin_top = val-margin_top.
    ms_head-margin_right = val-margin_right.
    ms_head-margin_bottom = val-margin_bottom.
    ms_head-header = val-header.
    ms_head-footer = val-footer.
    ms_head-absolute = val-absolute.
    ms_head-header_left = val-header_area-left.
    ms_head-header_center = val-header_area-center.
    ms_head-header_right = val-header_area-right.
    ms_head-footer_left = val-footer_area-left.
    ms_head-footer_center = val-footer_area-center.
    ms_head-footer_right = val-footer_area-right.
    ms_head-first_page = val-first_page.
    ms_head-first_header_left = val-header_first-left.
    ms_head-first_header_center = val-header_first-center.
    ms_head-first_header_right = val-header_first-right.
    ms_head-first_footer_left = val-footer_first-left.
    ms_head-first_footer_center = val-footer_first-center.
    ms_head-first_footer_right = val-footer_first-right.
    ms_head-space_before = val-space_before.
    ms_head-space_after = val-space_after.
    ms_head-keep_lines = val-keep_lines.
    ms_head-pdfa = val-pdfa.
    ms_form_rest = val.
    CLEAR ms_form_rest-t_element.
    mt_element = val-t_element.

    mv_selected = 0.
    IF mt_element IS NOT INITIAL.
      mv_selected = 1.
    ENDIF.
    refresh( ).

  ENDMETHOD.

  METHOD form_paste.
        DATA lx_paste TYPE REF TO z2ui5_cx_utk_util_error.

    TRY.
        z2ui5_cl_utk_pdf_form=>parse( z2ui5_cl_utk_pdf_source=>form_text( mv_paste ) ).
      CATCH z2ui5_cx_utk_util_error INTO lx_paste.
        client->message_box_display( text = lx_paste
                                     type = `error` ).
        RETURN.
    ENDTRY.
    client->popup_destroy( ).
    form_source( mv_paste ).
    view_display( ).

  ENDMETHOD.

  METHOD form_source.
        DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA lv_definition TYPE string.

    TRY.
        ls_form = z2ui5_cl_utk_pdf_form=>parse( z2ui5_cl_utk_pdf_source=>form_text( val ) ).
      CATCH z2ui5_cx_utk_util_error.
        RETURN.
    ENDTRY.

    " a class: its definition is the model from now on, and its
    " implementation is kept for the export. A method or a text alone is a
    " form for the class that is there
    lv_definition = z2ui5_cl_utk_pdf_source=>definition( val ).
    IF lv_definition IS NOT INITIAL.
      mv_definition = lv_definition.
      mv_implementation = z2ui5_cl_utk_pdf_source=>implementation( val ).
    ENDIF.
    form_set( ls_form ).
    result = abap_true.

  ENDMETHOD.

  METHOD draft_store.
    DATA temp296 TYPE string_table.
    DATA temp45 LIKE LINE OF temp296.

    ms_draft-type = cs_draft-type.
    ms_draft-prefix = cs_draft-prefix.
    ms_draft-key = cs_draft-key.
    ms_draft-value = code( ).
    CLEAR temp296.
    temp45 = |${ client->_bind( ms_draft ) }|.
    INSERT temp45 INTO TABLE temp296.
    client->follow_up_action( val   = z2ui5_if_client=>cs_event-store_data
                              t_arg = temp296 ).

  ENDMETHOD.

  METHOD draft_restore.

    " the draft is what the editor shows already, or nothing a form is made of
    IF val IS INITIAL OR val = code( ).
      RETURN.
    ENDIF.
    IF form_source( val ) = abap_false.
      RETURN.
    ENDIF.
    ms_draft-value = val.
    client->message_toast_display( `The form of your last session is back - Samples and New start another one` ).
    view_display( ).

  ENDMETHOD.

  METHOD layout_switch.

    FIELD-SYMBOLS <data> TYPE any.
      DATA ls_flow TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
      DATA lr_data TYPE REF TO data.
            DATA ls_drawn TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
          DATA lx_layout TYPE REF TO z2ui5_cx_utk_util_error.
      FIELD-SYMBOLS <element> LIKE LINE OF mt_element.

    " the checkbox has set the new layout already
    IF ms_head-absolute = abap_true.
      " on the canvas every element of the flow where the flow put it - laid
      " out with the sample values, as the preview printed it
      ls_flow = form( ).
      ls_flow-absolute = abap_false.
      lr_data = z2ui5_cl_utk_pdf_source=>sample_data( mv_definition ).
      TRY.
          IF lr_data IS BOUND.
            ASSIGN lr_data->* TO <data>.
            ls_drawn = z2ui5_cl_utk_pdf_form=>to_absolute( val  = ls_flow
                                                             data = <data> ).
          ELSE.
            ls_drawn = z2ui5_cl_utk_pdf_form=>to_absolute( ls_flow ).
          ENDIF.
          mt_element = ls_drawn-t_element.
        CATCH z2ui5_cx_utk_util_error INTO lx_layout.
          client->message_toast_display( lx_layout->get_text( ) ).
      ENDTRY.
    ELSE.
      " the flow runs down the page: what stood higher comes first, and
      " what was on every page stays there, at its position
      SORT mt_element STABLE BY y.
      LOOP AT mt_element ASSIGNING <element> WHERE every_page = abap_true.
        <element>-fixed = abap_true.
      ENDLOOP.
    ENDIF.

    mv_selected = 0.
    IF mt_element IS NOT INITIAL.
      mv_selected = 1.
    ENDIF.

  ENDMETHOD.

  METHOD image_upload.

    DATA lv_mm TYPE p LENGTH 8 DECIMALS 2.
    FIELD-SYMBOLS <element> TYPE z2ui5_cl_utk_pdf_form=>ty_s_element.
    DATA lv_bytes TYPE xstring.
        DATA lo_image TYPE REF TO z2ui5_cl_utk_pdf_image.
        DATA lx_image TYPE REF TO z2ui5_cx_utk_util_error.

    IF mv_selected < 1 OR mv_selected > lines( mt_element ) OR mv_upload IS INITIAL.
      RETURN.
    ENDIF.
    READ TABLE mt_element INDEX mv_selected ASSIGNING <element>.
    IF <element>-type <> z2ui5_cl_utk_pdf_form=>cs_type-image.
      client->message_toast_display( `Select an image to put the file into` ).
      RETURN.
    ENDIF.

    " data:image/png;base64,... - what the form prints is what it carries
    lv_bytes = z2ui5_cl_utk_util_context=>conv_decode_x_base64( substring_after( val = mv_upload
                                                                                  sub = `base64,` ) ).
    CLEAR mv_upload.
    TRY.
        CREATE OBJECT lo_image TYPE z2ui5_cl_utk_pdf_image EXPORTING content = lv_bytes resource = `Im1`.
      CATCH z2ui5_cx_utk_util_error INTO lx_image.
        client->message_box_display( text = |{ mv_upload_name }: { lx_image->get_text( ) }|
                                     type = `error` ).
        RETURN.
    ENDTRY.
    <element>-image = lv_bytes.
    CLEAR <element>-source.
    IF <element>-name IS INITIAL OR <element>-name = `Image`.
      <element>-name = mv_upload_name.
    ENDIF.

    " as large as a screen would show it, at most as wide as 60 mm, and as
    " high as its proportions make it
    IF lo_image->width( ) > 0.
      lv_mm = lo_image->width( ) * 254 / 960.
      IF lv_mm > 60.
        lv_mm = 60.
      ENDIF.
      <element>-w = lv_mm.
      <element>-h = lv_mm * lo_image->height( ) / lo_image->width( ).
    ENDIF.

  ENDMETHOD.

  METHOD form_upload.
    DATA lv_bytes TYPE xstring.
        DATA lo_pdf TYPE REF TO z2ui5_cl_utk_pdf.
        DATA lx_file TYPE REF TO cx_root.

    IF mv_upload IS INITIAL.
      RETURN.
    ENDIF.
    lv_bytes = z2ui5_cl_utk_util_context=>conv_decode_x_base64( substring_after( val = mv_upload
                                                                                  sub = `base64,` ) ).
    CLEAR mv_upload.

    " what the form cannot use is refused here, not when it prints
    TRY.
        lo_pdf = z2ui5_cl_utk_pdf=>create( ).
        IF kind = `FONT`.
          lo_pdf->font_ttf( lv_bytes ).
        ELSE.
          lo_pdf->import_page( lv_bytes ).
        ENDIF.
      CATCH cx_root INTO lx_file.
        client->message_box_display( text = |{ mv_upload_name }: { lx_file->get_text( ) }|
                                     type = `error` ).
        RETURN.
    ENDTRY.

    CASE kind.
      WHEN `FONT`.
        ms_form_rest-fallback_font = lv_bytes.
      WHEN `BACKGROUND`.
        ms_form_rest-background = lv_bytes.
      WHEN `BACKGROUND_FIRST`.
        ms_form_rest-background_first = lv_bytes.
    ENDCASE.

  ENDMETHOD.

  METHOD names_text.

    result = concat_lines_of( table = val
                              sep   = `, ` ).

  ENDMETHOD.

  METHOD text_names.

    DATA lt_part TYPE string_table.
    DATA lv_part LIKE LINE OF lt_part.
      DATA temp298 LIKE sy-subrc.

    SPLIT replace( val  = val
                   sub  = ` `
                   with = `,`
                   occ  = 0 ) AT `,` INTO TABLE lt_part.
    LOOP AT lt_part INTO lv_part.
      lv_part = to_upper( condense( lv_part ) ).
      READ TABLE result WITH KEY table_line = lv_part TRANSPORTING NO FIELDS.
      temp298 = sy-subrc.
      IF lv_part IS NOT INITIAL AND NOT temp298 = 0.
        INSERT lv_part INTO TABLE result.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD unknown_of.

    DATA lv_text TYPE string.

    DATA ls_unknown LIKE LINE OF mt_unknown.
          DATA temp299 TYPE string.
          FIELD-SYMBOLS <temp300> LIKE LINE OF mt_element.
          DATA temp301 LIKE sy-tabix.
      DATA temp302 LIKE sy-subrc.
    LOOP AT mt_unknown INTO ls_unknown WHERE element = index.
      CASE ls_unknown-part.
        WHEN z2ui5_cl_utk_pdf_form=>cs_part-source.
          IF ls_unknown-name IS INITIAL.
            temp299 = `no table`.
          ELSE.
            temp299 = to_upper( ls_unknown-name ).
          ENDIF.
          lv_text = temp299.
        WHEN z2ui5_cl_utk_pdf_form=>cs_part-column.
          temp301 = sy-tabix.
          READ TABLE mt_element INDEX index ASSIGNING <temp300>.
          sy-tabix = temp301.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lv_text = |{ to_upper( <temp300>-source ) }-{ to_upper( ls_unknown-name ) }|.
        WHEN z2ui5_cl_utk_pdf_form=>cs_part-condition.
          lv_text = |condition { to_upper( ls_unknown-name ) }|.
        WHEN z2ui5_cl_utk_pdf_form=>cs_part-block.
          lv_text = |no REPEAT { ls_unknown-name }|.
        WHEN OTHERS.
          lv_text = to_upper( ls_unknown-name ).
      ENDCASE.
      READ TABLE result WITH KEY table_line = lv_text TRANSPORTING NO FIELDS.
      temp302 = sy-subrc.
      IF NOT temp302 = 0.
        INSERT lv_text INTO TABLE result.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.
  METHOD code.

    DATA li_data TYPE REF TO z2ui5_if_utk_pdf_data.

    " the class is what names the form: its text does not
    DATA ls_form TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA lv_text TYPE string.
    DATA lv_interface TYPE string.
    DATA lv_source LIKE mv_definition.
    ls_form = form( ).
    CLEAR ls_form-name.
    CLEAR ls_form-data_class.
    lv_text = z2ui5_cl_utk_pdf_form=>stringify( ls_form ).

    " the name of the interface from a reference typed with it: in a renamed
    " installation it is the renamed interface
    lv_interface = z2ui5_cl_utk_util_context=>rtti_get_ref_type_name( li_data ).

    " no class in the editor: one for the fields the form names
    IF z2ui5_cl_utk_pdf_source=>class_name( mv_definition ) IS INITIAL.
      result = z2ui5_cl_utk_pdf_source=>class_of_form( name      = c_class
                                                   interface = lv_interface
                                                   form      = ls_form
                                                   text      = lv_text ).
      RETURN.
    ENDIF.

    " the definition as it is on screen, and behind it the implementation
    " that was imported with it - or none, and one is written
    lv_source = mv_definition.
    IF mv_implementation IS NOT INITIAL.
      lv_source = |{ mv_definition }\n\n\n{ mv_implementation }|.
    ENDIF.
    result = z2ui5_cl_utk_pdf_source=>with_form( val       = lv_source
                                             text      = lv_text
                                             interface = lv_interface ).

  ENDMETHOD.

  METHOD call.

    DATA lo_form TYPE REF TO z2ui5_cl_utk_pdf_form.

    " the class that prints, by its name in this installation
    DATA lv_form_class TYPE string.
    lv_form_class = to_lower( z2ui5_cl_utk_util_context=>rtti_get_ref_type_name( lo_form ) ).
    result = z2ui5_cl_utk_pdf_source=>call_example( val        = code( )
                                                form_class = lv_form_class
                                                classic    = classic ).

    " an archive file can be an e-invoice: the document before the file,
    " with the invoice as XML attached - which the program makes
    IF ms_head-pdfa = abap_true AND classic = abap_false AND result IS NOT INITIAL.
      result = result &&
               |\n" an e-invoice (ZUGFeRD / Factur-X): the CII XML of the invoice attached\n| &&
               |DATA(lo_pdf) = { lv_form_class }=>build( val  = { lv_form_class }=>form_of( lo_form )\n| &&
               |                                       data = lo_form ).\n| &&
               |lo_pdf->attach_invoice( lv_invoice_xml ).\n| &&
               |lv_pdf = lo_pdf->render( ).\n|.
    ENDIF.

  ENDMETHOD.

  METHOD model_init.

    mv_tab = `CLASS`.
    sample_set( z2ui5_cl_pdf_samples=>cs_id-delivery ).

  ENDMETHOD.

  METHOD sample_set.

    " a sample is the source of a class that exists nowhere: its definition
    " into the editor, its form on screen
    mv_definition = z2ui5_cl_pdf_samples=>definition( id ).
    CLEAR mv_implementation.
    form_set( z2ui5_cl_pdf_samples=>form( id ) ).

  ENDMETHOD.

ENDCLASS.
