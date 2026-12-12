CLASS ltcl_lock DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS locks
      RETURNING
        VALUE(result) TYPE zabap2ui5_cl_utk_util_context=>ty_t_lock.

    METHODS empty_pattern_keeps_all FOR TESTING.
    METHODS text_is_contained FOR TESTING.
    METHODS pattern_as_cp FOR TESTING.
ENDCLASS.


CLASS ltcl_lock IMPLEMENTATION.

  METHOD locks.

    DATA ls_lock TYPE zabap2ui5_cl_utk_util_context=>ty_s_lock.

    ls_lock-lock_object = `MARA`.
    ls_lock-argument    = `100000000000004711`.
    INSERT ls_lock INTO TABLE result.
    ls_lock-argument    = `100000000000004712`.
    INSERT ls_lock INTO TABLE result.
    ls_lock-lock_object = `VBAK`.
    ls_lock-argument    = `1000000815`.
    INSERT ls_lock INTO TABLE result.

  ENDMETHOD.

  METHOD empty_pattern_keeps_all.

    DATA lt_lock TYPE zabap2ui5_cl_utk_util_context=>ty_t_lock.

    lt_lock = locks( ).
    zabap2ui5_cl_asc_app_lock=>filter_by_argument( EXPORTING pattern = ` `
                                               CHANGING  locks   = lt_lock ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_lock )
                                        exp = 3 ).

  ENDMETHOD.

  METHOD text_is_contained.

    DATA lt_lock TYPE zabap2ui5_cl_utk_util_context=>ty_t_lock.
    DATA ls_lock TYPE zabap2ui5_cl_utk_util_context=>ty_s_lock.

    lt_lock = locks( ).
    zabap2ui5_cl_asc_app_lock=>filter_by_argument( EXPORTING pattern = `4711`
                                               CHANGING  locks   = lt_lock ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_lock )
                                        exp = 1 ).
    READ TABLE lt_lock INTO ls_lock INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_lock-argument
                                        exp = `100000000000004711` ).

  ENDMETHOD.

  METHOD pattern_as_cp.

    DATA lt_lock TYPE zabap2ui5_cl_utk_util_context=>ty_t_lock.

    lt_lock = locks( ).
    zabap2ui5_cl_asc_app_lock=>filter_by_argument( EXPORTING pattern = `1000000*`
                                               CHANGING  locks   = lt_lock ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_lock )
                                        exp = 3 ).

    lt_lock = locks( ).
    zabap2ui5_cl_asc_app_lock=>filter_by_argument( EXPORTING pattern = `10000008+5`
                                               CHANGING  locks   = lt_lock ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_lock )
                                        exp = 1 ).

  ENDMETHOD.

ENDCLASS.
