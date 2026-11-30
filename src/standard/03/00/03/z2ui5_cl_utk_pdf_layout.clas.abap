CLASS z2ui5_cl_utk_pdf_layout DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " Flowing content on top of z2ui5_cl_utk_pdf: paragraphs that wrap at
    " the margin, tables that continue on the next page with their header
    " row repeated, a header and a footer line with page numbers. It keeps
    " a cursor - the y position of the next line - and adds a page when
    " the content reaches the bottom margin.
    "
    "   DATA(lo_layout) = NEW z2ui5_cl_utk_pdf_layout( lo_pdf ).
    "   lo_layout->set_font( font = lo_pdf->font( ) size = 10 ).
    "   lo_layout->text( `A paragraph ...` ).
    "   lo_layout->table( columns = lt_columns rows = lt_rows ).
    "   lo_layout->set_footer( `Page {page} of {pages}` ).
    "   lo_layout->finish( ).
    "
    " Lengths are in the unit of the document, font sizes in points.
    " text( ) has one font per paragraph; rich_text( ) takes markup for
    " bold, italic, underlined and coloured words inside a line.

    TYPES:
      BEGIN OF ty_s_column,
        "! the component of the row the cell comes from; empty for the
        "! component at the position of the column
        name  TYPE string,
        "! the text of the header row
        title TYPE string,
        "! the width, 0 for an equal share of what the others leave
        width TYPE f,
        "! L, C or R
        align TYPE string,
        "! the cells of the data rows as a barcode of their text instead of
        "! the text: CODE128, EAN13, QR or DATAMATRIX
        "! (z2ui5_cl_utk_pdf_barcode=>cs_type); empty for the text. The
        "! header row and the sums stay texts, an empty cell stays empty. The
        "! symbol fills the cell with its quiet zone inside
        symbology TYPE string,
        "! the height of the bars of a linear barcode, 10 mm without it; the
        "! largest side of a matrix code, the width of the column without it
        height    TYPE f,
      END OF ty_s_column.
    TYPES ty_t_column TYPE STANDARD TABLE OF ty_s_column WITH DEFAULT KEY.
    "! the rows of a table as texts, a string_table per row
    TYPES ty_t_text_row TYPE STANDARD TABLE OF string_table WITH DEFAULT KEY.

    CONSTANTS:
      BEGIN OF cs_border,
        "! the lines of every cell, the default
        grid TYPE string VALUE `GRID`,
        "! a line below every row only
        rows TYPE string VALUE `ROWS`,
        "! no lines
        none TYPE string VALUE `NONE`,
      END OF cs_border.

    " A header or a footer: texts at the left margin, in the middle and at
    " the right margin, and an image. A line feed in a text starts another
    " line; the lines are centred in the margin. {page} is the number of
    " the page, {pages} their count
    TYPES:
      BEGIN OF ty_s_area,
        left        TYPE string,
        center      TYPE string,
        right       TYPE string,
        "! the font size in points; 0 for 8
        size        TYPE f,
        "! an image, centred in the margin
        image       TYPE REF TO z2ui5_cl_utk_pdf_image,
        "! L, C or R; L without it
        image_align TYPE string,
        "! the width of the image; 0 for what its height makes of it
        image_w     TYPE f,
        "! the height of the image; 0 for what its width makes of it, or
        "! the image at 72 dpi without both
        image_h     TYPE f,
      END OF ty_s_area.

    " How a table looks and what it adds up - all of it off by default
    TYPES:
      BEGIN OF ty_s_table_options,
        "! the components whose values are added up: a total row at the end.
        "! Only table( ) adds up - it knows the values, table_text( ) the texts
        t_sum         TYPE string_table,
        "! the text of the total row, in its first column; `Total` without it
        total_text    TYPE string,
        "! a component: a subtotal row whenever its value changes
        group         TYPE string,
        "! the text of a subtotal row; `Subtotal` without it
        subtotal_text TYPE string,
        "! the sums so far at the bottom of a page and at the top of the next one
        carry         TYPE abap_bool,
        "! `Carried forward` without it
        carry_text    TYPE string,
        "! `Brought forward` without it
        brought_text  TYPE string,
        "! the fill colour of every second row, RRGGBB; empty for none
        zebra         TYPE string,
        "! one of cs_border; empty for GRID
        border        TYPE string,
        "! the colour of the lines, RRGGBB; empty for 999999
        border_color  TYPE string,
        "! the fill colour of the header row, RRGGBB; empty for E8E8E8
        header_fill   TYPE string,
      END OF ty_s_table_options.

    "! @parameter pdf | the document; the margins start at 20 mm on every side
    METHODS constructor
      IMPORTING
        pdf TYPE REF TO z2ui5_cl_utk_pdf.

    "! The margins of the pages that follow, in the unit of the document
    METHODS set_margins
      IMPORTING
        left          TYPE numeric
        top           TYPE numeric
        right         TYPE numeric
        bottom        TYPE numeric
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf_layout.

    "! The font of the content that follows
    "! @parameter font | from z2ui5_cl_utk_pdf=&gt;font or =&gt;font_ttf
    "! @parameter size | the font size in points
    METHODS set_font
      IMPORTING
        font          TYPE REF TO z2ui5_if_utk_pdf_font
        size          TYPE numeric DEFAULT 10
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf_layout.

    "! The text colour of the content that follows, `RRGGBB`
    METHODS set_color
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf_layout.

    "! The distance of two baselines as a multiple of the font size, 1.25
    "! to begin with
    METHODS set_line_height
      IMPORTING
        val           TYPE numeric
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf_layout.

    "! Space before and after every paragraph of text( ) and rich_text( ) -
    "! a paragraph is what a line feed ends
    METHODS set_paragraph_spacing
      IMPORTING
        before        TYPE numeric DEFAULT 0
        after         TYPE numeric DEFAULT 0
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf_layout.

    "! How a paragraph is broken over two pages
    "! @parameter min      | the fewest lines of a paragraph at the bottom of a
    "!                       page and at the top of the next one; 1 for any
    "! @parameter together | a paragraph that fits on a page is not broken
    METHODS set_keep_lines
      IMPORTING
        min           TYPE i DEFAULT 2
        together      TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf_layout.

    "! One line stretched to a width: the blanks between its words are
    "! wider. In the current font, size and colour
    "! @parameter y      | the baseline
    "! @parameter width  | the width of the line
    "! @parameter markup | the line has markup
    METHODS justified_line
      IMPORTING
        page   TYPE REF TO z2ui5_cl_utk_pdf_page
        x      TYPE numeric
        y      TYPE numeric
        val    TYPE clike
        width  TYPE numeric
        markup TYPE abap_bool DEFAULT abap_false.

    "! A text, wrapped at the right margin; a line feed in it starts a new
    "! line. It continues on the next page when this one is full
    "! @parameter val   | the text
    "! @parameter align | L, C or R; J for justified - the last line of a
    "!                    paragraph stays at the left
    METHODS text
      IMPORTING
        val           TYPE clike
        align         TYPE clike DEFAULT `L`
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf_layout.

    "! Empty space
    "! @parameter val | its height; 0 for one line of the current font
    METHODS add_space
      IMPORTING
        val           TYPE numeric DEFAULT 0
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf_layout.

    "! A horizontal line from margin to margin
    METHODS rule
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf_layout.

    "! Make room for a block of this height: a new page when it does not
    "! fit above the bottom margin, unless the cursor is at the top already
    METHODS ensure_space
      IMPORTING
        val           TYPE numeric
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf_layout.

    "! Continue on a new page
    METHODS page_break
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf_layout.

    "! A table with a header row and one row per line of an internal
    "! table. A cell wraps inside its column, a row is cut in two only when
    "! it is higher than a page, and the header row is repeated on every
    "! page the table reaches.
    "! A value is written as a string template writes it - format dates
    "! and amounts into text components first. A component that is no
    "! single value (a structure, a table, a reference) is an empty cell
    "! @parameter columns     | the columns, from left to right
    "! @parameter rows        | an internal table of structures
    "! @parameter header_font | the font of the header row and of the sums; the current font without it
    "! @parameter options     | sums, carry-over, zebra stripes, lines
    METHODS table
      IMPORTING
        columns       TYPE ty_t_column
        rows          TYPE ANY TABLE
        header_font   TYPE REF TO z2ui5_if_utk_pdf_font OPTIONAL
        options       TYPE ty_s_table_options OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf_layout.

    "! The same table from texts: one row per line of rows, one text per
    "! column - for cells that are formatted already, or come from
    "! somewhere else than the components of a structure
    "! @parameter columns     | the columns, from left to right; name is not used
    "! @parameter rows        | the rows, each with the texts of its cells
    "! @parameter header_font | the font of the header row; the current font without it
    "! @parameter options     | zebra stripes and lines; the sums are table( )'s
    METHODS table_text
      IMPORTING
        columns       TYPE ty_t_column
        rows          TYPE ty_t_text_row
        header_font   TYPE REF TO z2ui5_if_utk_pdf_font OPTIONAL
        options       TYPE ty_s_table_options OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf_layout.

    "! A line in the top margin of every page of this layout, written by
    "! finish( ). `{page}` is the number of the page, `{pages}` their count
    "! @parameter val   | the text
    "! @parameter align | L, C or R
    "! @parameter size  | the font size in points
    METHODS set_header
      IMPORTING
        val           TYPE clike
        align         TYPE clike DEFAULT `L`
        size          TYPE numeric DEFAULT 8
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf_layout.

    "! A line in the bottom margin of every page of this layout, written
    "! by finish( ). `{page}` is the number of the page, `{pages}` their count
    "! @parameter val   | the text
    "! @parameter align | L, C or R
    "! @parameter size  | the font size in points
    METHODS set_footer
      IMPORTING
        val           TYPE clike
        align         TYPE clike DEFAULT `C`
        size          TYPE numeric DEFAULT 8
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf_layout.

    "! A header of several lines and parts, with an image, in the top margin
    "! of every page - or of the first page only. It replaces what
    "! set_header( ) set
    "! @parameter val        | the texts and the image
    "! @parameter first_page | for the first page, which then has this one
    "!                         instead of the header of the others - an
    "!                         empty one for none
    METHODS set_header_area
      IMPORTING
        val           TYPE ty_s_area
        first_page    TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf_layout.

    "! A footer of several lines and parts, with an image, in the bottom
    "! margin, as set_header_area( )
    METHODS set_footer_area
      IMPORTING
        val           TYPE ty_s_area
        first_page    TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf_layout.

    "! Write header and footer onto every page - call it once, after the
    "! last content, when the number of pages is known
    METHODS finish.

    "! The page the cursor is on, for drawing at a fixed position; the
    "! first call creates the first page
    METHODS page
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf_page.

    "! The cursor: where the next line starts, from the top of the page
    METHODS y
      RETURNING
        VALUE(result) TYPE f.

    "! Move the cursor
    METHODS set_y
      IMPORTING
        val           TYPE numeric
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf_layout.

    "! The fonts of the cuts that markup asks for (&lt;b&gt;, &lt;i&gt;, both); a cut
    "! that is not set is the current font - of a standard font its cut
    METHODS set_font_styles
      IMPORTING
        bold          TYPE REF TO z2ui5_if_utk_pdf_font OPTIONAL
        italic        TYPE REF TO z2ui5_if_utk_pdf_font OPTIONAL
        bold_italic   TYPE REF TO z2ui5_if_utk_pdf_font OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf_layout.

    "! A text with markup, wrapped at the right margin like text( ):
    "! &lt;b&gt;bold&lt;/b&gt;, &lt;i&gt;italic&lt;/i&gt;, &lt;u&gt;underlined&lt;/u&gt;, &lt;color=CC0000&gt;red&lt;/color&gt;,
    "! nested as they are opened; a `<` that opens none of them is a `<`
    "! @parameter val   | the text
    "! @parameter align | L, C, R or J
    METHODS rich_text
      IMPORTING
        val           TYPE clike
        align         TYPE clike DEFAULT `L`
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_pdf_layout.

    "! The lines a text with markup breaks into at a width; every line is
    "! a text with markup of its own, for markup_line( )
    "! @parameter val   | the text, without line feeds
    "! @parameter width | the width of a line
    METHODS wrap_markup
      IMPORTING
        val           TYPE clike
        width         TYPE numeric
      RETURNING
        VALUE(result) TYPE string_table.

    "! One line of a text with markup on a page, in the current font and size
    "! @parameter y     | the baseline
    "! @parameter align | L: x is where it starts, R: where it ends, C: its middle
    METHODS markup_line
      IMPORTING
        page  TYPE REF TO z2ui5_cl_utk_pdf_page
        x     TYPE numeric
        y     TYPE numeric
        val   TYPE clike
        align TYPE clike DEFAULT `L`.

    "! The lines a text breaks into at a width, in the current font. A
    "! word that is wider than the line is cut
    "! @parameter val   | the text, without line feeds
    "! @parameter width | the width of a line
    METHODS wrap
      IMPORTING
        val           TYPE clike
        width         TYPE numeric
      RETURNING
        VALUE(result) TYPE string_table.

  PROTECTED SECTION.

  PRIVATE SECTION.

    TYPES:
      BEGIN OF ty_s_cell,
        t_line  TYPE string_table,
        "! a cell of a barcode column: its text, and how high the symbol is
        barcode TYPE string,
        height  TYPE f,
      END OF ty_s_cell.
    TYPES ty_t_cell TYPE STANDARD TABLE OF ty_s_cell WITH DEFAULT KEY.

    CONSTANTS:
      BEGIN OF cs_kind,
        data     TYPE c LENGTH 1 VALUE `D`,
        header   TYPE c LENGTH 1 VALUE `H`,
        subtotal TYPE c LENGTH 1 VALUE `S`,
        total    TYPE c LENGTH 1 VALUE `T`,
        carry    TYPE c LENGTH 1 VALUE `C`,
      END OF cs_kind.

    " a row of a table as it is printed: a row of the data or a sum
    TYPES:
      BEGIN OF ty_s_line,
        kind    TYPE c LENGTH 1,
        t_cell  TYPE string_table,
        "! of a data row: the sums before it, a cell per column - what a
        "! page that ends in front of it carries forward
        t_carry TYPE string_table,
      END OF ty_s_line.
    TYPES ty_t_line TYPE STANDARD TABLE OF ty_s_line WITH DEFAULT KEY.

    " a piece of a text with markup in one style
    TYPES:
      BEGIN OF ty_s_run,
        text      TYPE string,
        bold      TYPE abap_bool,
        italic    TYPE abap_bool,
        underline TYPE abap_bool,
        color     TYPE string,
      END OF ty_s_run.
    TYPES ty_t_run TYPE STANDARD TABLE OF ty_s_run WITH DEFAULT KEY.

    " the lines of a rule and of the table cells: half a point, grey
    CONSTANTS c_line_width TYPE f VALUE '0.5'.
    CONSTANTS c_line_color TYPE string VALUE `999999`.

    DATA mo_pdf          TYPE REF TO z2ui5_cl_utk_pdf.
    DATA mo_page         TYPE REF TO z2ui5_cl_utk_pdf_page.
    TYPES temp1_cc6044c5cb TYPE STANDARD TABLE OF REF TO z2ui5_cl_utk_pdf_page WITH DEFAULT KEY.
DATA mt_page         TYPE temp1_cc6044c5cb.
    DATA mv_scale        TYPE f.
    DATA mv_left         TYPE f.
    DATA mv_top          TYPE f.
    DATA mv_right        TYPE f.
    DATA mv_bottom       TYPE f.
    DATA mv_y            TYPE f.
    DATA mo_font         TYPE REF TO z2ui5_if_utk_pdf_font.
    DATA mv_size         TYPE f.
    DATA mv_factor       TYPE f.
    DATA mv_color        TYPE string.
    DATA ms_header       TYPE ty_s_area.
    DATA ms_footer       TYPE ty_s_area.
    DATA ms_header_first TYPE ty_s_area.
    DATA ms_footer_first TYPE ty_s_area.
    DATA mv_header_first TYPE abap_bool.
    DATA mv_footer_first TYPE abap_bool.
    DATA mv_finished     TYPE abap_bool.
    " the table that is being written: its columns with their final
    " widths, and the font of its header row - a page break inside the
    " table repeats the header
    DATA mt_column       TYPE ty_t_column.
    DATA mo_header_font  TYPE REF TO z2ui5_if_utk_pdf_font.
    DATA ms_options      TYPE ty_s_table_options.
    " the sums before the row that is being written, for a carry-over
    DATA mt_carry        TYPE string_table.
    " data rows written, for the zebra stripes
    DATA mv_data_rows    TYPE i.
    DATA mv_before       TYPE f.
    DATA mv_after        TYPE f.
    DATA mv_keep_min     TYPE i VALUE 1.
    DATA mv_keep_all     TYPE abap_bool.
    DATA mo_bold         TYPE REF TO z2ui5_if_utk_pdf_font.
    DATA mo_italic       TYPE REF TO z2ui5_if_utk_pdf_font.
    DATA mo_bold_italic  TYPE REF TO z2ui5_if_utk_pdf_font.

    METHODS new_page.

    "! Make sure a block of this height fits: a new page when it does
    "! not, unless the cursor is at the top of a page already
    METHODS ensure
      IMPORTING
        height TYPE f.

    "! The distance of two baselines, in the unit of the document
    METHODS line_height
      RETURNING
        VALUE(result) TYPE f.

    "! From the top of a line to its baseline: the letters are centred
    "! in the line
    METHODS baseline
      IMPORTING
        font          TYPE REF TO z2ui5_if_utk_pdf_font
      RETURNING
        VALUE(result) TYPE f.

    METHODS font_check.

    METHODS wrap_font
      IMPORTING
        font          TYPE REF TO z2ui5_if_utk_pdf_font
        val           TYPE string
        width         TYPE f
      RETURNING
        VALUE(result) TYPE string_table.

    METHODS table_header.
    "! The box of the barcode of a cell: as wide as the column inside its
    "! padding; a matrix code is square
    METHODS barcode_box
      IMPORTING
        column TYPE ty_s_column
      EXPORTING
        width  TYPE f
        height TYPE f.

    "! The rows of a table, its sums among them
    METHODS table_lines
      IMPORTING
        columns     TYPE ty_t_column
        lines       TYPE ty_t_line
        header_font TYPE REF TO z2ui5_if_utk_pdf_font OPTIONAL
        options     TYPE ty_s_table_options.

    METHODS table_row
      IMPORTING
        cells     TYPE string_table
        font      TYPE REF TO z2ui5_if_utk_pdf_font
        is_header TYPE abap_bool DEFAULT abap_false
        kind      TYPE c DEFAULT `D`.

    "! The height a row of these cells needs
    METHODS row_height
      IMPORTING
        cells         TYPE string_table
        font          TYPE REF TO z2ui5_if_utk_pdf_font
      RETURNING
        VALUE(result) TYPE f.

    "! The row of a carry-over: its text in the first column, the sums
    METHODS carry_cells
      IMPORTING
        text          TYPE string
      RETURNING
        VALUE(result) TYPE string_table.

    "! The table goes on on the next page: the sums so far below the last
    "! row, the header row and the sums again on the new page
    METHODS table_page_break
      IMPORTING
        with_carry TYPE abap_bool.

    "! One piece of a row: the lines from first to last of every cell
    METHODS row_piece
      IMPORTING
        cells     TYPE ty_t_cell
        first     TYPE i
        last      TYPE i
        font      TYPE REF TO z2ui5_if_utk_pdf_font
        kind      TYPE c.

    "! A text that is the value of a component of a row, as a string
    "! template writes it; empty for a structure, a table or a reference
    CLASS-METHODS cell_text
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    METHODS margin_line
      IMPORTING
        page  TYPE REF TO z2ui5_cl_utk_pdf_page
        val   TYPE string
        align TYPE string
        size  TYPE f
        y     TYPE f.

    "! A header or a footer on a page
    "! @parameter middle | the middle of the margin, from the top of the page
    METHODS margin_area
      IMPORTING
        page   TYPE REF TO z2ui5_cl_utk_pdf_page
        area   TYPE ty_s_area
        number TYPE i
        middle TYPE f.

    "! The paragraphs of a text, wrapped and written in the flow
    METHODS flow_text
      IMPORTING
        val    TYPE clike
        align  TYPE clike
        markup TYPE abap_bool.

    "! The line of a paragraph the next page starts with: 0 when the
    "! paragraph is not broken on this page, 1 when it starts on the next
    METHODS paragraph_break
      IMPORTING
        lines         TYPE i
      RETURNING
        VALUE(result) TYPE i.

    "! The pieces of a text with markup
    CLASS-METHODS runs
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE ty_t_run.

    "! Pieces as a text with markup
    CLASS-METHODS markup
      IMPORTING
        runs          TYPE ty_t_run
      RETURNING
        VALUE(result) TYPE string.

    "! The font of a style
    METHODS style_font
      IMPORTING
        bold          TYPE abap_bool
        italic        TYPE abap_bool
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_if_utk_pdf_font.

    "! The width of pieces in points
    METHODS runs_width
      IMPORTING
        runs          TYPE ty_t_run
      RETURNING
        VALUE(result) TYPE f.

    CLASS-METHODS area_is_empty
      IMPORTING
        area          TYPE ty_s_area
      RETURNING
        VALUE(result) TYPE abap_bool.

ENDCLASS.


CLASS z2ui5_cl_utk_pdf_layout IMPLEMENTATION.

  METHOD constructor.

    mo_pdf = pdf.
    mv_scale = pdf->scale( ).

    " 20 mm, in the unit of the document
    mv_left = 20 * 720.
    mv_left = mv_left / 254 / mv_scale.
    mv_top = mv_left.
    mv_right = mv_left.
    mv_bottom = mv_left.

    mv_size = 10.
    mv_factor = 5.
    mv_factor = mv_factor / 4.
    mv_color = `000000`.

  ENDMETHOD.

  METHOD set_margins.

    mv_left = left.
    mv_top = top.
    mv_right = right.
    mv_bottom = bottom.
    result = me.

  ENDMETHOD.

  METHOD set_font.

    mo_font = font.
    mv_size = size.
    result = me.

  ENDMETHOD.

  METHOD set_color.

    mv_color = val.
    result = me.

  ENDMETHOD.

  METHOD set_line_height.

    mv_factor = val.
    result = me.

  ENDMETHOD.

  METHOD font_check.

    IF mo_font IS NOT BOUND.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `PDF: set a font before content is added to the layout (set_font)`.
    ENDIF.

  ENDMETHOD.

  METHOD new_page.

    mo_page = mo_pdf->add_page( ).
    INSERT mo_page INTO TABLE mt_page.
    mv_y = mv_top.

  ENDMETHOD.

  METHOD ensure.

    CONSTANTS lc_tolerance TYPE f VALUE '0.001'.

    IF mo_page IS NOT BOUND.
      new_page( ).
      RETURN.
    ENDIF.
    IF mv_y + height > mo_page->height( ) - mv_bottom + lc_tolerance AND mv_y > mv_top + lc_tolerance.
      new_page( ).
    ENDIF.

  ENDMETHOD.

  METHOD line_height.

    result = mv_size * mv_factor / mv_scale.

  ENDMETHOD.

  METHOD baseline.

    DATA lv_ascent TYPE f.
    DATA lv_descent TYPE f.
    lv_ascent = font->ascent( mv_size ) / mv_scale.
    lv_descent = font->descent( mv_size ) / mv_scale.
    result = ( line_height( ) - lv_ascent - lv_descent ) / 2 + lv_ascent.

  ENDMETHOD.

  METHOD page.

    IF mo_page IS NOT BOUND.
      new_page( ).
    ENDIF.
    result = mo_page.

  ENDMETHOD.

  METHOD y.

    result = mv_y.

  ENDMETHOD.

  METHOD set_y.

    page( ).
    mv_y = val.
    result = me.

  ENDMETHOD.

  METHOD ensure_space.

    DATA lv_height TYPE f.

    lv_height = val.
    ensure( lv_height ).
    result = me.

  ENDMETHOD.

  METHOD page_break.

    " an empty first page is a page, too
    page( ).
    new_page( ).
    result = me.

  ENDMETHOD.

  METHOD add_space.

    DATA lv_height TYPE f.

    lv_height = val.
    IF lv_height <= 0.
      lv_height = line_height( ).
    ENDIF.
    page( ).
    mv_y = mv_y + lv_height.
    result = me.

  ENDMETHOD.

  METHOD rule.

    DATA lv_gap TYPE f.
    lv_gap = line_height( ) / 2.

    ensure( lv_gap * 2 ).
    mv_y = mv_y + lv_gap.
    mo_page->set_draw_color( c_line_color ).
    mo_page->set_line_width( c_line_width ).
    mo_page->line( x1 = mv_left
                   y1 = mv_y
                   x2 = mo_page->width( ) - mv_right
                   y2 = mv_y ).
    mv_y = mv_y + lv_gap.
    result = me.

  ENDMETHOD.

  METHOD wrap.

    DATA lv_width TYPE f.
    DATA temp1 TYPE string.

    font_check( ).
    lv_width = width.
    temp1 = val.
    result = wrap_font( font  = mo_font
                        val   = temp1
                        width = lv_width ).

  ENDMETHOD.

  METHOD wrap_font.

    DATA lv_line       TYPE string.
    DATA lv_line_width TYPE f.
    DATA lv_word_width TYPE f.
    DATA lv_char       TYPE string.
    DATA lv_char_width TYPE f.
    DATA lv_off        TYPE i.

    " widths in points; a word is measured once, and a line is the sum
    " of its words and the blanks between them
    DATA lv_max TYPE f.
    DATA lv_blank TYPE f.
    TYPES temp2 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_word TYPE temp2.
    DATA lv_word LIKE LINE OF lt_word.
    lv_max = width * mv_scale.
    lv_blank = font->width( val  = ` `
                                  size = mv_size ).

    SPLIT val AT ` ` INTO TABLE lt_word.
    LOOP AT lt_word INTO lv_word.

      IF lv_word IS INITIAL.
        CONTINUE.
      ENDIF.
      lv_word_width = font->width( val  = lv_word
                                   size = mv_size ).

      IF lv_word_width > lv_max.
        " wider than a line of its own: cut it, character by character
        IF lv_line IS NOT INITIAL.
          INSERT lv_line INTO TABLE result.
        ENDIF.
        CLEAR lv_line.
        lv_line_width = 0.
        lv_off = 0.
        WHILE lv_off < strlen( lv_word ).
          lv_char = substring( val = lv_word
                               off = lv_off
                               len = 1 ).
          lv_char_width = font->width( val  = lv_char
                                       size = mv_size ).
          IF lv_line_width + lv_char_width > lv_max AND lv_line IS NOT INITIAL.
            INSERT lv_line INTO TABLE result.
            CLEAR lv_line.
            lv_line_width = 0.
          ENDIF.
          lv_line = lv_line && lv_char.
          lv_line_width = lv_line_width + lv_char_width.
          lv_off = lv_off + 1.
        ENDWHILE.
        CONTINUE.
      ENDIF.

      IF lv_line IS INITIAL.
        lv_line = lv_word.
        lv_line_width = lv_word_width.
      ELSEIF lv_line_width + lv_blank + lv_word_width <= lv_max.
        lv_line = lv_line && ` ` && lv_word.
        lv_line_width = lv_line_width + lv_blank + lv_word_width.
      ELSE.
        INSERT lv_line INTO TABLE result.
        lv_line = lv_word.
        lv_line_width = lv_word_width.
      ENDIF.

    ENDLOOP.

    IF lv_line IS NOT INITIAL.
      INSERT lv_line INTO TABLE result.
    ENDIF.

  ENDMETHOD.

  METHOD text.

    result = me.
    flow_text( val    = val
               align  = align
               markup = abap_false ).

  ENDMETHOD.

  METHOD set_paragraph_spacing.

    mv_before = before.
    mv_after = after.
    result = me.

  ENDMETHOD.

  METHOD set_keep_lines.

    mv_keep_min = min.
    IF mv_keep_min < 1.
      mv_keep_min = 1.
    ENDIF.
    mv_keep_all = together.
    result = me.

  ENDMETHOD.

  METHOD paragraph_break.

    CONSTANTS lc_tolerance TYPE f VALUE '0.001'.

    DATA lv_here  TYPE i.
    DATA lv_fresh TYPE i.

    " the lines that fit here and on an empty page
    DATA lv_height TYPE f.
    lv_height = line_height( ).
    lv_here = ( mo_page->height( ) - mv_bottom - mv_y + lc_tolerance ) / lv_height - 1 / 2.
    lv_fresh = ( mo_page->height( ) - mv_bottom - mv_top + lc_tolerance ) / lv_height - 1 / 2.
    IF lv_here < 0.
      lv_here = 0.
    ENDIF.
    IF lines <= lv_here.
      RETURN.
    ENDIF.

    " at the top of a page there is nothing to keep
    IF mv_y <= mv_top + lc_tolerance.
      RETURN.
    ENDIF.

    " a paragraph that fits on a page of its own starts one
    IF mv_keep_all = abap_true AND lines <= lv_fresh.
      result = 1.
      RETURN.
    ENDIF.

    " too few lines here: all of them on the next page; too few there:
    " some of these go along
    result = lv_here + 1.
    IF lv_here < mv_keep_min.
      result = 1.
    ELSEIF lines - lv_here < mv_keep_min.
      result = lines - mv_keep_min + 1.
      IF result - 1 < mv_keep_min.
        result = 1.
      ENDIF.
    ENDIF.

  ENDMETHOD.

  METHOD flow_text.

    DATA lv_x     TYPE f.
    DATA lv_break TYPE i.
    DATA temp2 TYPE string.
    DATA lv_text LIKE temp2.
    DATA lv_line_feed TYPE string.
    TYPES temp5 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_paragraph TYPE temp5.
    DATA lv_align TYPE string.
    DATA lv_height TYPE f.
    DATA lv_paragraph LIKE LINE OF lt_paragraph.
      DATA lv_width TYPE f.
        DATA lt_line TYPE string_table.
      DATA lv_line LIKE LINE OF lt_line.
        DATA lv_index LIKE sy-tabix.
          DATA temp3 TYPE string.
          DATA temp4 TYPE string.

    font_check( ).

    temp2 = val.
    lv_text = temp2.
    lv_line_feed = |\n|.
    lv_text = replace( val  = lv_text
                       sub  = |\r\n|
                       with = lv_line_feed
                       occ  = 0 ).
    SPLIT lv_text AT lv_line_feed INTO TABLE lt_paragraph.

    lv_align = to_upper( align ).
    lv_height = line_height( ).

    LOOP AT lt_paragraph INTO lv_paragraph.

      " the width of this page - a page break inside the text may change it
      page( ).
      IF mv_before > 0 AND mv_y > mv_top.
        mv_y = mv_y + mv_before.
      ENDIF.
      lv_width = mo_page->width( ) - mv_left - mv_right.
      IF markup = abap_true.
        lt_line = wrap_markup( val   = lv_paragraph
                                     width = lv_width ).
      ELSE.
        lt_line = wrap_font( font  = mo_font
                             val   = lv_paragraph
                             width = lv_width ).
      ENDIF.
      IF lt_line IS INITIAL.
        INSERT `` INTO TABLE lt_line.
      ENDIF.

      lv_break = 0.
      IF mv_keep_min > 1 OR mv_keep_all = abap_true.
        lv_break = paragraph_break( lines( lt_line ) ).
      ENDIF.

      LOOP AT lt_line INTO lv_line.
        lv_index = sy-tabix.
        IF lv_index = lv_break AND mv_y > mv_top.
          new_page( ).
        ENDIF.
        ensure( lv_height ).
        CASE lv_align.
          WHEN `R`.
            lv_x = mo_page->width( ) - mv_right.
          WHEN `C`.
            lv_x = ( mv_left + mo_page->width( ) - mv_right ) / 2.
          WHEN OTHERS.
            lv_x = mv_left.
        ENDCASE.
        IF lv_align = `J` AND lv_index < lines( lt_line ).
          justified_line( page   = mo_page
                          x      = lv_x
                          y      = mv_y + baseline( mo_font )
                          val    = lv_line
                          width  = lv_width
                          markup = markup ).
        ELSEIF markup = abap_true.
          IF lv_align = `J`.
            temp3 = `L`.
          ELSE.
            temp3 = lv_align.
          ENDIF.
          markup_line( page  = mo_page
                       x     = lv_x
                       y     = mv_y + baseline( mo_font )
                       val   = lv_line
                       align = temp3 ).
        ELSE.
          mo_page->set_font( font = mo_font
                             size = mv_size ).
          mo_page->set_text_color( mv_color ).
          IF lv_align = `J`.
            temp4 = `L`.
          ELSE.
            temp4 = lv_align.
          ENDIF.
          mo_page->text( x     = lv_x
                         y     = mv_y + baseline( mo_font )
                         val   = lv_line
                         align = temp4 ).
        ENDIF.
        mv_y = mv_y + lv_height.
      ENDLOOP.

      IF mv_after > 0.
        mv_y = mv_y + mv_after.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.

  METHOD justified_line.

    DATA lt_word  TYPE string_table.
    DATA lv_words TYPE f.
    DATA lv_x     TYPE f.
      DATA temp5 TYPE string.
      DATA lt_run TYPE z2ui5_cl_utk_pdf_layout=>ty_t_run.
      DATA lt_piece TYPE ty_t_run.
      DATA ls_run LIKE LINE OF lt_run.
        TYPES temp8 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_part TYPE temp8.
        DATA lv_part LIKE LINE OF lt_part.
            DATA ls_piece LIKE ls_run.
      DATA temp6 TYPE string.
    DATA lv_word LIKE LINE OF lt_word.
    DATA temp7 TYPE f.
    DATA lv_gap TYPE f.

    font_check( ).

    " the words of the line, each with the markup it is in
    IF markup = abap_true.
      temp5 = val.
      lt_run = runs( temp5 ).
      LOOP AT lt_run INTO ls_run.
        SPLIT ls_run-text AT ` ` INTO TABLE lt_part.
        LOOP AT lt_part INTO lv_part.
          IF sy-tabix > 1.
            INSERT markup( lt_piece ) INTO TABLE lt_word.
            CLEAR lt_piece.
          ENDIF.
          IF lv_part IS NOT INITIAL.
            ls_piece = ls_run.
            ls_piece-text = lv_part.
            INSERT ls_piece INTO TABLE lt_piece.
          ENDIF.
        ENDLOOP.
        IF strlen( ls_run-text ) > 0 AND substring( val = ls_run-text
                                                   off = strlen( ls_run-text ) - 1 ) = ` `.
          INSERT markup( lt_piece ) INTO TABLE lt_word.
          CLEAR lt_piece.
        ENDIF.
      ENDLOOP.
      INSERT markup( lt_piece ) INTO TABLE lt_word.
    ELSE.
      temp6 = val.
      SPLIT temp6 AT ` ` INTO TABLE lt_word.
    ENDIF.
    DELETE lt_word WHERE table_line IS INITIAL.
    IF lines( lt_word ) < 2.
      IF markup = abap_true.
        markup_line( page = page
                     x    = x
                     y    = y
                     val  = val ).
      ELSE.
        page->set_font( font = mo_font
                        size = mv_size ).
        page->set_text_color( mv_color ).
        page->text( x   = x
                    y   = y
                    val = val ).
      ENDIF.
      RETURN.
    ENDIF.

    " what the words leave of the width is shared by the gaps between them
    LOOP AT lt_word INTO lv_word.
      IF markup = abap_true.
        lv_words = lv_words + runs_width( runs( lv_word ) ) / mv_scale.
      ELSE.
        lv_words = lv_words + mo_font->width( val  = lv_word
                                              size = mv_size ) / mv_scale.
      ENDIF.
    ENDLOOP.
    temp7 = width.
    lv_gap = ( temp7 - lv_words ) / ( lines( lt_word ) - 1 ).

    lv_x = x.
    LOOP AT lt_word INTO lv_word.
      IF markup = abap_true.
        markup_line( page = page
                     x    = lv_x
                     y    = y
                     val  = lv_word ).
        lv_x = lv_x + runs_width( runs( lv_word ) ) / mv_scale + lv_gap.
      ELSE.
        page->set_font( font = mo_font
                        size = mv_size ).
        page->set_text_color( mv_color ).
        page->text( x   = lv_x
                    y   = y
                    val = lv_word ).
        lv_x = lv_x + mo_font->width( val  = lv_word
                                      size = mv_size ) / mv_scale + lv_gap.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD table.

    DATA lt_line   TYPE ty_t_line.
    DATA ls_line   TYPE ty_s_line.
    DATA ls_sum    TYPE ty_s_line.
    DATA lv_pass   TYPE i.
    DATA lv_index  TYPE i.
    DATA lv_group  TYPE string.
    DATA lv_last   TYPE string.
    DATA lv_first  TYPE abap_bool VALUE abap_true.
    TYPES temp9 TYPE STANDARD TABLE OF REF TO data WITH DEFAULT KEY.
DATA lt_sum    TYPE temp9.
    TYPES temp11 TYPE STANDARD TABLE OF REF TO data WITH DEFAULT KEY.
DATA lt_sub    TYPE temp11.
    DATA lr_sum    TYPE REF TO data.
    TYPES temp13 TYPE STANDARD TABLE OF abap_bool WITH DEFAULT KEY.
DATA lt_is_sum TYPE temp13.
    DATA lv_any    TYPE abap_bool.

    FIELD-SYMBOLS <row>   TYPE any.
    FIELD-SYMBOLS <value> TYPE any.
    FIELD-SYMBOLS <sum>   TYPE any.
    FIELD-SYMBOLS <sub>   TYPE any.
    FIELD-SYMBOLS <group> TYPE any.

    " the columns that are added up: by the name of their component
    FIELD-SYMBOLS <column> LIKE LINE OF columns.
      DATA lv_sum LIKE abap_false.
      DATA lv_name LIKE LINE OF options-t_sum.
        DATA temp8 TYPE string.
            FIELD-SYMBOLS <temp9> LIKE LINE OF lt_sum.
            DATA temp10 LIKE sy-tabix.
          FIELD-SYMBOLS <temp11> LIKE LINE OF lt_is_sum.
          DATA temp12 LIKE sy-tabix.
            FIELD-SYMBOLS <temp13> LIKE LINE OF ls_sum-t_cell.
            DATA temp14 LIKE sy-tabix.
            DATA temp1 TYPE string.
        FIELD-SYMBOLS <temp15> LIKE LINE OF lt_is_sum.
        DATA temp16 LIKE sy-tabix.
          DATA lv_kind TYPE string.
            FIELD-SYMBOLS <temp17> LIKE LINE OF lt_sum.
            DATA temp18 LIKE sy-tabix.
              FIELD-SYMBOLS <temp19> LIKE LINE OF lt_sum.
              DATA temp20 LIKE sy-tabix.
              FIELD-SYMBOLS <temp21> LIKE LINE OF lt_sub.
              DATA temp22 LIKE sy-tabix.
            FIELD-SYMBOLS <temp23> LIKE LINE OF lt_sum.
            DATA temp24 LIKE sy-tabix.
            FIELD-SYMBOLS <temp25> LIKE LINE OF lt_sub.
            DATA temp26 LIKE sy-tabix.
        DATA temp27 TYPE z2ui5_cl_utk_pdf_layout=>ty_s_line-kind.
            FIELD-SYMBOLS <temp28> LIKE LINE OF lt_sub.
            DATA temp29 LIKE sy-tabix.
            FIELD-SYMBOLS <temp30> LIKE LINE OF lt_sum.
            DATA temp31 LIKE sy-tabix.
          FIELD-SYMBOLS <temp32> LIKE LINE OF lt_sum.
          DATA temp33 LIKE sy-tabix.
        FIELD-SYMBOLS <temp34> LIKE LINE OF lt_is_sum.
        DATA temp35 LIKE sy-tabix.
            FIELD-SYMBOLS <temp36> LIKE LINE OF ls_line-t_cell.
            DATA temp37 LIKE sy-tabix.
            DATA temp2 TYPE string.
            FIELD-SYMBOLS <temp38> LIKE LINE OF ls_line-t_cell.
            DATA temp39 LIKE sy-tabix.
            DATA temp3 TYPE string.
    LOOP AT columns ASSIGNING <column>.
      lv_sum = abap_false.
      LOOP AT options-t_sum INTO lv_name.
        IF to_upper( condense( lv_name ) ) = to_upper( condense( <column>-name ) ) AND <column>-name IS NOT INITIAL.
          lv_sum = abap_true.
        ENDIF.
      ENDLOOP.
      INSERT lv_sum INTO TABLE lt_is_sum.
      IF lv_sum = abap_true.
        lv_any = abap_true.
      ENDIF.
      INSERT lr_sum INTO TABLE lt_sum.
      INSERT lr_sum INTO TABLE lt_sub.
    ENDLOOP.

    LOOP AT rows ASSIGNING <row>.
      CLEAR ls_line.
      ls_line-kind = cs_kind-data.

      " a new group: the subtotal of the one before
      IF options-group IS NOT INITIAL AND lv_any = abap_true.
        UNASSIGN <group>.
        temp8 = to_upper( options-group ).
ASSIGN COMPONENT temp8 OF STRUCTURE <row> TO <group>.
        CLEAR lv_group.
        IF <group> IS ASSIGNED.
          lv_group = cell_text( <group> ).
        ENDIF.
        IF lv_first = abap_false AND lv_group <> lv_last.
          CLEAR ls_sum.
          ls_sum-kind = cs_kind-subtotal.
          LOOP AT lt_sub INTO lr_sum.
            lv_index = sy-tabix.
            IF lr_sum IS BOUND.
              ASSIGN lr_sum->* TO <sub>.
              INSERT cell_text( <sub> ) INTO TABLE ls_sum-t_cell.
              CLEAR <sub>.
            ELSE.
              INSERT `` INTO TABLE ls_sum-t_cell.
            ENDIF.
            temp10 = sy-tabix.
            READ TABLE lt_sum INDEX lv_index ASSIGNING <temp9>.
            sy-tabix = temp10.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            lr_sum = <temp9>.
            IF lr_sum IS BOUND.
              ASSIGN lr_sum->* TO <sum>.
              INSERT cell_text( <sum> ) INTO TABLE ls_sum-t_carry.
            ELSE.
              INSERT `` INTO TABLE ls_sum-t_carry.
            ENDIF.
          ENDLOOP.
          temp12 = sy-tabix.
          READ TABLE lt_is_sum INDEX 1 ASSIGNING <temp11>.
          sy-tabix = temp12.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          IF <temp11> = abap_false.
            temp14 = sy-tabix.
            READ TABLE ls_sum-t_cell INDEX 1 ASSIGNING <temp13>.
            sy-tabix = temp14.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            IF options-subtotal_text IS INITIAL.
              temp1 = `Subtotal`.
            ELSE.
              temp1 = options-subtotal_text.
            ENDIF.
            <temp13> = temp1.
          ENDIF.
          INSERT ls_sum INTO TABLE lt_line.
        ENDIF.
        lv_last = lv_group.
        lv_first = abap_false.
      ENDIF.

      " the sums before the row, for the page that ends in front of it
      IF lv_any = abap_true.
        LOOP AT lt_sum INTO lr_sum.
          IF lr_sum IS BOUND.
            ASSIGN lr_sum->* TO <sum>.
            INSERT cell_text( <sum> ) INTO TABLE ls_line-t_carry.
          ELSE.
            INSERT `` INTO TABLE ls_line-t_carry.
          ENDIF.
        ENDLOOP.
      ENDIF.

      LOOP AT columns ASSIGNING <column>.
        lv_index = sy-tabix.
        UNASSIGN <value>.
        IF <column>-name IS INITIAL.
          ASSIGN COMPONENT lv_index OF STRUCTURE <row> TO <value>.
        ELSE.
          ASSIGN COMPONENT <column>-name OF STRUCTURE <row> TO <value>.
        ENDIF.
        IF <value> IS ASSIGNED.
          INSERT cell_text( <value> ) INTO TABLE ls_line-t_cell.
        ELSE.
          INSERT `` INTO TABLE ls_line-t_cell.
        ENDIF.

        " added up in a field of the type of the value: the sum is written
        " as the values are
        IF <value> IS ASSIGNED.
          temp16 = sy-tabix.
          READ TABLE lt_is_sum INDEX lv_index ASSIGNING <temp15>.
          sy-tabix = temp16.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
        ENDIF.
        IF <value> IS ASSIGNED AND <temp15> = abap_true.
          lv_kind = z2ui5_cl_utk_util_context=>rtti_get_type_kind( <value> ).
          IF lv_kind CA `bsI8PFae`.
            temp18 = sy-tabix.
            READ TABLE lt_sum INDEX lv_index ASSIGNING <temp17>.
            sy-tabix = temp18.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            IF <temp17> IS NOT BOUND.
              CREATE DATA lr_sum LIKE <value>.
              temp20 = sy-tabix.
              READ TABLE lt_sum INDEX lv_index ASSIGNING <temp19>.
              sy-tabix = temp20.
              IF sy-subrc <> 0.
                ASSERT 1 = 0.
              ENDIF.
              <temp19> = lr_sum.
              CREATE DATA lr_sum LIKE <value>.
              temp22 = sy-tabix.
              READ TABLE lt_sub INDEX lv_index ASSIGNING <temp21>.
              sy-tabix = temp22.
              IF sy-subrc <> 0.
                ASSERT 1 = 0.
              ENDIF.
              <temp21> = lr_sum.
            ENDIF.
            temp24 = sy-tabix.
            READ TABLE lt_sum INDEX lv_index ASSIGNING <temp23>.
            sy-tabix = temp24.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            lr_sum = <temp23>.
            ASSIGN lr_sum->* TO <sum>.
            <sum> = <sum> + <value>.
            temp26 = sy-tabix.
            READ TABLE lt_sub INDEX lv_index ASSIGNING <temp25>.
            sy-tabix = temp26.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            lr_sum = <temp25>.
            ASSIGN lr_sum->* TO <sub>.
            <sub> = <sub> + <value>.
          ENDIF.
        ENDIF.
      ENDLOOP.
      INSERT ls_line INTO TABLE lt_line.
    ENDLOOP.

    IF lv_any = abap_true AND lines( lt_line ) > 0.
      " the subtotal of the last group, and the total
      DO 2 TIMES.
        lv_pass = sy-index.
        IF lv_pass = 1 AND options-group IS INITIAL.
          CONTINUE.
        ENDIF.
        CLEAR ls_line.
        IF lv_pass = 1.
          temp27 = cs_kind-subtotal.
        ELSE.
          temp27 = cs_kind-total.
        ENDIF.
        ls_line-kind = temp27.
        LOOP AT columns ASSIGNING <column>.
          lv_index = sy-tabix.
          IF lv_pass = 1.
            temp29 = sy-tabix.
            READ TABLE lt_sub INDEX lv_index ASSIGNING <temp28>.
            sy-tabix = temp29.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            lr_sum = <temp28>.
          ELSE.
            temp31 = sy-tabix.
            READ TABLE lt_sum INDEX lv_index ASSIGNING <temp30>.
            sy-tabix = temp31.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            lr_sum = <temp30>.
          ENDIF.
          IF lr_sum IS BOUND.
            ASSIGN lr_sum->* TO <sum>.
            INSERT cell_text( <sum> ) INTO TABLE ls_line-t_cell.
          ELSE.
            INSERT `` INTO TABLE ls_line-t_cell.
          ENDIF.
          temp33 = sy-tabix.
          READ TABLE lt_sum INDEX lv_index ASSIGNING <temp32>.
          sy-tabix = temp33.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lr_sum = <temp32>.
          IF lr_sum IS BOUND.
            ASSIGN lr_sum->* TO <sum>.
            INSERT cell_text( <sum> ) INTO TABLE ls_line-t_carry.
          ELSE.
            INSERT `` INTO TABLE ls_line-t_carry.
          ENDIF.
        ENDLOOP.
        temp35 = sy-tabix.
        READ TABLE lt_is_sum INDEX 1 ASSIGNING <temp34>.
        sy-tabix = temp35.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        IF <temp34> = abap_false.
          IF ls_line-kind = cs_kind-total.
            temp37 = sy-tabix.
            READ TABLE ls_line-t_cell INDEX 1 ASSIGNING <temp36>.
            sy-tabix = temp37.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            IF options-total_text IS INITIAL.
              temp2 = `Total`.
            ELSE.
              temp2 = options-total_text.
            ENDIF.
            <temp36> = temp2.
          ELSE.
            temp39 = sy-tabix.
            READ TABLE ls_line-t_cell INDEX 1 ASSIGNING <temp38>.
            sy-tabix = temp39.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            IF options-subtotal_text IS INITIAL.
              temp3 = `Subtotal`.
            ELSE.
              temp3 = options-subtotal_text.
            ENDIF.
            <temp38> = temp3.
          ENDIF.
        ENDIF.
        INSERT ls_line INTO TABLE lt_line.
      ENDDO.
    ENDIF.

    table_lines( columns     = columns
                 lines       = lt_line
                 header_font = header_font
                 options     = options ).
    result = me.

  ENDMETHOD.

  METHOD cell_text.

    " a component that is a structure, a table or a reference is no
    " text - and a string template of one is a runtime error
    DATA lv_kind TYPE string.
    lv_kind = z2ui5_cl_utk_util_context=>rtti_get_type_kind( val ).
    IF lv_kind = `u` OR lv_kind = `v` OR lv_kind = `h` OR lv_kind = `l` OR lv_kind = `r`.
      RETURN.
    ENDIF.
    result = |{ val }|.

  ENDMETHOD.

  METHOD table_text.

    DATA lt_line TYPE ty_t_line.

    FIELD-SYMBOLS <row> LIKE LINE OF rows.
      DATA temp40 TYPE z2ui5_cl_utk_pdf_layout=>ty_s_line.
    LOOP AT rows ASSIGNING <row>.
      CLEAR temp40.
      temp40-kind = cs_kind-data.
      temp40-t_cell = <row>.
      INSERT temp40 INTO TABLE lt_line.
    ENDLOOP.
    table_lines( columns     = columns
                 lines       = lt_line
                 header_font = header_font
                 options     = options ).
    result = me.

  ENDMETHOD.

  METHOD table_lines.

    DATA lv_fixed TYPE f.
    DATA lv_open  TYPE i.
    DATA lv_share TYPE f.
    DATA lv_title TYPE abap_bool.
    FIELD-SYMBOLS <column> LIKE LINE OF mt_column.
    DATA lo_sum_font LIKE header_font.
    FIELD-SYMBOLS <line> LIKE LINE OF lines.

    font_check( ).
    IF columns IS INITIAL.
      RETURN.
    ENDIF.
    page( ).

    " a column without a width takes an equal share of what is left
    mt_column = columns.
    LOOP AT mt_column ASSIGNING <column>.
      IF <column>-width > 0.
        lv_fixed = lv_fixed + <column>-width.
      ELSE.
        lv_open = lv_open + 1.
      ENDIF.
      IF <column>-title IS NOT INITIAL.
        lv_title = abap_true.
      ENDIF.
    ENDLOOP.
    IF lv_open > 0.
      lv_share = ( mo_page->width( ) - mv_left - mv_right - lv_fixed ) / lv_open.
      IF lv_share < 0.
        lv_share = 0.
      ENDIF.
      LOOP AT mt_column ASSIGNING <column>.
        IF <column>-width <= 0.
          <column>-width = lv_share.
        ENDIF.
      ENDLOOP.
    ENDIF.

    ms_options = options.
    ms_options-border = to_upper( ms_options-border ).
    mv_data_rows = 0.
    CLEAR mt_carry.

    CLEAR mo_header_font.
    IF lv_title = abap_true.
      mo_header_font = header_font.
      IF mo_header_font IS NOT BOUND.
        mo_header_font = mo_font.
      ENDIF.
      table_header( ).
    ENDIF.

    lo_sum_font = header_font.
    IF lo_sum_font IS NOT BOUND.
      lo_sum_font = mo_font.
    ENDIF.

    LOOP AT lines ASSIGNING <line>.
      mt_carry = <line>-t_carry.
      IF <line>-kind = cs_kind-data.
        table_row( cells = <line>-t_cell
                   font  = mo_font
                   kind  = <line>-kind ).
      ELSE.
        table_row( cells = <line>-t_cell
                   font  = lo_sum_font
                   kind  = <line>-kind ).
      ENDIF.
    ENDLOOP.

    CLEAR mt_column.
    CLEAR mo_header_font.
    CLEAR ms_options.
    CLEAR mt_carry.

  ENDMETHOD.

  METHOD table_header.

    DATA lt_cell TYPE string_table.

    FIELD-SYMBOLS <column> LIKE LINE OF mt_column.
    LOOP AT mt_column ASSIGNING <column>.
      INSERT <column>-title INTO TABLE lt_cell.
    ENDLOOP.
    table_row( cells     = lt_cell
               font      = mo_header_font
               is_header = abap_true
               kind      = cs_kind-header ).

  ENDMETHOD.

  METHOD barcode_box.

    " 10 mm of bars: the unit of the document is mv_scale points
    CONSTANTS lc_bars_pt TYPE f VALUE '28.3465'.

    DATA lv_pad TYPE f.
    DATA lv_symbology TYPE string.
    lv_pad = 3 / mv_scale.
    width = column-width - lv_pad * 2.
    IF width < 0.
      width = 0.
    ENDIF.
    lv_symbology = to_upper( condense( column-symbology ) ).
    IF lv_symbology = z2ui5_cl_utk_pdf_barcode=>cs_type-qr OR lv_symbology = z2ui5_cl_utk_pdf_barcode=>cs_type-datamatrix.
      height = width.
      IF column-height > 0 AND column-height < width.
        height = column-height.
      ENDIF.
      width = height.
      RETURN.
    ENDIF.
    height = column-height.
    IF height <= 0.
      height = lc_bars_pt / mv_scale.
    ENDIF.

  ENDMETHOD.

  METHOD carry_cells.
        FIELD-SYMBOLS <temp41> LIKE LINE OF mt_carry.
        DATA temp42 LIKE sy-tabix.
    FIELD-SYMBOLS <temp43> LIKE LINE OF result.
    DATA temp44 LIKE sy-tabix.
      FIELD-SYMBOLS <temp45> LIKE LINE OF result.
      DATA temp46 LIKE sy-tabix.

    " a cell per column: the sum carried, or nothing
    DO lines( mt_column ) TIMES.
      IF sy-index <= lines( mt_carry ).
        temp42 = sy-tabix.
        READ TABLE mt_carry INDEX sy-index ASSIGNING <temp41>.
        sy-tabix = temp42.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        INSERT <temp41> INTO TABLE result.
      ELSE.
        INSERT `` INTO TABLE result.
      ENDIF.
    ENDDO.
    IF result IS NOT INITIAL.
      temp44 = sy-tabix.
      READ TABLE result INDEX 1 ASSIGNING <temp43>.
      sy-tabix = temp44.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
    ENDIF.
    IF result IS NOT INITIAL AND <temp43> IS INITIAL.
      temp46 = sy-tabix.
      READ TABLE result INDEX 1 ASSIGNING <temp45>.
      sy-tabix = temp46.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      <temp45> = text.
    ENDIF.

  ENDMETHOD.

  METHOD row_height.

    DATA lv_lines TYPE i VALUE 1.
    DATA lv_cell  TYPE string.

    DATA lv_pad TYPE f.
    FIELD-SYMBOLS <column> LIKE LINE OF mt_column.
        FIELD-SYMBOLS <temp47> LIKE LINE OF cells.
        DATA temp48 LIKE sy-tabix.
      DATA lt_wrapped TYPE string_table.
    lv_pad = 3 / mv_scale.
    LOOP AT mt_column ASSIGNING <column>.
      CLEAR lv_cell.
      IF sy-tabix <= lines( cells ).
        temp48 = sy-tabix.
        READ TABLE cells INDEX sy-tabix ASSIGNING <temp47>.
        sy-tabix = temp48.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_cell = <temp47>.
      ENDIF.
      lt_wrapped = wrap_font( font  = font
                                    val   = lv_cell
                                    width = <column>-width - lv_pad * 2 ).
      IF lines( lt_wrapped ) > lv_lines.
        lv_lines = lines( lt_wrapped ).
      ENDIF.
    ENDLOOP.
    result = lv_lines * line_height( ) + lv_pad * 2.

  ENDMETHOD.

  METHOD table_page_break.

    DATA lo_sum_font LIKE mo_header_font.
      DATA temp49 TYPE string.
      DATA temp50 TYPE string.
    lo_sum_font = mo_header_font.
    IF lo_sum_font IS NOT BOUND.
      lo_sum_font = mo_font.
    ENDIF.

    IF with_carry = abap_true.
      IF ms_options-carry_text IS INITIAL.
        temp49 = `Carried forward`.
      ELSE.
        temp49 = ms_options-carry_text.
      ENDIF.
      table_row( cells = carry_cells( temp49 )
                 font  = lo_sum_font
                 kind  = cs_kind-carry ).
    ENDIF.
    new_page( ).
    IF mo_header_font IS BOUND.
      table_header( ).
    ENDIF.
    IF with_carry = abap_true.
      IF ms_options-brought_text IS INITIAL.
        temp50 = `Brought forward`.
      ELSE.
        temp50 = ms_options-brought_text.
      ENDIF.
      table_row( cells = carry_cells( temp50 )
                 font  = lo_sum_font
                 kind  = cs_kind-carry ).
    ENDIF.

  ENDMETHOD.

  METHOD table_row.

    DATA lt_wrapped TYPE ty_t_cell.
    DATA ls_wrapped TYPE ty_s_cell.
    DATA lv_lines   TYPE i VALUE 1.
    DATA lv_index   TYPE i.
    DATA lv_cell    TYPE string.
    DATA lv_first   TYPE i VALUE 1.
    DATA lv_fit     TYPE i.
    DATA lv_reserve TYPE f.
    DATA lv_fresh   TYPE f.
    DATA lv_need    TYPE i.

    CONSTANTS lc_tolerance TYPE f VALUE '0.001'.

    " three points between the text and the lines of the cell
    DATA lv_pad TYPE f.
    DATA lv_height TYPE f.
    FIELD-SYMBOLS <column> LIKE LINE OF mt_column.
        FIELD-SYMBOLS <temp51> LIKE LINE OF cells.
        DATA temp52 LIKE sy-tabix.
    DATA lv_carry TYPE abap_bool.
    DATA temp1 TYPE xsdboolean.
      DATA temp53 TYPE REF TO z2ui5_if_utk_pdf_font.
      DATA lv_rest TYPE i.
      DATA lv_bottom TYPE f.
        DATA temp54 TYPE string_table.
        DATA c LIKE LINE OF mt_column.
    lv_pad = 3 / mv_scale.
    lv_height = line_height( ).

    LOOP AT mt_column ASSIGNING <column>.
      lv_index = sy-tabix.
      CLEAR lv_cell.
      IF lv_index <= lines( cells ).
        temp52 = sy-tabix.
        READ TABLE cells INDEX lv_index ASSIGNING <temp51>.
        sy-tabix = temp52.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_cell = <temp51>.
      ENDIF.
      CLEAR ls_wrapped.
      " a data row of a barcode column: the symbol, as many lines high as
      " it needs - so a row with a barcode is never cut
      IF <column>-symbology IS NOT INITIAL AND kind = cs_kind-data AND lv_cell IS NOT INITIAL.
        ls_wrapped-barcode = lv_cell.
        barcode_box( EXPORTING column = <column>
                     IMPORTING height = ls_wrapped-height ).
        lv_need = ceil( ls_wrapped-height / lv_height - lc_tolerance ).
        IF lv_need > lv_lines.
          lv_lines = lv_need.
        ENDIF.
        INSERT ls_wrapped INTO TABLE lt_wrapped.
        CONTINUE.
      ENDIF.
      ls_wrapped-t_line = wrap_font( font  = font
                                     val   = lv_cell
                                     width = <column>-width - lv_pad * 2 ).
      IF lines( ls_wrapped-t_line ) > lv_lines.
        lv_lines = lines( ls_wrapped-t_line ).
      ENDIF.
      INSERT ls_wrapped INTO TABLE lt_wrapped.
    ENDLOOP.

    " a data row leaves room for the carry-over below it
    temp1 = boolc( ms_options-carry = abap_true AND mt_carry IS NOT INITIAL AND kind <> cs_kind-header AND kind <> cs_kind-carry ).
    lv_carry = temp1.
    IF lv_carry = abap_true.
      IF mo_header_font IS BOUND.
        temp53 = mo_header_font.
      ELSE.
        temp53 = mo_font.
      ENDIF.
      lv_reserve = row_height( cells = carry_cells( ms_options-carry_text )
                               font  = temp53 ).
    ENDIF.

    " a row stays in one piece: when it does not fit, the table goes on
    " at the top of the next page, under a header row of its own. Only a
    " row higher than a page is cut, between two of its lines
    DO.
      lv_rest = lv_lines - lv_first + 1.
      lv_bottom = mo_page->height( ) - mv_bottom - lv_reserve.
      " the header row goes to the next page whole, the row of a carry-over
      " has its room
      IF is_header = abap_true AND mv_y + lv_rest * lv_height + lv_pad * 2 > lv_bottom + lc_tolerance
          AND mv_y > mv_top + lc_tolerance.
        new_page( ).
      ENDIF.
      IF mv_y + lv_rest * lv_height + lv_pad * 2 <= lv_bottom + lc_tolerance OR is_header = abap_true
          OR kind = cs_kind-carry.
        row_piece( cells = lt_wrapped
                   first = lv_first
                   last  = lv_lines
                   font  = font
                   kind  = kind ).
        EXIT.
      ENDIF.

      " what a fresh page has room for, below its header row
      lv_fresh = mo_page->height( ) - mv_bottom - lv_reserve - mv_top.
      IF mo_header_font IS BOUND.
        CLEAR temp54.
        LOOP AT mt_column INTO c.
          INSERT c-title INTO TABLE temp54.
        ENDLOOP.
        lv_fresh = lv_fresh - row_height( cells = temp54
                                          font  = mo_header_font ).
      ENDIF.
      IF lv_carry = abap_true.
        lv_fresh = lv_fresh - lv_reserve.
      ENDIF.
      IF mv_y > mv_top + lc_tolerance AND lv_rest * lv_height + lv_pad * 2 <= lv_fresh + lc_tolerance.
        table_page_break( lv_carry ).
        CONTINUE.
      ENDIF.

      " higher than a page: as many lines as fit here, the rest on the next
      lv_fit = ( lv_bottom - mv_y - lv_pad * 2 + lc_tolerance ) / lv_height - 1 / 2.
      IF lv_fit < 1 AND mv_y > mv_top + lc_tolerance.
        table_page_break( lv_carry ).
        CONTINUE.
      ENDIF.
      IF lv_fit < 1.
        lv_fit = 1.
      ENDIF.
      row_piece( cells = lt_wrapped
                 first = lv_first
                 last  = lv_first + lv_fit - 1
                 font  = font
                 kind  = kind ).
      lv_first = lv_first + lv_fit.
      table_page_break( lv_carry ).
    ENDDO.

    IF kind = cs_kind-data.
      mv_data_rows = mv_data_rows + 1.
    ENDIF.

  ENDMETHOD.

  METHOD row_piece.

    DATA lv_x      TYPE f.
    DATA lv_text_x TYPE f.
    DATA lv_text_y TYPE f.
    DATA lv_index  TYPE i.
    DATA lv_align  TYPE string.
    DATA lv_fill   TYPE string.
    DATA lv_width  TYPE f.
    DATA lv_bar_x  TYPE f.
    DATA lv_bar_w  TYPE f.
    DATA lv_bar_h  TYPE f.
    DATA lv_bar_y  TYPE f.
    DATA lv_module TYPE f.
    DATA lv_quiet  TYPE i.
    DATA lv_cols   TYPE i.
    DATA lv_symbology TYPE string.
    DATA lt_module TYPE string_table.

    DATA lv_pad TYPE f.
    DATA lv_height TYPE f.
    DATA lv_row_height TYPE f.
    DATA lv_color LIKE ms_options-border_color.
    FIELD-SYMBOLS <column> LIKE LINE OF mt_column.
        DATA temp56 TYPE string.
      FIELD-SYMBOLS <wrapped> TYPE z2ui5_cl_utk_pdf_layout=>ty_s_cell.
        DATA temp57 TYPE i.
          FIELD-SYMBOLS <temp58> LIKE LINE OF lt_module.
          DATA temp59 LIKE sy-tabix.
      DATA lv_line LIKE LINE OF <wrapped>-t_line.
    lv_pad = 3 / mv_scale.
    lv_height = line_height( ).
    lv_row_height = ( last - first + 1 ) * lv_height + lv_pad * 2.

    lv_color = ms_options-border_color.
    IF lv_color IS INITIAL.
      lv_color = c_line_color.
    ENDIF.
    mo_page->set_draw_color( lv_color ).
    mo_page->set_line_width( c_line_width ).
    mo_page->set_font( font = font
                       size = mv_size ).
    mo_page->set_text_color( mv_color ).

    " the header row is grey, every second data row striped when asked
    IF kind = cs_kind-header.
      lv_fill = ms_options-header_fill.
      IF lv_fill IS INITIAL.
        lv_fill = `E8E8E8`.
      ENDIF.
    ELSEIF kind = cs_kind-data AND ms_options-zebra IS NOT INITIAL AND mv_data_rows MOD 2 = 1.
      lv_fill = ms_options-zebra.
    ENDIF.

    lv_x = mv_left.
    LOOP AT mt_column ASSIGNING <column>.
      lv_index = sy-tabix.

      IF lv_fill IS NOT INITIAL.
        mo_page->set_fill_color( lv_fill ).
      ENDIF.
      IF ms_options-border = cs_border-grid OR ms_options-border IS INITIAL.
        IF lv_fill IS INITIAL.
          temp56 = `D`.
        ELSE.
          temp56 = `DF`.
        ENDIF.
        mo_page->rect( x     = lv_x
                       y     = mv_y
                       w     = <column>-width
                       h     = lv_row_height
                       style = temp56 ).
      ELSEIF lv_fill IS NOT INITIAL.
        mo_page->rect( x     = lv_x
                       y     = mv_y
                       w     = <column>-width
                       h     = lv_row_height
                       style = `F` ).
      ENDIF.

      lv_align = to_upper( <column>-align ).
      CASE lv_align.
        WHEN `R`.
          lv_text_x = lv_x + <column>-width - lv_pad.
        WHEN `C`.
          lv_text_x = lv_x + <column>-width / 2.
        WHEN OTHERS.
          lv_text_x = lv_x + lv_pad.
      ENDCASE.

      lv_text_y = mv_y + lv_pad + baseline( font ).
      READ TABLE cells INDEX lv_index ASSIGNING <wrapped>.
      IF <wrapped>-barcode IS NOT INITIAL AND first = 1.
        barcode_box( EXPORTING column = <column>
                     IMPORTING width  = lv_bar_w
                               height = lv_bar_h ).
        CASE lv_align.
          WHEN `R`.
            lv_bar_x = lv_x + <column>-width - lv_pad - lv_bar_w.
          WHEN `C`.
            lv_bar_x = lv_x + ( <column>-width - lv_bar_w ) / 2.
          WHEN OTHERS.
            lv_bar_x = lv_x + lv_pad.
        ENDCASE.
        " the quiet zone a scanner needs is inside the box - a cell has
        " its lines around it, nobody can leave it free there
        lv_symbology = to_upper( condense( <column>-symbology ) ).
        lt_module = z2ui5_cl_utk_pdf_barcode=>modules( type = lv_symbology
                                                       val  = <wrapped>-barcode ).
        CASE lv_symbology.
          WHEN z2ui5_cl_utk_pdf_barcode=>cs_type-qr.
            temp57 = 4.
          WHEN z2ui5_cl_utk_pdf_barcode=>cs_type-datamatrix.
            temp57 = 1.
          WHEN z2ui5_cl_utk_pdf_barcode=>cs_type-ean13.
            temp57 = 11.
          WHEN OTHERS.
            temp57 = 10.
        ENDCASE.
        lv_quiet = temp57.
        lv_cols = 1.
        IF lt_module IS NOT INITIAL.
          temp59 = sy-tabix.
          READ TABLE lt_module INDEX 1 ASSIGNING <temp58>.
          sy-tabix = temp59.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lv_cols = strlen( <temp58> ).
        ENDIF.
        lv_module = lv_bar_w / ( lv_cols + 2 * lv_quiet ).
        lv_bar_x = lv_bar_x + lv_quiet * lv_module.
        lv_bar_y = mv_y + lv_pad.
        IF lines( lt_module ) > 1.
          lv_bar_y = lv_bar_y + lv_quiet * lv_module.
          lv_bar_h = lv_bar_w - 2 * lv_quiet * lv_module.
        ENDIF.
        lv_bar_w = lv_cols * lv_module.
        z2ui5_cl_utk_pdf_barcode=>draw_symbol( page = mo_page
                                               type = lv_symbology
                                               val  = <wrapped>-barcode
                                               x    = lv_bar_x
                                               y    = lv_bar_y
                                               w    = lv_bar_w
                                               h    = lv_bar_h ).
      ENDIF.
      LOOP AT <wrapped>-t_line INTO lv_line FROM first TO last.
        mo_page->text( x     = lv_text_x
                       y     = lv_text_y
                       val   = lv_line
                       align = lv_align ).
        lv_text_y = lv_text_y + lv_height.
      ENDLOOP.

      lv_x = lv_x + <column>-width.
      lv_width = lv_width + <column>-width.
    ENDLOOP.

    IF ms_options-border = cs_border-rows.
      mo_page->line( x1 = mv_left
                     y1 = mv_y + lv_row_height
                     x2 = mv_left + lv_width
                     y2 = mv_y + lv_row_height ).
    ENDIF.

    mv_y = mv_y + lv_row_height.

  ENDMETHOD.

  METHOD set_header.
    DATA lv_align TYPE string.

    " one line in one place: a header area of one part
    CLEAR ms_header.
    lv_align = to_upper( align ).
    CASE lv_align.
      WHEN `R`.
        ms_header-right = val.
      WHEN `C`.
        ms_header-center = val.
      WHEN OTHERS.
        ms_header-left = val.
    ENDCASE.
    ms_header-size = size.
    result = me.

  ENDMETHOD.

  METHOD set_footer.
    DATA lv_align TYPE string.

    CLEAR ms_footer.
    lv_align = to_upper( align ).
    CASE lv_align.
      WHEN `R`.
        ms_footer-right = val.
      WHEN `C`.
        ms_footer-center = val.
      WHEN OTHERS.
        ms_footer-left = val.
    ENDCASE.
    ms_footer-size = size.
    result = me.

  ENDMETHOD.

  METHOD set_header_area.

    IF first_page = abap_true.
      ms_header_first = val.
      mv_header_first = abap_true.
    ELSE.
      ms_header = val.
    ENDIF.
    result = me.

  ENDMETHOD.

  METHOD set_footer_area.

    IF first_page = abap_true.
      ms_footer_first = val.
      mv_footer_first = abap_true.
    ELSE.
      ms_footer = val.
    ENDIF.
    result = me.

  ENDMETHOD.

  METHOD set_font_styles.

    mo_bold = bold.
    mo_italic = italic.
    mo_bold_italic = bold_italic.
    result = me.

  ENDMETHOD.

  METHOD style_font.

    DATA lo_std TYPE REF TO z2ui5_cl_utk_pdf_font_std.

    IF bold = abap_true AND italic = abap_true.
      result = mo_bold_italic.
    ELSEIF bold = abap_true.
      result = mo_bold.
    ELSEIF italic = abap_true.
      result = mo_italic.
    ELSE.
      result = mo_font.
      RETURN.
    ENDIF.
    IF result IS BOUND.
      RETURN.
    ENDIF.

    " a standard font has its cuts; any other font is what it is
    result = mo_font.
    TRY.
        lo_std ?= mo_font.
        result = mo_pdf->font( z2ui5_cl_utk_pdf_font_std=>styled( name   = lo_std->name( )
                                                                bold   = bold
                                                                italic = italic ) ).
      CATCH cx_sy_move_cast_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD runs.

    DATA ls_run    TYPE ty_s_run.
    DATA lv_rest   TYPE string.
    DATA lv_tag    TYPE string.
    DATA lv_close  TYPE i.
    DATA lv_bold   TYPE i.
    DATA lv_italic TYPE i.
    DATA lv_under  TYPE i.
    DATA lt_color  TYPE string_table.
    DATA lv_known  TYPE abap_bool.
      DATA lv_open TYPE i.
              DATA temp1 TYPE string.
          DATA temp2 TYPE xsdboolean.
          DATA temp3 TYPE xsdboolean.
          DATA temp4 TYPE xsdboolean.
            FIELD-SYMBOLS <temp60> LIKE LINE OF lt_color.
            DATA temp61 LIKE sy-tabix.

    lv_rest = val.
    WHILE lv_rest IS NOT INITIAL.
      lv_open = find( val = lv_rest
                            sub = `<` ).
      IF lv_open < 0.
        ls_run-text = ls_run-text && lv_rest.
        EXIT.
      ENDIF.
      ls_run-text = ls_run-text && substring( val = lv_rest
                                              len = lv_open ).
      lv_rest = substring( val = lv_rest
                           off = lv_open ).
      lv_close = find( val = lv_rest
                       sub = `>` ).
      lv_known = abap_false.
      IF lv_close > 0.
        lv_tag = to_lower( substring( val = lv_rest
                                      off = 1
                                      len = lv_close - 1 ) ).
        lv_known = abap_true.
        IF lv_tag = `b` OR lv_tag = `i` OR lv_tag = `u` OR lv_tag = `/b` OR lv_tag = `/i` OR lv_tag = `/u`
            OR lv_tag = `/color` OR ( strlen( lv_tag ) = 12 AND lv_tag CP `color=*` ).
          " the text so far in the style so far
          IF ls_run-text IS NOT INITIAL.
            INSERT ls_run INTO TABLE result.
          ENDIF.
          CLEAR ls_run-text.
          CASE lv_tag.
            WHEN `b`.
              lv_bold = lv_bold + 1.
            WHEN `/b`.
              lv_bold = nmax( val1 = 0
                              val2 = lv_bold - 1 ).
            WHEN `i`.
              lv_italic = lv_italic + 1.
            WHEN `/i`.
              lv_italic = nmax( val1 = 0
                                val2 = lv_italic - 1 ).
            WHEN `u`.
              lv_under = lv_under + 1.
            WHEN `/u`.
              lv_under = nmax( val1 = 0
                               val2 = lv_under - 1 ).
            WHEN `/color`.
              IF lt_color IS NOT INITIAL.
                DELETE lt_color INDEX lines( lt_color ).
              ENDIF.
            WHEN OTHERS.
              temp1 = to_upper( substring( val = lv_tag off = 6 ) ).
              INSERT temp1 INTO TABLE lt_color.
          ENDCASE.
          temp2 = boolc( lv_bold > 0 ).
          ls_run-bold = temp2.
          temp3 = boolc( lv_italic > 0 ).
          ls_run-italic = temp3.
          temp4 = boolc( lv_under > 0 ).
          ls_run-underline = temp4.
          CLEAR ls_run-color.
          IF lt_color IS NOT INITIAL.
            temp61 = sy-tabix.
            READ TABLE lt_color INDEX lines( lt_color ) ASSIGNING <temp60>.
            sy-tabix = temp61.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            ls_run-color = <temp60>.
          ENDIF.
          lv_rest = substring( val = lv_rest
                               off = lv_close + 1 ).
        ELSE.
          lv_known = abap_false.
        ENDIF.
      ENDIF.
      IF lv_known = abap_false.
        " a `<` of the text
        ls_run-text = ls_run-text && `<`.
        lv_rest = substring( val = lv_rest
                             off = 1 ).
      ENDIF.
    ENDWHILE.
    IF ls_run-text IS NOT INITIAL.
      INSERT ls_run INTO TABLE result.
    ENDIF.

  ENDMETHOD.

  METHOD markup.

    FIELD-SYMBOLS <run> LIKE LINE OF runs.
      DATA lv_open TYPE string.
      DATA lv_close TYPE string.
    LOOP AT runs ASSIGNING <run>.
      lv_open = ``.
      lv_close = ``.
      IF <run>-color IS NOT INITIAL.
        lv_open = |{ lv_open }<color={ <run>-color }>|.
        lv_close = |</color>{ lv_close }|.
      ENDIF.
      IF <run>-bold = abap_true.
        lv_open = |{ lv_open }<b>|.
        lv_close = |</b>{ lv_close }|.
      ENDIF.
      IF <run>-italic = abap_true.
        lv_open = |{ lv_open }<i>|.
        lv_close = |</i>{ lv_close }|.
      ENDIF.
      IF <run>-underline = abap_true.
        lv_open = |{ lv_open }<u>|.
        lv_close = |</u>{ lv_close }|.
      ENDIF.
      result = result && lv_open && <run>-text && lv_close.
    ENDLOOP.

  ENDMETHOD.

  METHOD runs_width.

    FIELD-SYMBOLS <run> LIKE LINE OF runs.
    LOOP AT runs ASSIGNING <run>.
      result = result + style_font( bold   = <run>-bold
                                    italic = <run>-italic )->width( val  = <run>-text
                                                                    size = mv_size ).
    ENDLOOP.

  ENDMETHOD.

  METHOD wrap_markup.

    " a word is the pieces between two blanks; a blank keeps the style it
    " has in the text, an underlined one is underlined
    DATA lt_line  TYPE ty_t_run.
    DATA lt_word  TYPE ty_t_run.
    DATA ls_blank TYPE ty_s_run.
    DATA ls_piece TYPE ty_s_run.
    DATA lv_line  TYPE f.
    DATA lv_word  TYPE f.
    DATA lv_off   TYPE i.
    DATA lv_char  TYPE string.
    DATA temp62 TYPE f.
    DATA lv_max TYPE f.
    DATA temp63 TYPE string.
    DATA lt_run TYPE z2ui5_cl_utk_pdf_layout=>ty_t_run.
    DATA lt_token TYPE ty_t_run.
    DATA ls_run LIKE LINE OF lt_run.
      TYPES temp14 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_part TYPE temp14.
      DATA lv_part LIKE LINE OF lt_part.
        DATA temp64 TYPE z2ui5_cl_utk_pdf_layout=>ty_t_run.
        DATA temp4 TYPE f.
        DATA lv_blank LIKE temp4.
          DATA ls_part LIKE LINE OF lt_word.
              DATA ls_char LIKE ls_part.
              DATA temp66 TYPE z2ui5_cl_utk_pdf_layout=>ty_t_run.
              DATA lv_char_width TYPE f.

    font_check( ).
    temp62 = width.
    lv_max = temp62 * mv_scale.

    " the pieces split at the blanks: a blank is a piece of its own
    temp63 = val.
    lt_run = runs( temp63 ).
    LOOP AT lt_run INTO ls_run.
      SPLIT ls_run-text AT ` ` INTO TABLE lt_part.
      " SPLIT drops a blank at the end
      IF strlen( ls_run-text ) > 0 AND substring( val = ls_run-text
                                                 off = strlen( ls_run-text ) - 1 ) = ` `.
        INSERT `` INTO TABLE lt_part.
      ENDIF.
      LOOP AT lt_part INTO lv_part.
        IF sy-tabix > 1.
          ls_piece = ls_run.
          ls_piece-text = ` `.
          INSERT ls_piece INTO TABLE lt_token.
        ENDIF.
        IF lv_part IS NOT INITIAL.
          ls_piece = ls_run.
          ls_piece-text = lv_part.
          INSERT ls_piece INTO TABLE lt_token.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
    " the end of the text ends the last word
    CLEAR ls_piece.
    ls_piece-text = ` `.
    INSERT ls_piece INTO TABLE lt_token.

    LOOP AT lt_token INTO ls_piece.
      IF ls_piece-text <> ` `.
        INSERT ls_piece INTO TABLE lt_word.
        CONTINUE.
      ENDIF.

      " a blank: the word before it is complete
      IF lt_word IS NOT INITIAL.
        lv_word = runs_width( lt_word ).
        CLEAR temp64.
        INSERT ls_blank INTO TABLE temp64.
        IF lt_line IS INITIAL.
          temp4 = 0.
        ELSE.
          temp4 = runs_width( temp64 ).
        ENDIF.
        lv_blank = temp4.

        IF lv_word > lv_max.
          " wider than a line of its own: cut it, character by character
          IF lt_line IS NOT INITIAL.
            INSERT markup( lt_line ) INTO TABLE result.
          ENDIF.
          CLEAR lt_line.
          lv_line = 0.
          LOOP AT lt_word INTO ls_part.
            lv_off = 0.
            WHILE lv_off < strlen( ls_part-text ).
              lv_char = substring( val = ls_part-text
                                   off = lv_off
                                   len = 1 ).
              ls_char = ls_part.
              ls_char-text = lv_char.
              CLEAR temp66.
              INSERT ls_char INTO TABLE temp66.
              lv_char_width = runs_width( temp66 ).
              IF lv_line + lv_char_width > lv_max AND lt_line IS NOT INITIAL.
                INSERT markup( lt_line ) INTO TABLE result.
                CLEAR lt_line.
                lv_line = 0.
              ENDIF.
              INSERT ls_char INTO TABLE lt_line.
              lv_line = lv_line + lv_char_width.
              lv_off = lv_off + 1.
            ENDWHILE.
          ENDLOOP.
        ELSEIF lt_line IS INITIAL.
          lt_line = lt_word.
          lv_line = lv_word.
        ELSEIF lv_line + lv_blank + lv_word <= lv_max.
          INSERT ls_blank INTO TABLE lt_line.
          INSERT LINES OF lt_word INTO TABLE lt_line.
          lv_line = lv_line + lv_blank + lv_word.
        ELSE.
          INSERT markup( lt_line ) INTO TABLE result.
          lt_line = lt_word.
          lv_line = lv_word.
        ENDIF.
        CLEAR lt_word.
      ENDIF.
      ls_blank = ls_piece.
    ENDLOOP.

    IF lt_line IS NOT INITIAL.
      INSERT markup( lt_line ) INTO TABLE result.
    ENDIF.

  ENDMETHOD.

  METHOD markup_line.

    DATA lv_x TYPE f.
    DATA lv_y TYPE f.
    DATA temp68 TYPE string.
    DATA lt_run TYPE z2ui5_cl_utk_pdf_layout=>ty_t_run.
    DATA lt_merged TYPE ty_t_run.
    DATA ls_run LIKE LINE OF lt_run.
      DATA lv_last TYPE i.
        FIELD-SYMBOLS <last> TYPE z2ui5_cl_utk_pdf_layout=>ty_s_run.
    DATA lv_width TYPE f.
    DATA lv_align TYPE string.
      DATA lo_font TYPE REF TO z2ui5_if_utk_pdf_font.
      DATA lv_color LIKE ls_run-color.
      DATA lv_run_width TYPE f.

    font_check( ).
    temp68 = val.
    lt_run = runs( temp68 ).
    " pieces of the same style are one
    LOOP AT lt_run INTO ls_run.
      lv_last = lines( lt_merged ).
      IF lv_last > 0.
        READ TABLE lt_merged INDEX lv_last ASSIGNING <last>.
        IF <last>-bold = ls_run-bold AND <last>-italic = ls_run-italic
            AND <last>-underline = ls_run-underline AND <last>-color = ls_run-color.
          <last>-text = <last>-text && ls_run-text.
          CONTINUE.
        ENDIF.
      ENDIF.
      INSERT ls_run INTO TABLE lt_merged.
    ENDLOOP.

    lv_x = x.
    lv_y = y.
    lv_width = runs_width( lt_merged ) / mv_scale.
    lv_align = to_upper( align ).
    CASE lv_align.
      WHEN `R`.
        lv_x = lv_x - lv_width.
      WHEN `C`.
        lv_x = lv_x - lv_width / 2.
    ENDCASE.

    LOOP AT lt_merged INTO ls_run.
      lo_font = style_font( bold   = ls_run-bold
                                  italic = ls_run-italic ).
      lv_color = ls_run-color.
      IF lv_color IS INITIAL.
        lv_color = mv_color.
      ENDIF.
      page->set_font( font = lo_font
                      size = mv_size ).
      page->set_text_color( lv_color ).
      page->text( x   = lv_x
                  y   = lv_y
                  val = ls_run-text ).
      lv_run_width = lo_font->width( val  = ls_run-text
                                           size = mv_size ) / mv_scale.
      IF ls_run-underline = abap_true.
        " a tenth of the size below the baseline, a twentieth thick
        page->set_draw_color( lv_color ).
        page->set_line_width( mv_size / 20 ).
        page->line( x1 = lv_x
                    y1 = lv_y + mv_size / 10 / mv_scale
                    x2 = lv_x + lv_run_width
                    y2 = lv_y + mv_size / 10 / mv_scale ).
      ENDIF.
      lv_x = lv_x + lv_run_width.
    ENDLOOP.

  ENDMETHOD.

  METHOD rich_text.

    result = me.
    flow_text( val    = val
               align  = align
               markup = abap_true ).

  ENDMETHOD.

  METHOD area_is_empty.

    DATA temp5 TYPE xsdboolean.
    temp5 = boolc( area-left IS INITIAL AND area-center IS INITIAL AND area-right IS INITIAL AND area-image IS NOT BOUND ).
    result = temp5.

  ENDMETHOD.

  METHOD finish.

    DATA lv_number TYPE i.
    DATA ls_header TYPE ty_s_area.
    DATA ls_footer TYPE ty_s_area.
    DATA lo_page LIKE LINE OF mt_page.

    IF mv_finished = abap_true.
      RETURN.
    ENDIF.
    mv_finished = abap_true.

    IF area_is_empty( ms_header ) = abap_true AND area_is_empty( ms_footer ) = abap_true
        AND area_is_empty( ms_header_first ) = abap_true AND area_is_empty( ms_footer_first ) = abap_true.
      RETURN.
    ENDIF.
    font_check( ).

    LOOP AT mt_page INTO lo_page.
      lv_number = sy-tabix.

      ls_header = ms_header.
      ls_footer = ms_footer.
      IF lv_number = 1 AND mv_header_first = abap_true.
        ls_header = ms_header_first.
      ENDIF.
      IF lv_number = 1 AND mv_footer_first = abap_true.
        ls_footer = ms_footer_first.
      ENDIF.

      margin_area( page   = lo_page
                   area   = ls_header
                   number = lv_number
                   middle = mv_top / 2 ).
      margin_area( page   = lo_page
                   area   = ls_footer
                   number = lv_number
                   middle = lo_page->height( ) - mv_bottom / 2 ).

    ENDLOOP.

  ENDMETHOD.

  METHOD margin_area.

    DATA lv_text   TYPE string.
    DATA lv_y      TYPE f.
    DATA lv_size   TYPE f.
    DATA lv_height TYPE f.
    DATA lv_w      TYPE f.
    DATA lv_h      TYPE f.
    DATA lv_x      TYPE f.
    DATA lv_align  TYPE string.
      TYPES temp15 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_line TYPE temp15.
      DATA lv_line LIKE LINE OF lt_line.

    IF area_is_empty( area ) = abap_true.
      RETURN.
    ENDIF.

    lv_size = area-size.
    IF lv_size <= 0.
      lv_size = 8.
    ENDIF.
    lv_height = lv_size * mv_factor / mv_scale.

    " the image first: the texts are written over it
    IF area-image IS BOUND.
      lv_w = area-image_w.
      lv_h = area-image_h.
      IF lv_w <= 0 AND lv_h <= 0.
        lv_w = area-image->width( ) / mv_scale.
        lv_h = area-image->height( ) / mv_scale.
      ELSEIF lv_h <= 0.
        lv_h = lv_w * area-image->height( ) / area-image->width( ).
      ELSEIF lv_w <= 0.
        lv_w = lv_h * area-image->width( ) / area-image->height( ).
      ENDIF.
      lv_align = to_upper( area-image_align ).
      CASE lv_align.
        WHEN `R`.
          lv_x = page->width( ) - mv_right - lv_w.
        WHEN `C`.
          lv_x = ( mv_left + page->width( ) - mv_right - lv_w ) / 2.
        WHEN OTHERS.
          lv_x = mv_left.
      ENDCASE.
      page->image( image = area-image
                   x     = lv_x
                   y     = middle - lv_h / 2
                   w     = lv_w
                   h     = lv_h ).
    ENDIF.

    DO 3 TIMES.
      CASE sy-index.
        WHEN 1.
          lv_text = area-left.
          lv_align = `L`.
        WHEN 2.
          lv_text = area-center.
          lv_align = `C`.
        WHEN 3.
          lv_text = area-right.
          lv_align = `R`.
      ENDCASE.
      IF lv_text IS INITIAL.
        CONTINUE.
      ENDIF.
      lv_text = replace( val  = lv_text
                         sub  = `{pages}`
                         with = |{ lines( mt_page ) }|
                         occ  = 0 ).
      lv_text = replace( val  = lv_text
                         sub  = `{page}`
                         with = |{ number }|
                         occ  = 0 ).
      lv_text = replace( val  = lv_text
                         sub  = |\r\n|
                         with = |\n|
                         occ  = 0 ).
      SPLIT lv_text AT |\n| INTO TABLE lt_line.

      " the lines centred around the middle of the margin: one line has
      " its baseline there
      lv_y = middle - ( lines( lt_line ) - 1 ) * lv_height / 2.
      LOOP AT lt_line INTO lv_line.
        margin_line( page  = page
                     val   = lv_line
                     align = lv_align
                     size  = lv_size
                     y     = lv_y ).
        lv_y = lv_y + lv_height.
      ENDLOOP.
    ENDDO.

  ENDMETHOD.

  METHOD margin_line.

    DATA lv_x TYPE f.

    CASE align.
      WHEN `R`.
        lv_x = page->width( ) - mv_right.
      WHEN `C`.
        lv_x = ( mv_left + page->width( ) - mv_right ) / 2.
      WHEN OTHERS.
        lv_x = mv_left.
    ENDCASE.

    page->set_font( font = mo_font
                    size = size ).
    page->set_text_color( mv_color ).
    page->text( x     = lv_x
                y     = y
                val   = val
                align = align ).

  ENDMETHOD.

ENDCLASS.
