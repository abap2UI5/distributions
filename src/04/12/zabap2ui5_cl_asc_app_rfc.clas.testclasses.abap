CLASS ltcl_rfc DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS queues
      RETURNING
        VALUE(result) TYPE zabap2ui5_cl_utk_util_context=>ty_t_qrfc_queue.

    METHODS trfc_status_colour FOR TESTING.
    METHODS queue_status_colour FOR TESTING.
    METHODS trfc_as_row FOR TESTING.
    METHODS queue_as_row FOR TESTING.
    METHODS no_range_keeps_all_queues FOR TESTING.
    METHODS queues_by_name_and_status FOR TESTING.
    METHODS queues_by_destination FOR TESTING.
    METHODS detail_of_a_call FOR TESTING.
    METHODS detail_of_a_queue FOR TESTING.
ENDCLASS.


CLASS ltcl_rfc IMPLEMENTATION.

  METHOD queues.

    DATA ls_queue TYPE zabap2ui5_cl_utk_util_context=>ty_s_qrfc_queue.

    ls_queue-qname  = `ZSALES_001`.
    ls_queue-dest   = `ERPCLNT100`.
    ls_queue-qstate = `SYSFAIL`.
    ls_queue-qdeep  = 12.
    INSERT ls_queue INTO TABLE result.
    ls_queue-qname  = `ZSALES_002`.
    ls_queue-qstate = `READY`.
    ls_queue-qdeep  = 1.
    INSERT ls_queue INTO TABLE result.
    ls_queue-qname  = `ZSTOCK_001`.
    ls_queue-dest   = `WMSCLNT200`.
    ls_queue-qstate = `SYSFAIL`.
    INSERT ls_queue INTO TABLE result.

  ENDMETHOD.

  METHOD trfc_status_colour.

    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_rfc=>trfc_state( `SYSFAIL` )
                                        exp = `Error` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_rfc=>trfc_state( `cpicerr` )
                                        exp = `Error` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_rfc=>trfc_state( `SYSLOAD` )
                                        exp = `Warning` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_rfc=>trfc_state( `RECORDED` )
                                        exp = `None` ).

  ENDMETHOD.

  METHOD queue_status_colour.

    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_rfc=>queue_state( `SYSFAIL` )
                                        exp = `Error` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_rfc=>queue_state( `STOP` )
                                        exp = `Warning` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_rfc=>queue_state( `RUNNING` )
                                        exp = `Information` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_rfc=>queue_state( `READY` )
                                        exp = `None` ).

  ENDMETHOD.

  METHOD trfc_as_row.

    DATA ls_trfc TYPE zabap2ui5_cl_utk_util_context=>ty_s_trfc.
    DATA ls_row TYPE zabap2ui5_cl_asc_app_rfc=>ty_s_row.

    ls_trfc-tid        = `0A1B2C3D4E5F0A1B2C3D4E5F`.
    ls_trfc-luw_count  = `1`.
    ls_trfc-dest       = `ERPCLNT100`.
    ls_trfc-function   = `IDOC_INBOUND_ASYNCHRONOUS`.
    ls_trfc-status     = `CPICERR`.
    ls_trfc-error_text = `Connection refused`.
    ls_trfc-user       = `BATCH`.
    ls_trfc-date       = '20261202'.
    ls_trfc-time       = '101500'.
    ls_trfc-retries    = 3.

    ls_row = zabap2ui5_cl_asc_app_rfc=>row_by_trfc( val    = ls_trfc
                                                row_id = `7` ).

    cl_abap_unit_assert=>assert_equals( act = ls_row-row_id
                                        exp = `7` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-function
                                        exp = `IDOC_INBOUND_ASYNCHRONOUS` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-state
                                        exp = `Error` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-called
                                        exp = `2026-12-02 10:15:00` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-retries
                                        exp = `3` ).

  ENDMETHOD.

  METHOD queue_as_row.

    DATA lt_queue TYPE zabap2ui5_cl_utk_util_context=>ty_t_qrfc_queue.
    DATA ls_queue TYPE zabap2ui5_cl_utk_util_context=>ty_s_qrfc_queue.
    DATA ls_row TYPE zabap2ui5_cl_asc_app_rfc=>ty_s_queue.

    lt_queue = queues( ).
    READ TABLE lt_queue INTO ls_queue INDEX 1.
    ls_row = zabap2ui5_cl_asc_app_rfc=>row_by_queue( val    = ls_queue
                                                 row_id = `1` ).

    cl_abap_unit_assert=>assert_equals( act = ls_row-qname
                                        exp = `ZSALES_001` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-qdeep
                                        exp = `12` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-state
                                        exp = `Error` ).

  ENDMETHOD.

  METHOD no_range_keeps_all_queues.

    DATA lt_queue TYPE zabap2ui5_cl_utk_util_context=>ty_t_qrfc_queue.

    lt_queue = queues( ).
    zabap2ui5_cl_asc_app_rfc=>filter_queues( CHANGING queues = lt_queue ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_queue )
                                        exp = 3 ).

  ENDMETHOD.

  METHOD queues_by_name_and_status.

    DATA lt_queue TYPE zabap2ui5_cl_utk_util_context=>ty_t_qrfc_queue.
    DATA ls_queue TYPE zabap2ui5_cl_utk_util_context=>ty_s_qrfc_queue.

    lt_queue = queues( ).
    zabap2ui5_cl_asc_app_rfc=>filter_queues(
      EXPORTING t_queue  = zabap2ui5_cl_asc_sel=>range_by_input( `ZSALES*` )
                t_status = zabap2ui5_cl_asc_sel=>range_by_input( `SYSFAIL` )
      CHANGING  queues   = lt_queue ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_queue )
                                        exp = 1 ).
    READ TABLE lt_queue INTO ls_queue INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_queue-qname
                                        exp = `ZSALES_001` ).

  ENDMETHOD.

  METHOD queues_by_destination.

    DATA lt_queue TYPE zabap2ui5_cl_utk_util_context=>ty_t_qrfc_queue.

    lt_queue = queues( ).
    zabap2ui5_cl_asc_app_rfc=>filter_queues(
      EXPORTING t_dest = zabap2ui5_cl_asc_sel=>range_by_input( `WMSCLNT200` )
      CHANGING  queues = lt_queue ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_queue )
                                        exp = 1 ).

  ENDMETHOD.

  METHOD detail_of_a_call.

    DATA ls_row TYPE zabap2ui5_cl_asc_app_rfc=>ty_s_row.
    DATA lt_detail TYPE zabap2ui5_cl_utk_util_context=>ty_t_name_value.
    DATA ls_detail TYPE zabap2ui5_cl_utk_util_context=>ty_s_name_value.

    ls_row-tid        = `0A1B`.
    ls_row-error_text = `Connection refused`.
    ls_row-host       = `apphost01`.

    lt_detail = zabap2ui5_cl_asc_app_rfc=>detail_by_row( ls_row ).

    READ TABLE lt_detail INTO ls_detail WITH KEY n = `Transaction ID`.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
    cl_abap_unit_assert=>assert_equals( act = ls_detail-v
                                        exp = `0A1B` ).
    READ TABLE lt_detail INTO ls_detail WITH KEY n = `Error`.
    cl_abap_unit_assert=>assert_equals( act = ls_detail-v
                                        exp = `Connection refused` ).
    READ TABLE lt_detail INTO ls_detail WITH KEY n = `Host`.
    cl_abap_unit_assert=>assert_equals( act = ls_detail-v
                                        exp = `apphost01` ).

  ENDMETHOD.

  METHOD detail_of_a_queue.

    DATA ls_queue TYPE zabap2ui5_cl_asc_app_rfc=>ty_s_queue.
    DATA lt_detail TYPE zabap2ui5_cl_utk_util_context=>ty_t_name_value.
    DATA ls_detail TYPE zabap2ui5_cl_utk_util_context=>ty_s_name_value.

    ls_queue-qname = `ZSALES_001`.
    ls_queue-qdeep = `12`.

    lt_detail = zabap2ui5_cl_asc_app_rfc=>detail_by_queue( ls_queue ).

    READ TABLE lt_detail INTO ls_detail WITH KEY n = `Queue`.
    cl_abap_unit_assert=>assert_equals( act = ls_detail-v
                                        exp = `ZSALES_001` ).
    READ TABLE lt_detail INTO ls_detail WITH KEY n = `Entries`.
    cl_abap_unit_assert=>assert_equals( act = ls_detail-v
                                        exp = `12` ).

  ENDMETHOD.

ENDCLASS.
