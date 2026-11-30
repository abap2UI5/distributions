CLASS z2ui5_cl_utk_pdf DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.

    " A PDF document, written in plain ABAP: no Adobe Document Services, no
    " spool, no kernel call beyond the byte conversion and the deflate of
    " z2ui5_cl_utk_util_context. The same source runs on NW 7.02, Standard
    " ABAP and ABAP Cloud.
    "
    "   DATA(lo_pdf) = z2ui5_cl_utk_pdf=>create( unit = `mm` ).
    "   DATA(lo_page) = lo_pdf->add_page( ).
    "   lo_page->set_font( font = lo_pdf->font( `Helvetica-Bold` ) size = 16 ).
    "   lo_page->text( x = 20 y = 30 val = `Hello` ).
    "   DATA(lv_file) = lo_pdf->render( ).
    "
    " The classes behind it: z2ui5_cl_utk_pdf_page draws at fixed
    " positions, z2ui5_cl_utk_pdf_layout flows text and tables over pages,
    " z2ui5_cl_utk_pdf_font_std / _font_ttf and z2ui5_cl_utk_pdf_image are
    " the resources, z2ui5_cl_utk_pdf_writer writes the file.

    "! A new, empty document
    "! @parameter unit        | the unit of every coordinate: pt, mm, cm or in
    "! @parameter format      | the size of a new page: A3, A4, A5, LETTER or LEGAL
    "! @parameter orientation | P portrait, L landscape
    "! @parameter compress    | deflate the content of the file
    CLASS-METHODS create
      IMPORTING
        unit          TYPE clike DEFAULT `pt`
        format        TYPE clike DEFAULT `A4`
        orientation   TYPE clike DEFAULT `P`
        compress      TYPE abap_bool DEFAULT abap_true
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf.

    "! A new page at the end of the document. Without parameters it has the
    "! size the document was created with
    "! @parameter format      | A3, A4, A5, LETTER or LEGAL
    "! @parameter orientation | P portrait, L landscape
    "! @parameter width       | a size of its own, in the unit of the
    "!                          document; format and orientation are ignored then
    "! @parameter height      | the height that goes with width
    METHODS add_page
      IMPORTING
        format        TYPE clike OPTIONAL
        orientation   TYPE clike OPTIONAL
        width         TYPE numeric DEFAULT 0
        height        TYPE numeric DEFAULT 0
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf_page.

    "! A page by its number, the first one is 1
    METHODS page
      IMPORTING
        val           TYPE i
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf_page.

    "! The number of pages
    METHODS page_count
      RETURNING
        VALUE(result) TYPE i.

    "! A standard font: nothing is embedded, Western European characters only
    "! @parameter name | Helvetica, Times-Roman or Courier, plain or with
    "!                   -Bold, -Oblique (Times: -Italic), -BoldOblique
    "!                   (Times: -BoldItalic)
    METHODS font
      IMPORTING
        name          TYPE clike DEFAULT `Helvetica`
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_if_utk_pdf_font.

    "! A TrueType or OpenType font, embedded into the file: every script
    "! the font has
    "! @parameter content | the bytes of the .ttf, .otf or .ttc file
    "! @parameter subset  | only the glyphs the document uses; abap_false
    "!                      embeds the whole file
    "! @parameter index   | of a collection (.ttc): the font, from 0
    METHODS font_ttf
      IMPORTING
        content       TYPE xstring
        subset        TYPE abap_bool DEFAULT abap_true
        index         TYPE i DEFAULT 0
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_if_utk_pdf_font.

    "! The font every standard font of the document writes the characters
    "! with that WinAnsiEncoding does not have - those of fonts asked for
    "! later, too
    "! @parameter val | an embedded font, from font_ttf( )
    METHODS set_fallback_font
      IMPORTING
        val           TYPE REF TO z2ui5_if_utk_pdf_font
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf.

    "! The characters written so far that no font of the document had: a
    "! question mark for a standard font, the missing glyph of an embedded
    "! one. Each once - empty when every character could be written
    METHODS missing_chars
      RETURNING
        VALUE(result) TYPE string_table.

    "! An image, to be placed with z2ui5_cl_utk_pdf_page=&gt;image - as often
    "! as needed, the file holds it once
    "! @parameter content | the bytes of a .jpg or .png file
    METHODS image
      IMPORTING
        content       TYPE xstring
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf_image.

    "! The document properties a viewer shows
    "! An entry of the outline of the document, the bookmarks a viewer
    "! shows beside the pages: in the order they are added, one level
    "! below the entry before when level is one more
    "! @parameter title | the text of the entry
    "! @parameter page  | the page it leads to; 0 for the last page so far
    "! @parameter y     | the place on that page, from its top
    "! @parameter level | 1 for the top level
    METHODS add_bookmark
      IMPORTING
        title         TYPE clike
        page          TYPE i DEFAULT 0
        y             TYPE numeric DEFAULT 0
        level         TYPE i DEFAULT 1
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf.

    "! A file embedded into the document - a viewer lists it as an
    "! attachment; an e-invoice carries its XML so
    "! @parameter name         | the file name, `factur-x.xml`
    "! @parameter content      | the bytes of the file
    "! @parameter mime         | its media type, `text/xml`
    "! @parameter description  | what it is, for the viewer
    "! @parameter relationship | how it belongs to the document (PDF/A-3):
    "!                           Source, Data, Alternative, Supplement or Unspecified
    METHODS attach
      IMPORTING
        name          TYPE clike
        content       TYPE xstring
        mime          TYPE clike DEFAULT `application/octet-stream`
        description   TYPE clike OPTIONAL
        relationship  TYPE clike DEFAULT `Unspecified`
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf.

    "! Write the document as PDF/A-3b, for archiving: XMP metadata, an
    "! output intent with an sRGB profile, an identifier. Every font has
    "! to be embedded - render( ) raises for a standard font
    METHODS set_pdfa
      IMPORTING
        val           TYPE abap_bool DEFAULT abap_true
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf.

    "! A description of the XMP metadata of a PDF/A file of its own - an
    "! rdf:Description element, as ZUGFeRD / Factur-X asks for
    METHODS add_xmp
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf.

    "! An e-invoice: the document becomes PDF/A-3b with the invoice XML
    "! (CII) attached, and the metadata say what it is - ZUGFeRD 2 /
    "! Factur-X 1.0. The XML is as the caller made it; nothing checks it
    "! @parameter xml       | the bytes of the invoice XML
    "! @parameter level     | MINIMUM, BASIC WL, BASIC, EN 16931, EXTENDED or XRECHNUNG
    "! @parameter file_name | factur-x.xml - xrechnung.xml for XRECHNUNG
    METHODS attach_invoice
      IMPORTING
        xml           TYPE xstring
        level         TYPE clike DEFAULT `EN 16931`
        file_name     TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf.

    "! A page of an existing PDF file - a letterhead - to be drawn with
    "! z2ui5_cl_utk_pdf_page=>place or =>background, on as many pages as
    "! needed; the file holds it once
    "! @parameter content | the bytes of the PDF file
    "! @parameter page    | its page, from 1
    METHODS import_page
      IMPORTING
        content       TYPE xstring
        page          TYPE i DEFAULT 1
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf_reader.

    "! Encrypt the file (AES-128): a password to open it - empty for none
    "! - and one for the owner, who is not bound by the permissions
    "! @parameter permissions | the sum of z2ui5_cl_utk_pdf_crypt=&gt;cs_permission
    "!                         for what a reader may do; printing by default
    METHODS set_password
      IMPORTING
        user          TYPE clike OPTIONAL
        owner         TYPE clike
        permissions   TYPE i DEFAULT 2052
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf.

    METHODS set_info
      IMPORTING
        title         TYPE clike OPTIONAL
        author        TYPE clike OPTIONAL
        subject       TYPE clike OPTIONAL
        keywords      TYPE clike OPTIONAL
        creator       TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf.

    "! Points per unit of the document: 1 for pt, 2.835 for mm
    METHODS scale
      RETURNING
        VALUE(result) TYPE f.

    "! The file. A document without a page gets an empty one
    METHODS render
      RETURNING
        VALUE(result) TYPE xstring.

  PROTECTED SECTION.

  PRIVATE SECTION.

    TYPES:
      BEGIN OF ty_s_font,
        name TYPE string,
        font TYPE REF TO z2ui5_if_utk_pdf_font,
      END OF ty_s_font.
    TYPES:
      BEGIN OF ty_s_info,
        key  TYPE string,
        text TYPE string,
      END OF ty_s_info.

    DATA mv_scale    TYPE f.
    DATA mv_width    TYPE f.
    DATA mv_height   TYPE f.
    DATA mv_compress TYPE abap_bool.
    TYPES temp1_3ff7c34a8d TYPE STANDARD TABLE OF REF TO z2ui5_cl_utk_pdf_page WITH DEFAULT KEY.
DATA mt_page     TYPE temp1_3ff7c34a8d.
    TYPES temp2_3ff7c34a8d TYPE STANDARD TABLE OF ty_s_font WITH DEFAULT KEY.
DATA mt_font     TYPE temp2_3ff7c34a8d.
    DATA mo_fallback TYPE REF TO z2ui5_if_utk_pdf_font.
    TYPES temp3_3ff7c34a8d TYPE STANDARD TABLE OF REF TO z2ui5_cl_utk_pdf_image WITH DEFAULT KEY.
DATA mt_image    TYPE temp3_3ff7c34a8d.
    TYPES temp4_3ff7c34a8d TYPE STANDARD TABLE OF ty_s_info WITH DEFAULT KEY.
DATA mt_info     TYPE temp4_3ff7c34a8d.
    TYPES:
      BEGIN OF ty_s_bookmark,
        title TYPE string,
        page  TYPE i,
        y     TYPE f,
        level TYPE i,
      END OF ty_s_bookmark.
    TYPES temp5_3ff7c34a8d TYPE STANDARD TABLE OF ty_s_bookmark WITH DEFAULT KEY.
DATA mt_bookmark TYPE temp5_3ff7c34a8d.
    TYPES:
      BEGIN OF ty_s_attachment,
        name         TYPE string,
        content      TYPE xstring,
        mime         TYPE string,
        description  TYPE string,
        relationship TYPE string,
      END OF ty_s_attachment.
    TYPES temp6_3ff7c34a8d TYPE STANDARD TABLE OF ty_s_attachment WITH DEFAULT KEY.
DATA mt_attachment TYPE temp6_3ff7c34a8d.
    DATA mv_pdfa       TYPE abap_bool.
    DATA mv_user       TYPE string.
    DATA mv_owner      TYPE string.
    DATA mv_permission TYPE i.
    TYPES temp7_3ff7c34a8d TYPE STANDARD TABLE OF REF TO z2ui5_cl_utk_pdf_reader WITH DEFAULT KEY.
DATA mt_import     TYPE temp7_3ff7c34a8d.
    DATA mt_xmp        TYPE string_table.

    "! The size of a page format in points
    CLASS-METHODS format_size
      IMPORTING
        format      TYPE clike
        orientation TYPE clike
      EXPORTING
        width       TYPE f
        height      TYPE f.

    "! A destination: the page object and the place on the page
    METHODS destination
      IMPORTING
        page          TYPE i
        y             TYPE f
        t_page_id     TYPE string_table
      RETURNING
        VALUE(result) TYPE string.

    "! The embedded files: the entries of the catalog for them, empty
    "! without any
    METHODS write_attachments
      IMPORTING
        writer        TYPE REF TO z2ui5_cl_utk_pdf_writer
      RETURNING
        VALUE(result) TYPE string.

    "! The XMP metadata of a PDF/A file
    "! @parameter date | the time of the document, YYYY-MM-DDThh:mm:ss
    METHODS xmp
      IMPORTING
        date          TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! An ICC profile of sRGB, made for this class - no copyright
    CLASS-METHODS srgb_profile
      RETURNING
        VALUE(result) TYPE xstring.

    "! A text as a PDF name: what is no letter, digit, dot, plus or
    "! hyphen as #XX
    CLASS-METHODS pdf_name
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! The objects of the fields of a page: the widgets for its annotations.
    "! Not functional: a method with a CHANGING parameter has no RETURNING
    "! before release 7.40
    "! @parameter result | the references of the widgets, for the page's Annots
    "! @parameter fonts  | the objects of Helvetica and ZapfDingbats, made
    "!                     with the first field
    METHODS write_fields
      IMPORTING
        writer  TYPE REF TO z2ui5_cl_utk_pdf_writer
        page    TYPE REF TO z2ui5_cl_utk_pdf_page
      EXPORTING
        result  TYPE string
      CHANGING
        fonts   TYPE string
        t_field TYPE string_table.

    "! The objects of the outline; its number, 0 without bookmarks
    METHODS write_outline
      IMPORTING
        writer        TYPE REF TO z2ui5_cl_utk_pdf_writer
        t_page_id     TYPE string_table
      RETURNING
        VALUE(result) TYPE i.

    METHODS info_put
      IMPORTING
        key TYPE string
        val TYPE clike.

ENDCLASS.


CLASS z2ui5_cl_utk_pdf IMPLEMENTATION.

  METHOD create.
    DATA lv_unit TYPE string.

    CREATE OBJECT result.
    result->mv_compress = compress.

    lv_unit = to_lower( unit ).
    CASE lv_unit.
      WHEN `pt`.
        result->mv_scale = 1.
      WHEN `mm`.
        " an inch is 72 points and 25.4 mm
        result->mv_scale = 720.
        result->mv_scale = result->mv_scale / 254.
      WHEN `cm`.
        result->mv_scale = 7200.
        result->mv_scale = result->mv_scale / 254.
      WHEN `in`.
        result->mv_scale = 72.
      WHEN OTHERS.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = |PDF: { unit } is not a unit (pt, mm, cm, in)|.
    ENDCASE.

    format_size( EXPORTING format      = format
                           orientation = orientation
                 IMPORTING width       = result->mv_width
                           height      = result->mv_height ).

  ENDMETHOD.

  METHOD format_size.

    DATA lv_swap TYPE f.

    DATA lv_format TYPE string.
    DATA lv_orientation TYPE string.
    lv_format = to_upper( format ).
    CASE lv_format.
      WHEN `A3`.
        width = '841.89'.
        height = '1190.55'.
      WHEN `A4`.
        width = '595.28'.
        height = '841.89'.
      WHEN `A5`.
        width = '419.53'.
        height = '595.28'.
      WHEN `LETTER`.
        width = 612.
        height = 792.
      WHEN `LEGAL`.
        width = 612.
        height = 1008.
      WHEN OTHERS.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = |PDF: { format } is not a page format (A3, A4, A5, LETTER, LEGAL)|.
    ENDCASE.

    lv_orientation = to_upper( orientation ).
    IF lv_orientation IS NOT INITIAL AND lv_orientation(1) = `L`.
      lv_swap = width.
      width = height.
      height = lv_swap.
    ENDIF.

  ENDMETHOD.

  METHOD add_page.

    DATA lv_width  TYPE f.
    DATA lv_height TYPE f.
      DATA lv_orientation TYPE string.

    lv_width = width.
    lv_height = height.

    IF lv_width > 0 AND lv_height > 0.
      lv_width = lv_width * mv_scale.
      lv_height = lv_height * mv_scale.
    ELSEIF format IS INITIAL AND orientation IS INITIAL.
      lv_width = mv_width.
      lv_height = mv_height.
    ELSEIF format IS INITIAL.
      " the document's format, turned when it lies the other way
      lv_width = mv_width.
      lv_height = mv_height.
      lv_orientation = to_upper( orientation ).
      IF ( lv_orientation(1) = `L` AND lv_width < lv_height )
          OR ( lv_orientation(1) <> `L` AND lv_width > lv_height ).
        lv_width = mv_height.
        lv_height = mv_width.
      ENDIF.
    ELSE.
      format_size( EXPORTING format      = format
                             orientation = orientation
                   IMPORTING width       = lv_width
                             height      = lv_height ).
    ENDIF.

    CREATE OBJECT result EXPORTING width = lv_width height = lv_height scale = mv_scale.
    INSERT result INTO TABLE mt_page.

  ENDMETHOD.

  METHOD page.
    FIELD-SYMBOLS <temp1> LIKE LINE OF mt_page.
    DATA temp2 LIKE sy-tabix.

    IF val < 1 OR val > lines( mt_page ).
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |PDF: there is no page { val }|.
    ENDIF.
    temp2 = sy-tabix.
    READ TABLE mt_page INDEX val ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    result = <temp1>.

  ENDMETHOD.

  METHOD page_count.

    result = lines( mt_page ).

  ENDMETHOD.

  METHOD font.

    DATA ls_font TYPE ty_s_font.
    FIELD-SYMBOLS <font> TYPE z2ui5_cl_utk_pdf=>ty_s_font.
    DATA lo_std TYPE REF TO z2ui5_cl_utk_pdf_font_std.

    " one object per name: asked for twice, it is the same font
    ls_font-name = name.
    READ TABLE mt_font WITH KEY name = ls_font-name ASSIGNING <font>.
    IF sy-subrc = 0.
      result = <font>-font.
      RETURN.
    ENDIF.

    CREATE OBJECT lo_std TYPE z2ui5_cl_utk_pdf_font_std EXPORTING name = ls_font-name resource = |F{ lines( mt_font ) + 1 }|.
    IF mo_fallback IS BOUND.
      lo_std->set_fallback( mo_fallback ).
    ENDIF.
    ls_font-font = lo_std.
    INSERT ls_font INTO TABLE mt_font.
    result = ls_font-font.

  ENDMETHOD.

  METHOD set_fallback_font.

    DATA lo_std TYPE REF TO z2ui5_cl_utk_pdf_font_std.
    FIELD-SYMBOLS <font> LIKE LINE OF mt_font.

    mo_fallback = val.
    LOOP AT mt_font ASSIGNING <font>.
      TRY.
          lo_std ?= <font>-font.
          lo_std->set_fallback( val ).
        CATCH cx_sy_move_cast_error ##NO_HANDLER.
      ENDTRY.
    ENDLOOP.
    result = me.

  ENDMETHOD.

  METHOD missing_chars.

    DATA lo_std TYPE REF TO z2ui5_cl_utk_pdf_font_std.
    DATA lo_ttf TYPE REF TO z2ui5_cl_utk_pdf_font_ttf.

    FIELD-SYMBOLS <font> LIKE LINE OF mt_font.
          DATA temp3 TYPE string_table.
          DATA lv_char LIKE LINE OF temp3.
            DATA temp4 LIKE sy-subrc.
          DATA temp5 TYPE z2ui5_cl_utk_util_context=>ty_t_codepoint.
          DATA lv_cp LIKE LINE OF temp5.
            DATA temp6 LIKE sy-subrc.
    LOOP AT mt_font ASSIGNING <font>.
      TRY.
          lo_std ?= <font>-font.
          temp3 = lo_std->missing( ).
          LOOP AT temp3 INTO lv_char.
            READ TABLE result WITH KEY table_line = lv_char TRANSPORTING NO FIELDS.
            temp4 = sy-subrc.
            IF NOT temp4 = 0.
              INSERT lv_char INTO TABLE result.
            ENDIF.
          ENDLOOP.
        CATCH cx_sy_move_cast_error ##NO_HANDLER.
      ENDTRY.
      TRY.
          lo_ttf ?= <font>-font.
          temp5 = lo_ttf->missing( ).
          LOOP AT temp5 INTO lv_cp.
            lv_char = z2ui5_cl_utk_pdf_font_std=>char( lv_cp ).
            READ TABLE result WITH KEY table_line = lv_char TRANSPORTING NO FIELDS.
            temp6 = sy-subrc.
            IF NOT temp6 = 0.
              INSERT lv_char INTO TABLE result.
            ENDIF.
          ENDLOOP.
        CATCH cx_sy_move_cast_error ##NO_HANDLER.
      ENDTRY.
    ENDLOOP.

  ENDMETHOD.

  METHOD font_ttf.

    DATA ls_font TYPE ty_s_font.

    CREATE OBJECT ls_font-font TYPE z2ui5_cl_utk_pdf_font_ttf EXPORTING content = content resource = |F{ lines( mt_font ) + 1 }| subset = subset index = index.
    INSERT ls_font INTO TABLE mt_font.
    result = ls_font-font.

  ENDMETHOD.

  METHOD image.

    CREATE OBJECT result EXPORTING content = content resource = |I{ lines( mt_image ) + 1 }|.
    INSERT result INTO TABLE mt_image.

  ENDMETHOD.

  METHOD add_bookmark.

    DATA ls_bookmark TYPE ty_s_bookmark.
      FIELD-SYMBOLS <temp7> LIKE LINE OF mt_bookmark.
      DATA temp8 LIKE sy-tabix.

    ls_bookmark-title = title.
    ls_bookmark-page = page.
    IF ls_bookmark-page <= 0.
      ls_bookmark-page = nmax( val1 = 1
                               val2 = lines( mt_page ) ).
    ENDIF.
    ls_bookmark-y = y.
    ls_bookmark-level = nmax( val1 = 1
                              val2 = level ).
    " a level deeper than one below the entry before is one below it
    IF mt_bookmark IS INITIAL.
      ls_bookmark-level = 1.
    ELSE.
      temp8 = sy-tabix.
      READ TABLE mt_bookmark INDEX lines( mt_bookmark ) ASSIGNING <temp7>.
      sy-tabix = temp8.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      ls_bookmark-level = nmin( val1 = ls_bookmark-level
                                val2 = <temp7>-level + 1 ).
    ENDIF.
    INSERT ls_bookmark INTO TABLE mt_bookmark.
    result = me.

  ENDMETHOD.

  METHOD attach_invoice.

    DATA lv_relationship TYPE string.

    DATA lv_level TYPE string.
    DATA temp9 TYPE string.
    DATA lv_name LIKE temp9.
      DATA temp10 TYPE string.
    DATA temp11 TYPE string.
    DATA lv_fx TYPE string.
    DATA lv_properties TYPE string.
    DATA temp12 TYPE string_table.
    DATA lt_property LIKE temp12.
    DATA lv_property LIKE LINE OF lt_property.
      DATA lv_property_name TYPE string.
      DATA lv_description TYPE string.
    lv_level = to_upper( condense( level ) ).
    IF lv_level <> `MINIMUM` AND lv_level <> `BASIC WL` AND lv_level <> `BASIC` AND lv_level <> `EN 16931`
        AND lv_level <> `EXTENDED` AND lv_level <> `XRECHNUNG`.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |PDF: { level } is no level of Factur-X (MINIMUM, BASIC WL, BASIC, EN 16931, EXTENDED, XRECHNUNG)|.
    ENDIF.
    temp9 = file_name.
    lv_name = temp9.
    IF lv_name IS INITIAL.
      IF lv_level = `XRECHNUNG`.
        temp10 = `xrechnung.xml`.
      ELSE.
        temp10 = `factur-x.xml`.
      ENDIF.
      lv_name = temp10.
    ENDIF.
    " MINIMUM and BASIC WL are no full invoice: the XML is data beside the
    " document, from BASIC on it is the same invoice once more
    IF lv_level = `MINIMUM` OR lv_level = `BASIC WL`.
      temp11 = `Data`.
    ELSE.
      temp11 = `Alternative`.
    ENDIF.
    lv_relationship = temp11.

    set_pdfa( ).
    attach( name         = lv_name
            content      = xml
            mime         = `text/xml`
            description  = `Factur-X invoice`
            relationship = lv_relationship ).

    " the properties of Factur-X, and the PDF/A extension schema that
    " describes them
    lv_fx = `urn:factur-x:pdfa:CrossIndustryDocument:invoice:1p0#`.
    add_xmp( |<rdf:Description rdf:about="" xmlns:fx="{ lv_fx }">| &&
             |<fx:DocumentType>INVOICE</fx:DocumentType>| &&
             |<fx:DocumentFileName>{ z2ui5_cl_utk_util_context=>c_escape_xml( lv_name ) }</fx:DocumentFileName>| &&
             |<fx:Version>1.0</fx:Version>| &&
             |<fx:ConformanceLevel>{ lv_level }</fx:ConformanceLevel>| &&
             |</rdf:Description>| ).
    lv_properties = ``.
    CLEAR temp12.
    INSERT `DocumentFileName:The name of the embedded XML document` INTO TABLE temp12.
    INSERT `DocumentType:The type of the hybrid document in capital letters, e.g. INVOICE or ORDER` INTO TABLE temp12.
    INSERT `Version:The actual version of the standard applying to the embedded XML document` INTO TABLE temp12.
    INSERT `ConformanceLevel:The conformance level of the embedded XML document` INTO TABLE temp12.
    lt_property = temp12.
    LOOP AT lt_property INTO lv_property.
      SPLIT lv_property AT `:` INTO lv_property_name lv_description.
      lv_properties = lv_properties &&
          |<rdf:li rdf:parseType="Resource"><pdfaProperty:name>{ lv_property_name }</pdfaProperty:name>| &&
          |<pdfaProperty:valueType>Text</pdfaProperty:valueType><pdfaProperty:category>external</pdfaProperty:category>| &&
          |<pdfaProperty:description>{ lv_description }</pdfaProperty:description></rdf:li>|.
    ENDLOOP.
    add_xmp( |<rdf:Description rdf:about="" xmlns:pdfaExtension="http://www.aiim.org/pdfa/ns/extension/" | &&
             |xmlns:pdfaSchema="http://www.aiim.org/pdfa/ns/schema#" xmlns:pdfaProperty="http://www.aiim.org/pdfa/ns/property#">| &&
             |<pdfaExtension:schemas><rdf:Bag><rdf:li rdf:parseType="Resource">| &&
             |<pdfaSchema:schema>Factur-X PDFA Extension Schema</pdfaSchema:schema>| &&
             |<pdfaSchema:namespaceURI>{ lv_fx }</pdfaSchema:namespaceURI>| &&
             |<pdfaSchema:prefix>fx</pdfaSchema:prefix>| &&
             |<pdfaSchema:property><rdf:Seq>{ lv_properties }</rdf:Seq></pdfaSchema:property>| &&
             |</rdf:li></rdf:Bag></pdfaExtension:schemas></rdf:Description>| ).
    result = me.

  ENDMETHOD.

  METHOD import_page.

    CREATE OBJECT result EXPORTING content = content page = page resource = |P{ lines( mt_import ) + 1 }|.
    INSERT result INTO TABLE mt_import.

  ENDMETHOD.

  METHOD set_password.

    IF owner IS INITIAL.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `PDF: an encrypted file needs an owner password`.
    ENDIF.
    mv_user = user.
    mv_owner = owner.
    mv_permission = permissions.
    result = me.

  ENDMETHOD.

  METHOD set_pdfa.

    mv_pdfa = val.
    result = me.

  ENDMETHOD.

  METHOD add_xmp.

    DATA temp14 LIKE LINE OF mt_xmp.
    temp14 = val.
    INSERT temp14 INTO TABLE mt_xmp.
    result = me.

  ENDMETHOD.

  METHOD xmp.

    DATA lv_dc  TYPE string.
    DATA lv_xmp TYPE string.
    DATA lv_pdf TYPE string.

    " the properties of the document, as the info dictionary has them
    FIELD-SYMBOLS <info> LIKE LINE OF mt_info.
      DATA lv_text TYPE string.
    DATA temp15 TYPE xstring.
    DATA lv_description LIKE LINE OF mt_xmp.
    LOOP AT mt_info ASSIGNING <info>.
      lv_text = z2ui5_cl_utk_util_context=>c_escape_xml( <info>-text ).
      CASE <info>-key.
        WHEN `Title`.
          lv_dc = |{ lv_dc }<dc:title><rdf:Alt><rdf:li xml:lang="x-default">{ lv_text }</rdf:li></rdf:Alt></dc:title>|.
        WHEN `Author`.
          lv_dc = |{ lv_dc }<dc:creator><rdf:Seq><rdf:li>{ lv_text }</rdf:li></rdf:Seq></dc:creator>|.
        WHEN `Subject`.
          lv_dc = |{ lv_dc }<dc:description><rdf:Alt><rdf:li xml:lang="x-default">{ lv_text }</rdf:li></rdf:Alt></dc:description>|.
        WHEN `Keywords`.
          lv_pdf = |{ lv_pdf }<pdf:Keywords>{ lv_text }</pdf:Keywords>|.
        WHEN `Creator`.
          lv_xmp = |{ lv_xmp }<xmp:CreatorTool>{ lv_text }</xmp:CreatorTool>|.
      ENDCASE.
    ENDLOOP.

    temp15 = `EFBBBF`.
    result = |<?xpacket begin="{ z2ui5_cl_utk_util_context=>conv_get_string_by_xstring( temp15 ) }" | &&
             |id="W5M0MpCehiHzreSzNTczkc9d"?>\n| &&
             |<x:xmpmeta xmlns:x="adobe:ns:meta/">\n| &&
             |<rdf:RDF xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#">\n| &&
             |<rdf:Description rdf:about="" xmlns:pdfaid="http://www.aiim.org/pdfa/ns/id/">| &&
             |<pdfaid:part>3</pdfaid:part><pdfaid:conformance>B</pdfaid:conformance></rdf:Description>\n| &&
             |<rdf:Description rdf:about="" xmlns:dc="http://purl.org/dc/elements/1.1/">| &&
             |<dc:format>application/pdf</dc:format>{ lv_dc }</rdf:Description>\n| &&
             |<rdf:Description rdf:about="" xmlns:xmp="http://ns.adobe.com/xap/1.0/">| &&
             |<xmp:CreateDate>{ date }</xmp:CreateDate><xmp:ModifyDate>{ date }</xmp:ModifyDate>{ lv_xmp }</rdf:Description>\n| &&
             |<rdf:Description rdf:about="" xmlns:pdf="http://ns.adobe.com/pdf/1.3/">| &&
             |<pdf:Producer>abap-util</pdf:Producer>{ lv_pdf }</rdf:Description>\n|.
    LOOP AT mt_xmp INTO lv_description.
      result = |{ result }{ lv_description }\n|.
    ENDLOOP.
    result = |{ result }</rdf:RDF>\n</x:xmpmeta>\n<?xpacket end="w"?>|.

  ENDMETHOD.

  METHOD srgb_profile.

    " v2, a display: the sRGB primaries adapted to D50, the white point,
    " and the sRGB tone curve as 256 points
    DATA lv_hex TYPE string.
    lv_hex = `000003DC6E6F6E65021000006D6E74725247422058595A2007EA00010001000000000000616373704150504C00000000` &&
             `6E6F6E656E6F6E650000000000000000000000000000F6D6000100000000D32D6E6F6E65000000000000000000000000` &&
             `00000000000000000000000000000000000000000000000000000000000000000000000964657363000000F00000006C` &&
             `637072740000015C000000217774707400000180000000147258595A00000194000000146758595A000001A800000014` &&
             `6258595A000001BC0000001472545243000001D00000020C67545243000001D00000020C62545243000001D00000020C` &&
             `646573630000000000000012735247422049454336313936362D322E3100000000000000000000000000000000000000` &&
             `000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000` &&
             `00000000000000000000000074657874000000004E6F20636F707972696768742C2075736520667265656C7900000000` &&
             `58595A20000000000000F6D6000100000000D32D58595A200000000000006FA4000038F60000038F58595A2000000000` &&
             `000062960000B787000018DC58595A2000000000000024A200000F830000B6CF63757276000000000000010000000014` &&
             `0028003C005000630077008B009F00B300C700DB00F10108012001390154016F018C01AB01CA01EB020E02320257027D` &&
             `02A502CE02F903250353038203B303E50418044D048404BC04F60532056F05AD05ED062F067306B806FE0747079107DD` &&
             `082A087A08CA091D097209C80A200A790AD50B320B910BF20C550CBA0D200D880DF20E5E0ECC0F3C0FAE10211097110E` &&
             `11881203128013001381140414891510159A162516B2174117D3186618FB19931A2C1AC81B661C061CA71D4C1DF21E9A` &&
             `1F441FF120A02150220422B92370242A24E525A32664272627EB28B1297B2A462B142BE32CB62D8A2E612F3A301530F2` &&
             `31D232B433993480356936553742383339253A1A3B123C0B3D073E063F07400A4110421843234430453F46514765487C` &&
             `49954AB14BCF4CF04E134F395061518C52B953E9551B5650578758C159FE5B3D5C7E5DC25F096052619E62ED643E6591` &&
             `66E86840699C6AFA6C5B6DBE6F24708D71F8736674D7764A77C079397AB47C327DB37F3780BD824683D1855F86F08884` &&
             `8A1B8BB48D508EEF9090923593DC9586973298E29A949C499E019FBBA179A339A4FCA6C2A88BAA56AC25ADF6AFCAB1A1` &&
             `B37BB557B737B919BAFFBCE7BED2C0C0C2B1C4A5C69CC895CA92CC91CE94D099D2A1D4ADD6BBD8CCDAE0DCF7DF11E12E` &&
             `E34EE571E797E9C0EBECEE1BF04DF282F4BAF6F5F933FB74FDB8FFFF`.
    result = lv_hex.

  ENDMETHOD.

  METHOD attach.

    DATA ls_attachment TYPE ty_s_attachment.

    ls_attachment-name = name.
    ls_attachment-content = content.
    ls_attachment-mime = mime.
    ls_attachment-description = description.
    ls_attachment-relationship = relationship.
    IF ls_attachment-relationship IS INITIAL.
      ls_attachment-relationship = `Unspecified`.
    ENDIF.
    IF ls_attachment-name IS INITIAL.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `PDF: an attachment needs a file name`.
    ENDIF.
    DELETE mt_attachment WHERE name = ls_attachment-name.
    INSERT ls_attachment INTO TABLE mt_attachment.
    result = me.

  ENDMETHOD.

  METHOD pdf_name.

    DATA lv_x TYPE x LENGTH 1.

    DATA temp16 TYPE string.
    DATA lv_bytes TYPE xstring.
    DATA lv_off TYPE i.
      DATA temp17 TYPE i.
      DATA lv_code LIKE temp17.
        DATA temp18 TYPE xstring.
    temp16 = val.
    lv_bytes = z2ui5_cl_utk_util_context=>conv_get_xstring_by_string( temp16 ).
    lv_off = 0.
    WHILE lv_off < xstrlen( lv_bytes ).
      lv_x = lv_bytes+lv_off(1).
      temp17 = lv_x.
      lv_code = temp17.
      IF ( lv_code >= 48 AND lv_code <= 57 ) OR ( lv_code >= 65 AND lv_code <= 90 )
          OR ( lv_code >= 97 AND lv_code <= 122 ) OR lv_code = 43 OR lv_code = 45 OR lv_code = 46.
        temp18 = lv_x.
        result = result && z2ui5_cl_utk_util_context=>conv_get_string_by_xstring( temp18 ).
      ELSE.
        result = |{ result }#{ lv_x }|.
      ENDIF.
      lv_off = lv_off + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD write_attachments.

    DATA lv_names TYPE string.
    DATA lv_files TYPE string.
    DATA lv_date  TYPE string.
    DATA lv_stamp TYPE string.
    DATA lt_sorted LIKE mt_attachment.
    FIELD-SYMBOLS <attachment> LIKE LINE OF lt_sorted.
      DATA lv_file TYPE i.
      DATA lv_spec TYPE string.
      DATA lv_id TYPE i.

    IF mt_attachment IS INITIAL.
      RETURN.
    ENDIF.

    " the time of the document, in the form of a PDF date
    lv_stamp = |{ z2ui5_cl_utk_util_context=>time_get_timestamp( ) }|.
    lv_date = |D:{ substring( val = lv_stamp
                              len = 14 ) }Z|.

    " the name tree wants its keys in the order of their bytes
    lt_sorted = mt_attachment.
    SORT lt_sorted BY name.
    LOOP AT lt_sorted ASSIGNING <attachment>.
      lv_file = writer->add_stream(
          dict    = |/Type /EmbeddedFile /Subtype /{ pdf_name( <attachment>-mime ) } | &&
                    |/Params << /Size { xstrlen( <attachment>-content ) } /ModDate ({ lv_date }) >>|
          content = <attachment>-content ).
      lv_spec = |<< /Type /Filespec /F <{ z2ui5_cl_utk_pdf_writer=>hex( <attachment>-name ) }> | &&
                      |/UF <{ z2ui5_cl_utk_pdf_writer=>hex_utf16( <attachment>-name ) }> | &&
                      |/AFRelationship /{ pdf_name( <attachment>-relationship ) }|.
      IF <attachment>-description IS NOT INITIAL.
        lv_spec = |{ lv_spec } /Desc <{ z2ui5_cl_utk_pdf_writer=>hex_utf16( <attachment>-description ) }>|.
      ENDIF.
      lv_id = writer->add_object( |{ lv_spec } /EF << /F { lv_file } 0 R /UF { lv_file } 0 R >> >>| ).
      lv_names = |{ lv_names } <{ z2ui5_cl_utk_pdf_writer=>hex_utf16( <attachment>-name ) }> { lv_id } 0 R|.
      lv_files = |{ lv_files } { lv_id } 0 R|.
    ENDLOOP.

    result = | /Names << /EmbeddedFiles << /Names [{ lv_names } ] >> >> /AF [{ lv_files } ]|.

  ENDMETHOD.

  METHOD destination.

    DATA lv_top TYPE f.

    " the top of the page in points, the place below it
    DATA lo_page LIKE LINE OF mt_page.
    FIELD-SYMBOLS <temp1> LIKE LINE OF mt_page.
    DATA temp2 LIKE sy-tabix.
    FIELD-SYMBOLS <temp19> LIKE LINE OF t_page_id.
    DATA temp20 LIKE sy-tabix.
    temp2 = sy-tabix.
    READ TABLE mt_page INDEX page ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lo_page = <temp1>.
    lv_top = lo_page->height_pt( ) - y * mv_scale.
    temp20 = sy-tabix.
    READ TABLE t_page_id INDEX page ASSIGNING <temp19>.
    sy-tabix = temp20.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    result = |[{ <temp19> } 0 R /XYZ 0 { z2ui5_cl_utk_pdf_writer=>num( lv_top ) } null]|.

  ENDMETHOD.

  METHOD write_fields.

    DATA lv_ap   TYPE i.
    DATA lv_off  TYPE i.
    DATA lv_on   TYPE i.
    DATA lv_id   TYPE i.
    DATA lv_dict TYPE string.
    DATA lt_field TYPE z2ui5_cl_utk_pdf_page=>ty_t_field.
      DATA lv_helv TYPE i.
      DATA lv_zadb TYPE i.
    DATA lo_helvetica TYPE REF TO z2ui5_cl_utk_pdf_font_std.
    DATA lv_resources TYPE string.
    FIELD-SYMBOLS <field> LIKE LINE OF lt_field.
      DATA lv_box TYPE string.
      DATA lv_frame TYPE string.
        DATA lv_baseline TYPE z2ui5_cl_utk_pdf_page=>ty_s_field-height.
        DATA lv_w LIKE <field>-width.
        DATA lv_h LIKE <field>-height.
        DATA temp21 TYPE string.
        DATA lv_state LIKE temp21.
      DATA temp22 LIKE LINE OF t_field.

    CLEAR result.

    lt_field = page->fields( ).
    IF lt_field IS INITIAL.
      RETURN.
    ENDIF.

    " the fonts of the appearances and of what a viewer types: Helvetica
    " and the check mark of ZapfDingbats
    IF fonts IS INITIAL.
      lv_helv = writer->add_object( `<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>` ).
      lv_zadb = writer->add_object( `<< /Type /Font /Subtype /Type1 /BaseFont /ZapfDingbats >>` ).
      fonts = | /Helv { lv_helv } 0 R /ZaDb { lv_zadb } 0 R|.
    ENDIF.
    CREATE OBJECT lo_helvetica TYPE z2ui5_cl_utk_pdf_font_std EXPORTING name = `Helvetica` resource = `Helv`.
    lv_resources = |/Resources << /Font <<{ fonts } >> >>|.

    LOOP AT lt_field ASSIGNING <field>.
      lv_box = |/BBox [0 0 { z2ui5_cl_utk_pdf_writer=>num( <field>-width ) } { z2ui5_cl_utk_pdf_writer=>num( <field>-height ) }]|.
      " a thin grey frame inside the area
      lv_frame = |q 0.5 G 0.5 w 0.25 0.25 { z2ui5_cl_utk_pdf_writer=>num( <field>-width - 1 / 2 ) } | &&
                       |{ z2ui5_cl_utk_pdf_writer=>num( <field>-height - 1 / 2 ) } re S Q|.
      lv_dict = |<< /Type /Annot /Subtype /Widget /F 4 /Rect [{ <field>-rect }] | &&
                |/T <{ z2ui5_cl_utk_pdf_writer=>hex_utf16( <field>-name ) }> |.
      IF <field>-kind = `T`.
        " the value as the viewer shows it: one line, 2 points in, centred
        " in the height
        lv_baseline = ( <field>-height - <field>-size ) / 2 + <field>-size / 5.
        lv_ap = writer->add_stream(
            dict    = |/Type /XObject /Subtype /Form { lv_box } { lv_resources }|
            content = z2ui5_cl_utk_util_context=>conv_get_xstring_by_string(
                          |{ lv_frame }\n/Tx BMC q BT /Helv { z2ui5_cl_utk_pdf_writer=>num( <field>-size ) } Tf 0 g | &&
                          |2 { z2ui5_cl_utk_pdf_writer=>num( lv_baseline ) } Td | &&
                          |{ lo_helvetica->z2ui5_if_utk_pdf_font~encode( <field>-value ) } Tj ET Q EMC| ) ).
        lv_dict = |{ lv_dict }/FT /Tx /V <{ z2ui5_cl_utk_pdf_writer=>hex_utf16( <field>-value ) }> | &&
                  |/DA (/Helv { z2ui5_cl_utk_pdf_writer=>num( <field>-size ) } Tf 0 g) /MK << /BC [0.5] >> | &&
                  |/AP << /N { lv_ap } 0 R >> >>|.
      ELSE.
        " two appearances: the frame with a check mark, drawn - no font a
        " viewer might not have - and the frame alone
        lv_w = <field>-width.
        lv_h = <field>-height.
        lv_on = writer->add_stream(
            dict    = |/Type /XObject /Subtype /Form { lv_box }|
            content = z2ui5_cl_utk_util_context=>conv_get_xstring_by_string(
                          |{ lv_frame }\nq 0 G { z2ui5_cl_utk_pdf_writer=>num( lv_w / 8 ) } w 1 J 1 j | &&
                          |{ z2ui5_cl_utk_pdf_writer=>num( lv_w * 2 / 10 ) } { z2ui5_cl_utk_pdf_writer=>num( lv_h * 5 / 10 ) } m | &&
                          |{ z2ui5_cl_utk_pdf_writer=>num( lv_w * 4 / 10 ) } { z2ui5_cl_utk_pdf_writer=>num( lv_h * 25 / 100 ) } l | &&
                          |{ z2ui5_cl_utk_pdf_writer=>num( lv_w * 8 / 10 ) } { z2ui5_cl_utk_pdf_writer=>num( lv_h * 8 / 10 ) } l S Q| ) ).
        lv_off = writer->add_stream( dict    = |/Type /XObject /Subtype /Form { lv_box }|
                                     content = z2ui5_cl_utk_util_context=>conv_get_xstring_by_string( lv_frame ) ).
        IF <field>-checked = abap_true.
          temp21 = `/Yes`.
        ELSE.
          temp21 = `/Off`.
        ENDIF.
        lv_state = temp21.
        lv_dict = |{ lv_dict }/FT /Btn /V { lv_state } /AS { lv_state } /DA (/ZaDb 0 Tf 0 g) | &&
                  |/MK << /CA (4) /BC [0.5] >> /AP << /N << /Yes { lv_on } 0 R /Off { lv_off } 0 R >> >> >>|.
      ENDIF.
      lv_id = writer->add_object( lv_dict ).
      result = |{ result } { lv_id } 0 R|.
      temp22 = | { lv_id } 0 R|.
      INSERT temp22 INTO TABLE t_field.
    ENDLOOP.

  ENDMETHOD.

  METHOD write_outline.

    TYPES temp9 TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
DATA lt_id     TYPE temp9.
    TYPES temp11 TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
DATA lt_parent TYPE temp11.
    DATA lv_index  TYPE i.
    DATA lv_other  TYPE i.
    DATA lv_dict   TYPE string.
    FIELD-SYMBOLS <bookmark> LIKE LINE OF mt_bookmark.
      DATA lv_parent TYPE i.
        FIELD-SYMBOLS <temp23> LIKE LINE OF mt_bookmark.
        DATA temp24 LIKE sy-tabix.
      DATA lv_parent_index LIKE LINE OF lt_parent.
      FIELD-SYMBOLS <temp3> LIKE LINE OF lt_parent.
      DATA temp4 LIKE sy-tabix.
      DATA temp25 TYPE i.
        FIELD-SYMBOLS <temp5> LIKE LINE OF lt_id.
        DATA temp6 LIKE sy-tabix.
      DATA lv_prev TYPE i.
      DATA lv_next TYPE i.
      DATA lv_first TYPE i.
      DATA lv_last TYPE i.
      DATA lv_count TYPE i.
      DATA lv_of LIKE LINE OF lt_parent.
        FIELD-SYMBOLS <temp26> LIKE LINE OF mt_bookmark.
        DATA temp27 LIKE sy-tabix.
        FIELD-SYMBOLS <temp28> LIKE LINE OF lt_id.
        DATA temp29 LIKE sy-tabix.
        FIELD-SYMBOLS <temp30> LIKE LINE OF lt_id.
        DATA temp31 LIKE sy-tabix.
        FIELD-SYMBOLS <temp32> LIKE LINE OF lt_id.
        DATA temp33 LIKE sy-tabix.
        FIELD-SYMBOLS <temp7> LIKE LINE OF lt_id.
        DATA temp8 LIKE sy-tabix.
      FIELD-SYMBOLS <temp34> LIKE LINE OF lt_id.
      DATA temp35 LIKE sy-tabix.
    FIELD-SYMBOLS <temp36> LIKE LINE OF lt_id.
    DATA temp37 LIKE sy-tabix.
    FIELD-SYMBOLS <temp9> LIKE LINE OF lt_id.
    DATA temp10 LIKE sy-tabix.

    IF mt_bookmark IS INITIAL.
      RETURN.
    ENDIF.

    " the outline and every entry an object; the parent of an entry is
    " the last entry before it one level higher
    result = writer->reserve( ).
    LOOP AT mt_bookmark ASSIGNING <bookmark>.
      lv_index = sy-tabix.
      INSERT writer->reserve( ) INTO TABLE lt_id.
      lv_parent = 0.
      lv_other = lv_index - 1.
      WHILE lv_other >= 1.
        temp24 = sy-tabix.
        READ TABLE mt_bookmark INDEX lv_other ASSIGNING <temp23>.
        sy-tabix = temp24.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        IF <temp23>-level < <bookmark>-level.
          lv_parent = lv_other.
          EXIT.
        ENDIF.
        lv_other = lv_other - 1.
      ENDWHILE.
      INSERT lv_parent INTO TABLE lt_parent.
    ENDLOOP.

    LOOP AT mt_bookmark ASSIGNING <bookmark>.
      lv_index = sy-tabix.
      temp4 = sy-tabix.
      READ TABLE lt_parent INDEX lv_index ASSIGNING <temp3>.
      sy-tabix = temp4.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_parent_index = <temp3>.
      IF lv_parent_index = 0.
        temp25 = result.
      ELSE.
        temp6 = sy-tabix.
        READ TABLE lt_id INDEX lv_parent_index ASSIGNING <temp5>.
        sy-tabix = temp6.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        temp25 = <temp5>.
      ENDIF.
      lv_dict = |<< /Title <{ z2ui5_cl_utk_pdf_writer=>hex_utf16( <bookmark>-title ) }> | &&
                |/Parent { temp25 } 0 R|.

      " the siblings: the entries of the same parent
      lv_prev = 0.
      lv_next = 0.
      lv_first = 0.
      lv_last = 0.
      lv_count = 0.
      LOOP AT lt_parent INTO lv_of .
        lv_other = sy-tabix.
        IF lv_of = lv_parent_index AND lv_other < lv_index.
          lv_prev = lv_other.
        ELSEIF lv_of = lv_parent_index AND lv_other > lv_index AND lv_next = 0.
          lv_next = lv_other.
        ENDIF.
        IF lv_of = lv_index.
          IF lv_first = 0.
            lv_first = lv_other.
          ENDIF.
          lv_last = lv_other.
        ENDIF.
      ENDLOOP.
      " every entry open: its count is all the entries below it
      " a DO with EXIT: the downport reads a table expression of a WHILE
      " condition once, in front of the loop
      lv_other = lv_index + 1.
      DO.
        IF lv_other > lines( mt_bookmark ).
          EXIT.
        ENDIF.
        temp27 = sy-tabix.
        READ TABLE mt_bookmark INDEX lv_other ASSIGNING <temp26>.
        sy-tabix = temp27.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        IF <temp26>-level <= <bookmark>-level.
          EXIT.
        ENDIF.
        lv_count = lv_count + 1.
        lv_other = lv_other + 1.
      ENDDO.

      IF lv_prev > 0.
        temp29 = sy-tabix.
        READ TABLE lt_id INDEX lv_prev ASSIGNING <temp28>.
        sy-tabix = temp29.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_dict = |{ lv_dict } /Prev { <temp28> } 0 R|.
      ENDIF.
      IF lv_next > 0.
        temp31 = sy-tabix.
        READ TABLE lt_id INDEX lv_next ASSIGNING <temp30>.
        sy-tabix = temp31.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_dict = |{ lv_dict } /Next { <temp30> } 0 R|.
      ENDIF.
      IF lv_first > 0.
        temp33 = sy-tabix.
        READ TABLE lt_id INDEX lv_first ASSIGNING <temp32>.
        sy-tabix = temp33.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        temp8 = sy-tabix.
        READ TABLE lt_id INDEX lv_last ASSIGNING <temp7>.
        sy-tabix = temp8.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_dict = |{ lv_dict } /First { <temp32> } 0 R /Last { <temp7> } 0 R /Count { lv_count }|.
      ENDIF.
      lv_dict = |{ lv_dict } /Dest { destination( page      = <bookmark>-page
                                                  y         = <bookmark>-y
                                                  t_page_id = t_page_id ) } >>|.
      temp35 = sy-tabix.
      READ TABLE lt_id INDEX lv_index ASSIGNING <temp34>.
      sy-tabix = temp35.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      writer->set_object( id  = <temp34>
                          val = lv_dict ).
    ENDLOOP.

    " the outline: its first and last entry of the top level
    lv_first = 0.
    LOOP AT lt_parent INTO lv_of.
      IF lv_of = 0.
        IF lv_first = 0.
          lv_first = sy-tabix.
        ENDIF.
        lv_last = sy-tabix.
      ENDIF.
    ENDLOOP.
    temp37 = sy-tabix.
    READ TABLE lt_id INDEX lv_first ASSIGNING <temp36>.
    sy-tabix = temp37.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp10 = sy-tabix.
    READ TABLE lt_id INDEX lv_last ASSIGNING <temp9>.
    sy-tabix = temp10.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    writer->set_object( id  = result
                        val = |<< /Type /Outlines /First { <temp36> } 0 R /Last { <temp9> } 0 R | &&
                              |/Count { lines( mt_bookmark ) } >>| ).

  ENDMETHOD.

  METHOD set_info.

    info_put( key = `Title`
              val = title ).
    info_put( key = `Author`
              val = author ).
    info_put( key = `Subject`
              val = subject ).
    info_put( key = `Keywords`
              val = keywords ).
    info_put( key = `Creator`
              val = creator ).
    result = me.

  ENDMETHOD.

  METHOD info_put.

    DATA ls_info TYPE ty_s_info.

    ls_info-key = key.
    ls_info-text = val.
    IF ls_info-text IS INITIAL.
      RETURN.
    ENDIF.
    DELETE mt_info WHERE key = ls_info-key.
    INSERT ls_info INTO TABLE mt_info.

  ENDMETHOD.

  METHOD scale.

    result = mv_scale.

  ENDMETHOD.

  METHOD render.

    DATA lv_fonts   TYPE string.
    DATA lv_images  TYPE string.
    DATA lv_kids    TYPE string.
    DATA lv_annots  TYPE string.
    DATA lv_info    TYPE string.
    DATA lv_info_id TYPE i.
    DATA lv_id      TYPE i.
      DATA lo_std TYPE REF TO z2ui5_cl_utk_pdf_font_std.
      FIELD-SYMBOLS <std> LIKE LINE OF mt_font.
      DATA lo_field_page LIKE LINE OF mt_page.
      DATA lt_missing TYPE string_table.
    DATA lo_writer TYPE REF TO z2ui5_cl_utk_pdf_writer.
    DATA lv_crypt_id TYPE i.
    DATA lv_crypt_file_id TYPE string.
    DATA lo_crypt TYPE REF TO z2ui5_cl_utk_pdf_crypt.
    FIELD-SYMBOLS <font> LIKE LINE OF mt_font.
    DATA lo_image LIKE LINE OF mt_image.
    DATA lo_import LIKE LINE OF mt_import.
    DATA lt_alpha TYPE string_table.
    DATA lv_states TYPE string.
    DATA lo_alpha_page LIKE LINE OF mt_page.
      DATA temp38 TYPE string_table.
      DATA lv_alpha LIKE LINE OF temp38.
        DATA temp39 LIKE sy-subrc.
        DATA temp40 LIKE sy-tabix.
      DATA lv_state TYPE string.
      DATA lv_ca TYPE string.
      DATA lv_stroke_ca TYPE string.
    DATA lv_resources TYPE i.
    DATA lv_pages TYPE i.
    DATA lv_field_fonts TYPE string.
    DATA lt_field_id TYPE string_table.
    DATA lt_page_id TYPE string_table.
    DATA lv_reserve TYPE abap_bool.
    DATA temp1 TYPE xsdboolean.
    DATA lo_goto_page LIKE LINE OF mt_page.
        DATA temp41 LIKE LINE OF lt_page_id.
    DATA lo_page LIKE LINE OF mt_page.
      DATA lv_page_index LIKE sy-tabix.
      DATA lv_content TYPE i.
      DATA temp42 TYPE string_table.
      DATA lv_annotation LIKE LINE OF temp42.
      DATA lv_field_refs TYPE string.
      DATA temp43 TYPE z2ui5_cl_utk_pdf_page=>ty_t_goto.
      DATA ls_goto LIKE LINE OF temp43.
        DATA temp44 TYPE string.
      DATA lv_page_object TYPE string.
        FIELD-SYMBOLS <temp45> LIKE LINE OF lt_page_id.
        DATA temp46 LIKE sy-tabix.
    DATA lv_catalog_extra TYPE string.
    DATA lv_outline TYPE i.
    DATA lv_date TYPE string.
    DATA lv_pdf_date TYPE string.
    DATA lv_file_id TYPE string.
      DATA lv_stamp TYPE string.
      DATA lv_metadata TYPE i.
      DATA lv_profile TYPE i.
      DATA lv_intent TYPE i.
    DATA lv_catalog TYPE i.
    FIELD-SYMBOLS <info> LIKE LINE OF mt_info.

    IF mt_page IS INITIAL.
      add_page( ).
    ENDIF.

    " PDF/A embeds every font: a standard font is a reason to stop
    IF mv_pdfa = abap_true.
      LOOP AT mt_font ASSIGNING <std>.
        TRY.
            lo_std ?= <std>-font.
            RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
              EXPORTING
                val = |PDF/A: the standard font { lo_std->name( ) } is not embedded - use font_ttf( )|.
          CATCH cx_sy_move_cast_error ##NO_HANDLER.
        ENDTRY.
      ENDLOOP.
      " the appearance of a text field is in Helvetica
      LOOP AT mt_page INTO lo_field_page.
        IF lo_field_page->fields( ) IS NOT INITIAL.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = `PDF/A: the fields of a form are written in Helvetica, which is not embedded`.
        ENDIF.
      ENDLOOP.
      " nor does it show the missing glyph
      lt_missing = missing_chars( ).
      IF lt_missing IS NOT INITIAL.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = |PDF/A: the fonts have no glyph for { concat_lines_of( table = lt_missing
                                                                         sep   = ` ` ) }|.
      ENDIF.
    ENDIF.

    CREATE OBJECT lo_writer TYPE z2ui5_cl_utk_pdf_writer EXPORTING COMPRESS = mv_compress.

    " encrypted: the identifier first, the key depends on it
    IF mv_owner IS NOT INITIAL.
      IF mv_pdfa = abap_true.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = `PDF/A: an archive file is not encrypted`.
      ENDIF.
      lv_crypt_file_id = to_upper( z2ui5_cl_utk_util_context=>uuid_get_c32( ) ).
      CREATE OBJECT lo_crypt EXPORTING user = mv_user owner = mv_owner permissions = mv_permission id = lv_crypt_file_id.
      lv_crypt_id = lo_writer->reserve( ).
      lo_writer->set_crypt( crypt = lo_crypt
                            id    = lv_crypt_id ).
    ENDIF.

    " every page shares one resource dictionary with all fonts and images
    LOOP AT mt_font ASSIGNING <font>.
      lv_id = <font>-font->write( lo_writer ).
      lv_fonts = lv_fonts && | /{ <font>-font->resource( ) } { lv_id } 0 R|.
    ENDLOOP.
    LOOP AT mt_image INTO lo_image.
      lv_id = lo_image->write( lo_writer ).
      lv_images = lv_images && | /{ lo_image->resource( ) } { lv_id } 0 R|.
    ENDLOOP.
    " the pages of other files, as forms
    LOOP AT mt_import INTO lo_import.
      lv_id = lo_import->write( lo_writer ).
      lv_images = lv_images && | /{ lo_import->resource( ) } { lv_id } 0 R|.
    ENDLOOP.
    " the transparencies of all pages, a graphics state each
    LOOP AT mt_page INTO lo_alpha_page.
      temp38 = lo_alpha_page->alphas( ).
      LOOP AT temp38 INTO lv_alpha.
        temp40 = sy-tabix.
        READ TABLE lt_alpha WITH KEY table_line = lv_alpha TRANSPORTING NO FIELDS.
        temp39 = sy-subrc.
        sy-tabix = temp40.
        IF NOT temp39 = 0.
          INSERT lv_alpha INTO TABLE lt_alpha.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
    LOOP AT lt_alpha INTO lv_alpha.
      SPLIT lv_alpha AT ` ` INTO lv_state lv_ca lv_stroke_ca.
      lv_id = lo_writer->add_object( |<< /Type /ExtGState /ca { lv_ca } /CA { lv_stroke_ca } >>| ).
      lv_states = lv_states && | /{ lv_state } { lv_id } 0 R|.
    ENDLOOP.
    IF lv_states IS NOT INITIAL.
      lv_states = | /ExtGState <<{ lv_states } >>|.
    ENDIF.

    lv_resources = lo_writer->add_object(
        |<< /ProcSet [/PDF /Text /ImageB /ImageC /ImageI] /Font <<{ lv_fonts } >> /XObject <<{ lv_images } >>{ lv_states } >>| ).

    lv_pages = lo_writer->reserve( ).

    " links into the document and bookmarks need the numbers of the page
    " objects before the pages are written
    temp1 = boolc( mt_bookmark IS NOT INITIAL ).
    lv_reserve = temp1.
    LOOP AT mt_page INTO lo_goto_page.
      IF lo_goto_page->gotos( ) IS NOT INITIAL.
        lv_reserve = abap_true.
      ENDIF.
    ENDLOOP.
    IF lv_reserve = abap_true.
      LOOP AT mt_page INTO lo_goto_page.
        temp41 = |{ lo_writer->reserve( ) }|.
        INSERT temp41 INTO TABLE lt_page_id.
      ENDLOOP.
    ENDIF.

    LOOP AT mt_page INTO lo_page.
      lv_page_index = sy-tabix.

      lv_content = lo_writer->add_stream(
          z2ui5_cl_utk_util_context=>conv_get_xstring_by_string( lo_page->content( ) ) ).

      CLEAR lv_annots.
      temp42 = lo_page->annotations( ).
      LOOP AT temp42 INTO lv_annotation.
        " PDF/A: an annotation is printed
        IF mv_pdfa = abap_true.
          lv_annotation = replace( val  = lv_annotation
                                   sub  = `/Subtype /Link `
                                   with = `/Subtype /Link /F 4 ` ).
        ENDIF.
        lv_id = lo_writer->add_object( lv_annotation ).
        lv_annots = lv_annots && | { lv_id } 0 R|.
      ENDLOOP.
      " the fields of a fillable form: widgets with their appearance
      write_fields( EXPORTING writer  = lo_writer
                              page    = lo_page
                    IMPORTING result  = lv_field_refs
                    CHANGING  fonts   = lv_field_fonts
                              t_field = lt_field_id ).
      lv_annots = lv_annots && lv_field_refs.
      temp43 = lo_page->gotos( ).
      LOOP AT temp43 INTO ls_goto.
        IF ls_goto-page < 1 OR ls_goto-page > lines( mt_page ).
          CONTINUE.
        ENDIF.
        IF mv_pdfa = abap_true.
          temp44 = ` /F 4`.
        ELSE.
          CLEAR temp44.
        ENDIF.
        lv_id = lo_writer->add_object( |<< /Type /Annot /Subtype /Link{ temp44 } | &&
                                       |/Rect [{ ls_goto-rect }] /Border [0 0 0] | &&
                                       |/Dest { destination( page      = ls_goto-page
                                                             y         = ls_goto-y
                                                             t_page_id = lt_page_id ) } >>| ).
        lv_annots = lv_annots && | { lv_id } 0 R|.
      ENDLOOP.
      IF lv_annots IS NOT INITIAL.
        lv_annots = | /Annots [{ lv_annots } ]|.
      ENDIF.

      lv_page_object = |<< /Type /Page /Parent { lv_pages } 0 R | &&
          |/MediaBox [0 0 { z2ui5_cl_utk_pdf_writer=>num( lo_page->width_pt( ) ) } | &&
          |{ z2ui5_cl_utk_pdf_writer=>num( lo_page->height_pt( ) ) }] | &&
          |/Resources { lv_resources } 0 R /Contents { lv_content } 0 R{ lv_annots } >>|.
      IF lv_reserve = abap_true.
        temp46 = sy-tabix.
        READ TABLE lt_page_id INDEX lv_page_index ASSIGNING <temp45>.
        sy-tabix = temp46.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_id = <temp45>.
        lo_writer->set_object( id  = lv_id
                               val = lv_page_object ).
      ELSE.
        lv_id = lo_writer->add_object( lv_page_object ).
      ENDIF.
      lv_kids = lv_kids && | { lv_id } 0 R|.

    ENDLOOP.
    lo_writer->set_object( id  = lv_pages
                           val = |<< /Type /Pages /Kids [{ lv_kids } ] /Count { lines( mt_page ) } >>| ).

    lv_catalog_extra = ``.
    lv_outline = write_outline( writer    = lo_writer
                                      t_page_id = lt_page_id ).
    IF lv_outline > 0.
      lv_catalog_extra = | /Outlines { lv_outline } 0 R /PageMode /UseOutlines|.
    ENDIF.
    lv_catalog_extra = lv_catalog_extra && write_attachments( lo_writer ).
    IF lt_field_id IS NOT INITIAL.
      lv_catalog_extra = |{ lv_catalog_extra } /AcroForm << /Fields [{ concat_lines_of( lt_field_id ) } ] | &&
                         |/DA (/Helv 0 Tf 0 g) /DR << /Font <<{ lv_field_fonts } >> >> >>|.
    ENDIF.

    " PDF/A: the metadata, the colours of the device as sRGB, the time
    IF mv_pdfa = abap_true.
      lv_stamp = |{ z2ui5_cl_utk_util_context=>time_get_timestamp( ) }|.
      lv_date = |{ lv_stamp(4) }-{ lv_stamp+4(2) }-{ lv_stamp+6(2) }T{ lv_stamp+8(2) }:{ lv_stamp+10(2) }:{ lv_stamp+12(2) }+00:00|.
      lv_pdf_date = |D:{ lv_stamp(14) }+00'00'|.
      lv_metadata = lo_writer->add_stream(
          dict     = `/Type /Metadata /Subtype /XML`
          content  = z2ui5_cl_utk_util_context=>conv_get_xstring_by_string( xmp( lv_date ) )
          compress = abap_false ).
      lv_profile = lo_writer->add_stream( dict    = `/N 3`
                                                content = srgb_profile( ) ).
      lv_intent = lo_writer->add_object(
          |<< /Type /OutputIntent /S /GTS_PDFA1 /OutputConditionIdentifier (sRGB IEC61966-2.1) | &&
          |/Info (sRGB IEC61966-2.1) /DestOutputProfile { lv_profile } 0 R >>| ).
      lv_catalog_extra = |{ lv_catalog_extra } /Metadata { lv_metadata } 0 R /OutputIntents [{ lv_intent } 0 R]|.
      lv_file_id = substring( val = to_upper( z2ui5_cl_utk_util_context=>hash_calculate(
                                                  |{ lv_stamp }{ lines( mt_page ) }{ lines( mt_font ) }{ lv_kids }| ) )
                              len = 32 ).
    ENDIF.
    lv_catalog = lo_writer->add_object( |<< /Type /Catalog /Pages { lv_pages } 0 R{ lv_catalog_extra } >>| ).

    " text strings in UTF-16: a title is not limited to one code page
    LOOP AT mt_info ASSIGNING <info>.
      lv_info = lv_info && | /{ <info>-key } <{ z2ui5_cl_utk_pdf_writer=>hex_utf16( <info>-text ) }>|.
    ENDLOOP.
    IF lv_pdf_date IS NOT INITIAL.
      lv_info = |{ lv_info } /CreationDate ({ lv_pdf_date }) /ModDate ({ lv_pdf_date })|.
    ENDIF.
    lv_info_id = lo_writer->add_object( |<<{ lv_info } /Producer (abap-util) >>| ).

    IF lo_crypt IS BOUND.
      lo_writer->set_object( id  = lv_crypt_id
                             val = lo_crypt->dict( ) ).
      result = lo_writer->render( root    = lv_catalog
                                  info    = lv_info_id
                                  version = `1.6`
                                  id      = lv_crypt_file_id
                                  encrypt = lv_crypt_id ).
    ELSEIF mv_pdfa = abap_true.
      result = lo_writer->render( root    = lv_catalog
                                  info    = lv_info_id
                                  version = `1.7`
                                  id      = lv_file_id ).
    ELSE.
      result = lo_writer->render( root = lv_catalog
                                  info = lv_info_id ).
    ENDIF.

  ENDMETHOD.

ENDCLASS.
