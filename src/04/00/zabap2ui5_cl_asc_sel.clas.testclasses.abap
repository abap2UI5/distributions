CLASS ltcl_sel DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS filter
      RETURNING
        VALUE(result) TYPE zabap2ui5_cl_utk_util_context=>ty_t_filter_multi.

    METHODS range_by_name FOR TESTING.
    METHODS range_unknown_name FOR TESTING.
    METHODS single_eq FOR TESTING.
    METHODS single_pattern_is_none FOR TESTING.
    METHODS single_two_rows_is_none FOR TESTING.
    METHODS date_both_forms FOR TESTING.
    METHODS date_invalid FOR TESTING.
    METHODS input_eq_and_cp FOR TESTING.
    METHODS input_several_values FOR TESTING.
    METHODS pattern_one_value FOR TESTING.
    METHODS date_time_as_text FOR TESTING.
ENDCLASS.


CLASS ltcl_sel IMPLEMENTATION.

  METHOD filter.

    DATA ls_filter TYPE zabap2ui5_cl_utk_util_context=>ty_s_filter_multi.
    DATA ls_range TYPE zabap2ui5_cl_utk_util_context=>ty_s_range.

    ls_filter-name = `OBJECT`.
    ls_range-sign = `I`.
    ls_range-option = `EQ`.
    ls_range-low = `ZAPP`.
    INSERT ls_range INTO TABLE ls_filter-t_range.
    INSERT ls_filter INTO TABLE result.

    CLEAR ls_filter.
    ls_filter-name = `USER`.
    ls_range-option = `CP`.
    ls_range-low = `AB*`.
    INSERT ls_range INTO TABLE ls_filter-t_range.
    INSERT ls_filter INTO TABLE result.

    CLEAR ls_filter.
    ls_filter-name = `SUBOBJECT`.
    ls_range-option = `EQ`.
    ls_range-low = `A`.
    INSERT ls_range INTO TABLE ls_filter-t_range.
    ls_range-low = `B`.
    INSERT ls_range INTO TABLE ls_filter-t_range.
    INSERT ls_filter INTO TABLE result.

  ENDMETHOD.

  METHOD range_by_name.

    cl_abap_unit_assert=>assert_equals(
      act = lines( zabap2ui5_cl_asc_sel=>range( filter = filter( )
                                            name   = `subobject` ) )
      exp = 2 ).

  ENDMETHOD.

  METHOD range_unknown_name.

    cl_abap_unit_assert=>assert_initial(
      zabap2ui5_cl_asc_sel=>range( filter = filter( )
                               name   = `NOTHING` ) ).

  ENDMETHOD.

  METHOD single_eq.

    cl_abap_unit_assert=>assert_equals(
      act = zabap2ui5_cl_asc_sel=>single( filter = filter( )
                                      name   = `OBJECT` )
      exp = `ZAPP` ).

  ENDMETHOD.

  METHOD single_pattern_is_none.

    cl_abap_unit_assert=>assert_initial(
      zabap2ui5_cl_asc_sel=>single( filter = filter( )
                                name   = `USER` ) ).

  ENDMETHOD.

  METHOD single_two_rows_is_none.

    cl_abap_unit_assert=>assert_initial(
      zabap2ui5_cl_asc_sel=>single( filter = filter( )
                                name   = `SUBOBJECT` ) ).

  ENDMETHOD.

  METHOD date_both_forms.

    DATA lv_exp TYPE d VALUE '20261129'.

    cl_abap_unit_assert=>assert_equals(
      act = zabap2ui5_cl_asc_sel=>date( `20261129` )
      exp = lv_exp ).
    cl_abap_unit_assert=>assert_equals(
      act = zabap2ui5_cl_asc_sel=>date( `2026-11-29` )
      exp = lv_exp ).

  ENDMETHOD.

  METHOD date_invalid.

    cl_abap_unit_assert=>assert_initial( zabap2ui5_cl_asc_sel=>date( `` ) ).
    cl_abap_unit_assert=>assert_initial( zabap2ui5_cl_asc_sel=>date( `29.11.2026` ) ).
    cl_abap_unit_assert=>assert_initial( zabap2ui5_cl_asc_sel=>date( `2026112` ) ).

  ENDMETHOD.

  METHOD input_eq_and_cp.

    DATA lt_range TYPE zabap2ui5_cl_utk_util_context=>ty_t_range.
    DATA ls_range TYPE zabap2ui5_cl_utk_util_context=>ty_s_range.

    cl_abap_unit_assert=>assert_initial( zabap2ui5_cl_asc_sel=>range_by_input( ` ` ) ).

    lt_range = zabap2ui5_cl_asc_sel=>range_by_input( `DEVK900001` ).
    READ TABLE lt_range INTO ls_range INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_range-option
                                        exp = `EQ` ).

    lt_range = zabap2ui5_cl_asc_sel=>range_by_input( `*fix*` ).
    READ TABLE lt_range INTO ls_range INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_range-option
                                        exp = `CP` ).
    cl_abap_unit_assert=>assert_equals( act = ls_range-low
                                        exp = `*fix*` ).

  ENDMETHOD.

  METHOD input_several_values.

    DATA lt_range TYPE zabap2ui5_cl_utk_util_context=>ty_t_range.
    DATA ls_range TYPE zabap2ui5_cl_utk_util_context=>ty_s_range.

    lt_range = zabap2ui5_cl_asc_sel=>ranges_by_input( `VA*, !VA05 , ZA..ZC,, MM01` ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_range )
                                        exp = 4 ).
    READ TABLE lt_range INTO ls_range INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = |{ ls_range-sign }{ ls_range-option }{ ls_range-low }|
                                        exp = `ICPVA*` ).
    READ TABLE lt_range INTO ls_range INDEX 2.
    cl_abap_unit_assert=>assert_equals( act = |{ ls_range-sign }{ ls_range-option }{ ls_range-low }|
                                        exp = `EEQVA05` ).
    READ TABLE lt_range INTO ls_range INDEX 3.
    cl_abap_unit_assert=>assert_equals( act = |{ ls_range-sign }{ ls_range-option }{ ls_range-low }-{ ls_range-high }|
                                        exp = `IBTZA-ZC` ).
    READ TABLE lt_range INTO ls_range INDEX 4.
    cl_abap_unit_assert=>assert_equals( act = |{ ls_range-sign }{ ls_range-option }{ ls_range-low }|
                                        exp = `IEQMM01` ).

    cl_abap_unit_assert=>assert_initial( zabap2ui5_cl_asc_sel=>ranges_by_input( `  ` ) ).

  ENDMETHOD.

  METHOD pattern_one_value.

    DATA lt_filter TYPE zabap2ui5_cl_utk_util_context=>ty_t_filter_multi.
    DATA ls_filter TYPE zabap2ui5_cl_utk_util_context=>ty_s_filter_multi.
    DATA ls_range TYPE zabap2ui5_cl_utk_util_context=>ty_s_range.

    lt_filter = filter( ).
    " one value and one pattern are both handed on
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_sel=>pattern( filter = lt_filter
                                                                         name   = `object` )
                                        exp = `ZAPP` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_sel=>pattern( filter = lt_filter
                                                                         name   = `USER` )
                                        exp = `AB*` ).
    cl_abap_unit_assert=>assert_initial( zabap2ui5_cl_asc_sel=>pattern( filter = lt_filter
                                                                    name   = `NONE` ) ).

    " an exclusion and more than one row are not
    CLEAR lt_filter.
    ls_filter-name = `QUEUE`.
    ls_range-sign = `E`.
    ls_range-option = `EQ`.
    ls_range-low = `Q1`.
    INSERT ls_range INTO TABLE ls_filter-t_range.
    INSERT ls_filter INTO TABLE lt_filter.
    cl_abap_unit_assert=>assert_initial( zabap2ui5_cl_asc_sel=>pattern( filter = lt_filter
                                                                    name   = `QUEUE` ) ).

    CLEAR: lt_filter, ls_filter.
    ls_filter-name = `QUEUE`.
    ls_range-sign = `I`.
    INSERT ls_range INTO TABLE ls_filter-t_range.
    ls_range-low = `Q2`.
    INSERT ls_range INTO TABLE ls_filter-t_range.
    INSERT ls_filter INTO TABLE lt_filter.
    cl_abap_unit_assert=>assert_initial( zabap2ui5_cl_asc_sel=>pattern( filter = lt_filter
                                                                    name   = `QUEUE` ) ).

  ENDMETHOD.

  METHOD date_time_as_text.

    DATA lv_date TYPE d.
    DATA lv_time TYPE t.

    lv_time = '101500'.
    cl_abap_unit_assert=>assert_initial( zabap2ui5_cl_asc_sel=>date_time_text( date = lv_date
                                                                           time = lv_time ) ).
    lv_date = '20261202'.
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_sel=>date_time_text( date = lv_date
                                                                                time = lv_time )
                                        exp = `2026-12-02 10:15:00` ).

  ENDMETHOD.

ENDCLASS.
