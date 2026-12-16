CLASS ltcl_transfer DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    TYPES:
      BEGIN OF ty_s_row,
        mandt  TYPE c LENGTH 3,
        id     TYPE c LENGTH 10,
        pos    TYPE n LENGTH 4,
        text   TYPE string,
        date   TYPE d,
        time   TYPE t,
        amount TYPE p LENGTH 8 DECIMALS 2,
        count  TYPE i,
        raw    TYPE x LENGTH 4,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

    TYPES:
      "! the same table in a system where ID is shorter and NOTE is new
      BEGIN OF ty_s_other,
        mandt TYPE c LENGTH 3,
        id    TYPE c LENGTH 4,
        pos   TYPE n LENGTH 4,
        count TYPE i,
        note  TYPE c LENGTH 20,
      END OF ty_s_other.
    TYPES ty_t_other TYPE STANDARD TABLE OF ty_s_other WITH DEFAULT KEY.

    METHODS fields
      RETURNING
        VALUE(result) TYPE zabap2ui5_cl_asc_transfer=>ty_t_field.

    METHODS rows
      RETURNING
        VALUE(result) TYPE ty_t_row.

    METHODS field
      IMPORTING
        name          TYPE string
        is_key        TYPE abap_bool DEFAULT abap_false
        is_client     TYPE abap_bool DEFAULT abap_false
        inttype       TYPE string DEFAULT `C`
        length        TYPE i DEFAULT 20
      RETURNING
        VALUE(result) TYPE zabap2ui5_cl_asc_transfer=>ty_s_field.

    METHODS requests_one_per_line FOR TESTING.
    METHODS requests_with_condition FOR TESTING.
    METHODS requests_separators FOR TESTING.
    METHODS name_is_plain FOR TESTING.
    METHODS pattern_is_recognized FOR TESTING.
    METHODS requests_keep_patterns FOR TESTING.
    METHODS pattern_range FOR TESTING.
    METHODS pattern_range_needs_include FOR TESTING.
    METHODS expand_pattern FOR TESTING.
    METHODS expand_leaves_out FOR TESTING.
    METHODS expand_named_keeps_condition FOR TESTING.
    METHODS expand_without_match_stays FOR TESTING.
    METHODS condition_without_subquery FOR TESTING.
    METHODS filename_of_namespace FOR TESTING.
    METHODS file_has_no_client FOR TESTING.
    METHODS file_round_trip FOR TESTING.
    METHODS special_characters_round_trip FOR TESTING.
    METHODS single_empty_column FOR TESTING.
    METHODS value_too_long_is_error FOR TESTING.
    METHODS no_number_is_error FOR TESTING.
    METHODS rounded_number_is_error FOR TESTING.
    METHODS wrong_cell_count_is_error FOR TESTING.
    METHODS unknown_column_left_out FOR TESTING.
    METHODS line_ends_of_an_editor FOR TESTING.
    METHODS fields_equal FOR TESTING.
    METHODS fields_new_in_target_kept FOR TESTING.
    METHODS fields_key_missing_is_error FOR TESTING.
    METHODS fields_type_changed_is_note FOR TESTING.
    METHODS fields_without_key_is_error FOR TESTING.
    METHODS compare_new_changed_same FOR TESTING.
    METHODS compare_duplicates FOR TESTING.
    METHODS compare_keeps_fields FOR TESTING.
    METHODS compare_ignores_client FOR TESTING.
    METHODS client_rule FOR TESTING.
    METHODS package_round_trip FOR TESTING.
    METHODS no_package_refused FOR TESTING.
    METHODS foreign_archive_refused FOR TESTING.
ENDCLASS.


CLASS ltcl_transfer IMPLEMENTATION.

  METHOD field.

    result-name      = name.
    result-is_key    = is_key.
    result-is_client = is_client.
    result-inttype   = inttype.
    result-length    = length.

  ENDMETHOD.

  METHOD fields.

    INSERT field( name      = `MANDT`
                  is_key    = abap_true
                  is_client = abap_true
                  length    = 6 ) INTO TABLE result.
    INSERT field( name   = `ID`
                  is_key = abap_true ) INTO TABLE result.
    INSERT field( name    = `POS`
                  is_key  = abap_true
                  inttype = `N`
                  length  = 8 ) INTO TABLE result.
    INSERT field( name    = `TEXT`
                  inttype = `g`
                  length  = 8 ) INTO TABLE result.
    INSERT field( name    = `DATE`
                  inttype = `D`
                  length  = 16 ) INTO TABLE result.
    INSERT field( name    = `TIME`
                  inttype = `T`
                  length  = 12 ) INTO TABLE result.
    INSERT field( name    = `AMOUNT`
                  inttype = `P`
                  length  = 8 ) INTO TABLE result.
    INSERT field( name    = `COUNT`
                  inttype = `I`
                  length  = 4 ) INTO TABLE result.
    INSERT field( name    = `RAW`
                  inttype = `X`
                  length  = 4 ) INTO TABLE result.

  ENDMETHOD.

  METHOD rows.

    DATA ls_row TYPE ty_s_row.

    ls_row-mandt  = `100`.
    ls_row-id     = `A`.
    ls_row-pos    = `0001`.
    ls_row-text   = `first`.
    ls_row-date   = `20261130`.
    ls_row-time   = `235959`.
    ls_row-amount = `-1234.50`.
    ls_row-count  = -7.
    ls_row-raw    = `0A1B2C3D`.
    INSERT ls_row INTO TABLE result.

    CLEAR ls_row.
    ls_row-mandt = `100`.
    ls_row-id    = `B`.
    ls_row-pos   = `0002`.
    INSERT ls_row INTO TABLE result.

  ENDMETHOD.

  METHOD requests_one_per_line.

    DATA lt_request TYPE zabap2ui5_cl_asc_transfer=>ty_t_request.
    DATA ls_request TYPE zabap2ui5_cl_asc_transfer=>ty_s_request.

    lt_request = zabap2ui5_cl_asc_transfer=>parse_requests( |ztab_one\n\n  /ns/tab_two  \r\nZTAB_ONE| ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_request )
                                        exp = 2 ).
    READ TABLE lt_request INTO ls_request INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_request-tabname
                                        exp = `ZTAB_ONE` ).
    READ TABLE lt_request INTO ls_request INDEX 2.
    cl_abap_unit_assert=>assert_equals( act = ls_request-tabname
                                        exp = `/NS/TAB_TWO` ).
    cl_abap_unit_assert=>assert_initial( ls_request-condition ).

  ENDMETHOD.

  METHOD requests_with_condition.

    DATA lt_request TYPE zabap2ui5_cl_asc_transfer=>ty_t_request.
    DATA ls_request TYPE zabap2ui5_cl_asc_transfer=>ty_s_request.

    lt_request = zabap2ui5_cl_asc_transfer=>parse_requests( `ztab where land1 IN ('DE', 'at') AND name = 'a b'` ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_request )
                                        exp = 1 ).
    READ TABLE lt_request INTO ls_request INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_request-tabname
                                        exp = `ZTAB` ).
    " the condition as written - a literal keeps its case
    cl_abap_unit_assert=>assert_equals( act = ls_request-condition
                                        exp = `land1 IN ('DE', 'at') AND name = 'a b'` ).

  ENDMETHOD.

  METHOD requests_separators.

    DATA lt_request TYPE zabap2ui5_cl_asc_transfer=>ty_t_request.

    lt_request = zabap2ui5_cl_asc_transfer=>parse_requests( `ZA, ZB ZC;ZD` ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_request )
                                        exp = 4 ).

    lt_request = zabap2ui5_cl_asc_transfer=>parse_requests( `` ).
    cl_abap_unit_assert=>assert_initial( lt_request ).

  ENDMETHOD.

  METHOD name_is_plain.

    cl_abap_unit_assert=>assert_true( zabap2ui5_cl_asc_transfer=>check_name( `ZTAB_1` ) ).
    cl_abap_unit_assert=>assert_true( zabap2ui5_cl_asc_transfer=>check_name( `/NS/TAB` ) ).
    cl_abap_unit_assert=>assert_false( zabap2ui5_cl_asc_transfer=>check_name( `` ) ).
    cl_abap_unit_assert=>assert_false( zabap2ui5_cl_asc_transfer=>check_name( `ZTAB AS A INNER JOIN USR02` ) ).
    cl_abap_unit_assert=>assert_false( zabap2ui5_cl_asc_transfer=>check_name( `ZTAB;` ) ).
    cl_abap_unit_assert=>assert_false( zabap2ui5_cl_asc_transfer=>check_name( `ztab` ) ).
    cl_abap_unit_assert=>assert_false( zabap2ui5_cl_asc_transfer=>check_name( `Z234567890123456789012345678901` ) ).

  ENDMETHOD.

  METHOD pattern_is_recognized.

    cl_abap_unit_assert=>assert_true( zabap2ui5_cl_asc_transfer=>check_pattern( `ZTAB*` ) ).
    cl_abap_unit_assert=>assert_true( zabap2ui5_cl_asc_transfer=>check_pattern( `/NS/T+B*` ) ).
    " a plain name is no pattern, and a pattern no plain name
    cl_abap_unit_assert=>assert_false( zabap2ui5_cl_asc_transfer=>check_pattern( `ZTAB` ) ).
    cl_abap_unit_assert=>assert_false( zabap2ui5_cl_asc_transfer=>check_name( `ZTAB*` ) ).
    cl_abap_unit_assert=>assert_false( zabap2ui5_cl_asc_transfer=>check_pattern( `` ) ).
    cl_abap_unit_assert=>assert_false( zabap2ui5_cl_asc_transfer=>check_pattern( `ZTAB%` ) ).
    cl_abap_unit_assert=>assert_false( zabap2ui5_cl_asc_transfer=>check_pattern( `ZTAB* OR 1 = 1` ) ).
    cl_abap_unit_assert=>assert_false( zabap2ui5_cl_asc_transfer=>check_pattern( `Z23456789012345678901234567890*` ) ).

  ENDMETHOD.

  METHOD requests_keep_patterns.

    DATA lt_request TYPE zabap2ui5_cl_asc_transfer=>ty_t_request.
    DATA ls_request TYPE zabap2ui5_cl_asc_transfer=>ty_s_request.

    lt_request = zabap2ui5_cl_asc_transfer=>parse_requests( |/ns/tab*\n-/ns/tab_log\nztab+ where land1 = 'DE'| ).

    " as typed, in upper case - resolve_requests( ) makes tables of them
    cl_abap_unit_assert=>assert_equals( act = lines( lt_request )
                                        exp = 3 ).
    READ TABLE lt_request INTO ls_request INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_request-tabname
                                        exp = `/NS/TAB*` ).
    READ TABLE lt_request INTO ls_request INDEX 2.
    cl_abap_unit_assert=>assert_equals( act = ls_request-tabname
                                        exp = `-/NS/TAB_LOG` ).
    READ TABLE lt_request INTO ls_request INDEX 3.
    cl_abap_unit_assert=>assert_equals( act = ls_request-tabname
                                        exp = `ZTAB+` ).
    cl_abap_unit_assert=>assert_equals( act = ls_request-condition
                                        exp = `land1 = 'DE'` ).

  ENDMETHOD.

  METHOD pattern_range.

    DATA lt_range TYPE zabap2ui5_cl_asc_transfer=>ty_t_name_range.
    DATA ls_range TYPE zabap2ui5_cl_asc_transfer=>ty_s_name_range.

    lt_range = zabap2ui5_cl_asc_transfer=>get_pattern_range(
                   zabap2ui5_cl_asc_transfer=>parse_requests( `ZPLAIN ZTAB* -ZTAB_LOG -ZTAB_T* -ZTAB%` ) ).

    " the plain name is not read from the dictionary, the entry that is no
    " name leaves nothing out
    cl_abap_unit_assert=>assert_equals( act = lines( lt_range )
                                        exp = 3 ).
    READ TABLE lt_range INTO ls_range INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = |{ ls_range-sign }{ ls_range-option } { ls_range-low }|
                                        exp = `ICP ZTAB*` ).
    READ TABLE lt_range INTO ls_range INDEX 2.
    cl_abap_unit_assert=>assert_equals( act = |{ ls_range-sign }{ ls_range-option } { ls_range-low }|
                                        exp = `EEQ ZTAB_LOG` ).
    READ TABLE lt_range INTO ls_range INDEX 3.
    cl_abap_unit_assert=>assert_equals( act = |{ ls_range-sign }{ ls_range-option } { ls_range-low }|
                                        exp = `ECP ZTAB_T*` ).

  ENDMETHOD.

  METHOD pattern_range_needs_include.

    " exclusions alone would select every table of the system
    cl_abap_unit_assert=>assert_initial(
        zabap2ui5_cl_asc_transfer=>get_pattern_range( zabap2ui5_cl_asc_transfer=>parse_requests( `ZPLAIN -ZTAB*` ) ) ).

  ENDMETHOD.

  METHOD expand_pattern.

    DATA lt_found TYPE string_table.
    DATA lt_request TYPE zabap2ui5_cl_asc_transfer=>ty_t_request.
    DATA ls_request TYPE zabap2ui5_cl_asc_transfer=>ty_s_request.

    INSERT `ZTAB_A` INTO TABLE lt_found.
    INSERT `ZTAB_B` INTO TABLE lt_found.
    INSERT `ZXAB_C` INTO TABLE lt_found.

    lt_request = zabap2ui5_cl_asc_transfer=>expand_requests(
                     requests = zabap2ui5_cl_asc_transfer=>parse_requests( |ZFIRST\nZTAB* WHERE spras = 'E'\nZ+AB_C\nZ*| )
                     found    = lt_found ).

    " the tables of a pattern where the pattern stood, each once
    cl_abap_unit_assert=>assert_equals( act = lines( lt_request )
                                        exp = 4 ).
    READ TABLE lt_request INTO ls_request INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_request-tabname
                                        exp = `ZFIRST` ).
    READ TABLE lt_request INTO ls_request INDEX 2.
    cl_abap_unit_assert=>assert_equals( act = ls_request-tabname
                                        exp = `ZTAB_A` ).
    cl_abap_unit_assert=>assert_equals( act = ls_request-condition
                                        exp = `spras = 'E'` ).
    READ TABLE lt_request INTO ls_request INDEX 3.
    cl_abap_unit_assert=>assert_equals( act = ls_request-tabname
                                        exp = `ZTAB_B` ).
    READ TABLE lt_request INTO ls_request INDEX 4.
    cl_abap_unit_assert=>assert_equals( act = ls_request-tabname
                                        exp = `ZXAB_C` ).
    cl_abap_unit_assert=>assert_initial( ls_request-condition ).

  ENDMETHOD.

  METHOD expand_leaves_out.

    DATA lt_found TYPE string_table.
    DATA lt_request TYPE zabap2ui5_cl_asc_transfer=>ty_t_request.
    DATA ls_request TYPE zabap2ui5_cl_asc_transfer=>ty_s_request.

    INSERT `ZTAB_A` INTO TABLE lt_found.
    INSERT `ZTAB_LOG` INTO TABLE lt_found.
    INSERT `ZTAB_T1` INTO TABLE lt_found.

    lt_request = zabap2ui5_cl_asc_transfer=>expand_requests(
                     requests = zabap2ui5_cl_asc_transfer=>parse_requests( `ZTAB* ZOTHER ZGONE -ZTAB_LOG -ZTAB_T* -ZGONE` )
                     found    = lt_found ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_request )
                                        exp = 2 ).
    READ TABLE lt_request INTO ls_request INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_request-tabname
                                        exp = `ZTAB_A` ).
    READ TABLE lt_request INTO ls_request INDEX 2.
    cl_abap_unit_assert=>assert_equals( act = ls_request-tabname
                                        exp = `ZOTHER` ).

  ENDMETHOD.

  METHOD expand_named_keeps_condition.

    DATA lt_found TYPE string_table.
    DATA lt_request TYPE zabap2ui5_cl_asc_transfer=>ty_t_request.
    DATA ls_request TYPE zabap2ui5_cl_asc_transfer=>ty_s_request.

    INSERT `ZTAB_A` INTO TABLE lt_found.
    INSERT `ZTAB_B` INTO TABLE lt_found.

    lt_request = zabap2ui5_cl_asc_transfer=>expand_requests(
                     requests = zabap2ui5_cl_asc_transfer=>parse_requests( |ZTAB*\nZTAB_B WHERE land1 = 'DE'| )
                     found    = lt_found ).

    " the table named itself is not the one of the pattern as well
    cl_abap_unit_assert=>assert_equals( act = lines( lt_request )
                                        exp = 2 ).
    READ TABLE lt_request INTO ls_request INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_request-tabname
                                        exp = `ZTAB_A` ).
    READ TABLE lt_request INTO ls_request INDEX 2.
    cl_abap_unit_assert=>assert_equals( act = ls_request-tabname
                                        exp = `ZTAB_B` ).
    cl_abap_unit_assert=>assert_equals( act = ls_request-condition
                                        exp = `land1 = 'DE'` ).

  ENDMETHOD.

  METHOD expand_without_match_stays.

    DATA lt_found TYPE string_table.
    DATA lt_request TYPE zabap2ui5_cl_asc_transfer=>ty_t_request.
    DATA ls_request TYPE zabap2ui5_cl_asc_transfer=>ty_s_request.

    INSERT `ZTAB_A` INTO TABLE lt_found.

    lt_request = zabap2ui5_cl_asc_transfer=>expand_requests(
                     requests = zabap2ui5_cl_asc_transfer=>parse_requests( `ZNONE* ZTAB_A -ZTAB%` )
                     found    = lt_found ).

    " the caller lists both with what is wrong with them
    cl_abap_unit_assert=>assert_equals( act = lines( lt_request )
                                        exp = 3 ).
    READ TABLE lt_request INTO ls_request INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_request-tabname
                                        exp = `ZNONE*` ).
    READ TABLE lt_request INTO ls_request INDEX 3.
    cl_abap_unit_assert=>assert_equals( act = ls_request-tabname
                                        exp = `-ZTAB%` ).

  ENDMETHOD.

  METHOD condition_without_subquery.

    cl_abap_unit_assert=>assert_true( zabap2ui5_cl_asc_transfer=>check_condition( `` ) ).
    cl_abap_unit_assert=>assert_true( zabap2ui5_cl_asc_transfer=>check_condition( `LAND1 = 'DE'` ) ).
    cl_abap_unit_assert=>assert_false(
        zabap2ui5_cl_asc_transfer=>check_condition( `ID IN ( select bname FROM usr02 )` ) ).

  ENDMETHOD.

  METHOD filename_of_namespace.

    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_transfer=>get_filename( `ztab` )
                                        exp = `ZTAB.txt` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_transfer=>get_filename( `/NS/TAB` )
                                        exp = `#NS#TAB.txt` ).

  ENDMETHOD.

  METHOD file_has_no_client.

    DATA lv_content TYPE string.
    DATA lt_line TYPE string_table.
    DATA lv_line TYPE string.

    lv_content = zabap2ui5_cl_asc_transfer=>serialize( rows   = rows( )
                                                   fields = fields( ) ).
    SPLIT lv_content AT |\n| INTO TABLE lt_line.

    cl_abap_unit_assert=>assert_equals( act = lines( lt_line )
                                        exp = 3 ).
    READ TABLE lt_line INTO lv_line INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = lv_line
                                        exp = |ID\tPOS\tTEXT\tDATE\tTIME\tAMOUNT\tCOUNT\tRAW| ).
    READ TABLE lt_line INTO lv_line INDEX 2.
    cl_abap_unit_assert=>assert_equals( act = lv_line
                                        exp = |A\t0001\tfirst\t20261130\t235959\t-1234.50\t-7\t0A1B2C3D| ).
    " an initial text is the empty value, never an empty cell
    READ TABLE lt_line INTO lv_line INDEX 3.
    cl_abap_unit_assert=>assert_equals( act = lv_line
                                        exp = |B\t0002\t~e\t00000000\t000000\t0.00\t0\t00000000| ).

  ENDMETHOD.

  METHOD file_round_trip.

    DATA lt_row TYPE ty_t_row.
    DATA lt_back TYPE ty_t_row.
    DATA lt_error TYPE string_table.
    DATA ls_row TYPE ty_s_row.

    lt_row = rows( ).
    zabap2ui5_cl_asc_transfer=>deserialize(
      EXPORTING content = zabap2ui5_cl_asc_transfer=>serialize( rows   = lt_row
                                                            fields = fields( ) )
      IMPORTING errors  = lt_error
      CHANGING  rows    = lt_back ).

    cl_abap_unit_assert=>assert_initial( lt_error ).
    " everything but the client, which a file does not carry
    LOOP AT lt_row INTO ls_row.
      CLEAR ls_row-mandt.
      MODIFY lt_row FROM ls_row.
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals( act = lt_back
                                        exp = lt_row ).

  ENDMETHOD.

  METHOD special_characters_round_trip.

    DATA lt_row TYPE ty_t_row.
    DATA lt_back TYPE ty_t_row.
    DATA lt_error TYPE string_table.
    DATA ls_row TYPE ty_s_row.
    DATA lv_content TYPE string.
    DATA lt_line TYPE string_table.

    ls_row-id   = `~e`.
    ls_row-pos  = `0001`.
    ls_row-text = |a\tb\nc\r\nd ~ e\\t $& "x" |.
    INSERT ls_row INTO TABLE lt_row.
    ls_row-id   = ` lead`.
    ls_row-pos  = `0002`.
    ls_row-text = `~`.
    INSERT ls_row INTO TABLE lt_row.

    lv_content = zabap2ui5_cl_asc_transfer=>serialize( rows   = lt_row
                                                   fields = fields( ) ).
    " a line per row and the header - a line break in a value is no line
    SPLIT lv_content AT |\n| INTO TABLE lt_line.
    cl_abap_unit_assert=>assert_equals( act = lines( lt_line )
                                        exp = 3 ).

    zabap2ui5_cl_asc_transfer=>deserialize( EXPORTING content = lv_content
                                        IMPORTING errors  = lt_error
                                        CHANGING  rows    = lt_back ).

    cl_abap_unit_assert=>assert_initial( lt_error ).
    cl_abap_unit_assert=>assert_equals( act = lt_back
                                        exp = lt_row ).

  ENDMETHOD.

  METHOD single_empty_column.

    TYPES:
      BEGIN OF ty_s_one,
        id TYPE c LENGTH 5,
      END OF ty_s_one.
    DATA lt_row TYPE STANDARD TABLE OF ty_s_one WITH DEFAULT KEY.
    DATA lt_back TYPE STANDARD TABLE OF ty_s_one WITH DEFAULT KEY.
    DATA ls_row TYPE ty_s_one.
    DATA lt_field TYPE zabap2ui5_cl_asc_transfer=>ty_t_field.
    DATA lt_error TYPE string_table.

    INSERT field( name   = `ID`
                  is_key = abap_true ) INTO TABLE lt_field.
    " rows whose only value is empty - the first, one in between, the last
    INSERT ls_row INTO TABLE lt_row.
    ls_row-id = `A`.
    INSERT ls_row INTO TABLE lt_row.
    CLEAR ls_row.
    INSERT ls_row INTO TABLE lt_row.
    INSERT ls_row INTO TABLE lt_row.

    zabap2ui5_cl_asc_transfer=>deserialize(
      EXPORTING content = zabap2ui5_cl_asc_transfer=>serialize( rows   = lt_row
                                                            fields = lt_field )
      IMPORTING errors  = lt_error
      CHANGING  rows    = lt_back ).

    cl_abap_unit_assert=>assert_initial( lt_error ).
    cl_abap_unit_assert=>assert_equals( act = lt_back
                                        exp = lt_row ).

  ENDMETHOD.

  METHOD value_too_long_is_error.

    DATA lt_back TYPE ty_t_other.
    DATA lt_error TYPE string_table.
    DATA lv_error TYPE string.

    " ID has four characters here - a longer one would be cut
    zabap2ui5_cl_asc_transfer=>deserialize( EXPORTING content = |ID\tPOS\nABCD\t0001\nABCDE\t0002\nAB  \t123456|
                                        IMPORTING errors  = lt_error
                                        CHANGING  rows    = lt_back ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_back )
                                        exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_error )
                                        exp = 2 ).
    READ TABLE lt_error INTO lv_error INDEX 1.
    cl_abap_unit_assert=>assert_char_cp( act = lv_error
                                         exp = `Row 2, column ID*` ).
    READ TABLE lt_error INTO lv_error INDEX 2.
    cl_abap_unit_assert=>assert_char_cp( act = lv_error
                                         exp = `Row 3, column POS*` ).

  ENDMETHOD.

  METHOD no_number_is_error.

    DATA lt_back TYPE ty_t_other.
    DATA lt_error TYPE string_table.

    zabap2ui5_cl_asc_transfer=>deserialize( EXPORTING content = |ID\tCOUNT\nA\tseven\nB\t7|
                                        IMPORTING errors  = lt_error
                                        CHANGING  rows    = lt_back ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_back )
                                        exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_error )
                                        exp = 1 ).

  ENDMETHOD.

  METHOD rounded_number_is_error.

    DATA lt_back TYPE ty_t_row.
    DATA lt_error TYPE string_table.
    DATA ls_back TYPE ty_s_row.

    " AMOUNT has two decimals here - a third one would be rounded away
    zabap2ui5_cl_asc_transfer=>deserialize( EXPORTING content = |ID\tAMOUNT\nA\t1.255\nB\t-1.25\nC\t7|
                                        IMPORTING errors  = lt_error
                                        CHANGING  rows    = lt_back ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_error )
                                        exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_back )
                                        exp = 2 ).
    READ TABLE lt_back INTO ls_back INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_back-id
                                        exp = `B` ).

  ENDMETHOD.

  METHOD wrong_cell_count_is_error.

    DATA lt_back TYPE ty_t_other.
    DATA lt_error TYPE string_table.

    zabap2ui5_cl_asc_transfer=>deserialize( EXPORTING content = |ID\tCOUNT\nA\nB\t7\t8\nC\t9|
                                        IMPORTING errors  = lt_error
                                        CHANGING  rows    = lt_back ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_back )
                                        exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_error )
                                        exp = 2 ).

  ENDMETHOD.

  METHOD unknown_column_left_out.

    DATA lt_back TYPE ty_t_other.
    DATA ls_back TYPE ty_s_other.
    DATA lt_error TYPE string_table.

    " GONE is no field here, NOTE is no column of the file
    zabap2ui5_cl_asc_transfer=>deserialize( EXPORTING content = |id\tGONE\tCOUNT\nA\tx\t7|
                                        IMPORTING errors  = lt_error
                                        CHANGING  rows    = lt_back ).

    cl_abap_unit_assert=>assert_initial( lt_error ).
    READ TABLE lt_back INTO ls_back INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_back-id
                                        exp = `A` ).
    cl_abap_unit_assert=>assert_equals( act = ls_back-count
                                        exp = 7 ).
    cl_abap_unit_assert=>assert_initial( ls_back-note ).

  ENDMETHOD.

  METHOD line_ends_of_an_editor.

    DATA lt_back TYPE ty_t_other.
    DATA lt_error TYPE string_table.

    zabap2ui5_cl_asc_transfer=>deserialize( EXPORTING content = |ID\tCOUNT\r\nA\t1\r\n\r\nB\t2\r\n|
                                        IMPORTING errors  = lt_error
                                        CHANGING  rows    = lt_back ).

    cl_abap_unit_assert=>assert_initial( lt_error ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_back )
                                        exp = 2 ).

  ENDMETHOD.

  METHOD fields_equal.

    DATA lt_message TYPE string_table.
    DATA lv_error TYPE abap_bool.
    DATA lt_keep TYPE string_table.
    DATA lt_file TYPE zabap2ui5_cl_asc_transfer=>ty_t_field.

    " the package has no client, the table has
    lt_file = fields( ).
    DELETE lt_file WHERE is_client = abap_true.
    zabap2ui5_cl_asc_transfer=>compare_fields( EXPORTING fields_file   = lt_file
                                                     fields_target = fields( )
                                           IMPORTING messages      = lt_message
                                                     check_error   = lv_error
                                                     keep          = lt_keep ).

    cl_abap_unit_assert=>assert_initial( lt_message ).
    cl_abap_unit_assert=>assert_false( lv_error ).
    cl_abap_unit_assert=>assert_initial( lt_keep ).

  ENDMETHOD.

  METHOD fields_new_in_target_kept.

    DATA lt_message TYPE string_table.
    DATA lv_error TYPE abap_bool.
    DATA lt_keep TYPE string_table.
    DATA lt_file TYPE zabap2ui5_cl_asc_transfer=>ty_t_field.
    DATA lt_target TYPE zabap2ui5_cl_asc_transfer=>ty_t_field.
    DATA lv_keep TYPE string.

    lt_file = fields( ).
    lt_target = fields( ).
    INSERT field( `NOTE` ) INTO TABLE lt_target.
    INSERT field( `OLD` ) INTO TABLE lt_file.

    zabap2ui5_cl_asc_transfer=>compare_fields( EXPORTING fields_file   = lt_file
                                                     fields_target = lt_target
                                           IMPORTING messages      = lt_message
                                                     check_error   = lv_error
                                                     keep          = lt_keep ).

    cl_abap_unit_assert=>assert_false( lv_error ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_message )
                                        exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_keep )
                                        exp = 1 ).
    READ TABLE lt_keep INTO lv_keep INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = lv_keep
                                        exp = `NOTE` ).

  ENDMETHOD.

  METHOD fields_key_missing_is_error.

    DATA lt_message TYPE string_table.
    DATA lv_error TYPE abap_bool.
    DATA lt_file TYPE zabap2ui5_cl_asc_transfer=>ty_t_field.
    DATA lt_target TYPE zabap2ui5_cl_asc_transfer=>ty_t_field.

    " a key field the table does not have
    lt_file = fields( ).
    lt_target = fields( ).
    DELETE lt_target WHERE name = `POS`.
    zabap2ui5_cl_asc_transfer=>compare_fields( EXPORTING fields_file   = lt_file
                                                     fields_target = lt_target
                                           IMPORTING messages      = lt_message
                                                     check_error   = lv_error ).
    cl_abap_unit_assert=>assert_true( lv_error ).

    " a key field the package does not have
    lt_file = fields( ).
    lt_target = fields( ).
    DELETE lt_file WHERE name = `POS`.
    zabap2ui5_cl_asc_transfer=>compare_fields( EXPORTING fields_file   = lt_file
                                                     fields_target = lt_target
                                           IMPORTING messages      = lt_message
                                                     check_error   = lv_error ).
    cl_abap_unit_assert=>assert_true( lv_error ).

    " a field that is a key on one side only
    lt_file = fields( ).
    lt_target = fields( ).
    DELETE lt_target WHERE name = `TEXT`.
    INSERT field( name   = `TEXT`
                  is_key = abap_true ) INTO TABLE lt_target.
    zabap2ui5_cl_asc_transfer=>compare_fields( EXPORTING fields_file   = lt_file
                                                     fields_target = lt_target
                                           IMPORTING messages      = lt_message
                                                     check_error   = lv_error ).
    cl_abap_unit_assert=>assert_true( lv_error ).

  ENDMETHOD.

  METHOD fields_type_changed_is_note.

    DATA lt_message TYPE string_table.
    DATA lv_error TYPE abap_bool.
    DATA lt_keep TYPE string_table.
    DATA lt_target TYPE zabap2ui5_cl_asc_transfer=>ty_t_field.

    lt_target = fields( ).
    DELETE lt_target WHERE name = `ID`.
    INSERT field( name   = `ID`
                  is_key = abap_true
                  length = 8 ) INTO lt_target INDEX 2.

    zabap2ui5_cl_asc_transfer=>compare_fields( EXPORTING fields_file   = fields( )
                                                     fields_target = lt_target
                                           IMPORTING messages      = lt_message
                                                     check_error   = lv_error
                                                     keep          = lt_keep ).

    cl_abap_unit_assert=>assert_false( lv_error ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_message )
                                        exp = 1 ).
    cl_abap_unit_assert=>assert_initial( lt_keep ).

  ENDMETHOD.

  METHOD fields_without_key_is_error.

    DATA lt_message TYPE string_table.
    DATA lv_error TYPE abap_bool.
    DATA lt_field TYPE zabap2ui5_cl_asc_transfer=>ty_t_field.

    INSERT field( `A` ) INTO TABLE lt_field.
    zabap2ui5_cl_asc_transfer=>compare_fields( EXPORTING fields_file   = lt_field
                                                     fields_target = lt_field
                                           IMPORTING messages      = lt_message
                                                     check_error   = lv_error ).
    cl_abap_unit_assert=>assert_true( lv_error ).

  ENDMETHOD.

  METHOD compare_new_changed_same.

    DATA lt_file TYPE ty_t_row.
    DATA lt_db TYPE ty_t_row.
    DATA ls_row TYPE ty_s_row.
    DATA lt_new TYPE zabap2ui5_cl_asc_transfer=>ty_t_index.
    DATA lt_changed TYPE zabap2ui5_cl_asc_transfer=>ty_t_index.
    DATA lt_missing TYPE zabap2ui5_cl_asc_transfer=>ty_t_index.
    DATA lv_same TYPE i.
    DATA lv_duplicates TYPE i.
    DATA lv_index TYPE i.

    " the table: A/1 as in the package, B/2 with another text, C/3 only here
    lt_db = rows( ).
    READ TABLE lt_db INTO ls_row INDEX 2.
    ls_row-text = `old`.
    MODIFY lt_db FROM ls_row INDEX 2.
    CLEAR ls_row.
    ls_row-id  = `C`.
    ls_row-pos = `0003`.
    INSERT ls_row INTO TABLE lt_db.

    " the package: A/1, B/2 and a new D/4
    lt_file = rows( ).
    CLEAR ls_row.
    ls_row-id  = `D`.
    ls_row-pos = `0004`.
    INSERT ls_row INTO TABLE lt_file.

    zabap2ui5_cl_asc_transfer=>compare( EXPORTING rows_db       = lt_db
                                              fields        = fields( )
                                    IMPORTING new_index     = lt_new
                                              changed_index = lt_changed
                                              missing_index = lt_missing
                                              same_count    = lv_same
                                              duplicates    = lv_duplicates
                                    CHANGING  rows_file     = lt_file ).

    cl_abap_unit_assert=>assert_equals( act = lv_same
                                        exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lv_duplicates
                                        exp = 0 ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_new )
                                        exp = 1 ).
    READ TABLE lt_new INTO lv_index INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = lv_index
                                        exp = 3 ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_changed )
                                        exp = 1 ).
    READ TABLE lt_changed INTO lv_index INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = lv_index
                                        exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_missing )
                                        exp = 1 ).
    READ TABLE lt_missing INTO lv_index INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = lv_index
                                        exp = 3 ).

  ENDMETHOD.

  METHOD compare_duplicates.

    DATA lt_file TYPE ty_t_row.
    DATA lt_db TYPE ty_t_row.
    DATA ls_row TYPE ty_s_row.
    DATA lv_duplicates TYPE i.

    lt_file = rows( ).
    READ TABLE lt_file INTO ls_row INDEX 1.
    ls_row-text = `again`.
    INSERT ls_row INTO TABLE lt_file.

    zabap2ui5_cl_asc_transfer=>compare( EXPORTING rows_db    = lt_db
                                              fields     = fields( )
                                    IMPORTING duplicates = lv_duplicates
                                    CHANGING  rows_file  = lt_file ).

    cl_abap_unit_assert=>assert_equals( act = lv_duplicates
                                        exp = 1 ).

  ENDMETHOD.

  METHOD compare_keeps_fields.

    DATA lt_file TYPE ty_t_row.
    DATA lt_db TYPE ty_t_row.
    DATA ls_row TYPE ty_s_row.
    DATA lt_keep TYPE string_table.
    DATA lt_changed TYPE zabap2ui5_cl_asc_transfer=>ty_t_index.
    DATA lv_same TYPE i.

    " the package carries no COUNT: the one of the table stays
    lt_db = rows( ).
    lt_file = rows( ).
    LOOP AT lt_file INTO ls_row.
      CLEAR ls_row-count.
      MODIFY lt_file FROM ls_row.
    ENDLOOP.
    INSERT `COUNT` INTO TABLE lt_keep.

    zabap2ui5_cl_asc_transfer=>compare( EXPORTING rows_db       = lt_db
                                              fields        = fields( )
                                              keep          = lt_keep
                                    IMPORTING changed_index = lt_changed
                                              same_count    = lv_same
                                    CHANGING  rows_file     = lt_file ).

    cl_abap_unit_assert=>assert_initial( lt_changed ).
    cl_abap_unit_assert=>assert_equals( act = lv_same
                                        exp = 2 ).
    READ TABLE lt_file INTO ls_row INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_row-count
                                        exp = -7 ).

  ENDMETHOD.

  METHOD compare_ignores_client.

    DATA lt_file TYPE ty_t_row.
    DATA lt_db TYPE ty_t_row.
    DATA ls_row TYPE ty_s_row.
    DATA lv_same TYPE i.

    " a row read from a file has no client, the row of the table has
    lt_db = rows( ).
    lt_file = rows( ).
    LOOP AT lt_file INTO ls_row.
      CLEAR ls_row-mandt.
      MODIFY lt_file FROM ls_row.
    ENDLOOP.

    zabap2ui5_cl_asc_transfer=>compare( EXPORTING rows_db    = lt_db
                                              fields     = fields( )
                                    IMPORTING same_count = lv_same
                                    CHANGING  rows_file  = lt_file ).

    cl_abap_unit_assert=>assert_equals( act = lv_same
                                        exp = 2 ).

  ENDMETHOD.

  METHOD client_rule.

    DATA ls_info TYPE zabap2ui5_cl_asc_transfer=>ty_s_info.
    DATA ls_client TYPE zabap2ui5_cl_asc_transfer=>ty_s_client.

    ls_info-client_dependent = abap_true.
    ls_info-contflag = `C`.

    ls_client-change_option = `1`.
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_transfer=>get_client_rule( info   = ls_info
                                                                                      client = ls_client )
                                        exp = zabap2ui5_cl_asc_transfer=>cs_client_rule-recording ).
    ls_client-change_option = `2`.
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_transfer=>get_client_rule( info   = ls_info
                                                                                      client = ls_client )
                                        exp = zabap2ui5_cl_asc_transfer=>cs_client_rule-locked ).
    ls_client-change_option = ``.
    cl_abap_unit_assert=>assert_initial( zabap2ui5_cl_asc_transfer=>get_client_rule( info   = ls_info
                                                                                 client = ls_client ) ).

    " application data and cross-client tables: not what the option is about
    ls_client-change_option = `2`.
    ls_info-contflag = `A`.
    cl_abap_unit_assert=>assert_initial( zabap2ui5_cl_asc_transfer=>get_client_rule( info   = ls_info
                                                                                 client = ls_client ) ).
    ls_info-contflag = `C`.
    ls_info-client_dependent = abap_false.
    cl_abap_unit_assert=>assert_initial( zabap2ui5_cl_asc_transfer=>get_client_rule( info   = ls_info
                                                                                 client = ls_client ) ).

  ENDMETHOD.

  METHOD package_round_trip.

    DATA ls_package TYPE zabap2ui5_cl_asc_transfer=>ty_s_package.
    DATA ls_back TYPE zabap2ui5_cl_asc_transfer=>ty_s_package.
    DATA ls_content TYPE zabap2ui5_cl_asc_transfer=>ty_s_content.
    DATA ls_file TYPE zabap2ui5_cl_utk_util_context=>ty_s_zip_file.

    ls_package-manifest-kind       = zabap2ui5_cl_asc_transfer=>mc_kind.
    ls_package-manifest-version    = zabap2ui5_cl_asc_transfer=>mc_version.
    ls_package-manifest-sysid      = `DEV`.
    ls_package-manifest-mandt      = `100`.
    ls_package-manifest-uname      = `DEVELOPER`.
    ls_package-manifest-created_at = `20261130120000`.
    ls_content-tabname   = `/NS/TAB`.
    ls_content-filename  = zabap2ui5_cl_asc_transfer=>get_filename( ls_content-tabname ).
    ls_content-row_count = 2.
    ls_content-condition = `LAND1 = 'DE'`.
    ls_content-fields    = fields( ).
    INSERT ls_content INTO TABLE ls_package-manifest-contents.
    ls_file-name    = ls_content-filename.
    ls_file-content = zabap2ui5_cl_utk_util_context=>conv_get_xstring_by_string(
                          zabap2ui5_cl_asc_transfer=>serialize( rows   = rows( )
                                                            fields = fields( ) ) ).
    INSERT ls_file INTO TABLE ls_package-files.

    ls_back = zabap2ui5_cl_asc_transfer=>unpack( zabap2ui5_cl_asc_transfer=>pack( ls_package ) ).

    cl_abap_unit_assert=>assert_equals( act = ls_back-manifest
                                        exp = ls_package-manifest ).
    cl_abap_unit_assert=>assert_equals( act = ls_back-files
                                        exp = ls_package-files ).

  ENDMETHOD.

  METHOD no_package_refused.

    DATA lx_error TYPE REF TO zabap2ui5_cx_utk_util_error.

    TRY.
        zabap2ui5_cl_asc_transfer=>unpack(
            zabap2ui5_cl_utk_util_context=>conv_get_xstring_by_string( `ID;NAME` ) ).
        cl_abap_unit_assert=>fail( `data that is no archive was taken` ).
      CATCH zabap2ui5_cx_utk_util_error INTO lx_error.
        cl_abap_unit_assert=>assert_bound( lx_error ).
    ENDTRY.

  ENDMETHOD.

  METHOD foreign_archive_refused.

    DATA lt_file TYPE zabap2ui5_cl_utk_util_context=>ty_t_zip_file.
    DATA ls_file TYPE zabap2ui5_cl_utk_util_context=>ty_s_zip_file.
    DATA lx_error TYPE REF TO zabap2ui5_cx_utk_util_error.

    " an archive without a manifest
    ls_file-name    = `ZTAB.txt`.
    ls_file-content = zabap2ui5_cl_utk_util_context=>conv_get_xstring_by_string( `ID` ).
    INSERT ls_file INTO TABLE lt_file.
    TRY.
        zabap2ui5_cl_asc_transfer=>unpack( zabap2ui5_cl_utk_util_context=>zip_pack( lt_file ) ).
        cl_abap_unit_assert=>fail( `an archive without a manifest was taken` ).
      CATCH zabap2ui5_cx_utk_util_error INTO lx_error.
        cl_abap_unit_assert=>assert_bound( lx_error ).
    ENDTRY.

    " a manifest of something else
    CLEAR lt_file.
    ls_file-name    = zabap2ui5_cl_asc_transfer=>mc_manifest.
    ls_file-content = zabap2ui5_cl_utk_util_context=>conv_get_xstring_by_string( `{"kind":"other","version":1}` ).
    INSERT ls_file INTO TABLE lt_file.
    TRY.
        zabap2ui5_cl_asc_transfer=>unpack( zabap2ui5_cl_utk_util_context=>zip_pack( lt_file ) ).
        cl_abap_unit_assert=>fail( `the manifest of something else was taken` ).
      CATCH zabap2ui5_cx_utk_util_error INTO lx_error.
        cl_abap_unit_assert=>assert_bound( lx_error ).
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
