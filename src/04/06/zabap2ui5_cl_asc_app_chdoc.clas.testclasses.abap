CLASS ltcl_chdoc DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS rows
      RETURNING
        VALUE(result) TYPE zabap2ui5_cl_utk_util_context=>ty_t_changdoc.

    METHODS newest_first FOR TESTING.
    METHODS cut_at_max_rows FOR TESTING.
    METHODS factory_presets FOR TESTING.
ENDCLASS.


CLASS ltcl_chdoc IMPLEMENTATION.

  METHOD rows.

    DATA ls_row TYPE zabap2ui5_cl_utk_util_context=>ty_s_changdoc.

    ls_row-changenr = `1`.
    ls_row-udate    = '20261101'.
    ls_row-utime    = '120000'.
    INSERT ls_row INTO TABLE result.
    ls_row-changenr = `3`.
    ls_row-udate    = '20261128'.
    ls_row-utime    = '080000'.
    INSERT ls_row INTO TABLE result.
    ls_row-changenr = `2`.
    ls_row-udate    = '20261101'.
    ls_row-utime    = '130000'.
    INSERT ls_row INTO TABLE result.

  ENDMETHOD.

  METHOD newest_first.

    DATA lt_row TYPE zabap2ui5_cl_utk_util_context=>ty_t_changdoc.
    DATA ls_row TYPE zabap2ui5_cl_utk_util_context=>ty_s_changdoc.
    DATA lv_more TYPE abap_bool.

    lt_row = rows( ).
    zabap2ui5_cl_asc_app_chdoc=>sort_rows( IMPORTING more = lv_more
                                       CHANGING  rows = lt_row ).

    cl_abap_unit_assert=>assert_false( lv_more ).
    READ TABLE lt_row INTO ls_row INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_row-changenr
                                        exp = `3` ).
    READ TABLE lt_row INTO ls_row INDEX 2.
    cl_abap_unit_assert=>assert_equals( act = ls_row-changenr
                                        exp = `2` ).

  ENDMETHOD.

  METHOD cut_at_max_rows.

    DATA lt_row TYPE zabap2ui5_cl_utk_util_context=>ty_t_changdoc.
    DATA lv_more TYPE abap_bool.

    lt_row = rows( ).
    zabap2ui5_cl_asc_app_chdoc=>sort_rows( EXPORTING max_rows = 2
                                       IMPORTING more     = lv_more
                                       CHANGING  rows     = lt_row ).

    cl_abap_unit_assert=>assert_true( lv_more ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_row )
                                        exp = 2 ).

  ENDMETHOD.

  METHOD factory_presets.

    DATA lo_app TYPE REF TO zabap2ui5_cl_asc_app_chdoc.

    lo_app = zabap2ui5_cl_asc_app_chdoc=>factory( i_objectclass = `material`
                                              i_objectid    = `4711` ).

    cl_abap_unit_assert=>assert_equals( act = lo_app->mv_objectclass
                                        exp = `MATERIAL` ).
    cl_abap_unit_assert=>assert_equals( act = lo_app->mv_objectid
                                        exp = `4711` ).

  ENDMETHOD.

ENDCLASS.
