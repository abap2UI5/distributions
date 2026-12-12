CLASS ltcl_toc DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS rows_grouped_by_request FOR TESTING.
    METHODS task_takes_target_of_request FOR TESTING.
    METHODS status_text FOR TESTING.
    METHODS highlight_of_rc FOR TESTING.
ENDCLASS.


CLASS ltcl_toc IMPLEMENTATION.

  METHOD rows_grouped_by_request.

    DATA lt_req TYPE zabap2ui5_cl_utk_util_context=>ty_t_tr_header.
    DATA ls_req TYPE zabap2ui5_cl_utk_util_context=>ty_s_tr_header.
    DATA lt_row TYPE zabap2ui5_cl_asc_app_toc=>ty_t_row.
    DATA ls_row TYPE zabap2ui5_cl_asc_app_toc=>ty_s_row.

    " an older request with a task of today, and a newer request
    ls_req-trkorr = `DEVK900010`.
    ls_req-type   = `K`.
    ls_req-date   = '20261101'.
    ls_req-status = `D`.
    ls_req-target = `QAS`.
    INSERT ls_req INTO TABLE lt_req.
    ls_req-trkorr = `DEVK900011`.
    ls_req-type   = `S`.
    ls_req-parent = `DEVK900010`.
    ls_req-date   = '20261129'.
    CLEAR ls_req-target.
    INSERT ls_req INTO TABLE lt_req.
    CLEAR ls_req.
    ls_req-trkorr = `DEVK900020`.
    ls_req-type   = `K`.
    ls_req-date   = '20261115'.
    ls_req-status = `R`.
    INSERT ls_req INTO TABLE lt_req.

    lt_row = zabap2ui5_cl_asc_app_toc=>rows_by_requests( lt_req ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_row )
                                        exp = 3 ).
    READ TABLE lt_row INTO ls_row INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_row-transport
                                        exp = `DEVK900020` ).
    READ TABLE lt_row INTO ls_row INDEX 2.
    cl_abap_unit_assert=>assert_equals( act = ls_row-transport
                                        exp = `DEVK900010` ).
    READ TABLE lt_row INTO ls_row INDEX 3.
    cl_abap_unit_assert=>assert_equals( act = ls_row-transport
                                        exp = `DEVK900011` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-main_transport
                                        exp = `DEVK900010` ).

  ENDMETHOD.

  METHOD task_takes_target_of_request.

    DATA lt_req TYPE zabap2ui5_cl_utk_util_context=>ty_t_tr_header.
    DATA ls_req TYPE zabap2ui5_cl_utk_util_context=>ty_s_tr_header.
    DATA lt_row TYPE zabap2ui5_cl_asc_app_toc=>ty_t_row.
    DATA ls_row TYPE zabap2ui5_cl_asc_app_toc=>ty_s_row.

    ls_req-trkorr = `DEVK900010`.
    ls_req-target = `/GROUP/`.
    INSERT ls_req INTO TABLE lt_req.
    CLEAR ls_req.
    ls_req-trkorr = `DEVK900011`.
    ls_req-parent = `DEVK900010`.
    INSERT ls_req INTO TABLE lt_req.

    lt_row = zabap2ui5_cl_asc_app_toc=>rows_by_requests( lt_req ).

    READ TABLE lt_row INTO ls_row WITH KEY transport = `DEVK900011`.
    cl_abap_unit_assert=>assert_equals( act = ls_row-target_system
                                        exp = `/GROUP/` ).

  ENDMETHOD.

  METHOD status_text.

    DATA lt_req TYPE zabap2ui5_cl_utk_util_context=>ty_t_tr_header.
    DATA ls_req TYPE zabap2ui5_cl_utk_util_context=>ty_s_tr_header.
    DATA lt_row TYPE zabap2ui5_cl_asc_app_toc=>ty_t_row.
    DATA ls_row TYPE zabap2ui5_cl_asc_app_toc=>ty_s_row.

    ls_req-trkorr = `A`.
    ls_req-status = `L`.
    INSERT ls_req INTO TABLE lt_req.
    ls_req-trkorr = `B`.
    ls_req-status = `N`.
    INSERT ls_req INTO TABLE lt_req.

    lt_row = zabap2ui5_cl_asc_app_toc=>rows_by_requests( lt_req ).

    READ TABLE lt_row INTO ls_row WITH KEY transport = `A`.
    cl_abap_unit_assert=>assert_equals( act = ls_row-released_text
                                        exp = `Open` ).
    READ TABLE lt_row INTO ls_row WITH KEY transport = `B`.
    cl_abap_unit_assert=>assert_equals( act = ls_row-released_text
                                        exp = `Released` ).

  ENDMETHOD.

  METHOD highlight_of_rc.

    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_toc=>highlight_by_rc( 0 )
                                        exp = `Success` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_toc=>highlight_by_rc( 4 )
                                        exp = `Warning` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_toc=>highlight_by_rc( 8 )
                                        exp = `Error` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_toc=>highlight_by_rc( 152 )
                                        exp = `Error` ).

  ENDMETHOD.

ENDCLASS.
