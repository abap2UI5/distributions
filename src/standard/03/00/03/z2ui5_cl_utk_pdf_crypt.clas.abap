CLASS z2ui5_cl_utk_pdf_crypt DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " The standard security handler of PDF, revision 4 with AES-128
    " (AESV2): a user password to open the file - empty for none - and an
    " owner password for what the permissions forbid. Every string and
    " every stream of an object is encrypted with a key of its own; RC4,
    " AES-128 and the CBC mode are plain ABAP here, MD5 comes from the
    " context class.

    CONSTANTS:
      BEGIN OF cs_permission ##NEEDED,
        print       TYPE i VALUE 4,
        modify      TYPE i VALUE 8,
        copy        TYPE i VALUE 16,
        annotate    TYPE i VALUE 32,
        fill_forms  TYPE i VALUE 256,
        extract     TYPE i VALUE 512,
        assemble    TYPE i VALUE 1024,
        print_high  TYPE i VALUE 2048,
      END OF cs_permission.

    "! @parameter user        | the password that opens the file; empty for none
    "! @parameter owner       | the password that lifts the permissions
    "! @parameter permissions | the sum of cs_permission for what is allowed
    "! @parameter id          | the identifier of the file, 32 hex digits
    METHODS constructor
      IMPORTING
        user        TYPE clike OPTIONAL
        owner       TYPE clike
        permissions TYPE i
        id          TYPE clike.

    "! The encryption dictionary
    METHODS dict
      RETURNING
        VALUE(result) TYPE string.

    "! The bytes of a string or a stream of an object, encrypted: a random
    "! initialisation vector of 16 bytes, then the AES-128-CBC text
    METHODS encrypt
      IMPORTING
        num           TYPE i
        val           TYPE xstring
      RETURNING
        VALUE(result) TYPE xstring.

    "! A dictionary or an array with its strings encrypted, as hex strings
    METHODS encrypt_strings
      IMPORTING
        num           TYPE i
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS rc4
      IMPORTING
        key           TYPE xstring
        val           TYPE xstring
      RETURNING
        VALUE(result) TYPE xstring.

    "! AES-128 of one block of 16 bytes
    CLASS-METHODS aes_block
      IMPORTING
        key           TYPE xstring
        val           TYPE xstring
      RETURNING
        VALUE(result) TYPE xstring.

    "! AES-128 in CBC mode with PKCS#5 padding
    CLASS-METHODS aes_cbc
      IMPORTING
        key           TYPE xstring
        iv            TYPE xstring
        val           TYPE xstring
      RETURNING
        VALUE(result) TYPE xstring.

    "! The bytes of a literal string as PDF writes it, without the brackets
    CLASS-METHODS literal_bytes
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE xstring.

  PROTECTED SECTION.

  PRIVATE SECTION.

    TYPES ty_t_int TYPE STANDARD TABLE OF i WITH DEFAULT KEY.

    DATA mv_key TYPE xstring.
    DATA mv_o   TYPE xstring.
    DATA mv_u   TYPE xstring.
    DATA mv_p   TYPE i.

    " a ^ b for all bytes, the S-box, and doubling in GF(2^8)
    CLASS-DATA gt_xor  TYPE ty_t_int.
    CLASS-DATA gt_sbox TYPE ty_t_int.
    CLASS-DATA gt_mul2 TYPE ty_t_int.

    CLASS-METHODS init.

    CLASS-METHODS xor
      IMPORTING
        a             TYPE i
        b             TYPE i
      RETURNING
        VALUE(result) TYPE i.

    CLASS-METHODS bytes
      IMPORTING
        val           TYPE xstring
      RETURNING
        VALUE(result) TYPE ty_t_int.

    CLASS-METHODS xstring_of
      IMPORTING
        val           TYPE ty_t_int
      RETURNING
        VALUE(result) TYPE xstring.

    "! Bytes after bytes
    CLASS-METHODS join
      IMPORTING
        a             TYPE xstring
        b             TYPE xstring
        c             TYPE xstring OPTIONAL
        d             TYPE xstring OPTIONAL
      RETURNING
        VALUE(result) TYPE xstring.

    CLASS-METHODS md5
      IMPORTING
        val           TYPE xstring
      RETURNING
        VALUE(result) TYPE xstring.

    "! A password, cut or padded to 32 bytes with the padding of the standard
    CLASS-METHODS padded
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE xstring.

    "! An integer as four bytes, the low one first
    CLASS-METHODS le32
      IMPORTING
        val           TYPE i
      RETURNING
        VALUE(result) TYPE xstring.

ENDCLASS.


CLASS z2ui5_cl_utk_pdf_crypt IMPLEMENTATION.

  METHOD init.

    DATA lv_a TYPE x LENGTH 1.
    DATA lv_b TYPE x LENGTH 1.
    DATA lv_c TYPE x LENGTH 1.
    DATA lv_i TYPE i.
    DATA lv_j TYPE i.
    DATA lv_hex TYPE string.
        DATA temp1 LIKE LINE OF gt_xor.
    DATA lv_sbox TYPE xstring.
        FIELD-SYMBOLS <temp2> LIKE LINE OF gt_xor.
        DATA temp3 LIKE sy-tabix.

    IF gt_xor IS NOT INITIAL.
      RETURN.
    ENDIF.
    WHILE lv_i < 256.
      lv_a = lv_i.
      lv_j = 0.
      WHILE lv_j < 256.
        lv_b = lv_j.
        lv_c = lv_a BIT-XOR lv_b.
        temp1 = lv_c.
        INSERT temp1 INTO TABLE gt_xor.
        lv_j = lv_j + 1.
      ENDWHILE.
      lv_i = lv_i + 1.
    ENDWHILE.

    lv_hex = `637C777BF26B6FC53001672BFED7AB76CA82C97DFA5947F0ADD4A2AF9CA472C0B7FD9326363FF7CC34A5E5F171D83115` &&
                `04C723C31896059A071280E2EB27B27509832C1A1B6E5AA0523BD6B329E32F8453D100ED20FCB15B6ACBBE394A4C58CF` &&
                `D0EFAAFB434D338545F9027F503C9FA851A3408F929D38F5BCB6DA2110FFF3D2CD0C13EC5F974417C4A77E3D645D1973` &&
                `60814FDC222A908846EEB814DE5E0BDBE0323A0A4906245CC2D3AC629195E479E7C8376D8DD54EA96C56F4EA657AAE08` &&
                `BA78252E1CA6B4C6E8DD741F4BBD8B8A703EB5664803F60E613557B986C11D9EE1F8981169D98E949B1E87E9CE5528DF` &&
                `8CA1890DBFE6426841992D0FB054BB16`.
    lv_sbox = lv_hex.
    gt_sbox = bytes( lv_sbox ).

    lv_i = 0.
    WHILE lv_i < 256.
      lv_j = lv_i * 2.
      IF lv_j >= 256.
        temp3 = sy-tabix.
        READ TABLE gt_xor INDEX ( lv_j - 256 ) * 256 + 27 + 1 ASSIGNING <temp2>.
        sy-tabix = temp3.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_j = <temp2>.
      ENDIF.
      INSERT lv_j INTO TABLE gt_mul2.
      lv_i = lv_i + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD xor.

    FIELD-SYMBOLS <temp4> LIKE LINE OF gt_xor.
    DATA temp5 LIKE sy-tabix.
    temp5 = sy-tabix.
    READ TABLE gt_xor INDEX a * 256 + b + 1 ASSIGNING <temp4>.
    sy-tabix = temp5.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    result = <temp4>.

  ENDMETHOD.

  METHOD bytes.

    DATA lv_x TYPE x LENGTH 1.

    DATA lv_off TYPE i.
    DATA lv_length TYPE i.
      DATA temp6 LIKE LINE OF result.
    lv_off = 0.
    lv_length = xstrlen( val ).
    WHILE lv_off < lv_length.
      lv_x = val+lv_off(1).
      temp6 = lv_x.
      INSERT temp6 INTO TABLE result.
      lv_off = lv_off + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD xstring_of.

    DATA lv_x  TYPE x LENGTH 1.
    DATA lt_hex TYPE string_table.
    DATA lv_hex TYPE string.

    DATA lv_byte LIKE LINE OF val.
    LOOP AT val INTO lv_byte.
      lv_x = lv_byte.
      lv_hex = lv_x.
      INSERT lv_hex INTO TABLE lt_hex.
    ENDLOOP.
    lv_hex = concat_lines_of( lt_hex ).
    result = lv_hex.

  ENDMETHOD.

  METHOD join.

    DATA lv_a TYPE string.
    DATA lv_b TYPE string.
    DATA lv_c TYPE string.
    DATA lv_d TYPE string.
    DATA lv_hex TYPE string.

    lv_a = a.
    lv_b = b.
    lv_c = c.
    lv_d = d.
    lv_hex = lv_a && lv_b && lv_c && lv_d.
    result = lv_hex.

  ENDMETHOD.

  METHOD md5.

    result = z2ui5_cl_utk_util_context=>hash_calculate_raw( val       = val
                                                           algorithm = `MD5` ).

  ENDMETHOD.

  METHOD le32.

    DATA lv_x TYPE x LENGTH 4.
    DATA lv_hex TYPE string.

    lv_x = val.
    lv_hex = lv_x.
    " big-endian from the conversion, reversed
    result = |{ lv_hex+6(2) }{ lv_hex+4(2) }{ lv_hex+2(2) }{ lv_hex(2) }|.

  ENDMETHOD.

  METHOD padded.

    DATA lv_pad TYPE xstring.
    DATA temp7 TYPE string.
    DATA lv_bytes TYPE xstring.
    DATA lv_rest TYPE i.
      DATA lv_tail TYPE xstring.

    lv_pad = `28BF4E5E4E758A4164004E56FFFA01082E2E00B6D0683E802F0CA9FE6453697A`.
    temp7 = val.
    lv_bytes = z2ui5_cl_utk_util_context=>conv_get_xstring_by_string( temp7 ).
    IF xstrlen( lv_bytes ) > 32.
      lv_bytes = lv_bytes(32).
    ENDIF.
    lv_rest = 32 - xstrlen( lv_bytes ).
    IF lv_rest > 0.
      lv_tail = lv_pad(lv_rest).
      result = join( a = lv_bytes
                     b = lv_tail ).
    ELSE.
      result = lv_bytes.
    ENDIF.

  ENDMETHOD.

  METHOD rc4.

    DATA lt_s TYPE ty_t_int.
    DATA lv_i TYPE i.
    DATA lv_j TYPE i.
    DATA lv_t TYPE i.
    DATA lt_key TYPE z2ui5_cl_utk_pdf_crypt=>ty_t_int.
    DATA lv_length TYPE i.
      FIELD-SYMBOLS <temp8> LIKE LINE OF lt_s.
      DATA temp9 LIKE sy-tabix.
      FIELD-SYMBOLS <temp1> LIKE LINE OF lt_key.
      DATA temp2 LIKE sy-tabix.
      FIELD-SYMBOLS <temp10> LIKE LINE OF lt_s.
      DATA temp11 LIKE sy-tabix.
      FIELD-SYMBOLS <temp12> LIKE LINE OF lt_s.
      DATA temp13 LIKE sy-tabix.
      FIELD-SYMBOLS <temp3> LIKE LINE OF lt_s.
      DATA temp4 LIKE sy-tabix.
      FIELD-SYMBOLS <temp14> LIKE LINE OF lt_s.
      DATA temp15 LIKE sy-tabix.
    DATA lt_data TYPE z2ui5_cl_utk_pdf_crypt=>ty_t_int.
    FIELD-SYMBOLS <byte> LIKE LINE OF lt_data.
      FIELD-SYMBOLS <temp16> LIKE LINE OF lt_s.
      DATA temp17 LIKE sy-tabix.
      FIELD-SYMBOLS <temp18> LIKE LINE OF lt_s.
      DATA temp19 LIKE sy-tabix.
      FIELD-SYMBOLS <temp20> LIKE LINE OF lt_s.
      DATA temp21 LIKE sy-tabix.
      FIELD-SYMBOLS <temp5> LIKE LINE OF lt_s.
      DATA temp6 LIKE sy-tabix.
      FIELD-SYMBOLS <temp22> LIKE LINE OF lt_s.
      DATA temp23 LIKE sy-tabix.
      FIELD-SYMBOLS <temp24> LIKE LINE OF lt_s.
      DATA temp25 LIKE sy-tabix.
      FIELD-SYMBOLS <temp7> LIKE LINE OF lt_s.
      DATA temp8 LIKE sy-tabix.
      FIELD-SYMBOLS <temp2> LIKE LINE OF lt_s.
      DATA temp3 LIKE sy-tabix.

    init( ).
    lt_key = bytes( key ).
    lv_length = lines( lt_key ).
    WHILE lv_i < 256.
      INSERT lv_i INTO TABLE lt_s.
      lv_i = lv_i + 1.
    ENDWHILE.
    lv_i = 0.
    WHILE lv_i < 256.
      temp9 = sy-tabix.
      READ TABLE lt_s INDEX lv_i + 1 ASSIGNING <temp8>.
      sy-tabix = temp9.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      temp2 = sy-tabix.
      READ TABLE lt_key INDEX lv_i MOD lv_length + 1 ASSIGNING <temp1>.
      sy-tabix = temp2.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_j = ( lv_j + <temp8> + <temp1> ) MOD 256.
      temp11 = sy-tabix.
      READ TABLE lt_s INDEX lv_i + 1 ASSIGNING <temp10>.
      sy-tabix = temp11.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_t = <temp10>.
      temp13 = sy-tabix.
      READ TABLE lt_s INDEX lv_i + 1 ASSIGNING <temp12>.
      sy-tabix = temp13.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      temp4 = sy-tabix.
      READ TABLE lt_s INDEX lv_j + 1 ASSIGNING <temp3>.
      sy-tabix = temp4.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      <temp12> = <temp3>.
      temp15 = sy-tabix.
      READ TABLE lt_s INDEX lv_j + 1 ASSIGNING <temp14>.
      sy-tabix = temp15.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      <temp14> = lv_t.
      lv_i = lv_i + 1.
    ENDWHILE.

    lt_data = bytes( val ).
    lv_i = 0.
    lv_j = 0.
    LOOP AT lt_data ASSIGNING <byte>.
      lv_i = ( lv_i + 1 ) MOD 256.
      temp17 = sy-tabix.
      READ TABLE lt_s INDEX lv_i + 1 ASSIGNING <temp16>.
      sy-tabix = temp17.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_j = ( lv_j + <temp16> ) MOD 256.
      temp19 = sy-tabix.
      READ TABLE lt_s INDEX lv_i + 1 ASSIGNING <temp18>.
      sy-tabix = temp19.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_t = <temp18>.
      temp21 = sy-tabix.
      READ TABLE lt_s INDEX lv_i + 1 ASSIGNING <temp20>.
      sy-tabix = temp21.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      temp6 = sy-tabix.
      READ TABLE lt_s INDEX lv_j + 1 ASSIGNING <temp5>.
      sy-tabix = temp6.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      <temp20> = <temp5>.
      temp23 = sy-tabix.
      READ TABLE lt_s INDEX lv_j + 1 ASSIGNING <temp22>.
      sy-tabix = temp23.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      <temp22> = lv_t.
      temp25 = sy-tabix.
      temp8 = sy-tabix.
      READ TABLE lt_s INDEX lv_i + 1 ASSIGNING <temp7>.
      sy-tabix = temp8.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      temp3 = sy-tabix.
      READ TABLE lt_s INDEX lv_j + 1 ASSIGNING <temp2>.
      sy-tabix = temp3.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      READ TABLE lt_s INDEX ( <temp7> + <temp2> ) MOD 256 + 1 ASSIGNING <temp24>.
      sy-tabix = temp25.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      <byte> = xor( a = <byte>
                    b = <temp24> ).
    ENDLOOP.
    result = xstring_of( lt_data ).

  ENDMETHOD.

  METHOD aes_block.

    DATA lt_w     TYPE ty_t_int.
    DATA lt_state TYPE ty_t_int.
    DATA lt_new   TYPE ty_t_int.
    DATA lv_i     TYPE i.
    DATA lv_round TYPE i.
    DATA lv_c     TYPE i.
    DATA lv_r     TYPE i.
    DATA lv_rcon  TYPE i VALUE 1.
      DATA lv_b0 LIKE LINE OF lt_w.
      FIELD-SYMBOLS <temp9> LIKE LINE OF lt_w.
      DATA temp10 LIKE sy-tabix.
      DATA lv_b1 LIKE LINE OF lt_w.
      FIELD-SYMBOLS <temp11> LIKE LINE OF lt_w.
      DATA temp12 LIKE sy-tabix.
      DATA lv_b2 LIKE LINE OF lt_w.
      FIELD-SYMBOLS <temp13> LIKE LINE OF lt_w.
      DATA temp14 LIKE sy-tabix.
      DATA lv_b3 LIKE LINE OF lt_w.
      FIELD-SYMBOLS <temp15> LIKE LINE OF lt_w.
      DATA temp16 LIKE sy-tabix.
        DATA lv_t LIKE lv_b0.
        FIELD-SYMBOLS <temp26> LIKE LINE OF gt_sbox.
        DATA temp27 LIKE sy-tabix.
        FIELD-SYMBOLS <temp28> LIKE LINE OF gt_sbox.
        DATA temp29 LIKE sy-tabix.
        FIELD-SYMBOLS <temp30> LIKE LINE OF gt_sbox.
        DATA temp31 LIKE sy-tabix.
        FIELD-SYMBOLS <temp32> LIKE LINE OF gt_sbox.
        DATA temp33 LIKE sy-tabix.
        FIELD-SYMBOLS <temp34> LIKE LINE OF gt_mul2.
        DATA temp35 LIKE sy-tabix.
      FIELD-SYMBOLS <temp36> LIKE LINE OF lt_w.
      DATA temp37 LIKE sy-tabix.
      FIELD-SYMBOLS <temp38> LIKE LINE OF lt_w.
      DATA temp39 LIKE sy-tabix.
      FIELD-SYMBOLS <temp40> LIKE LINE OF lt_w.
      DATA temp41 LIKE sy-tabix.
      FIELD-SYMBOLS <temp42> LIKE LINE OF lt_w.
      DATA temp43 LIKE sy-tabix.
      FIELD-SYMBOLS <temp44> LIKE LINE OF lt_state.
      DATA temp45 LIKE sy-tabix.
      FIELD-SYMBOLS <temp17> LIKE LINE OF lt_state.
      DATA temp18 LIKE sy-tabix.
      FIELD-SYMBOLS <temp4> LIKE LINE OF lt_w.
      DATA temp5 LIKE sy-tabix.
          FIELD-SYMBOLS <temp46> LIKE LINE OF lt_new.
          DATA temp47 LIKE sy-tabix.
          FIELD-SYMBOLS <temp19> LIKE LINE OF gt_sbox.
          DATA temp20 LIKE sy-tabix.
          FIELD-SYMBOLS <temp6> LIKE LINE OF lt_state.
          DATA temp7 LIKE sy-tabix.
          DATA lv_a0 LIKE LINE OF lt_state.
          FIELD-SYMBOLS <temp21> LIKE LINE OF lt_state.
          DATA temp22 LIKE sy-tabix.
          DATA lv_a1 LIKE LINE OF lt_state.
          FIELD-SYMBOLS <temp23> LIKE LINE OF lt_state.
          DATA temp24 LIKE sy-tabix.
          DATA lv_a2 LIKE LINE OF lt_state.
          FIELD-SYMBOLS <temp25> LIKE LINE OF lt_state.
          DATA temp26 LIKE sy-tabix.
          DATA lv_a3 LIKE LINE OF lt_state.
          FIELD-SYMBOLS <temp27> LIKE LINE OF lt_state.
          DATA temp28 LIKE sy-tabix.
          DATA lv_all TYPE i.
          FIELD-SYMBOLS <temp48> LIKE LINE OF lt_state.
          DATA temp49 LIKE sy-tabix.
          FIELD-SYMBOLS <temp29> LIKE LINE OF gt_mul2.
          DATA temp30 LIKE sy-tabix.
          FIELD-SYMBOLS <temp50> LIKE LINE OF lt_state.
          DATA temp51 LIKE sy-tabix.
          FIELD-SYMBOLS <temp31> LIKE LINE OF gt_mul2.
          DATA temp32 LIKE sy-tabix.
          FIELD-SYMBOLS <temp52> LIKE LINE OF lt_state.
          DATA temp53 LIKE sy-tabix.
          FIELD-SYMBOLS <temp33> LIKE LINE OF gt_mul2.
          DATA temp34 LIKE sy-tabix.
          FIELD-SYMBOLS <temp54> LIKE LINE OF lt_state.
          DATA temp55 LIKE sy-tabix.
          FIELD-SYMBOLS <temp35> LIKE LINE OF gt_mul2.
          DATA temp36 LIKE sy-tabix.
        FIELD-SYMBOLS <temp56> LIKE LINE OF lt_state.
        DATA temp57 LIKE sy-tabix.
        FIELD-SYMBOLS <temp37> LIKE LINE OF lt_state.
        DATA temp38 LIKE sy-tabix.
        FIELD-SYMBOLS <temp8> LIKE LINE OF lt_w.
        DATA temp9 LIKE sy-tabix.

    init( ).

    " the key schedule: 44 words of 4 bytes, here 176 bytes
    lt_w = bytes( key ).
    lv_i = 4.
    WHILE lv_i < 44.
      temp10 = sy-tabix.
      READ TABLE lt_w INDEX ( lv_i - 1 ) * 4 + 1 ASSIGNING <temp9>.
      sy-tabix = temp10.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_b0 = <temp9>.
      temp12 = sy-tabix.
      READ TABLE lt_w INDEX ( lv_i - 1 ) * 4 + 2 ASSIGNING <temp11>.
      sy-tabix = temp12.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_b1 = <temp11>.
      temp14 = sy-tabix.
      READ TABLE lt_w INDEX ( lv_i - 1 ) * 4 + 3 ASSIGNING <temp13>.
      sy-tabix = temp14.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_b2 = <temp13>.
      temp16 = sy-tabix.
      READ TABLE lt_w INDEX ( lv_i - 1 ) * 4 + 4 ASSIGNING <temp15>.
      sy-tabix = temp16.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_b3 = <temp15>.
      IF lv_i MOD 4 = 0.
        " rotate, substitute, the round constant
        lv_t = lv_b0.
        temp27 = sy-tabix.
        READ TABLE gt_sbox INDEX lv_b1 + 1 ASSIGNING <temp26>.
        sy-tabix = temp27.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_b0 = xor( a = <temp26>
                     b = lv_rcon ).
        temp29 = sy-tabix.
        READ TABLE gt_sbox INDEX lv_b2 + 1 ASSIGNING <temp28>.
        sy-tabix = temp29.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_b1 = <temp28>.
        temp31 = sy-tabix.
        READ TABLE gt_sbox INDEX lv_b3 + 1 ASSIGNING <temp30>.
        sy-tabix = temp31.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_b2 = <temp30>.
        temp33 = sy-tabix.
        READ TABLE gt_sbox INDEX lv_t + 1 ASSIGNING <temp32>.
        sy-tabix = temp33.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_b3 = <temp32>.
        temp35 = sy-tabix.
        READ TABLE gt_mul2 INDEX lv_rcon + 1 ASSIGNING <temp34>.
        sy-tabix = temp35.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_rcon = <temp34>.
      ENDIF.
      temp37 = sy-tabix.
      READ TABLE lt_w INDEX ( lv_i - 4 ) * 4 + 1 ASSIGNING <temp36>.
      sy-tabix = temp37.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      INSERT xor( a = <temp36> b = lv_b0 ) INTO TABLE lt_w.
      temp39 = sy-tabix.
      READ TABLE lt_w INDEX ( lv_i - 4 ) * 4 + 2 ASSIGNING <temp38>.
      sy-tabix = temp39.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      INSERT xor( a = <temp38> b = lv_b1 ) INTO TABLE lt_w.
      temp41 = sy-tabix.
      READ TABLE lt_w INDEX ( lv_i - 4 ) * 4 + 3 ASSIGNING <temp40>.
      sy-tabix = temp41.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      INSERT xor( a = <temp40> b = lv_b2 ) INTO TABLE lt_w.
      temp43 = sy-tabix.
      READ TABLE lt_w INDEX ( lv_i - 4 ) * 4 + 4 ASSIGNING <temp42>.
      sy-tabix = temp43.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      INSERT xor( a = <temp42> b = lv_b3 ) INTO TABLE lt_w.
      lv_i = lv_i + 1.
    ENDWHILE.

    " the state is the block, column by column; the first round key
    lt_state = bytes( val ).
    lv_i = 1.
    WHILE lv_i <= 16.
      temp45 = sy-tabix.
      READ TABLE lt_state INDEX lv_i ASSIGNING <temp44>.
      sy-tabix = temp45.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      temp18 = sy-tabix.
      READ TABLE lt_state INDEX lv_i ASSIGNING <temp17>.
      sy-tabix = temp18.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      temp5 = sy-tabix.
      READ TABLE lt_w INDEX lv_i ASSIGNING <temp4>.
      sy-tabix = temp5.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      <temp44> = xor( a = <temp17>
                              b = <temp4> ).
      lv_i = lv_i + 1.
    ENDWHILE.

    lv_round = 1.
    WHILE lv_round <= 10.
      " substitute, and shift row r by r to the left
      CLEAR lt_new.
      DO 16 TIMES.
        INSERT 0 INTO TABLE lt_new.
      ENDDO.
      lv_c = 0.
      WHILE lv_c < 4.
        lv_r = 0.
        WHILE lv_r < 4.
          temp47 = sy-tabix.
          READ TABLE lt_new INDEX lv_r + 4 * lv_c + 1 ASSIGNING <temp46>.
          sy-tabix = temp47.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          temp20 = sy-tabix.
          temp7 = sy-tabix.
          READ TABLE lt_state INDEX lv_r + 4 * ( ( lv_c + lv_r ) MOD 4 ) + 1 ASSIGNING <temp6>.
          sy-tabix = temp7.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          READ TABLE gt_sbox INDEX <temp6> + 1 ASSIGNING <temp19>.
          sy-tabix = temp20.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp46> = <temp19>.
          lv_r = lv_r + 1.
        ENDWHILE.
        lv_c = lv_c + 1.
      ENDWHILE.
      lt_state = lt_new.

      " mix the columns - not in the last round
      IF lv_round < 10.
        lv_c = 0.
        WHILE lv_c < 4.
          temp22 = sy-tabix.
          READ TABLE lt_state INDEX 4 * lv_c + 1 ASSIGNING <temp21>.
          sy-tabix = temp22.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lv_a0 = <temp21>.
          temp24 = sy-tabix.
          READ TABLE lt_state INDEX 4 * lv_c + 2 ASSIGNING <temp23>.
          sy-tabix = temp24.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lv_a1 = <temp23>.
          temp26 = sy-tabix.
          READ TABLE lt_state INDEX 4 * lv_c + 3 ASSIGNING <temp25>.
          sy-tabix = temp26.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lv_a2 = <temp25>.
          temp28 = sy-tabix.
          READ TABLE lt_state INDEX 4 * lv_c + 4 ASSIGNING <temp27>.
          sy-tabix = temp28.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lv_a3 = <temp27>.
          lv_all = xor( a = xor( a = lv_a0 b = lv_a1 ) b = xor( a = lv_a2 b = lv_a3 ) ).
          " a_i ^ all ^ 2 (a_i ^ a_i+1)
          temp49 = sy-tabix.
          READ TABLE lt_state INDEX 4 * lv_c + 1 ASSIGNING <temp48>.
          sy-tabix = temp49.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          temp30 = sy-tabix.
          READ TABLE gt_mul2 INDEX xor( a = lv_a0 b = lv_a1 ) + 1 ASSIGNING <temp29>.
          sy-tabix = temp30.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp48> = xor( a = xor( a = lv_a0 b = lv_all ) b = <temp29> ).
          temp51 = sy-tabix.
          READ TABLE lt_state INDEX 4 * lv_c + 2 ASSIGNING <temp50>.
          sy-tabix = temp51.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          temp32 = sy-tabix.
          READ TABLE gt_mul2 INDEX xor( a = lv_a1 b = lv_a2 ) + 1 ASSIGNING <temp31>.
          sy-tabix = temp32.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp50> = xor( a = xor( a = lv_a1 b = lv_all ) b = <temp31> ).
          temp53 = sy-tabix.
          READ TABLE lt_state INDEX 4 * lv_c + 3 ASSIGNING <temp52>.
          sy-tabix = temp53.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          temp34 = sy-tabix.
          READ TABLE gt_mul2 INDEX xor( a = lv_a2 b = lv_a3 ) + 1 ASSIGNING <temp33>.
          sy-tabix = temp34.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp52> = xor( a = xor( a = lv_a2 b = lv_all ) b = <temp33> ).
          temp55 = sy-tabix.
          READ TABLE lt_state INDEX 4 * lv_c + 4 ASSIGNING <temp54>.
          sy-tabix = temp55.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          temp36 = sy-tabix.
          READ TABLE gt_mul2 INDEX xor( a = lv_a3 b = lv_a0 ) + 1 ASSIGNING <temp35>.
          sy-tabix = temp36.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp54> = xor( a = xor( a = lv_a3 b = lv_all ) b = <temp35> ).
          lv_c = lv_c + 1.
        ENDWHILE.
      ENDIF.

      " the round key
      lv_i = 1.
      WHILE lv_i <= 16.
        temp57 = sy-tabix.
        READ TABLE lt_state INDEX lv_i ASSIGNING <temp56>.
        sy-tabix = temp57.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        temp38 = sy-tabix.
        READ TABLE lt_state INDEX lv_i ASSIGNING <temp37>.
        sy-tabix = temp38.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        temp9 = sy-tabix.
        READ TABLE lt_w INDEX lv_round * 16 + lv_i ASSIGNING <temp8>.
        sy-tabix = temp9.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        <temp56> = xor( a = <temp37>
                                b = <temp8> ).
        lv_i = lv_i + 1.
      ENDWHILE.
      lv_round = lv_round + 1.
    ENDWHILE.

    result = xstring_of( lt_state ).

  ENDMETHOD.

  METHOD aes_cbc.

    DATA lv_data  TYPE xstring.
    DATA lv_prev  TYPE xstring.
    DATA lv_block TYPE xstring.
    DATA lt_out   TYPE string_table.
    DATA lv_hex   TYPE string.
    DATA lv_pad   TYPE x LENGTH 1.
    DATA lv_count TYPE i.
    DATA lv_tail_hex TYPE string.
    DATA lv_pad_hex TYPE string.
    DATA lv_tail_x TYPE xstring.
    DATA lv_off TYPE i.
      DATA lt_a TYPE z2ui5_cl_utk_pdf_crypt=>ty_t_int.
      DATA lt_b TYPE z2ui5_cl_utk_pdf_crypt=>ty_t_int.
      FIELD-SYMBOLS <a> LIKE LINE OF lt_a.
        FIELD-SYMBOLS <temp58> LIKE LINE OF lt_b.
        DATA temp59 LIKE sy-tabix.

    init( ).
    " PKCS#5: n bytes of the value n, 1 to 16
    lv_data = val.
    lv_count = 16 - xstrlen( lv_data ) MOD 16.
    lv_pad = lv_count.
    lv_pad_hex = lv_pad.
    DO lv_count TIMES.
      lv_tail_hex = lv_tail_hex && lv_pad_hex.
    ENDDO.
    lv_tail_x = lv_tail_hex.
    lv_data = join( a = lv_data
                    b = lv_tail_x ).

    lv_prev = iv.
    lv_off = 0.
    WHILE lv_off < xstrlen( lv_data ).
      lv_block = lv_data+lv_off(16).
      lt_a = bytes( lv_block ).
      lt_b = bytes( lv_prev ).
      LOOP AT lt_a ASSIGNING <a>.
        temp59 = sy-tabix.
        READ TABLE lt_b INDEX sy-tabix ASSIGNING <temp58>.
        sy-tabix = temp59.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        <a> = xor( a = <a>
                   b = <temp58> ).
      ENDLOOP.
      lv_prev = aes_block( key = key
                           val = xstring_of( lt_a ) ).
      lv_hex = lv_prev.
      INSERT lv_hex INTO TABLE lt_out.
      lv_off = lv_off + 16.
    ENDWHILE.
    lv_hex = concat_lines_of( lt_out ).
    result = lv_hex.

  ENDMETHOD.

  METHOD constructor.

    DATA lv_hash TYPE xstring.
    DATA lv_data TYPE xstring.
    DATA lv_id   TYPE xstring.
    DATA lv_key  TYPE xstring.
    DATA lt_key  TYPE ty_t_int.
    DATA temp60 TYPE string.
      DATA lv_round TYPE i.
      FIELD-SYMBOLS <k> LIKE LINE OF lt_key.
    DATA lv_p TYPE xstring.
    DATA lv_pad TYPE xstring.
    DATA lv_zero TYPE xstring.

    init( ).
    lv_id = id.
    " every bit above the twelve of the permissions is set
    mv_p = -3904 + permissions.

    " O: the owner password, hashed 51 times, encrypts the user password
    " 20 times with RC4
    IF owner IS INITIAL.
      temp60 = user.
    ELSE.
      temp60 = owner.
    ENDIF.
    lv_hash = md5( padded( temp60 ) ).
    DO 50 TIMES.
      lv_hash = md5( lv_hash ).
    ENDDO.
    mv_o = padded( user ).
    DO 20 TIMES.
      lv_round = sy-index - 1.
      lt_key = bytes( lv_hash ).
      LOOP AT lt_key ASSIGNING <k>.
        <k> = xor( a = <k>
                   b = lv_round ).
      ENDLOOP.
      mv_o = rc4( key = xstring_of( lt_key )
                  val = mv_o ).
    ENDDO.

    " the key of the file: the user password, O, P and the identifier
    lv_p = le32( mv_p ).
    lv_data = join( a = padded( user )
                    b = mv_o
                    c = lv_p
                    d = lv_id ).
    lv_key = md5( lv_data ).
    DO 50 TIMES.
      lv_key = md5( lv_key ).
    ENDDO.
    mv_key = lv_key.

    " U: the padding and the identifier, hashed and encrypted 20 times,
    " then 16 bytes of anything
    lv_pad = `28BF4E5E4E758A4164004E56FFFA01082E2E00B6D0683E802F0CA9FE6453697A`.
    lv_data = join( a = lv_pad
                    b = lv_id ).
    mv_u = md5( lv_data ).
    DO 20 TIMES.
      lv_round = sy-index - 1.
      lt_key = bytes( mv_key ).
      LOOP AT lt_key ASSIGNING <k>.
        <k> = xor( a = <k>
                   b = lv_round ).
      ENDLOOP.
      mv_u = rc4( key = xstring_of( lt_key )
                  val = mv_u ).
    ENDDO.
    lv_zero = `00000000000000000000000000000000`.
    mv_u = join( a = mv_u
                 b = lv_zero ).

  ENDMETHOD.

  METHOD dict.

    DATA lv_o TYPE string.
    DATA lv_u TYPE string.

    lv_o = mv_o.
    lv_u = mv_u.
    result = |<< /Filter /Standard /V 4 /R 4 /Length 128 | &&
             |/CF << /StdCF << /AuthEvent /DocOpen /CFM /AESV2 /Length 16 >> >> /StmF /StdCF /StrF /StdCF | &&
             |/O <{ lv_o }> /U <{ lv_u }> /P { mv_p } /EncryptMetadata true >>|.

  ENDMETHOD.

  METHOD encrypt.

    DATA lv_data TYPE xstring.
    DATA lv_iv   TYPE xstring.

    " the key of the object: the key of the file, its number (3 bytes,
    " the low first), its generation 0 (2 bytes) and sAlT
    DATA lv_num TYPE xstring.
    DATA lv_low TYPE xstring.
    DATA lv_salt TYPE xstring.
    DATA lv_key TYPE xstring.
    DATA lv_cipher TYPE xstring.
    lv_num = le32( num ).
    lv_low = lv_num(3).
    lv_salt = `000073416C54`.
    lv_data = join( a = mv_key
                    b = lv_low
                    c = lv_salt ).
    lv_key = md5( lv_data ).
    lv_iv = z2ui5_cl_utk_util_context=>uuid_get_c32( ).
    lv_cipher = aes_cbc( key = lv_key
                               iv  = lv_iv
                               val = val ).
    result = join( a = lv_iv
                   b = lv_cipher ).

  ENDMETHOD.

  METHOD literal_bytes.

    DATA lt_hex  TYPE string_table.
    DATA lv_x    TYPE x LENGTH 1.
    DATA lv_hex  TYPE string.
    DATA lv_char TYPE string.

    DATA lv_length TYPE i.
    DATA lv_off TYPE i.
            DATA temp61 LIKE lv_x.
              DATA lv_value TYPE i.
              DATA lv_digits TYPE i.
                DATA temp62 TYPE i.
    lv_length = strlen( val ).
    lv_off = 0.
    WHILE lv_off < lv_length.
      lv_char = val+lv_off(1).
      IF lv_char = `\` AND lv_off + 1 < lv_length.
        lv_off = lv_off + 1.
        lv_char = val+lv_off(1).
        CASE lv_char.
          WHEN `n`.
            lv_char = |\n|.
          WHEN `r`.
            lv_char = |\r|.
          WHEN `t`.
            lv_char = |\t|.
          WHEN `b` OR `f`.
            " backspace and form feed: their codes
            IF lv_char = `b`.
              temp61 = 8.
            ELSE.
              temp61 = 12.
            ENDIF.
            lv_x = temp61.
            lv_hex = lv_x.
            INSERT lv_hex INTO TABLE lt_hex.
            lv_off = lv_off + 1.
            CONTINUE.
          WHEN OTHERS.
            IF lv_char CO `01234567`.
              " up to three octal digits
              lv_value = 0.
              lv_digits = 0.
              WHILE lv_off < lv_length AND lv_digits < 3 AND val+lv_off(1) CO `01234567`.
                temp62 = val+lv_off(1).
                lv_value = lv_value * 8 + temp62.
                lv_off = lv_off + 1.
                lv_digits = lv_digits + 1.
              ENDWHILE.
              lv_x = lv_value MOD 256.
              lv_hex = lv_x.
              INSERT lv_hex INTO TABLE lt_hex.
              CONTINUE.
            ENDIF.
        ENDCASE.
      ENDIF.
      lv_hex = z2ui5_cl_utk_util_context=>conv_get_xstring_by_string( lv_char ).
      INSERT lv_hex INTO TABLE lt_hex.
      lv_off = lv_off + 1.
    ENDWHILE.
    lv_hex = concat_lines_of( lt_hex ).
    result = lv_hex.

  ENDMETHOD.

  METHOD encrypt_strings.

    DATA lt_part TYPE string_table.
    DATA lv_last TYPE i.
    DATA lv_bytes TYPE xstring.
    DATA lv_hex  TYPE string.

    " every string of the value, as the encrypted bytes in hex
    DATA temp63 TYPE z2ui5_cl_utk_pdf_reader=>ty_t_token.
    DATA ls_token LIKE LINE OF temp63.
      DATA temp1 TYPE string.
      DATA temp64 LIKE LINE OF lt_part.
    DATA temp2 TYPE string.
    temp63 = z2ui5_cl_utk_pdf_reader=>tokens( val ).
    LOOP AT temp63 INTO ls_token WHERE kind = `S` OR kind = `H`.
      temp1 = substring( val = val off = lv_last len = ls_token-off - lv_last ).
      INSERT temp1 INTO TABLE lt_part.
      IF ls_token-kind = `S`.
        lv_bytes = literal_bytes( substring( val = ls_token-text
                                             off = 1
                                             len = ls_token-len - 2 ) ).
      ELSE.
        lv_hex = condense( val = substring( val = ls_token-text
                                            off = 1
                                            len = ls_token-len - 2 )
                           del = ` ` ).
        IF strlen( lv_hex ) MOD 2 = 1.
          lv_hex = lv_hex && `0`.
        ENDIF.
        lv_bytes = lv_hex.
      ENDIF.
      lv_hex = encrypt( num = num
                        val = lv_bytes ).
      temp64 = |<{ lv_hex }>|.
      INSERT temp64 INTO TABLE lt_part.
      lv_last = ls_token-off + ls_token-len.
    ENDLOOP.
    temp2 = substring( val = val off = lv_last ).
    INSERT temp2 INTO TABLE lt_part.
    result = concat_lines_of( lt_part ).

  ENDMETHOD.

ENDCLASS.
