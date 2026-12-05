CLASS ltcl_mass_tr DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS selection_names_and_patterns FOR TESTING.
    METHODS selection_excludes FOR TESTING.
    METHODS selection_once_per_entry FOR TESTING.
    METHODS selection_refuses_other_chars FOR TESTING.
    METHODS selection_needs_an_include FOR TESTING.
    METHODS selection_empty_refused FOR TESTING.
    METHODS names_only_plain_includes FOR TESTING.
    METHODS tabkey_generic FOR TESTING.
    METHODS check_transparent_only FOR TESTING.
    METHODS check_temporary_data FOR TESTING.
    METHODS check_client_settings FOR TESTING.
    METHODS check_cross_client_free FOR TESTING.
    METHODS check_application_data_warns FOR TESTING.

    METHODS get_info
      IMPORTING
        contflag         TYPE string DEFAULT `C`
        client_dependent TYPE abap_bool DEFAULT abap_true
      PREFERRED PARAMETER contflag
      RETURNING
        VALUE(result)    TYPE zabap2ui5_cl_asc_transfer=>ty_s_info.

    METHODS get_parse_error
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.
ENDCLASS.


CLASS ltcl_mass_tr IMPLEMENTATION.

  METHOD get_info.

    result-tabname          = `ZTAB`.
    result-check_exists     = abap_true.
    result-tabclass         = `TRANSP`.
    result-contflag         = contflag.
    result-client_dependent = client_dependent.

  ENDMETHOD.

  METHOD get_parse_error.

    DATA lx_error TYPE REF TO zabap2ui5_cx_utk_util_error.

    TRY.
        zabap2ui5_cl_asc_mass_tr=>parse_selection( val ).
      CATCH zabap2ui5_cx_utk_util_error INTO lx_error.
        result = lx_error->get_text( ).
    ENDTRY.

  ENDMETHOD.

  METHOD selection_names_and_patterns.

    DATA lt_range TYPE zabap2ui5_cl_asc_mass_tr=>ty_t_range.
    DATA ls_range TYPE zabap2ui5_cl_asc_mass_tr=>ty_s_range.

    lt_range = zabap2ui5_cl_asc_mass_tr=>parse_selection( |/abc/tab*\nztab, z+b| ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_range )
                                        exp = 3 ).
    READ TABLE lt_range INTO ls_range INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_range-sign
                                        exp = `I` ).
    cl_abap_unit_assert=>assert_equals( act = ls_range-option
                                        exp = `CP` ).
    cl_abap_unit_assert=>assert_equals( act = ls_range-low
                                        exp = `/ABC/TAB*` ).
    READ TABLE lt_range INTO ls_range INDEX 2.
    cl_abap_unit_assert=>assert_equals( act = ls_range-option
                                        exp = `EQ` ).
    cl_abap_unit_assert=>assert_equals( act = ls_range-low
                                        exp = `ZTAB` ).
    READ TABLE lt_range INTO ls_range INDEX 3.
    cl_abap_unit_assert=>assert_equals( act = ls_range-option
                                        exp = `CP` ).

  ENDMETHOD.

  METHOD selection_excludes.

    DATA lt_range TYPE zabap2ui5_cl_asc_mass_tr=>ty_t_range.
    DATA ls_range TYPE zabap2ui5_cl_asc_mass_tr=>ty_s_range.
    DATA lv_name TYPE c LENGTH 30.
    DATA lv_in TYPE abap_bool.

    lt_range = zabap2ui5_cl_asc_mass_tr=>parse_selection( `ZTAB* -ZTAB_LOG` ).

    READ TABLE lt_range INTO ls_range INDEX 2.
    cl_abap_unit_assert=>assert_equals( act = ls_range-sign
                                        exp = `E` ).
    cl_abap_unit_assert=>assert_equals( act = ls_range-low
                                        exp = `ZTAB_LOG` ).

    " the range is what the dictionary read is filtered with - and _ is no
    " wildcard in a pattern of CP
    lv_name = `ZTAB_LOG`.
    lv_in = boolc( lv_name IN lt_range ).
    cl_abap_unit_assert=>assert_false( lv_in ).
    lv_name = `ZTAB_ITEM`.
    lv_in = boolc( lv_name IN lt_range ).
    cl_abap_unit_assert=>assert_true( lv_in ).
    lv_name = `ZTXB`.
    lv_in = boolc( lv_name IN lt_range ).
    cl_abap_unit_assert=>assert_false( lv_in ).

  ENDMETHOD.

  METHOD selection_once_per_entry.

    DATA lt_range TYPE zabap2ui5_cl_asc_mass_tr=>ty_t_range.

    lt_range = zabap2ui5_cl_asc_mass_tr=>parse_selection( |ZTAB\nztab;ZTAB| ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_range )
                                        exp = 1 ).

  ENDMETHOD.

  METHOD selection_refuses_other_chars.

    " nothing but a name or a pattern reaches the WHERE of the dictionary
    cl_abap_unit_assert=>assert_char_cp( act = get_parse_error( `ZTAB'` )
                                         exp = `*no table name*` ).
    cl_abap_unit_assert=>assert_char_cp( act = get_parse_error( `ZTAB%` )
                                         exp = `*no table name*` ).
    cl_abap_unit_assert=>assert_char_cp( act = get_parse_error( `ZTABLE_WITH_A_NAME_FAR_TOO_LONG_` )
                                         exp = `*no table name*` ).
    cl_abap_unit_assert=>assert_char_cp( act = get_parse_error( `-` )
                                         exp = `*no table name*` ).

  ENDMETHOD.

  METHOD selection_needs_an_include.

    " exclusions alone would select every table of the system
    cl_abap_unit_assert=>assert_char_cp( act = get_parse_error( `-ZTAB*` )
                                         exp = `*include*` ).

  ENDMETHOD.

  METHOD selection_empty_refused.

    cl_abap_unit_assert=>assert_not_initial( get_parse_error( |  \n | ) ).

  ENDMETHOD.

  METHOD names_only_plain_includes.

    DATA lt_name TYPE string_table.

    lt_name = zabap2ui5_cl_asc_mass_tr=>get_names(
        zabap2ui5_cl_asc_mass_tr=>parse_selection( `ZTAB ZA* ZLOG -ZLOG -ZB` ) ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_name )
                                        exp = 1 ).
    READ TABLE lt_name WITH KEY table_line = `ZTAB` TRANSPORTING NO FIELDS.
    cl_abap_unit_assert=>assert_subrc( ).

  ENDMETHOD.

  METHOD tabkey_generic.

    cl_abap_unit_assert=>assert_equals(
      act = zabap2ui5_cl_asc_mass_tr=>get_tabkey( client_dependent = abap_true
                                              mandt            = `100` )
      exp = `100*` ).
    cl_abap_unit_assert=>assert_equals(
      act = zabap2ui5_cl_asc_mass_tr=>get_tabkey( client_dependent = abap_false
                                              mandt            = `100` )
      exp = `*` ).

  ENDMETHOD.

  METHOD check_transparent_only.

    DATA ls_info TYPE zabap2ui5_cl_asc_transfer=>ty_s_info.
    DATA ls_client TYPE zabap2ui5_cl_asc_transfer=>ty_s_client.

    ls_info = get_info( ).
    cl_abap_unit_assert=>assert_false(
      zabap2ui5_cl_asc_mass_tr=>check_table( info   = ls_info
                                         client = ls_client )-check_error ).

    ls_info-tabclass = `POOL`.
    cl_abap_unit_assert=>assert_true(
      zabap2ui5_cl_asc_mass_tr=>check_table( info   = ls_info
                                         client = ls_client )-check_error ).

    ls_info = get_info( ).
    ls_info-check_exists = abap_false.
    cl_abap_unit_assert=>assert_true(
      zabap2ui5_cl_asc_mass_tr=>check_table( info   = ls_info
                                         client = ls_client )-check_error ).

  ENDMETHOD.

  METHOD check_temporary_data.

    DATA ls_client TYPE zabap2ui5_cl_asc_transfer=>ty_s_client.

    cl_abap_unit_assert=>assert_true(
      zabap2ui5_cl_asc_mass_tr=>check_table( info   = get_info( `L` )
                                         client = ls_client )-check_error ).

  ENDMETHOD.

  METHOD check_client_settings.

    DATA ls_client TYPE zabap2ui5_cl_asc_transfer=>ty_s_client.
    DATA ls_check TYPE zabap2ui5_cl_asc_mass_tr=>ty_s_check.

    " automatic recording: a request is what the tool asks for anyway
    ls_client-change_option = `1`.
    ls_check = zabap2ui5_cl_asc_mass_tr=>check_table( info   = get_info( `C` )
                                                  client = ls_client ).
    cl_abap_unit_assert=>assert_false( ls_check-check_error ).

    ls_client-change_option = `2`.
    ls_check = zabap2ui5_cl_asc_mass_tr=>check_table( info   = get_info( `G` )
                                                  client = ls_client ).
    cl_abap_unit_assert=>assert_true( ls_check-check_error ).
    cl_abap_unit_assert=>assert_char_cp( act = ls_check-message
                                         exp = `*SCC4*` ).

    ls_client-change_option = `3`.
    ls_check = zabap2ui5_cl_asc_mass_tr=>check_table( info   = get_info( `C` )
                                                  client = ls_client ).
    cl_abap_unit_assert=>assert_true( ls_check-check_error ).

    " the change option is about customizing - not about application data
    ls_check = zabap2ui5_cl_asc_mass_tr=>check_table( info   = get_info( `A` )
                                                  client = ls_client ).
    cl_abap_unit_assert=>assert_false( ls_check-check_error ).

  ENDMETHOD.

  METHOD check_cross_client_free.

    DATA ls_client TYPE zabap2ui5_cl_asc_transfer=>ty_s_client.

    " as SM30: the client-specific setting covers client-dependent tables
    ls_client-change_option = `2`.
    cl_abap_unit_assert=>assert_false(
      zabap2ui5_cl_asc_mass_tr=>check_table( info   = get_info( contflag         = `C`
                                                            client_dependent = abap_false )
                                         client = ls_client )-check_error ).

  ENDMETHOD.

  METHOD check_application_data_warns.

    DATA ls_client TYPE zabap2ui5_cl_asc_transfer=>ty_s_client.
    DATA ls_check TYPE zabap2ui5_cl_asc_mass_tr=>ty_s_check.

    ls_check = zabap2ui5_cl_asc_mass_tr=>check_table( info   = get_info( `A` )
                                                  client = ls_client ).
    cl_abap_unit_assert=>assert_false( ls_check-check_error ).
    cl_abap_unit_assert=>assert_true( ls_check-check_warning ).

    ls_check = zabap2ui5_cl_asc_mass_tr=>check_table( info   = get_info( `S` )
                                                  client = ls_client ).
    cl_abap_unit_assert=>assert_true( ls_check-check_warning ).

    ls_check = zabap2ui5_cl_asc_mass_tr=>check_table( info   = get_info( `C` )
                                                  client = ls_client ).
    cl_abap_unit_assert=>assert_false( ls_check-check_warning ).

  ENDMETHOD.

ENDCLASS.
