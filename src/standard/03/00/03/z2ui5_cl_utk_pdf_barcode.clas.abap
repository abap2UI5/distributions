CLASS z2ui5_cl_utk_pdf_barcode DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " Code 128, the barcode of logistics: delivery notes, pick lists, storage
    " bin labels, the SSCC of a pallet. Every scanner reads it, and it takes
    " every printable ASCII character - digits at half the width.
    "
    " A text in the GS1 notation - application identifiers in parentheses,
    " (00)340123450000000017 or (02)04012345000009(37)24(10)LOT42 - is
    " written as GS1-128: FNC1 behind the start character, the parentheses
    " left out, and FNC1 behind every value of a variable length that is not
    " the last. The scanner hands over ]C1 0204012345000009 3724 <GS> 10LOT42.
    " A GS1 key with a check digit - SSCC, GTIN, GLN, GSRN - may be given one
    " digit short: (00)34012345000000001 is encoded with its check digit 7,
    " and gs1_text( ) is the text to print below the bars. A key of its full
    " length is encoded as it is.
    " Which identifiers there are and which have a fixed length is what
    " z2ui5_cl_utk_util_context=>barcode_gs1_build( ) knows - the same that
    " barcode_gs1_parse( ) reads a scan with.
    "
    " The modules are drawn as bars, nothing else: the quiet zone of ten
    " modules left and right of the symbol is the caller's to leave free.
    "
    " Besides Code 128: EAN-13 (12 digits and the check digit, or 13 with a
    " correct one), QR (byte mode, UTF-8, versions 1 to 40, error correction
    " L, M, Q, H) and Data Matrix (ECC 200, square, ASCII encodation,
    " Latin-1) - modules( ) of any of them, draw_symbol( ) on a page. A
    " matrix code is its rows from the top, `1` a dark module; leave four
    " modules free around a QR code, one around a Data Matrix.

    CONSTANTS:
      BEGIN OF cs_type,
        code128    TYPE string VALUE `CODE128`,
        ean13      TYPE string VALUE `EAN13`,
        qr         TYPE string VALUE `QR`,
        datamatrix TYPE string VALUE `DATAMATRIX`,
      END OF cs_type.

    "! The modules of the symbol: `1` a bar module, `0` a space module, from
    "! the start character to the end of the stop character. Code set C for
    "! runs of digits, B for the rest. Raises for a character that Code 128
    "! B does not have (outside of ASCII 32 to 126) and for an empty text
    "! @parameter val | the text, or GS1 data in parentheses
    CLASS-METHODS code128
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! GS1 data as it is printed below its bars: the check digits of the
    "! keys that are given one digit short added, as code128( ) encodes them
    "! @parameter val | GS1 data in parentheses, (00)34012345000000001
    CLASS-METHODS gs1_text
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! The bars of the modules, filled in the fill colour the page has
    "! @parameter page    | the page
    "! @parameter modules | what code128( ) returns
    "! @parameter x       | the left edge
    "! @parameter y       | the top edge
    "! @parameter w       | the width of the symbol
    "! @parameter h       | the height of the bars
    CLASS-METHODS draw
      IMPORTING
        page    TYPE REF TO z2ui5_cl_utk_pdf_page
        modules TYPE string
        x       TYPE numeric
        y       TYPE numeric
        w       TYPE numeric
        h       TYPE numeric.

    "! The 95 modules of an EAN-13 symbol
    "! @parameter val | 12 digits, the check digit is added; or 13 with it
    CLASS-METHODS ean13
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! The rows of a QR code, the smallest version the text fits into
    "! @parameter val  | the text, written as UTF-8 bytes
    "! @parameter ecc  | the error correction: L 7%, M 15%, Q 25%, H 30%
    "! @parameter mask | 0 to 7; -1 for the mask the rules of the standard choose
    CLASS-METHODS qr
      IMPORTING
        val           TYPE clike
        ecc           TYPE clike DEFAULT `M`
        mask          TYPE i DEFAULT -1
      RETURNING
        VALUE(result) TYPE string_table.

    "! The rows of a Data Matrix (ECC 200), the smallest square size the
    "! text fits into
    "! @parameter val | the text: characters up to U+00FF
    CLASS-METHODS datamatrix
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string_table.

    "! The rows of a symbol: one row for a linear code
    "! @parameter type | one of cs_type
    CLASS-METHODS modules
      IMPORTING
        type          TYPE clike
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string_table.

    "! A barcode of any type on a page, in black, inside the box x, y, w, h.
    "! A linear code fills the box; the modules of a matrix code are square,
    "! as large as the box allows, at its top left corner
    "! @parameter type | one of cs_type
    CLASS-METHODS draw_symbol
      IMPORTING
        page TYPE REF TO z2ui5_cl_utk_pdf_page
        type TYPE clike
        val  TYPE clike
        x    TYPE numeric
        y    TYPE numeric
        w    TYPE numeric
        h    TYPE numeric.

  PROTECTED SECTION.
  PRIVATE SECTION.

    TYPES ty_t_int TYPE STANDARD TABLE OF i WITH DEFAULT KEY.

    " a matrix of modules: value and whether it is a function module
    TYPES:
      BEGIN OF ty_s_matrix,
        size     TYPE i,
        t_module TYPE ty_t_int,
        t_fixed  TYPE ty_t_int,
      END OF ty_s_matrix.

    CLASS-METHODS xor
      IMPORTING
        a             TYPE i
        b             TYPE i
      RETURNING
        VALUE(result) TYPE i.

    "! Exponents and logarithms in GF(256) of a primitive polynomial
    CLASS-METHODS gf_tables
      IMPORTING
        poly TYPE i
      EXPORTING
        exp  TYPE ty_t_int
        log  TYPE ty_t_int.

    "! The error correction codewords of a block (Reed-Solomon)
    "! @parameter first | the exponent of the first root of the generator
    CLASS-METHODS reed_solomon
      IMPORTING
        data          TYPE ty_t_int
        count         TYPE i
        poly          TYPE i
        first         TYPE i
      RETURNING
        VALUE(result) TYPE ty_t_int.

    CLASS-METHODS rows_of
      IMPORTING
        matrix        TYPE ty_s_matrix
      RETURNING
        VALUE(result) TYPE string_table.

    CLASS-METHODS set
      IMPORTING
        x      TYPE i
        y      TYPE i
        val    TYPE abap_bool
        fixed  TYPE abap_bool DEFAULT abap_true
      CHANGING
        matrix TYPE ty_s_matrix.

    CLASS-METHODS qr_blocks
      IMPORTING
        version TYPE i
        ecc     TYPE string
      EXPORTING
        t_count TYPE ty_t_int
        t_total TYPE ty_t_int
        t_data  TYPE ty_t_int.

    CLASS-METHODS qr_function
      IMPORTING
        version TYPE i
      CHANGING
        matrix  TYPE ty_s_matrix.

    CLASS-METHODS qr_format
      IMPORTING
        ecc    TYPE string
        mask   TYPE i
      CHANGING
        matrix TYPE ty_s_matrix.

    CLASS-METHODS qr_masked
      IMPORTING
        x             TYPE i
        y             TYPE i
        mask          TYPE i
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS qr_penalty
      IMPORTING
        matrix        TYPE ty_s_matrix
      RETURNING
        VALUE(result) TYPE i.

    CLASS-METHODS dm_module
      IMPORTING
        row       TYPE i
        col       TYPE i
        codeword  TYPE i
        bit       TYPE i
        rows      TYPE i
        cols      TYPE i
        codewords TYPE ty_t_int
      CHANGING
        modules   TYPE ty_t_int.

    CLASS-METHODS dm_place
      IMPORTING
        rows          TYPE i
        cols          TYPE i
        codewords     TYPE ty_t_int
      RETURNING
        VALUE(result) TYPE ty_t_int.


    CONSTANTS c_fnc1 TYPE string VALUE `FNC1`.
    "! the characters of Code 128 B, by their value: ASCII 32 to 126
    CONSTANTS c_ascii TYPE string VALUE ` !"#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\]^_``abcdefghijklmnopqrstuvwxyz{|}~`.
    CONSTANTS:
      BEGIN OF cs_code,
        shift_c TYPE i VALUE 99,
        shift_b TYPE i VALUE 100,
        fnc1    TYPE i VALUE 102,
        start_b TYPE i VALUE 104,
        start_c TYPE i VALUE 105,
        stop    TYPE i VALUE 106,
      END OF cs_code.

    "! The widths of bar, space, bar ... of a symbol value
    CLASS-METHODS pattern
      IMPORTING
        val           TYPE i
      RETURNING
        VALUE(result) TYPE string.

    "! The text as symbols: one character each, or FNC1
    CLASS-METHODS symbols
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string_table.

    "! The data of GS1 notation as symbols
    CLASS-METHODS gs1_pairs
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_util_context=>ty_t_gs1.

    CLASS-METHODS gs1_symbols
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string_table.

    "! How many digits follow from a position on
    CLASS-METHODS digits
      IMPORTING
        symbols       TYPE string_table
        from          TYPE i
      RETURNING
        VALUE(result) TYPE i.

ENDCLASS.


CLASS z2ui5_cl_utk_pdf_barcode IMPLEMENTATION.

  METHOD code128.

    TYPES temp1 TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
DATA lt_value TYPE temp1.
    DATA lv_set   TYPE c LENGTH 1.
    DATA lv_index TYPE i.
    DATA lv_run   TYPE i.
    DATA lv_value TYPE i.
    DATA lv_sum   TYPE i.
    DATA lv_first TYPE i.

    DATA lt_symbol TYPE string_table.
    DATA lv_count TYPE i.
    FIELD-SYMBOLS <temp1> LIKE LINE OF lt_symbol.
    DATA temp2 LIKE sy-tabix.
      DATA lv_symbol LIKE LINE OF lt_symbol.
      FIELD-SYMBOLS <temp2> LIKE LINE OF lt_symbol.
      DATA temp3 LIKE sy-tabix.
          FIELD-SYMBOLS <temp3> LIKE LINE OF lt_symbol.
          DATA temp4 LIKE sy-tabix.
      DATA lv_pattern TYPE string.
      DATA lv_bar LIKE abap_true.
        DATA lv_offset TYPE i.
        DATA temp5 TYPE i.
        DATA lv_width LIKE temp5.
        DATA temp6 TYPE xsdboolean.
    lt_symbol = symbols( val ).
    lv_count = lines( lt_symbol ).
    IF lv_count = 0.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `Barcode: there is no text to encode`.
    ENDIF.

    " the start: C when the text begins with four digits - behind an FNC1,
    " where GS1 data begins - or is two digits alone
    lv_first = 1.
    temp2 = sy-tabix.
    READ TABLE lt_symbol INDEX 1 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    IF <temp1> = c_fnc1.
      lv_first = 2.
    ENDIF.
    lv_run = digits( symbols = lt_symbol
                     from    = lv_first ).
    IF lv_run >= 4 OR ( lv_run = 2 AND lv_count = lv_first + 1 ).
      lv_set = `C`.
      INSERT cs_code-start_c INTO TABLE lt_value.
    ELSE.
      lv_set = `B`.
      INSERT cs_code-start_b INTO TABLE lt_value.
    ENDIF.

    lv_index = 1.
    WHILE lv_index <= lv_count.
      temp3 = sy-tabix.
      READ TABLE lt_symbol INDEX lv_index ASSIGNING <temp2>.
      sy-tabix = temp3.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_symbol = <temp2>.

      IF lv_symbol = c_fnc1.
        INSERT cs_code-fnc1 INTO TABLE lt_value.
        lv_index = lv_index + 1.
        CONTINUE.
      ENDIF.

      lv_run = digits( symbols = lt_symbol
                       from    = lv_index ).

      IF lv_set = `C`.
        IF lv_run >= 2.
          temp4 = sy-tabix.
          READ TABLE lt_symbol INDEX lv_index + 1 ASSIGNING <temp3>.
          sy-tabix = temp4.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lv_value = lv_symbol && <temp3>.
          INSERT lv_value INTO TABLE lt_value.
          lv_index = lv_index + 2.
          CONTINUE.
        ENDIF.
        lv_set = `B`.
        INSERT cs_code-shift_b INTO TABLE lt_value.
        CONTINUE.
      ENDIF.

      " in B: a run of six digits, or of four that ends the text, is worth
      " the change to C - an odd one after its first digit
      IF lv_run >= 6 OR ( lv_run >= 4 AND lv_index + lv_run - 1 = lv_count ).
        IF lv_run MOD 2 = 1.
          lv_value = find( val = c_ascii
                           sub = lv_symbol ).
          INSERT lv_value INTO TABLE lt_value.
          lv_index = lv_index + 1.
        ENDIF.
        lv_set = `C`.
        INSERT cs_code-shift_c INTO TABLE lt_value.
        CONTINUE.
      ENDIF.

      lv_value = find( val = c_ascii
                       sub = lv_symbol ).
      INSERT lv_value INTO TABLE lt_value.
      lv_index = lv_index + 1.
    ENDWHILE.

    " the check character: the start, and every value by its position
    LOOP AT lt_value INTO lv_value.
      IF sy-tabix = 1.
        lv_sum = lv_value.
      ELSE.
        lv_sum = lv_sum + lv_value * ( sy-tabix - 1 ).
      ENDIF.
    ENDLOOP.
    lv_value = lv_sum MOD 103.
    INSERT lv_value INTO TABLE lt_value.
    INSERT cs_code-stop INTO TABLE lt_value.

    LOOP AT lt_value INTO lv_value.
      lv_pattern = pattern( lv_value ).
      lv_bar = abap_true.
      DO strlen( lv_pattern ) TIMES.
        lv_offset = sy-index - 1.
        temp5 = lv_pattern+lv_offset(1).
        lv_width = temp5.
        DO lv_width TIMES.
          IF lv_bar = abap_true.
            result = result && `1`.
          ELSE.
            result = result && `0`.
          ENDIF.
        ENDDO.
        temp6 = boolc( lv_bar = abap_false ).
        lv_bar = temp6.
      ENDDO.
    ENDLOOP.

  ENDMETHOD.

  METHOD draw.

    DATA lv_module TYPE f.
    DATA lv_start  TYPE i.
    DATA lv_offset TYPE i.

    DATA lv_count TYPE i.
    lv_count = strlen( modules ).
    IF lv_count = 0.
      RETURN.
    ENDIF.
    lv_module = w.
    lv_module = lv_module / lv_count.

    " a run of bar modules is one bar
    lv_start = -1.
    DO lv_count + 1 TIMES.
      lv_offset = sy-index - 1.
      IF lv_offset < lv_count AND modules+lv_offset(1) = `1`.
        IF lv_start < 0.
          lv_start = lv_offset.
        ENDIF.
      ELSEIF lv_start >= 0.
        page->rect( x     = x + lv_start * lv_module
                    y     = y
                    w     = ( lv_offset - lv_start ) * lv_module
                    h     = h
                    style = `F` ).
        lv_start = -1.
      ENDIF.
    ENDDO.

  ENDMETHOD.

  METHOD symbols.

    DATA lv_text TYPE string.
      DATA lv_char TYPE string.

    lv_text = val.
    IF strlen( lv_text ) > 0 AND lv_text(1) = `(`.
      result = gs1_symbols( lv_text ).
      RETURN.
    ENDIF.

    " a blank is a character of its own: substring( ) keeps it, a field
    " of type c would lose it
    DO strlen( lv_text ) TIMES.
      lv_char = substring( val = lv_text
                                 off = sy-index - 1
                                 len = 1 ).
      IF find( val = c_ascii
               sub = lv_char ) < 0.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = |Barcode: Code 128 has no character "{ lv_char }" (position { sy-index })|.
      ENDIF.
      INSERT lv_char INTO TABLE result.
    ENDDO.

  ENDMETHOD.

  METHOD gs1_text.

    result = z2ui5_cl_utk_util_context=>barcode_gs1_build( t_gs1          = gs1_pairs( |{ val }| )
                                                           human_readable = abap_true
                                                           check_digit    = abap_true ).

  ENDMETHOD.

  METHOD gs1_pairs.

    DATA ls_gs1   TYPE z2ui5_cl_utk_util_context=>ty_s_gs1.
    DATA lv_rest  TYPE string.
    DATA lv_close TYPE i.
    DATA lv_next  TYPE i.

    " (ai)value(ai)value ... as the pairs of the GS1 element string
    lv_rest = val.
    WHILE lv_rest IS NOT INITIAL.
      lv_close = find( val = lv_rest
                       sub = `)` ).
      IF lv_rest(1) <> `(` OR lv_close < 2.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = |Barcode: { val } is no GS1 data - (AI)value(AI)value|.
      ENDIF.
      CLEAR ls_gs1.
      ls_gs1-ai = substring( val = lv_rest
                             off = 1
                             len = lv_close - 1 ).
      lv_rest = substring( val = lv_rest
                           off = lv_close + 1 ).
      lv_next = find( val = lv_rest
                      sub = `(` ).
      IF lv_next < 0.
        ls_gs1-value = lv_rest.
        CLEAR lv_rest.
      ELSE.
        ls_gs1-value = substring( val = lv_rest
                                  len = lv_next ).
        lv_rest = substring( val = lv_rest
                             off = lv_next ).
      ENDIF.
      INSERT ls_gs1 INTO TABLE result.
    ENDWHILE.

  ENDMETHOD.

  METHOD gs1_symbols.

    " the element string as the utilities of GS1 write it: a group separator
    " behind every value of a variable length that is followed by another -
    " where GS1-128 has FNC1. An identifier GS1 does not know raises there
    DATA temp6 TYPE xstring.
    DATA lv_separator TYPE string.
    DATA lv_data TYPE string.
    TYPES temp2 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_field TYPE temp2.
    DATA lv_field LIKE LINE OF lt_field.
    temp6 = `1D`.
    lv_separator = z2ui5_cl_utk_util_context=>conv_get_string_by_xstring( temp6 ).
    lv_data = z2ui5_cl_utk_util_context=>barcode_gs1_build( t_gs1       = gs1_pairs( val )
                                                                  check_digit = abap_true ).

    INSERT c_fnc1 INTO TABLE result.
    SPLIT lv_data AT lv_separator INTO TABLE lt_field.
    LOOP AT lt_field INTO lv_field.
      IF sy-tabix > 1.
        INSERT c_fnc1 INTO TABLE result.
      ENDIF.
      INSERT LINES OF symbols( lv_field ) INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD digits.

    DATA lv_index TYPE i.
      DATA lv_symbol LIKE LINE OF symbols.
      FIELD-SYMBOLS <temp4> LIKE LINE OF symbols.
      DATA temp5 LIKE sy-tabix.

    lv_index = from.
    WHILE lv_index <= lines( symbols ).
      temp5 = sy-tabix.
      READ TABLE symbols INDEX lv_index ASSIGNING <temp4>.
      sy-tabix = temp5.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_symbol = <temp4>.
      IF strlen( lv_symbol ) <> 1 OR lv_symbol CN `0123456789`.
        EXIT.
      ENDIF.
      result = result + 1.
      lv_index = lv_index + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD pattern.

    " the widths of the symbols 0 to 105 of Code 128, six each, bar first;
    " the stop character is the one with seven
    CONSTANTS lc_stop TYPE string VALUE `2331112`.
    DATA lv_all TYPE string.

    IF val = cs_code-stop.
      result = lc_stop.
      RETURN.
    ENDIF.
    lv_all = `212222222122222221121223121322131222122213122312132212221213221312` &&
                `231212112232122132122231113222123122123221223211221132221231213212` &&
                `223112312131311222321122321221312212322112322211212123212321232121` &&
                `111323131123131321112313132113132311211313231113231311112133112331` &&
                `132131113123113321133121313121211331231131213113213311213131311123` &&
                `311321331121312113312311332111314111221411431111111224111422121124` &&
                `121421141122141221112214112412122114122411142112142211241211221114` &&
                `413111241112134111111242121142121241114212124112124211411212421112` &&
                `421211212141214121412121111143111341131141114113114311411113411311` &&
                `113141114131311141411131211412211214211232`.
    result = substring( val = lv_all
                        off = val * 6
                        len = 6 ).

  ENDMETHOD.

  METHOD ean13.

    DATA lv_sum   TYPE i.
    DATA lv_digit TYPE i.

    DATA temp7 TYPE string_table.
    DATA lt_l LIKE temp7.
    DATA temp8 TYPE string_table.
    DATA lt_g LIKE temp8.
    DATA temp9 TYPE string_table.
    DATA lt_r LIKE temp9.
    DATA temp10 TYPE string_table.
    DATA lt_parity LIKE temp10.
    DATA lv_text TYPE string.
    DATA lv_check TYPE i.
    DATA lv_parity LIKE LINE OF lt_parity.
    FIELD-SYMBOLS <temp6> LIKE LINE OF lt_parity.
    DATA temp11 LIKE sy-tabix.
        FIELD-SYMBOLS <temp11> LIKE LINE OF lt_l.
        DATA temp12 LIKE sy-tabix.
        FIELD-SYMBOLS <temp13> LIKE LINE OF lt_g.
        DATA temp14 LIKE sy-tabix.
      FIELD-SYMBOLS <temp15> LIKE LINE OF lt_r.
      DATA temp16 LIKE sy-tabix.
    CLEAR temp7.
    lt_l = temp7.
    CLEAR temp8.
    lt_g = temp8.
    CLEAR temp9.
    lt_r = temp9.
    CLEAR temp10.
    lt_parity = temp10.
    SPLIT `0001101 0011001 0010011 0111101 0100011 0110001 0101111 0111011 0110111 0001011` AT ` ` INTO TABLE lt_l.
    SPLIT `0100111 0110011 0011011 0100001 0011101 0111001 0000101 0010001 0001001 0010111` AT ` ` INTO TABLE lt_g.
    SPLIT `1110010 1100110 1101100 1000010 1011100 1001110 1010000 1000100 1001000 1110100` AT ` ` INTO TABLE lt_r.
    SPLIT `AAAAAA AABABB AABBAB AABBBA ABAABB ABBAAB ABBBAA ABABAB ABABBA ABBABA` AT ` ` INTO TABLE lt_parity.

    lv_text = condense( val ).
    IF lv_text CN `0123456789` OR ( strlen( lv_text ) <> 12 AND strlen( lv_text ) <> 13 ).
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |PDF: { lv_text } is no EAN-13 - 12 or 13 digits|.
    ENDIF.

    " the check digit: weights 1 and 3 from the left
    DO 12 TIMES.
      lv_digit = substring( val = lv_text
                            off = sy-index - 1
                            len = 1 ).
      IF sy-index MOD 2 = 0.
        lv_sum = lv_sum + lv_digit * 3.
      ELSE.
        lv_sum = lv_sum + lv_digit.
      ENDIF.
    ENDDO.
    lv_check = ( 10 - lv_sum MOD 10 ) MOD 10.
    IF strlen( lv_text ) = 13.
      IF substring( val = lv_text
                    off = 12
                    len = 1 ) <> |{ lv_check }|.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = |PDF: the check digit of the EAN-13 { lv_text } is { lv_check }|.
      ENDIF.
    ELSE.
      lv_text = |{ lv_text }{ lv_check }|.
    ENDIF.

    " the first digit is in the parity of the next six
    lv_digit = lv_text(1).
    temp11 = sy-tabix.
    READ TABLE lt_parity INDEX lv_digit + 1 ASSIGNING <temp6>.
    sy-tabix = temp11.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_parity = <temp6>.
    result = `101`.
    DO 6 TIMES.
      lv_digit = substring( val = lv_text
                            off = sy-index
                            len = 1 ).
      IF substring( val = lv_parity
                    off = sy-index - 1
                    len = 1 ) = `A`.
        temp12 = sy-tabix.
        READ TABLE lt_l INDEX lv_digit + 1 ASSIGNING <temp11>.
        sy-tabix = temp12.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        result = result && <temp11>.
      ELSE.
        temp14 = sy-tabix.
        READ TABLE lt_g INDEX lv_digit + 1 ASSIGNING <temp13>.
        sy-tabix = temp14.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        result = result && <temp13>.
      ENDIF.
    ENDDO.
    result = result && `01010`.
    DO 6 TIMES.
      lv_digit = substring( val = lv_text
                            off = 6 + sy-index
                            len = 1 ).
      temp16 = sy-tabix.
      READ TABLE lt_r INDEX lv_digit + 1 ASSIGNING <temp15>.
      sy-tabix = temp16.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      result = result && <temp15>.
    ENDDO.
    result = result && `101`.

  ENDMETHOD.

  METHOD qr.

    DATA lt_count   TYPE ty_t_int.
    DATA lt_total   TYPE ty_t_int.
    DATA lt_data    TYPE ty_t_int.
    DATA lv_version TYPE i.
    DATA lv_capacity TYPE i.
    DATA lv_bits    TYPE string.
    DATA lt_byte    TYPE ty_t_int.
    DATA lv_x1      TYPE x LENGTH 1.
    DATA lv_i       TYPE i.
    TYPES temp3 TYPE STANDARD TABLE OF ty_t_int WITH DEFAULT KEY.
DATA lt_block   TYPE temp3.
    TYPES temp4 TYPE STANDARD TABLE OF ty_t_int WITH DEFAULT KEY.
DATA lt_ecc     TYPE temp4.
    DATA lt_final   TYPE ty_t_int.
    DATA ls_matrix  TYPE ty_s_matrix.
    DATA ls_best    TYPE ty_s_matrix.
    DATA lv_best    TYPE i.

    DATA lv_ecc TYPE string.
    DATA temp17 TYPE string.
    DATA lv_bytes TYPE xstring.
    DATA lv_length TYPE i.
      DATA lv_count LIKE LINE OF lt_count.
        FIELD-SYMBOLS <temp18> LIKE LINE OF lt_data.
        DATA temp19 LIKE sy-tabix.
      DATA temp20 TYPE i.
      DATA lv_count_bits LIKE temp20.
    DATA lv_count_value LIKE lv_length.
    DATA lv_count_text TYPE string.
      DATA temp21 TYPE i.
      DATA lv_byte LIKE temp21.
      DATA lv_byte_text TYPE string.
      DATA lv_value TYPE i.
        DATA temp22 TYPE i.
    DATA lv_pad TYPE i.
    DATA lv_offset TYPE i.
      DATA lv_group LIKE sy-tabix.
        DATA lt_one TYPE ty_t_int.
        FIELD-SYMBOLS <temp23> LIKE LINE OF lt_data.
        DATA temp24 LIKE sy-tabix.
          FIELD-SYMBOLS <temp25> LIKE LINE OF lt_byte.
          DATA temp26 LIKE sy-tabix.
        FIELD-SYMBOLS <temp27> LIKE LINE OF lt_data.
        DATA temp28 LIKE sy-tabix.
        FIELD-SYMBOLS <temp29> LIKE LINE OF lt_total.
        DATA temp30 LIKE sy-tabix.
        FIELD-SYMBOLS <temp12> LIKE LINE OF lt_data.
        DATA temp13 LIKE sy-tabix.
    DATA lv_most TYPE i.
          FIELD-SYMBOLS <temp31> LIKE LINE OF lt_one.
          DATA temp32 LIKE sy-tabix.
    DATA lv_ecc_count TYPE i.
    FIELD-SYMBOLS <temp14> LIKE LINE OF lt_ecc.
    DATA temp15 LIKE sy-tabix.
        FIELD-SYMBOLS <temp33> LIKE LINE OF lt_one.
        DATA temp34 LIKE sy-tabix.
    DATA lv_bit_count TYPE i.
    DATA lv_bit_index TYPE i.
    DATA lv_right TYPE z2ui5_cl_utk_pdf_barcode=>ty_s_matrix-size.
      DATA lv_vert TYPE i.
          DATA lv_x TYPE z2ui5_cl_utk_pdf_barcode=>ty_s_matrix-size.
          DATA temp35 TYPE i.
          DATA lv_y LIKE temp35.
          FIELD-SYMBOLS <temp36> LIKE LINE OF ls_matrix-t_fixed.
          DATA temp37 LIKE sy-tabix.
            FIELD-SYMBOLS <temp38> LIKE LINE OF lt_final.
            DATA temp39 LIKE sy-tabix.
            DATA lv_dark TYPE abap_bool.
            DATA temp7 TYPE xsdboolean.
    DATA lv_mask TYPE i.
        DATA ls_try LIKE ls_matrix.
            DATA lv_index TYPE i.
            FIELD-SYMBOLS <temp40> LIKE LINE OF ls_try-t_fixed.
            DATA temp41 LIKE sy-tabix.
              FIELD-SYMBOLS <temp42> LIKE LINE OF ls_try-t_module.
              DATA temp43 LIKE sy-tabix.
              FIELD-SYMBOLS <temp16> LIKE LINE OF ls_try-t_module.
              DATA temp18 LIKE sy-tabix.
        DATA lv_penalty TYPE i.
    lv_ecc = to_upper( condense( ecc ) ).
    IF lv_ecc <> `L` AND lv_ecc <> `M` AND lv_ecc <> `Q` AND lv_ecc <> `H`.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |PDF: { ecc } is no error correction of a QR code (L, M, Q, H)|.
    ENDIF.

    " the text as bytes of UTF-8
    temp17 = val.
    lv_bytes = z2ui5_cl_utk_util_context=>conv_get_xstring_by_string( temp17 ).
    lv_length = xstrlen( lv_bytes ).

    " the smallest version the byte mode fits into
    lv_version = 1.
    DO.
      IF lv_version > 40.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = |PDF: the text is too long for a QR code ({ lv_length } bytes)|.
      ENDIF.
      qr_blocks( EXPORTING version = lv_version
                           ecc     = lv_ecc
                 IMPORTING t_count = lt_count
                           t_total = lt_total
                           t_data  = lt_data ).
      lv_capacity = 0.
      LOOP AT lt_count INTO lv_count.
        temp19 = sy-tabix.
        READ TABLE lt_data INDEX sy-tabix ASSIGNING <temp18>.
        sy-tabix = temp19.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_capacity = lv_capacity + lv_count * <temp18>.
      ENDLOOP.
      IF lv_version <= 9.
        temp20 = 8.
      ELSE.
        temp20 = 16.
      ENDIF.
      lv_count_bits = temp20.
      IF 4 + lv_count_bits + lv_length * 8 <= lv_capacity * 8.
        EXIT.
      ENDIF.
      lv_version = lv_version + 1.
    ENDDO.

    " mode byte, the count, the bytes, at most four bits of terminator
    lv_bits = `0100`.
    lv_count_value = lv_length.
    DO lv_count_bits TIMES.
      lv_count_text = |{ lv_count_value MOD 2 }{ lv_count_text }|.
      lv_count_value = lv_count_value DIV 2.
    ENDDO.
    lv_bits = lv_bits && lv_count_text.
    lv_i = 0.
    WHILE lv_i < lv_length.
      lv_x1 = lv_bytes+lv_i(1).
      temp21 = lv_x1.
      lv_byte = temp21.
      CLEAR lv_byte_text.
      DO 8 TIMES.
        lv_byte_text = |{ lv_byte MOD 2 }{ lv_byte_text }|.
        lv_byte = lv_byte DIV 2.
      ENDDO.
      lv_bits = lv_bits && lv_byte_text.
      lv_i = lv_i + 1.
    ENDWHILE.
    DO 4 TIMES.
      IF strlen( lv_bits ) < lv_capacity * 8.
        lv_bits = lv_bits && `0`.
      ENDIF.
    ENDDO.
    WHILE strlen( lv_bits ) MOD 8 <> 0.
      lv_bits = lv_bits && `0`.
    ENDWHILE.
    lv_i = 0.
    WHILE lv_i < strlen( lv_bits ).
      lv_value = 0.
      DO 8 TIMES.
        IF substring( val = lv_bits off = lv_i + sy-index - 1 len = 1 ) = `1`.
          temp22 = 1.
        ELSE.
          temp22 = 0.
        ENDIF.
        lv_value = lv_value * 2 + temp22.
      ENDDO.
      INSERT lv_value INTO TABLE lt_byte.
      lv_i = lv_i + 8.
    ENDWHILE.
    " the rest of the room: EC and 11 by turns, EC first
    lv_pad = 236.
    WHILE lines( lt_byte ) < lv_capacity.
      INSERT lv_pad INTO TABLE lt_byte.
      lv_pad = 253 - lv_pad.
    ENDWHILE.
    " the bytes in blocks, each with its error correction
    lv_offset = 0.
    LOOP AT lt_count INTO lv_count.
      lv_group = sy-tabix.
      DO lv_count TIMES.
        CLEAR lt_one.
        temp24 = sy-tabix.
        READ TABLE lt_data INDEX lv_group ASSIGNING <temp23>.
        sy-tabix = temp24.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        DO <temp23> TIMES.
          temp26 = sy-tabix.
          READ TABLE lt_byte INDEX lv_offset + sy-index ASSIGNING <temp25>.
          sy-tabix = temp26.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          INSERT <temp25> INTO TABLE lt_one.
        ENDDO.
        temp28 = sy-tabix.
        READ TABLE lt_data INDEX lv_group ASSIGNING <temp27>.
        sy-tabix = temp28.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_offset = lv_offset + <temp27>.
        INSERT lt_one INTO TABLE lt_block.
        temp30 = sy-tabix.
        READ TABLE lt_total INDEX lv_group ASSIGNING <temp29>.
        sy-tabix = temp30.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        temp13 = sy-tabix.
        READ TABLE lt_data INDEX lv_group ASSIGNING <temp12>.
        sy-tabix = temp13.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        INSERT reed_solomon( data  = lt_one
                             count = <temp29> - <temp12>
                             poly  = 285
                             first = 0 ) INTO TABLE lt_ecc.
      ENDDO.
    ENDLOOP.

    " interleaved: the first byte of every block, then the second, ...
    lv_most = 0.
    LOOP AT lt_block INTO lt_one.
      lv_most = nmax( val1 = lv_most
                      val2 = lines( lt_one ) ).
    ENDLOOP.
    lv_i = 1.
    WHILE lv_i <= lv_most.
      LOOP AT lt_block INTO lt_one.
        IF lv_i <= lines( lt_one ).
          temp32 = sy-tabix.
          READ TABLE lt_one INDEX lv_i ASSIGNING <temp31>.
          sy-tabix = temp32.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          INSERT <temp31> INTO TABLE lt_final.
        ENDIF.
      ENDLOOP.
      lv_i = lv_i + 1.
    ENDWHILE.
    lv_i = 1.
    temp15 = sy-tabix.
    READ TABLE lt_ecc INDEX 1 ASSIGNING <temp14>.
    sy-tabix = temp15.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_ecc_count = lines( <temp14> ).
    WHILE lv_i <= lv_ecc_count.
      LOOP AT lt_ecc INTO lt_one.
        temp34 = sy-tabix.
        READ TABLE lt_one INDEX lv_i ASSIGNING <temp33>.
        sy-tabix = temp34.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        INSERT <temp33> INTO TABLE lt_final.
      ENDLOOP.
      lv_i = lv_i + 1.
    ENDWHILE.

    " the matrix: the function patterns, then the bits from the bottom
    " right, two columns at a time, up and down by turns
    ls_matrix-size = lv_version * 4 + 17.
    DO ls_matrix-size * ls_matrix-size TIMES.
      INSERT 0 INTO TABLE ls_matrix-t_module.
      INSERT 0 INTO TABLE ls_matrix-t_fixed.
    ENDDO.
    qr_function( EXPORTING version = lv_version
                 CHANGING  matrix  = ls_matrix ).

    lv_bit_count = lines( lt_final ) * 8.
    lv_bit_index = 0.
    lv_right = ls_matrix-size - 1.
    WHILE lv_right >= 1.
      IF lv_right = 6.
        lv_right = 5.
      ENDIF.
      lv_vert = 0.
      WHILE lv_vert < ls_matrix-size.
        DO 2 TIMES.
          lv_x = lv_right - sy-index + 1.
          IF ( lv_right + 1 ) MOD 4 < 2.
            temp35 = ls_matrix-size - 1 - lv_vert.
          ELSE.
            temp35 = lv_vert.
          ENDIF.
          lv_y = temp35.
          temp37 = sy-tabix.
          READ TABLE ls_matrix-t_fixed INDEX lv_y * ls_matrix-size + lv_x + 1 ASSIGNING <temp36>.
          sy-tabix = temp37.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          IF <temp36> = 0 AND lv_bit_index < lv_bit_count.
            temp39 = sy-tabix.
            READ TABLE lt_final INDEX lv_bit_index DIV 8 + 1 ASSIGNING <temp38>.
            sy-tabix = temp39.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            lv_value = <temp38>.
            temp7 = boolc( ( lv_value DIV ipow( base = 2 exp = 7 - lv_bit_index MOD 8 ) ) MOD 2 = 1 ).
            lv_dark = temp7.
            set( EXPORTING x      = lv_x
                           y      = lv_y
                           val    = lv_dark
                           fixed  = abap_false
                 CHANGING  matrix = ls_matrix ).
            lv_bit_index = lv_bit_index + 1.
          ENDIF.
        ENDDO.
        lv_vert = lv_vert + 1.
      ENDWHILE.
      lv_right = lv_right - 2.
    ENDWHILE.

    " the mask asked for, or the one with the least penalty
    lv_best = -1.
    lv_mask = 0.
    WHILE lv_mask < 8.
      IF mask < 0 OR mask = lv_mask.
        ls_try = ls_matrix.
        lv_y = 0.
        WHILE lv_y < ls_try-size.
          lv_x = 0.
          WHILE lv_x < ls_try-size.
            lv_index = lv_y * ls_try-size + lv_x + 1.
            temp41 = sy-tabix.
            READ TABLE ls_try-t_fixed INDEX lv_index ASSIGNING <temp40>.
            sy-tabix = temp41.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            IF <temp40> = 0 AND qr_masked( x    = lv_x
                                                             y    = lv_y
                                                             mask = lv_mask ) = abap_true.
              temp43 = sy-tabix.
              READ TABLE ls_try-t_module INDEX lv_index ASSIGNING <temp42>.
              sy-tabix = temp43.
              IF sy-subrc <> 0.
                ASSERT 1 = 0.
              ENDIF.
              temp18 = sy-tabix.
              READ TABLE ls_try-t_module INDEX lv_index ASSIGNING <temp16>.
              sy-tabix = temp18.
              IF sy-subrc <> 0.
                ASSERT 1 = 0.
              ENDIF.
              <temp42> = 1 - <temp16>.
            ENDIF.
            lv_x = lv_x + 1.
          ENDWHILE.
          lv_y = lv_y + 1.
        ENDWHILE.
        qr_format( EXPORTING ecc    = lv_ecc
                             mask   = lv_mask
                   CHANGING  matrix = ls_try ).
        lv_penalty = qr_penalty( ls_try ).
        IF lv_best < 0 OR lv_penalty < lv_best.
          lv_best = lv_penalty.
          ls_best = ls_try.
        ENDIF.
      ENDIF.
      lv_mask = lv_mask + 1.
    ENDWHILE.

    result = rows_of( ls_best ).

  ENDMETHOD.

  METHOD datamatrix.

    TYPES:
      BEGIN OF ty_s_size,
        size    TYPE i,
        data    TYPE i,
        ecc     TYPE i,
        regions TYPE i,
        blocks  TYPE i,
      END OF ty_s_size.

    TYPES temp5 TYPE STANDARD TABLE OF ty_s_size WITH DEFAULT KEY.
DATA lt_size     TYPE temp5.
    DATA ls_size     TYPE ty_s_size.
    DATA lt_word     TYPE ty_t_int.
    DATA lv_pos      TYPE i.
    DATA lt_final    TYPE ty_t_int.
    DATA lv_i        TYPE i.
    DATA lv_row      TYPE string.

    " square symbols: size, data and error correction codewords, data
    " regions along a side, interleaved blocks
    DATA temp44 LIKE lt_size.
    DATA temp45 LIKE LINE OF temp44.
    DATA temp46 TYPE string.
    DATA lt_cp TYPE z2ui5_cl_utk_util_context=>ty_t_codepoint.
      DATA lv_cp LIKE LINE OF lt_cp.
      FIELD-SYMBOLS <temp19> LIKE LINE OF lt_cp.
      DATA temp20 LIKE sy-tabix.
        DATA lv_next LIKE LINE OF lt_cp.
        FIELD-SYMBOLS <temp21> LIKE LINE OF lt_cp.
        DATA temp22 LIKE sy-tabix.
          DATA temp47 LIKE LINE OF lt_word.
        DATA temp48 LIKE LINE OF lt_word.
        DATA temp49 LIKE LINE OF lt_word.
      DATA lv_pad TYPE i.
    TYPES temp6 TYPE STANDARD TABLE OF ty_t_int WITH DEFAULT KEY.
DATA lt_block TYPE temp6.
    DATA lt_one TYPE ty_t_int.
      DATA temp50 TYPE ty_t_int.
    DATA lv_word LIKE LINE OF lt_word.
      FIELD-SYMBOLS <block> TYPE z2ui5_cl_utk_pdf_barcode=>ty_t_int.
    DATA lv_per_block TYPE ty_s_size-ecc.
      DATA lv_block LIKE sy-tabix.
      DATA lt_ecc TYPE z2ui5_cl_utk_pdf_barcode=>ty_t_int.
      DATA lv_ecc LIKE LINE OF lt_ecc.
        FIELD-SYMBOLS <temp51> LIKE LINE OF lt_final.
        DATA temp52 LIKE sy-tabix.
    DATA lv_region TYPE ty_s_size-size.
    DATA lv_inner TYPE ty_s_size-size.
    DATA lt_module TYPE z2ui5_cl_utk_pdf_barcode=>ty_t_int.
    DATA lv_y TYPE i.
      DATA lv_ry TYPE i.
      DATA lv_x TYPE i.
        DATA lv_rx TYPE i.
          DATA temp53 TYPE string.
          DATA temp54 TYPE string.
          FIELD-SYMBOLS <temp55> LIKE LINE OF lt_module.
          DATA temp56 LIKE sy-tabix.
    CLEAR temp44.
    temp45-size = 10.
    temp45-data = 3.
    temp45-ecc = 5.
    temp45-regions = 1.
    temp45-blocks = 1.
    INSERT temp45 INTO TABLE temp44.
    temp45-size = 12.
    temp45-data = 5.
    temp45-ecc = 7.
    temp45-regions = 1.
    temp45-blocks = 1.
    INSERT temp45 INTO TABLE temp44.
    temp45-size = 14.
    temp45-data = 8.
    temp45-ecc = 10.
    temp45-regions = 1.
    temp45-blocks = 1.
    INSERT temp45 INTO TABLE temp44.
    temp45-size = 16.
    temp45-data = 12.
    temp45-ecc = 12.
    temp45-regions = 1.
    temp45-blocks = 1.
    INSERT temp45 INTO TABLE temp44.
    temp45-size = 18.
    temp45-data = 18.
    temp45-ecc = 14.
    temp45-regions = 1.
    temp45-blocks = 1.
    INSERT temp45 INTO TABLE temp44.
    temp45-size = 20.
    temp45-data = 22.
    temp45-ecc = 18.
    temp45-regions = 1.
    temp45-blocks = 1.
    INSERT temp45 INTO TABLE temp44.
    temp45-size = 22.
    temp45-data = 30.
    temp45-ecc = 20.
    temp45-regions = 1.
    temp45-blocks = 1.
    INSERT temp45 INTO TABLE temp44.
    temp45-size = 24.
    temp45-data = 36.
    temp45-ecc = 24.
    temp45-regions = 1.
    temp45-blocks = 1.
    INSERT temp45 INTO TABLE temp44.
    temp45-size = 26.
    temp45-data = 44.
    temp45-ecc = 28.
    temp45-regions = 1.
    temp45-blocks = 1.
    INSERT temp45 INTO TABLE temp44.
    temp45-size = 32.
    temp45-data = 62.
    temp45-ecc = 36.
    temp45-regions = 2.
    temp45-blocks = 1.
    INSERT temp45 INTO TABLE temp44.
    temp45-size = 36.
    temp45-data = 86.
    temp45-ecc = 42.
    temp45-regions = 2.
    temp45-blocks = 1.
    INSERT temp45 INTO TABLE temp44.
    temp45-size = 40.
    temp45-data = 114.
    temp45-ecc = 48.
    temp45-regions = 2.
    temp45-blocks = 1.
    INSERT temp45 INTO TABLE temp44.
    temp45-size = 44.
    temp45-data = 144.
    temp45-ecc = 56.
    temp45-regions = 2.
    temp45-blocks = 1.
    INSERT temp45 INTO TABLE temp44.
    temp45-size = 48.
    temp45-data = 174.
    temp45-ecc = 68.
    temp45-regions = 2.
    temp45-blocks = 1.
    INSERT temp45 INTO TABLE temp44.
    temp45-size = 52.
    temp45-data = 204.
    temp45-ecc = 84.
    temp45-regions = 2.
    temp45-blocks = 2.
    INSERT temp45 INTO TABLE temp44.
    temp45-size = 64.
    temp45-data = 280.
    temp45-ecc = 112.
    temp45-regions = 4.
    temp45-blocks = 2.
    INSERT temp45 INTO TABLE temp44.
    temp45-size = 72.
    temp45-data = 368.
    temp45-ecc = 144.
    temp45-regions = 4.
    temp45-blocks = 4.
    INSERT temp45 INTO TABLE temp44.
    temp45-size = 80.
    temp45-data = 456.
    temp45-ecc = 192.
    temp45-regions = 4.
    temp45-blocks = 4.
    INSERT temp45 INTO TABLE temp44.
    temp45-size = 88.
    temp45-data = 576.
    temp45-ecc = 224.
    temp45-regions = 4.
    temp45-blocks = 4.
    INSERT temp45 INTO TABLE temp44.
    temp45-size = 96.
    temp45-data = 696.
    temp45-ecc = 272.
    temp45-regions = 4.
    temp45-blocks = 4.
    INSERT temp45 INTO TABLE temp44.
    temp45-size = 104.
    temp45-data = 816.
    temp45-ecc = 336.
    temp45-regions = 4.
    temp45-blocks = 6.
    INSERT temp45 INTO TABLE temp44.
    temp45-size = 120.
    temp45-data = 1050.
    temp45-ecc = 408.
    temp45-regions = 6.
    temp45-blocks = 6.
    INSERT temp45 INTO TABLE temp44.
    temp45-size = 132.
    temp45-data = 1304.
    temp45-ecc = 496.
    temp45-regions = 6.
    temp45-blocks = 8.
    INSERT temp45 INTO TABLE temp44.
    temp45-size = 144.
    temp45-data = 1558.
    temp45-ecc = 620.
    temp45-regions = 6.
    temp45-blocks = 10.
    INSERT temp45 INTO TABLE temp44.
    lt_size = temp44.

    " ASCII encodation: two digits in one codeword, a character above 127
    " after an upper shift
    temp46 = val.
    lt_cp = z2ui5_cl_utk_util_context=>c_get_codepoints( temp46 ).
    WHILE lv_pos < lines( lt_cp ).
      temp20 = sy-tabix.
      READ TABLE lt_cp INDEX lv_pos + 1 ASSIGNING <temp19>.
      sy-tabix = temp20.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_cp = <temp19>.
      IF lv_cp >= 48 AND lv_cp <= 57 AND lv_pos + 1 < lines( lt_cp ).
        temp22 = sy-tabix.
        READ TABLE lt_cp INDEX lv_pos + 2 ASSIGNING <temp21>.
        sy-tabix = temp22.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_next = <temp21>.
        IF lv_next >= 48 AND lv_next <= 57.
          temp47 = 130 + ( lv_cp - 48 ) * 10 + lv_next - 48.
          INSERT temp47 INTO TABLE lt_word.
          lv_pos = lv_pos + 2.
          CONTINUE.
        ENDIF.
      ENDIF.
      IF lv_cp > 255.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = `PDF: a Data Matrix takes characters up to U+00FF`.
      ELSEIF lv_cp > 127.
        INSERT 235 INTO TABLE lt_word.
        temp48 = lv_cp - 127.
        INSERT temp48 INTO TABLE lt_word.
      ELSE.
        temp49 = lv_cp + 1.
        INSERT temp49 INTO TABLE lt_word.
      ENDIF.
      lv_pos = lv_pos + 1.
    ENDWHILE.

    " the smallest size it fits into
    LOOP AT lt_size INTO ls_size.
      IF ls_size-data >= lines( lt_word ).
        EXIT.
      ENDIF.
    ENDLOOP.
    IF ls_size-data < lines( lt_word ).
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `PDF: the text is too long for a Data Matrix`.
    ENDIF.

    " the padding: 129, then values that look random (253-state)
    IF lines( lt_word ) < ls_size-data.
      INSERT 129 INTO TABLE lt_word.
    ENDIF.
    WHILE lines( lt_word ) < ls_size-data.
      lv_pad = 129 + ( 149 * ( lines( lt_word ) + 1 ) ) MOD 253 + 1.
      IF lv_pad > 254.
        lv_pad = lv_pad - 254.
      ENDIF.
      INSERT lv_pad INTO TABLE lt_word.
    ENDWHILE.

    " error correction per block; codeword i goes to block i mod blocks
    DO ls_size-blocks TIMES.
      CLEAR temp50.
      INSERT temp50 INTO TABLE lt_block.
    ENDDO.
    LOOP AT lt_word INTO lv_word.
      READ TABLE lt_block INDEX ( sy-tabix - 1 ) MOD ls_size-blocks + 1 ASSIGNING <block>.
      INSERT lv_word INTO TABLE <block>.
    ENDLOOP.
    lt_final = lt_word.
    DO ls_size-ecc TIMES.
      INSERT 0 INTO TABLE lt_final.
    ENDDO.
    lv_per_block = ls_size-ecc DIV ls_size-blocks.
    LOOP AT lt_block INTO lt_one.
      lv_block = sy-tabix.
      lt_ecc = reed_solomon( data  = lt_one
                                   count = lv_per_block
                                   poly  = 301
                                   first = 1 ).
      LOOP AT lt_ecc INTO lv_ecc.
        temp52 = sy-tabix.
        READ TABLE lt_final INDEX ls_size-data + ( sy-tabix - 1 ) * ls_size-blocks + lv_block ASSIGNING <temp51>.
        sy-tabix = temp52.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        <temp51> = lv_ecc.
      ENDLOOP.
    ENDLOOP.

    " the codewords placed in the data regions as one matrix, then the
    " regions with their finder patterns
    lv_region = ( ls_size-size - 2 * ls_size-regions ) DIV ls_size-regions.
    lv_inner = lv_region * ls_size-regions.
    lt_module = dm_place( rows      = lv_inner
                                cols      = lv_inner
                                codewords = lt_final ).

    lv_y = 0.
    WHILE lv_y < ls_size-size.
      CLEAR lv_row.
      lv_ry = lv_y MOD ( lv_region + 2 ).
      lv_x = 0.
      WHILE lv_x < ls_size-size.
        lv_rx = lv_x MOD ( lv_region + 2 ).
        IF lv_ry = lv_region + 1.
          " the bottom edge of a region: solid
          lv_row = lv_row && `1`.
        ELSEIF lv_rx = 0.
          " the left edge: solid
          lv_row = lv_row && `1`.
        ELSEIF lv_ry = 0.
          " the top edge: dark and light by turns
          IF lv_rx MOD 2 = 0.
            temp53 = `1`.
          ELSE.
            temp53 = `0`.
          ENDIF.
          lv_row = lv_row && temp53.
        ELSEIF lv_rx = lv_region + 1.
          " the right edge: dark and light by turns
          IF lv_ry MOD 2 = 1.
            temp54 = `1`.
          ELSE.
            temp54 = `0`.
          ENDIF.
          lv_row = lv_row && temp54.
        ELSE.
          lv_i = ( ( lv_y DIV ( lv_region + 2 ) ) * lv_region + lv_ry - 1 ) * lv_inner
                 + ( lv_x DIV ( lv_region + 2 ) ) * lv_region + lv_rx - 1.
          temp56 = sy-tabix.
          READ TABLE lt_module INDEX lv_i + 1 ASSIGNING <temp55>.
          sy-tabix = temp56.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lv_row = lv_row && |{ <temp55> }|.
        ENDIF.
        lv_x = lv_x + 1.
      ENDWHILE.
      INSERT lv_row INTO TABLE result.
      lv_y = lv_y + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD modules.

    DATA lv_type TYPE string.
    lv_type = to_upper( condense( type ) ).
    IF lv_type = cs_type-code128.
      INSERT code128( val ) INTO TABLE result.
    ELSEIF lv_type = cs_type-ean13.
      INSERT ean13( val ) INTO TABLE result.
    ELSEIF lv_type = cs_type-qr.
      result = qr( val ).
    ELSEIF lv_type = cs_type-datamatrix.
      result = datamatrix( val ).
    ELSE.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |PDF: { type } is no barcode type (CODE128, EAN13, QR, DATAMATRIX)|.
    ENDIF.

  ENDMETHOD.

  METHOD xor.

    DATA lv_a TYPE x LENGTH 4.
    DATA lv_b TYPE x LENGTH 4.
    DATA lv_c TYPE x LENGTH 4.

    lv_a = a.
    lv_b = b.
    lv_c = lv_a BIT-XOR lv_b.
    result = lv_c.

  ENDMETHOD.

  METHOD gf_tables.

    DATA lv_value TYPE i VALUE 1.
      FIELD-SYMBOLS <temp57> LIKE LINE OF log.
      DATA temp58 LIKE sy-tabix.

    CLEAR exp.
    CLEAR log.
    DO 256 TIMES.
      INSERT 0 INTO TABLE log.
    ENDDO.
    DO 255 TIMES.
      INSERT lv_value INTO TABLE exp.
      temp58 = sy-tabix.
      READ TABLE log INDEX lv_value + 1 ASSIGNING <temp57>.
      sy-tabix = temp58.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      <temp57> = sy-index - 1.
      lv_value = lv_value * 2.
      IF lv_value >= 256.
        lv_value = xor( a = lv_value
                        b = poly ).
      ENDIF.
    ENDDO.

  ENDMETHOD.

  METHOD reed_solomon.

    DATA lt_exp       TYPE ty_t_int.
    DATA lt_log       TYPE ty_t_int.
    DATA lt_generator TYPE ty_t_int.
    DATA lt_next      TYPE ty_t_int.
    DATA lv_factor    TYPE i.
    DATA lv_term      TYPE i.
    DATA lv_index     TYPE i.
      DATA lv_root LIKE LINE OF lt_exp.
      FIELD-SYMBOLS <temp23> LIKE LINE OF lt_exp.
      DATA temp24 LIKE sy-tabix.
      DATA lv_coefficient LIKE LINE OF lt_generator.
          FIELD-SYMBOLS <temp59> LIKE LINE OF lt_exp.
          DATA temp60 LIKE sy-tabix.
          FIELD-SYMBOLS <temp25> LIKE LINE OF lt_log.
          DATA temp26 LIKE sy-tabix.
          FIELD-SYMBOLS <temp1> LIKE LINE OF lt_log.
          DATA temp2 LIKE sy-tabix.
          FIELD-SYMBOLS <temp61> LIKE LINE OF lt_next.
          DATA temp62 LIKE sy-tabix.
          FIELD-SYMBOLS <temp27> LIKE LINE OF lt_next.
          DATA temp28 LIKE sy-tabix.
    DATA lv_byte LIKE LINE OF data.
      FIELD-SYMBOLS <temp63> LIKE LINE OF result.
      DATA temp64 LIKE sy-tabix.
        FIELD-SYMBOLS <temp65> LIKE LINE OF lt_generator.
        DATA temp66 LIKE sy-tabix.
          FIELD-SYMBOLS <temp67> LIKE LINE OF lt_exp.
          DATA temp68 LIKE sy-tabix.
          FIELD-SYMBOLS <temp29> LIKE LINE OF lt_log.
          DATA temp30 LIKE sy-tabix.
          FIELD-SYMBOLS <temp3> LIKE LINE OF lt_log.
          DATA temp4 LIKE sy-tabix.
          FIELD-SYMBOLS <temp69> LIKE LINE OF result.
          DATA temp70 LIKE sy-tabix.
          FIELD-SYMBOLS <temp31> LIKE LINE OF result.
          DATA temp32 LIKE sy-tabix.

    gf_tables( EXPORTING poly = poly
               IMPORTING exp  = lt_exp
                         log  = lt_log ).

    " the generator: the product of (x - a^i), highest power first
    INSERT 1 INTO TABLE lt_generator.
    DO count TIMES.
      temp24 = sy-tabix.
      READ TABLE lt_exp INDEX ( first + sy-index - 1 ) MOD 255 + 1 ASSIGNING <temp23>.
      sy-tabix = temp24.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_root = <temp23>.
      CLEAR lt_next.
      LOOP AT lt_generator INTO lv_coefficient.
        INSERT lv_coefficient INTO TABLE lt_next.
      ENDLOOP.
      INSERT 0 INTO TABLE lt_next.
      LOOP AT lt_generator INTO lv_coefficient.
        lv_index = sy-tabix + 1.
        IF lv_coefficient <> 0.
          temp60 = sy-tabix.
          temp26 = sy-tabix.
          READ TABLE lt_log INDEX lv_coefficient + 1 ASSIGNING <temp25>.
          sy-tabix = temp26.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          temp2 = sy-tabix.
          READ TABLE lt_log INDEX lv_root + 1 ASSIGNING <temp1>.
          sy-tabix = temp2.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          READ TABLE lt_exp INDEX ( <temp25> + <temp1> ) MOD 255 + 1 ASSIGNING <temp59>.
          sy-tabix = temp60.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lv_term = <temp59>.
          temp62 = sy-tabix.
          READ TABLE lt_next INDEX lv_index ASSIGNING <temp61>.
          sy-tabix = temp62.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          temp28 = sy-tabix.
          READ TABLE lt_next INDEX lv_index ASSIGNING <temp27>.
          sy-tabix = temp28.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp61> = xor( a = <temp27>
                                     b = lv_term ).
        ENDIF.
      ENDLOOP.
      lt_generator = lt_next.
    ENDDO.

    " the remainder of the data times x^count, divided by the generator
    DO count TIMES.
      INSERT 0 INTO TABLE result.
    ENDDO.
    LOOP AT data INTO lv_byte.
      temp64 = sy-tabix.
      READ TABLE result INDEX 1 ASSIGNING <temp63>.
      sy-tabix = temp64.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_factor = xor( a = lv_byte
                       b = <temp63> ).
      DELETE result INDEX 1.
      INSERT 0 INTO TABLE result.
      IF lv_factor = 0.
        CONTINUE.
      ENDIF.
      lv_index = 0.
      WHILE lv_index < count.
        temp66 = sy-tabix.
        READ TABLE lt_generator INDEX lv_index + 2 ASSIGNING <temp65>.
        sy-tabix = temp66.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_coefficient = <temp65>.
        IF lv_coefficient <> 0.
          temp68 = sy-tabix.
          temp30 = sy-tabix.
          READ TABLE lt_log INDEX lv_coefficient + 1 ASSIGNING <temp29>.
          sy-tabix = temp30.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          temp4 = sy-tabix.
          READ TABLE lt_log INDEX lv_factor + 1 ASSIGNING <temp3>.
          sy-tabix = temp4.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          READ TABLE lt_exp INDEX ( <temp29> + <temp3> ) MOD 255 + 1 ASSIGNING <temp67>.
          sy-tabix = temp68.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lv_term = <temp67>.
          temp70 = sy-tabix.
          READ TABLE result INDEX lv_index + 1 ASSIGNING <temp69>.
          sy-tabix = temp70.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          temp32 = sy-tabix.
          READ TABLE result INDEX lv_index + 1 ASSIGNING <temp31>.
          sy-tabix = temp32.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp69> = xor( a = <temp31>
                                        b = lv_term ).
        ENDIF.
        lv_index = lv_index + 1.
      ENDWHILE.
    ENDLOOP.

  ENDMETHOD.

  METHOD rows_of.

    DATA lv_row TYPE string.
    DATA lv_y   TYPE i.
    DATA lv_x   TYPE i.
        FIELD-SYMBOLS <temp71> LIKE LINE OF matrix-t_module.
        DATA temp72 LIKE sy-tabix.

    WHILE lv_y < matrix-size.
      CLEAR lv_row.
      lv_x = 0.
      WHILE lv_x < matrix-size.
        temp72 = sy-tabix.
        READ TABLE matrix-t_module INDEX lv_y * matrix-size + lv_x + 1 ASSIGNING <temp71>.
        sy-tabix = temp72.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_row = lv_row && |{ <temp71> }|.
        lv_x = lv_x + 1.
      ENDWHILE.
      INSERT lv_row INTO TABLE result.
      lv_y = lv_y + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD set.

    DATA lv_index TYPE i.
    FIELD-SYMBOLS <temp73> LIKE LINE OF matrix-t_module.
    DATA temp74 LIKE sy-tabix.
    DATA temp33 TYPE i.
      FIELD-SYMBOLS <temp75> LIKE LINE OF matrix-t_fixed.
      DATA temp76 LIKE sy-tabix.
    lv_index = y * matrix-size + x + 1.
    temp74 = sy-tabix.
    READ TABLE matrix-t_module INDEX lv_index ASSIGNING <temp73>.
    sy-tabix = temp74.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    IF val = abap_true.
      temp33 = 1.
    ELSE.
      temp33 = 0.
    ENDIF.
    <temp73> = temp33.
    IF fixed = abap_true.
      temp76 = sy-tabix.
      READ TABLE matrix-t_fixed INDEX lv_index ASSIGNING <temp75>.
      sy-tabix = temp76.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      <temp75> = 1.
    ENDIF.

  ENDMETHOD.

  METHOD qr_blocks.

    DATA lv_table TYPE string.
    TYPES temp7 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_entry TYPE temp7.
    DATA lv_key TYPE string.
    DATA lv_entry LIKE LINE OF lt_entry.
      TYPES temp8 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_group TYPE temp8.
      DATA lv_group LIKE LINE OF lt_group.
        DATA lv_count TYPE string.
        DATA lv_total TYPE string.
        DATA lv_data TYPE string.
        DATA temp77 LIKE LINE OF t_count.
        DATA temp78 LIKE LINE OF t_total.
        DATA temp79 LIKE LINE OF t_data.

    CLEAR t_count.
    CLEAR t_total.
    CLEAR t_data.
    lv_table = `1L:1,26,19 1M:1,26,16 1Q:1,26,13 1H:1,26,9 2L:1,44,34 2M:1,44,28 2Q:1,44,22 2H:1,44,16 3L:` &&
      `1,70,55 3M:1,70,44 3Q:2,35,17 3H:2,35,13 4L:1,100,80 4M:2,50,32 4Q:2,50,24 4H:4,25,9 5L:1,` &&
      `134,108 5M:2,67,43 5Q:2,33,15;2,34,16 5H:2,33,11;2,34,12 6L:2,86,68 6M:4,43,27 6Q:4,43,19 ` &&
      `6H:4,43,15 7L:2,98,78 7M:4,49,31 7Q:2,32,14;4,33,15 7H:4,39,13;1,40,14 8L:2,121,97 8M:2,60` &&
      `,38;2,61,39 8Q:4,40,18;2,41,19 8H:4,40,14;2,41,15 9L:2,146,116 9M:3,58,36;2,59,37 9Q:4,36,` &&
      `16;4,37,17 9H:4,36,12;4,37,13 10L:2,86,68;2,87,69 10M:4,69,43;1,70,44 10Q:6,43,19;2,44,20 ` &&
      `10H:6,43,15;2,44,16 11L:4,101,81 11M:1,80,50;4,81,51 11Q:4,50,22;4,51,23 11H:3,36,12;8,37,` &&
      `13 12L:2,116,92;2,117,93 12M:6,58,36;2,59,37 12Q:4,46,20;6,47,21 12H:7,42,14;4,43,15 13L:4` &&
      `,133,107 13M:8,59,37;1,60,38 13Q:8,44,20;4,45,21 13H:12,33,11;4,34,12 14L:3,145,115;1,146,` &&
      `116 14M:4,64,40;5,65,41 14Q:11,36,16;5,37,17 14H:11,36,12;5,37,13 15L:5,109,87;1,110,88 15` &&
      `M:5,65,41;5,66,42 15Q:5,54,24;7,55,25 15H:11,36,12;7,37,13 16L:5,122,98;1,123,99 16M:7,73,` &&
      `45;3,74,46 16Q:15,43,19;2,44,20 16H:3,45,15;13,46,16 17L:1,135,107;5,136,108 17M:10,74,46;` &&
      `1,75,47 17Q:1,50,22;15,51,23 17H:2,42,14;17,43,15 18L:5,150,120;1,151,121 18M:9,69,43;4,70` &&
      `,44 18Q:17,50,22;1,51,23 18H:2,42,14;19,43,15 19L:3,141,113;4,142,114 19M:3,70,44;11,71,45` &&
      ` 19Q:17,47,21;4,48,22 19H:9,39,13;16,40,14 20L:3,135,107;5,136,108 20M:3,67,41;13,68,42 20` &&
      `Q:15,54,24;5,55,25 20H:15,43,15;10,44,16 21L:4,144,116;4,145,117 21M:17,68,42 21Q:17,50,22` &&
      `;6,51,23 21H:19,46,16;6,47,17 22L:2,139,111;7,140,112 22M:17,74,46 22Q:7,54,24;16,55,25 22` &&
      `H:34,37,13 23L:4,151,121;5,152,122 23M:4,75,47;14,76,48 23Q:11,54,24;14,55,25 23H:16,45,15` &&
      `;14,46,16 24L:6,147,117;4,148,118 24M:6,73,45;14,74,46 24Q:11,54,24;16,55,25 24H:30,46,16;` &&
      `2,47,17 25L:8,132,106;4,133,107 25M:8,75,47;13,76,48 25Q:7,54,24;22,55,25 25H:22,45,15;13,` &&
      `46,16 26L:10,142,114;2,143,115 26M:19,74,46;4,75,47 26Q:28,50,22;6,51,23 26H:33,46,16;4,47` &&
      `,17 27L:8,152,122;4,153,123 27M:22,73,45;3,74,46 27Q:8,53,23;26,54,24 27H:12,45,15;28,46,1` &&
      `6 28L:3,147,117;10,148,118 28M:3,73,45;23,74,46 28Q:4,54,24;31,55,25 28H:11,45,15;31,46,16` &&
      ` 29L:7,146,116;7,147,117 29M:21,73,45;7,74,46 29Q:1,53,23;37,54,24 29H:19,45,15;26,46,16 3` &&
      `0L:5,145,115;10,146,116 30M:19,75,47;10,76,48 30Q:15,54,24;25,55,25 30H:23,45,15;25,46,16 ` &&
      `31L:13,145,115;3,146,116 31M:2,74,46;29,75,47 31Q:42,54,24;1,55,25 31H:23,45,15;28,46,16 3` &&
      `2L:17,145,115 32M:10,74,46;23,75,47 32Q:10,54,24;35,55,25 32H:19,45,15;35,46,16 33L:17,145` &&
      `,115;1,146,116 33M:14,74,46;21,75,47 33Q:29,54,24;19,55,25 33H:11,45,15;46,46,16 34L:13,14` &&
      `5,115;6,146,116 34M:14,74,46;23,75,47 34Q:44,54,24;7,55,25 34H:59,46,16;1,47,17 35L:12,151` &&
      `,121;7,152,122 35M:12,75,47;26,76,48 35Q:39,54,24;14,55,25 35H:22,45,15;41,46,16 36L:6,151` &&
      `,121;14,152,122 36M:6,75,47;34,76,48 36Q:46,54,24;10,55,25 36H:2,45,15;64,46,16 37L:17,152` &&
      `,122;4,153,123 37M:29,74,46;14,75,47 37Q:49,54,24;10,55,25 37H:24,45,15;46,46,16 38L:4,152` &&
      `,122;18,153,123 38M:13,74,46;32,75,47 38Q:48,54,24;14,55,25 38H:42,45,15;32,46,16 39L:20,1` &&
      `47,117;4,148,118 39M:40,75,47;7,76,48 39Q:43,54,24;22,55,25 39H:10,45,15;67,46,16 40L:19,1` &&
      `48,118;6,149,119 40M:18,75,47;31,76,48 40Q:34,54,24;34,55,25 40H:20,45,15;61,46,16`.
    SPLIT lv_table AT ` ` INTO TABLE lt_entry.
    lv_key = |{ version }{ ecc }:|.
    LOOP AT lt_entry INTO lv_entry.
      IF strlen( lv_entry ) <= strlen( lv_key ) OR substring( val = lv_entry
                                                             len = strlen( lv_key ) ) <> lv_key.
        CONTINUE.
      ENDIF.
      SPLIT substring( val = lv_entry
                       off = strlen( lv_key ) ) AT `;` INTO TABLE lt_group.
      LOOP AT lt_group INTO lv_group.
        SPLIT lv_group AT `,` INTO lv_count lv_total lv_data.
        temp77 = lv_count.
        INSERT temp77 INTO TABLE t_count.
        temp78 = lv_total.
        INSERT temp78 INTO TABLE t_total.
        temp79 = lv_data.
        INSERT temp79 INTO TABLE t_data.
      ENDLOOP.
      RETURN.
    ENDLOOP.

  ENDMETHOD.

  METHOD qr_function.

    DATA lv_i     TYPE i.
    DATA lv_dx    TYPE i.
    DATA lv_dy    TYPE i.
    DATA lv_dist  TYPE i.
    DATA lv_x     TYPE i.
    DATA lv_y     TYPE i.
    DATA lv_table TYPE string.
    DATA lv_rem   TYPE i.
    DATA lv_bits  TYPE i.

    DATA lv_size LIKE matrix-size.
      DATA temp8 TYPE xsdboolean.
      DATA temp11 TYPE xsdboolean.
    DATA temp80 TYPE ty_t_int.
    DATA temp34 LIKE LINE OF temp80.
    DATA temp35 LIKE LINE OF temp80.
    DATA lt_center LIKE temp80.
          FIELD-SYMBOLS <temp82> LIKE LINE OF lt_center.
          DATA temp83 LIKE sy-tabix.
          FIELD-SYMBOLS <temp84> LIKE LINE OF lt_center.
          DATA temp85 LIKE sy-tabix.
            DATA temp12 TYPE xsdboolean.
      TYPES temp9 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_version TYPE temp9.
      TYPES temp10 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_position TYPE temp10.
      FIELD-SYMBOLS <temp36> LIKE LINE OF lt_version.
      DATA temp37 LIKE sy-tabix.
      DATA lv_count TYPE i.
      DATA lv_row_text LIKE LINE OF lt_position.
        DATA lv_row_index LIKE sy-tabix.
        DATA lv_col_text LIKE LINE OF lt_position.
          DATA lv_col_index LIKE sy-tabix.
              DATA temp86 TYPE i.
              DATA temp38 TYPE i.
              DATA temp13 TYPE xsdboolean.
        DATA lv_bit TYPE abap_bool.
        DATA temp14 TYPE xsdboolean.
    lv_size = matrix-size.

    " the timing patterns
    lv_i = 0.
    WHILE lv_i < lv_size.
      temp8 = boolc( lv_i MOD 2 = 0 ).
      set( EXPORTING x = 6
                     y = lv_i
                     val = temp8
           CHANGING matrix = matrix ).
      temp11 = boolc( lv_i MOD 2 = 0 ).
      set( EXPORTING x = lv_i
                     y = 6
                     val = temp11
           CHANGING matrix = matrix ).
      lv_i = lv_i + 1.
    ENDWHILE.

    " the three finder patterns with their separators
    CLEAR temp80.
    INSERT 3 INTO TABLE temp80.
    INSERT 3 INTO TABLE temp80.
    temp34 = lv_size - 4.
    INSERT temp34 INTO TABLE temp80.
    INSERT 3 INTO TABLE temp80.
    INSERT 3 INTO TABLE temp80.
    temp35 = lv_size - 4.
    INSERT temp35 INTO TABLE temp80.
    lt_center = temp80.
    lv_i = 1.
    WHILE lv_i < 6.
      lv_dy = -4.
      WHILE lv_dy <= 4.
        lv_dx = -4.
        WHILE lv_dx <= 4.
          lv_dist = nmax( val1 = abs( lv_dx )
                          val2 = abs( lv_dy ) ).
          temp83 = sy-tabix.
          READ TABLE lt_center INDEX lv_i ASSIGNING <temp82>.
          sy-tabix = temp83.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lv_x = <temp82> + lv_dx.
          temp85 = sy-tabix.
          READ TABLE lt_center INDEX lv_i + 1 ASSIGNING <temp84>.
          sy-tabix = temp85.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lv_y = <temp84> + lv_dy.
          IF lv_x >= 0 AND lv_x < lv_size AND lv_y >= 0 AND lv_y < lv_size.
            temp12 = boolc( lv_dist <> 2 AND lv_dist <> 4 ).
            set( EXPORTING x = lv_x
                           y = lv_y
                           val = temp12
                 CHANGING matrix = matrix ).
          ENDIF.
          lv_dx = lv_dx + 1.
        ENDWHILE.
        lv_dy = lv_dy + 1.
      ENDWHILE.
      lv_i = lv_i + 2.
    ENDWHILE.

    " the alignment patterns, not over the finder patterns
    IF version >= 2.
      lv_table = `6,18 6,22 6,26 6,30 6,34 6,22,38 6,24,42 6,26,46 6,28,50 6,30,54 6,32,58 6,34,62 6,26,46,6` &&
      `6 6,26,48,70 6,26,50,74 6,30,54,78 6,30,56,82 6,30,58,86 6,34,62,90 6,28,50,72,94 6,26,50,` &&
      `74,98 6,30,54,78,102 6,28,54,80,106 6,32,58,84,110 6,30,58,86,114 6,34,62,90,118 6,26,50,7` &&
      `4,98,122 6,30,54,78,102,126 6,26,52,78,104,130 6,30,56,82,108,134 6,34,60,86,112,138 6,30,` &&
      `58,86,114,142 6,34,62,90,118,146 6,30,54,78,102,126,150 6,24,50,76,102,128,154 6,28,54,80,` &&
      `106,132,158 6,32,58,84,110,136,162 6,26,54,82,110,138,166 6,30,58,86,114,142,170`.
      SPLIT lv_table AT ` ` INTO TABLE lt_version.
      temp37 = sy-tabix.
      READ TABLE lt_version INDEX version - 1 ASSIGNING <temp36>.
      sy-tabix = temp37.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      SPLIT <temp36> AT `,` INTO TABLE lt_position.
      lv_count = lines( lt_position ).
      LOOP AT lt_position INTO lv_row_text.
        lv_row_index = sy-tabix.
        LOOP AT lt_position INTO lv_col_text.
          lv_col_index = sy-tabix.
          IF ( lv_row_index = 1 AND lv_col_index = 1 ) OR ( lv_row_index = 1 AND lv_col_index = lv_count )
              OR ( lv_row_index = lv_count AND lv_col_index = 1 ).
            CONTINUE.
          ENDIF.
          lv_dy = -2.
          WHILE lv_dy <= 2.
            lv_dx = -2.
            WHILE lv_dx <= 2.
              temp86 = lv_col_text.
              temp38 = lv_row_text.
              temp13 = boolc( nmax( val1 = abs( lv_dx ) val2 = abs( lv_dy ) ) <> 1 ).
              set( EXPORTING x = temp86 + lv_dx
                             y = temp38 + lv_dy
                             val = temp13
                   CHANGING matrix = matrix ).
              lv_dx = lv_dx + 1.
            ENDWHILE.
            lv_dy = lv_dy + 1.
          ENDWHILE.
        ENDLOOP.
      ENDLOOP.
    ENDIF.

    " the room of the format information, and the dark module
    qr_format( EXPORTING ecc    = `M`
                         mask   = 0
               CHANGING  matrix = matrix ).

    " the version information from version 7 on: 6 bits and 12 of BCH code
    IF version >= 7.
      lv_rem = version.
      DO 12 TIMES.
        lv_rem = xor( a = lv_rem * 2
                      b = ( lv_rem DIV 2048 ) * 7973 ).
      ENDDO.
      lv_bits = version * 4096 + lv_rem.
      lv_i = 0.
      WHILE lv_i < 18.
        temp14 = boolc( ( lv_bits DIV ipow( base = 2 exp = lv_i ) ) MOD 2 = 1 ).
        lv_bit = temp14.
        set( EXPORTING x = lv_size - 11 + lv_i MOD 3
                       y = lv_i DIV 3
                       val = lv_bit
             CHANGING matrix = matrix ).
        set( EXPORTING x = lv_i DIV 3
                       y = lv_size - 11 + lv_i MOD 3
                       val = lv_bit
             CHANGING matrix = matrix ).
        lv_i = lv_i + 1.
      ENDWHILE.
    ENDIF.

  ENDMETHOD.

  METHOD qr_format.

    DATA lv_rem  TYPE i.
    DATA lv_bits TYPE i.
    DATA lv_i    TYPE i.
    DATA lv_bit  TYPE abap_bool.

    DATA lv_size LIKE matrix-size.
    DATA temp87 TYPE i.
    DATA lv_data LIKE temp87.
      DATA temp15 TYPE xsdboolean.
    lv_size = matrix-size.

    " 2 bits of the error correction, 3 of the mask, 10 of BCH code
    IF ecc = `L`.
      temp87 = 1.
    ELSEIF ecc = `M`.
      temp87 = 0.
    ELSEIF ecc = `Q`.
      temp87 = 3.
    ELSE.
      temp87 = 2.
    ENDIF.
    lv_data = temp87.
    lv_data = lv_data * 8 + mask.
    lv_rem = lv_data.
    DO 10 TIMES.
      lv_rem = xor( a = lv_rem * 2
                    b = ( lv_rem DIV 512 ) * 1335 ).
    ENDDO.
    lv_bits = xor( a = lv_data * 1024 + lv_rem
                   b = 21522 ).

    WHILE lv_i < 15.
      temp15 = boolc( ( lv_bits DIV ipow( base = 2 exp = lv_i ) ) MOD 2 = 1 ).
      lv_bit = temp15.
      " beside the finder pattern at the top left
      IF lv_i <= 5.
        set( EXPORTING x = 8 y = lv_i val = lv_bit CHANGING matrix = matrix ).
      ELSEIF lv_i = 6.
        set( EXPORTING x = 8 y = 7 val = lv_bit CHANGING matrix = matrix ).
      ELSEIF lv_i = 7.
        set( EXPORTING x = 8 y = 8 val = lv_bit CHANGING matrix = matrix ).
      ELSEIF lv_i = 8.
        set( EXPORTING x = 7 y = 8 val = lv_bit CHANGING matrix = matrix ).
      ELSE.
        set( EXPORTING x = 14 - lv_i y = 8 val = lv_bit CHANGING matrix = matrix ).
      ENDIF.
      " beside the two others
      IF lv_i < 8.
        set( EXPORTING x = lv_size - 1 - lv_i y = 8 val = lv_bit CHANGING matrix = matrix ).
      ELSE.
        set( EXPORTING x = 8 y = lv_size - 15 + lv_i val = lv_bit CHANGING matrix = matrix ).
      ENDIF.
      lv_i = lv_i + 1.
    ENDWHILE.
    set( EXPORTING x = 8 y = lv_size - 8 val = abap_true CHANGING matrix = matrix ).

  ENDMETHOD.

  METHOD qr_masked.
        DATA temp16 TYPE xsdboolean.
        DATA temp17 TYPE xsdboolean.
        DATA temp18 TYPE xsdboolean.
        DATA temp19 TYPE xsdboolean.
        DATA temp20 TYPE xsdboolean.
        DATA temp21 TYPE xsdboolean.
        DATA temp22 TYPE xsdboolean.
        DATA temp23 TYPE xsdboolean.

    CASE mask.
      WHEN 0.
        temp16 = boolc( ( x + y ) MOD 2 = 0 ).
        result = temp16.
      WHEN 1.
        temp17 = boolc( y MOD 2 = 0 ).
        result = temp17.
      WHEN 2.
        temp18 = boolc( x MOD 3 = 0 ).
        result = temp18.
      WHEN 3.
        temp19 = boolc( ( x + y ) MOD 3 = 0 ).
        result = temp19.
      WHEN 4.
        temp20 = boolc( ( x DIV 3 + y DIV 2 ) MOD 2 = 0 ).
        result = temp20.
      WHEN 5.
        temp21 = boolc( ( x * y ) MOD 2 + ( x * y ) MOD 3 = 0 ).
        result = temp21.
      WHEN 6.
        temp22 = boolc( ( ( x * y ) MOD 2 + ( x * y ) MOD 3 ) MOD 2 = 0 ).
        result = temp22.
      WHEN 7.
        temp23 = boolc( ( ( x + y ) MOD 2 + ( x * y ) MOD 3 ) MOD 2 = 0 ).
        result = temp23.
    ENDCASE.

  ENDMETHOD.

  METHOD qr_penalty.

    DATA lv_size TYPE i.
    DATA lv_a    TYPE i.
    DATA lv_b    TYPE i.
    DATA lv_run  TYPE i.
    DATA lv_last TYPE i.
    DATA lv_dark TYPE i.
    DATA lv_line TYPE string.
      DATA lv_dir LIKE sy-index.
          DATA temp88 TYPE i.
            FIELD-SYMBOLS <temp39> LIKE LINE OF matrix-t_module.
            DATA temp40 LIKE sy-tabix.
            FIELD-SYMBOLS <temp41> LIKE LINE OF matrix-t_module.
            DATA temp42 LIKE sy-tabix.
          DATA lv_module LIKE temp88.
        FIELD-SYMBOLS <temp89> LIKE LINE OF matrix-t_module.
        DATA temp90 LIKE sy-tabix.
        FIELD-SYMBOLS <temp91> LIKE LINE OF matrix-t_module.
        DATA temp92 LIKE sy-tabix.
        FIELD-SYMBOLS <temp43> LIKE LINE OF matrix-t_module.
        DATA temp44 LIKE sy-tabix.
        FIELD-SYMBOLS <temp5> LIKE LINE OF matrix-t_module.
        DATA temp6 LIKE sy-tabix.
    DATA lv_total TYPE i.

    lv_size = matrix-size.

    " rule 1 and 3, along the rows (lv_dir 1) and the columns (2)
    DO 2 TIMES.
      lv_dir = sy-index.
      lv_a = 0.
      WHILE lv_a < lv_size.
        lv_run = 0.
        lv_last = -1.
        CLEAR lv_line.
        lv_b = 0.
        WHILE lv_b < lv_size.
          IF lv_dir = 1.
            temp40 = sy-tabix.
            READ TABLE matrix-t_module INDEX lv_a * lv_size + lv_b + 1 ASSIGNING <temp39>.
            sy-tabix = temp40.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            temp88 = <temp39>.
          ELSE.
            temp42 = sy-tabix.
            READ TABLE matrix-t_module INDEX lv_b * lv_size + lv_a + 1 ASSIGNING <temp41>.
            sy-tabix = temp42.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            temp88 = <temp41>.
          ENDIF.
          lv_module = temp88.
          lv_line = lv_line && |{ lv_module }|.
          IF lv_module = lv_last.
            lv_run = lv_run + 1.
            IF lv_run = 5.
              result = result + 3.
            ELSEIF lv_run > 5.
              result = result + 1.
            ENDIF.
          ELSE.
            lv_run = 1.
            lv_last = lv_module.
          ENDIF.
          lv_b = lv_b + 1.
        ENDWHILE.
        " a finder pattern like 1011101 with four light modules on a side,
        " the quiet zone counting as light
        lv_line = |0000{ lv_line }0000|.
        result = result + 40 * count( val = lv_line
                                      sub = `00001011101` ).
        result = result + 40 * count( val = lv_line
                                      sub = `10111010000` ).
        lv_a = lv_a + 1.
      ENDWHILE.
    ENDDO.

    " rule 2: blocks of 2 x 2 of one colour
    lv_a = 0.
    WHILE lv_a < lv_size - 1.
      lv_b = 0.
      WHILE lv_b < lv_size - 1.
        temp90 = sy-tabix.
        READ TABLE matrix-t_module INDEX lv_a * lv_size + lv_b + 1 ASSIGNING <temp89>.
        sy-tabix = temp90.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_module = <temp89>.
        temp92 = sy-tabix.
        READ TABLE matrix-t_module INDEX lv_a * lv_size + lv_b + 2 ASSIGNING <temp91>.
        sy-tabix = temp92.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        IF lv_module = <temp91>.
          temp44 = sy-tabix.
          READ TABLE matrix-t_module INDEX ( lv_a + 1 ) * lv_size + lv_b + 1 ASSIGNING <temp43>.
          sy-tabix = temp44.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
        ENDIF.
        IF lv_module = <temp91> AND lv_module = <temp43>.
          temp6 = sy-tabix.
          READ TABLE matrix-t_module INDEX ( lv_a + 1 ) * lv_size + lv_b + 2 ASSIGNING <temp5>.
          sy-tabix = temp6.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
        ENDIF.
        IF lv_module = <temp91>
            AND lv_module = <temp43>
            AND lv_module = <temp5>.
          result = result + 3.
        ENDIF.
        lv_b = lv_b + 1.
      ENDWHILE.
      lv_a = lv_a + 1.
    ENDWHILE.

    " rule 4: the share of dark modules, away from half of them
    LOOP AT matrix-t_module INTO lv_module.
      lv_dark = lv_dark + lv_module.
    ENDLOOP.
    lv_total = lv_size * lv_size.
    result = result + abs( lv_dark * 2 - lv_total ) * 10 DIV lv_total * 10.

  ENDMETHOD.

  METHOD dm_module.

    DATA lv_row TYPE i.
    DATA lv_col TYPE i.
    DATA lv_value TYPE i.
      FIELD-SYMBOLS <temp93> LIKE LINE OF codewords.
      DATA temp94 LIKE sy-tabix.
    DATA lv_dark TYPE i.
    FIELD-SYMBOLS <temp95> LIKE LINE OF modules.
    DATA temp96 LIKE sy-tabix.
    DATA temp45 TYPE i.

    lv_row = row.
    lv_col = col.
    IF lv_row < 0.
      lv_row = lv_row + rows.
      lv_col = lv_col + 4 - ( rows + 4 ) MOD 8.
    ENDIF.
    IF lv_col < 0.
      lv_col = lv_col + cols.
      lv_row = lv_row + 4 - ( cols + 4 ) MOD 8.
    ENDIF.
    " 2 for a light module that is placed, 1 for a dark one
    lv_value = 0.
    IF codeword <= lines( codewords ).
      temp94 = sy-tabix.
      READ TABLE codewords INDEX codeword ASSIGNING <temp93>.
      sy-tabix = temp94.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_value = <temp93>.
    ENDIF.
    lv_dark = ( lv_value DIV ipow( base = 2
                                         exp  = 8 - bit ) ) MOD 2.
    temp96 = sy-tabix.
    READ TABLE modules INDEX lv_row * cols + lv_col + 1 ASSIGNING <temp95>.
    sy-tabix = temp96.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    IF lv_dark = 1.
      temp45 = 1.
    ELSE.
      temp45 = 2.
    ENDIF.
    <temp95> = temp45.

  ENDMETHOD.

  METHOD dm_place.

    DATA lv_pos TYPE i VALUE 1.
    DATA lv_row TYPE i VALUE 4.
    DATA lv_col TYPE i.
        FIELD-SYMBOLS <temp97> LIKE LINE OF result.
        DATA temp98 LIKE sy-tabix.
        FIELD-SYMBOLS <temp99> LIKE LINE OF result.
        DATA temp100 LIKE sy-tabix.
    FIELD-SYMBOLS <temp101> LIKE LINE OF result.
    DATA temp102 LIKE sy-tabix.
      FIELD-SYMBOLS <temp103> LIKE LINE OF result.
      DATA temp104 LIKE sy-tabix.
      FIELD-SYMBOLS <temp105> LIKE LINE OF result.
      DATA temp106 LIKE sy-tabix.
    FIELD-SYMBOLS <module> LIKE LINE OF result.

    DO rows * cols TIMES.
      INSERT 0 INTO TABLE result.
    ENDDO.

    DO.
      " the four corner cases
      IF lv_row = rows AND lv_col = 0.
        dm_module( EXPORTING row = rows - 1 col = 0 codeword = lv_pos bit = 1 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        dm_module( EXPORTING row = rows - 1 col = 1 codeword = lv_pos bit = 2 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        dm_module( EXPORTING row = rows - 1 col = 2 codeword = lv_pos bit = 3 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        dm_module( EXPORTING row = 0 col = cols - 2 codeword = lv_pos bit = 4 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        dm_module( EXPORTING row = 0 col = cols - 1 codeword = lv_pos bit = 5 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        dm_module( EXPORTING row = 1 col = cols - 1 codeword = lv_pos bit = 6 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        dm_module( EXPORTING row = 2 col = cols - 1 codeword = lv_pos bit = 7 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        dm_module( EXPORTING row = 3 col = cols - 1 codeword = lv_pos bit = 8 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        lv_pos = lv_pos + 1.
      ENDIF.
      IF lv_row = rows - 2 AND lv_col = 0 AND cols MOD 4 <> 0.
        dm_module( EXPORTING row = rows - 3 col = 0 codeword = lv_pos bit = 1 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        dm_module( EXPORTING row = rows - 2 col = 0 codeword = lv_pos bit = 2 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        dm_module( EXPORTING row = rows - 1 col = 0 codeword = lv_pos bit = 3 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        dm_module( EXPORTING row = 0 col = cols - 4 codeword = lv_pos bit = 4 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        dm_module( EXPORTING row = 0 col = cols - 3 codeword = lv_pos bit = 5 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        dm_module( EXPORTING row = 0 col = cols - 2 codeword = lv_pos bit = 6 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        dm_module( EXPORTING row = 0 col = cols - 1 codeword = lv_pos bit = 7 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        dm_module( EXPORTING row = 1 col = cols - 1 codeword = lv_pos bit = 8 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        lv_pos = lv_pos + 1.
      ENDIF.
      IF lv_row = rows - 2 AND lv_col = 0 AND cols MOD 8 = 4.
        dm_module( EXPORTING row = rows - 3 col = 0 codeword = lv_pos bit = 1 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        dm_module( EXPORTING row = rows - 2 col = 0 codeword = lv_pos bit = 2 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        dm_module( EXPORTING row = rows - 1 col = 0 codeword = lv_pos bit = 3 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        dm_module( EXPORTING row = 0 col = cols - 2 codeword = lv_pos bit = 4 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        dm_module( EXPORTING row = 0 col = cols - 1 codeword = lv_pos bit = 5 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        dm_module( EXPORTING row = 1 col = cols - 1 codeword = lv_pos bit = 6 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        dm_module( EXPORTING row = 2 col = cols - 1 codeword = lv_pos bit = 7 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        dm_module( EXPORTING row = 3 col = cols - 1 codeword = lv_pos bit = 8 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        lv_pos = lv_pos + 1.
      ENDIF.
      IF lv_row = rows + 4 AND lv_col = 2 AND cols MOD 8 = 0.
        dm_module( EXPORTING row = rows - 1 col = 0 codeword = lv_pos bit = 1 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        dm_module( EXPORTING row = rows - 1 col = cols - 1 codeword = lv_pos bit = 2 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        dm_module( EXPORTING row = 0 col = cols - 3 codeword = lv_pos bit = 3 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        dm_module( EXPORTING row = 0 col = cols - 2 codeword = lv_pos bit = 4 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        dm_module( EXPORTING row = 0 col = cols - 1 codeword = lv_pos bit = 5 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        dm_module( EXPORTING row = 1 col = cols - 3 codeword = lv_pos bit = 6 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        dm_module( EXPORTING row = 1 col = cols - 2 codeword = lv_pos bit = 7 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        dm_module( EXPORTING row = 1 col = cols - 1 codeword = lv_pos bit = 8 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
        lv_pos = lv_pos + 1.
      ENDIF.

      " up and to the right
      DO.
        IF lv_row < rows AND lv_col >= 0.
          temp98 = sy-tabix.
          READ TABLE result INDEX lv_row * cols + lv_col + 1 ASSIGNING <temp97>.
          sy-tabix = temp98.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
        ENDIF.
        IF lv_row < rows AND lv_col >= 0 AND <temp97> = 0.
          dm_module( EXPORTING row = lv_row - 2 col = lv_col - 2 codeword = lv_pos bit = 1 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
          dm_module( EXPORTING row = lv_row - 2 col = lv_col - 1 codeword = lv_pos bit = 2 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
          dm_module( EXPORTING row = lv_row - 1 col = lv_col - 2 codeword = lv_pos bit = 3 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
          dm_module( EXPORTING row = lv_row - 1 col = lv_col - 1 codeword = lv_pos bit = 4 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
          dm_module( EXPORTING row = lv_row - 1 col = lv_col codeword = lv_pos bit = 5 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
          dm_module( EXPORTING row = lv_row col = lv_col - 2 codeword = lv_pos bit = 6 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
          dm_module( EXPORTING row = lv_row col = lv_col - 1 codeword = lv_pos bit = 7 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
          dm_module( EXPORTING row = lv_row col = lv_col codeword = lv_pos bit = 8 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
          lv_pos = lv_pos + 1.
        ENDIF.
        lv_row = lv_row - 2.
        lv_col = lv_col + 2.
        IF lv_row < 0 OR lv_col >= cols.
          EXIT.
        ENDIF.
      ENDDO.
      lv_row = lv_row + 1.
      lv_col = lv_col + 3.

      " down and to the left
      DO.
        IF lv_row >= 0 AND lv_col < cols.
          temp100 = sy-tabix.
          READ TABLE result INDEX lv_row * cols + lv_col + 1 ASSIGNING <temp99>.
          sy-tabix = temp100.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
        ENDIF.
        IF lv_row >= 0 AND lv_col < cols AND <temp99> = 0.
          dm_module( EXPORTING row = lv_row - 2 col = lv_col - 2 codeword = lv_pos bit = 1 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
          dm_module( EXPORTING row = lv_row - 2 col = lv_col - 1 codeword = lv_pos bit = 2 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
          dm_module( EXPORTING row = lv_row - 1 col = lv_col - 2 codeword = lv_pos bit = 3 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
          dm_module( EXPORTING row = lv_row - 1 col = lv_col - 1 codeword = lv_pos bit = 4 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
          dm_module( EXPORTING row = lv_row - 1 col = lv_col codeword = lv_pos bit = 5 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
          dm_module( EXPORTING row = lv_row col = lv_col - 2 codeword = lv_pos bit = 6 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
          dm_module( EXPORTING row = lv_row col = lv_col - 1 codeword = lv_pos bit = 7 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
          dm_module( EXPORTING row = lv_row col = lv_col codeword = lv_pos bit = 8 rows = rows cols = cols codewords = codewords CHANGING modules = result ).
          lv_pos = lv_pos + 1.
        ENDIF.
        lv_row = lv_row + 2.
        lv_col = lv_col - 2.
        IF lv_row >= rows OR lv_col < 0.
          EXIT.
        ENDIF.
      ENDDO.
      lv_row = lv_row + 3.
      lv_col = lv_col + 1.

      IF lv_row >= rows AND lv_col >= cols.
        EXIT.
      ENDIF.
    ENDDO.

    " a corner that no codeword reached: a fixed pattern
    temp102 = sy-tabix.
    READ TABLE result INDEX rows * cols ASSIGNING <temp101>.
    sy-tabix = temp102.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    IF <temp101> = 0.
      temp104 = sy-tabix.
      READ TABLE result INDEX rows * cols ASSIGNING <temp103>.
      sy-tabix = temp104.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      <temp103> = 1.
      temp106 = sy-tabix.
      READ TABLE result INDEX ( rows - 2 ) * cols + cols - 1 ASSIGNING <temp105>.
      sy-tabix = temp106.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      <temp105> = 1.
    ENDIF.

    " 1 dark, everything else light
    LOOP AT result ASSIGNING <module>.
      IF <module> <> 1.
        <module> = 0.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD draw_symbol.

    DATA lv_module TYPE f.
    DATA lv_x      TYPE f.
    DATA lv_y      TYPE f.
    DATA lv_w      TYPE f.
    DATA lv_h      TYPE f.
    DATA lv_start  TYPE i.
    DATA lv_off    TYPE i.

    DATA lt_row TYPE string_table.
    DATA lv_cols TYPE i.
    FIELD-SYMBOLS <temp46> LIKE LINE OF lt_row.
    DATA temp47 LIKE sy-tabix.
    DATA lv_rows TYPE i.
    DATA lv_height LIKE lv_h.
    DATA lv_row LIKE LINE OF lt_row.
    lt_row = modules( type = type
                            val  = val ).
    IF lt_row IS INITIAL.
      RETURN.
    ENDIF.
    temp47 = sy-tabix.
    READ TABLE lt_row INDEX 1 ASSIGNING <temp46>.
    sy-tabix = temp47.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_cols = strlen( <temp46> ).
    lv_rows = lines( lt_row ).

    lv_w = w.
    lv_h = h.
    page->save( ).
    page->set_fill_color( `000000` ).

    " a linear code fills the box; the modules of a matrix code are square
    lv_module = lv_w / lv_cols.
    lv_height = lv_h.
    IF lv_rows > 1.
      lv_module = nmin( val1 = lv_w / lv_cols
                        val2 = lv_h / lv_rows ).
      lv_height = lv_module.
    ENDIF.

    " a run of dark modules in a row is one rectangle
    LOOP AT lt_row INTO lv_row.
      lv_y = y.
      lv_y = lv_y + ( sy-tabix - 1 ) * lv_height.
      lv_off = 0.
      WHILE lv_off < lv_cols.
        IF lv_row+lv_off(1) = `1`.
          lv_start = lv_off.
          WHILE lv_off < lv_cols AND lv_row+lv_off(1) = `1`.
            lv_off = lv_off + 1.
          ENDWHILE.
          lv_x = x.
          lv_x = lv_x + lv_start * lv_module.
          page->rect( x     = lv_x
                      y     = lv_y
                      w     = ( lv_off - lv_start ) * lv_module
                      h     = lv_height
                      style = `F` ).
        ELSE.
          lv_off = lv_off + 1.
        ENDIF.
      ENDWHILE.
    ENDLOOP.

    page->restore( ).

  ENDMETHOD.

ENDCLASS.
