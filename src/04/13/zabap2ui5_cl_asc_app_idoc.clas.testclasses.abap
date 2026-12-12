CLASS ltcl_idoc DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS status_in_words FOR TESTING.
    METHODS status_colour FOR TESTING.
    METHODS direction_in_words FOR TESTING.
    METHODS partner_with_its_parts FOR TESTING.
    METHODS idoc_as_row FOR TESTING.
    METHODS status_record_by_message FOR TESTING.
    METHODS status_record_by_status FOR TESTING.
ENDCLASS.


CLASS ltcl_idoc IMPLEMENTATION.

  METHOD status_in_words.

    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_idoc=>status_text( `53` )
                                        exp = `Application document posted` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_idoc=>status_text( `51` )
                                        exp = `Application document not posted` ).
    " a status the list does not know stays its code
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_idoc=>status_text( `99` )
                                        exp = `99` ).

  ENDMETHOD.

  METHOD status_colour.

    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_idoc=>status_state( `51` )
                                        exp = `Error` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_idoc=>status_state( `02` )
                                        exp = `Error` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_idoc=>status_state( `52` )
                                        exp = `Warning` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_idoc=>status_state( `53` )
                                        exp = `Success` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_idoc=>status_state( `64` )
                                        exp = `None` ).

  ENDMETHOD.

  METHOD direction_in_words.

    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_idoc=>direction_text( `1` )
                                        exp = `Outbound` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_idoc=>direction_text( `2` )
                                        exp = `Inbound` ).

  ENDMETHOD.

  METHOD partner_with_its_parts.

    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_idoc=>partner_text( type    = `LS`
                                                                                   partner = `ERPCLNT100`
                                                                                   port    = `SAPERP` )
                                        exp = `LS ERPCLNT100 (SAPERP)` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_idoc=>partner_text( type    = `KU`
                                                                                   partner = `4711`
                                                                                   port    = `` )
                                        exp = `KU 4711` ).
    cl_abap_unit_assert=>assert_initial( zabap2ui5_cl_asc_app_idoc=>partner_text( type    = ``
                                                                              partner = ``
                                                                              port    = `` ) ).

  ENDMETHOD.

  METHOD idoc_as_row.

    DATA ls_idoc TYPE zabap2ui5_cl_utk_util_context=>ty_s_idoc.
    DATA ls_row TYPE zabap2ui5_cl_asc_app_idoc=>ty_s_row.

    ls_idoc-docnum           = `0000000000004711`.
    ls_idoc-status           = `51`.
    ls_idoc-direction        = `2`.
    ls_idoc-message_type     = `ORDERS`.
    ls_idoc-basic_type       = `ORDERS05`.
    ls_idoc-extension        = `ZORDERS05`.
    ls_idoc-sender_type      = `LS`.
    ls_idoc-sender_partner   = `SHOP`.
    ls_idoc-receiver_type    = `LS`.
    ls_idoc-receiver_partner = `ERPCLNT100`.
    ls_idoc-created_date     = '20261202'.
    ls_idoc-created_time     = '101500'.

    ls_row = zabap2ui5_cl_asc_app_idoc=>row_by_idoc( ls_idoc ).

    cl_abap_unit_assert=>assert_equals( act = ls_row-docnum
                                        exp = `0000000000004711` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-state
                                        exp = `Error` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-direction_text
                                        exp = `Inbound` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-basic_type
                                        exp = `ORDERS05 / ZORDERS05` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-sender
                                        exp = `LS SHOP` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-created
                                        exp = `2026-12-02 10:15:00` ).
    " never changed: no text
    cl_abap_unit_assert=>assert_initial( ls_row-changed ).

  ENDMETHOD.

  METHOD status_record_by_message.

    DATA ls_status TYPE zabap2ui5_cl_utk_util_context=>ty_s_idoc_status.
    DATA ls_row TYPE zabap2ui5_cl_asc_app_idoc=>ty_s_status.

    ls_status-status      = `53`.
    ls_status-status_text = `Application document posted`.
    ls_status-text        = `Order 4711 saved with a warning`.
    ls_status-msgtype     = `W`.
    ls_status-msgid       = `V1`.
    ls_status-msgno       = `311`.
    ls_status-segment     = `000002`.
    ls_status-field       = `MENGE`.

    ls_row = zabap2ui5_cl_asc_app_idoc=>row_by_status( ls_status ).

    " the type of the message colours the record, not its status
    cl_abap_unit_assert=>assert_equals( act = ls_row-state
                                        exp = `Warning` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-message
                                        exp = `V1 311` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-segment
                                        exp = `000002 MENGE` ).

  ENDMETHOD.

  METHOD status_record_by_status.

    DATA ls_status TYPE zabap2ui5_cl_utk_util_context=>ty_s_idoc_status.
    DATA ls_row TYPE zabap2ui5_cl_asc_app_idoc=>ty_s_status.

    " no message, no description: the status says both
    ls_status-status = `51`.

    ls_row = zabap2ui5_cl_asc_app_idoc=>row_by_status( ls_status ).

    cl_abap_unit_assert=>assert_equals( act = ls_row-state
                                        exp = `Error` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-status_text
                                        exp = `Application document not posted` ).
    cl_abap_unit_assert=>assert_initial( ls_row-message ).

  ENDMETHOD.

ENDCLASS.
