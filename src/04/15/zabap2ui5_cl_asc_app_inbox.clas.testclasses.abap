CLASS ltcl_inbox DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS alternatives
      RETURNING
        VALUE(result) TYPE zabap2ui5_cl_utk_util_context=>ty_t_wf_alternative.

    METHODS status_in_words FOR TESTING.
    METHODS status_colour FOR TESTING.
    METHODS priority_in_words FOR TESTING.
    METHODS item_as_row FOR TESTING.
    METHODS forwarded_item_names_both FOR TESTING.
    METHODS ready_decision_offer FOR TESTING.
    METHODS reserved_task_offer FOR TESTING.
    METHODS closed_item_offers_nothing FOR TESTING.
    METHODS offered_by_action FOR TESTING.
    METHODS alternative_of_a_position FOR TESTING.
    METHODS hook_action_per_action FOR TESTING.
ENDCLASS.


CLASS ltcl_inbox IMPLEMENTATION.

  METHOD alternatives.

    DATA ls_alternative TYPE zabap2ui5_cl_utk_util_context=>ty_s_wf_alternative.

    ls_alternative-key  = `0001`.
    ls_alternative-text = `Approve`.
    INSERT ls_alternative INTO TABLE result.
    ls_alternative-key  = `0002`.
    ls_alternative-text = `Reject`.
    INSERT ls_alternative INTO TABLE result.

  ENDMETHOD.

  METHOD status_in_words.

    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_inbox=>status_text( `READY` )
                                        exp = `Ready` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_inbox=>status_text( `SELECTED` )
                                        exp = `Reserved` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_inbox=>status_text( `STARTED` )
                                        exp = `In Process` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_inbox=>status_text( `OTHER` )
                                        exp = `OTHER` ).

  ENDMETHOD.

  METHOD status_colour.

    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_inbox=>status_state( `READY` )
                                        exp = `None` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_inbox=>status_state( `SELECTED` )
                                        exp = `Information` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_inbox=>status_state( `ERROR` )
                                        exp = `Error` ).

  ENDMETHOD.

  METHOD priority_in_words.

    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_inbox=>priority_text( `1` )
                                        exp = `1 - Highest` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_inbox=>priority_text( `5` )
                                        exp = `5 - Normal` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_inbox=>priority_text( `9` )
                                        exp = `9 - Lowest` ).

  ENDMETHOD.

  METHOD item_as_row.

    DATA ls_item TYPE zabap2ui5_cl_utk_util_context=>ty_s_wf_item.
    DATA ls_row TYPE zabap2ui5_cl_asc_app_inbox=>ty_s_row.

    ls_item-workitem_id  = `000000123456`.
    ls_item-task_id      = `TS00008267`.
    ls_item-text         = `Approve purchase order 4500000001`.
    ls_item-status       = `READY`.
    ls_item-priority     = `5`.
    ls_item-created_date = '20261202'.
    ls_item-created_time = '101500'.
    ls_item-creator      = `BUYER`.
    ls_item-is_decision  = abap_true.

    ls_row = zabap2ui5_cl_asc_app_inbox=>row_by_item( ls_item ).

    cl_abap_unit_assert=>assert_equals( act = ls_row-workitem_id
                                        exp = `000000123456` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-status_text
                                        exp = `Ready` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-type_text
                                        exp = `Decision` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-created
                                        exp = `2026-12-02 10:15:00` ).
    " no deadline: no text
    cl_abap_unit_assert=>assert_initial( ls_row-due ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-sender
                                        exp = `BUYER` ).

  ENDMETHOD.

  METHOD forwarded_item_names_both.

    DATA ls_item TYPE zabap2ui5_cl_utk_util_context=>ty_s_wf_item.
    DATA ls_row TYPE zabap2ui5_cl_asc_app_inbox=>ty_s_row.

    ls_item-creator      = `BUYER`.
    ls_item-forwarded_by = `MANAGER`.

    ls_row = zabap2ui5_cl_asc_app_inbox=>row_by_item( ls_item ).

    cl_abap_unit_assert=>assert_equals( act = ls_row-sender
                                        exp = `BUYER (forwarded by MANAGER)` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-type_text
                                        exp = `Task` ).

  ENDMETHOD.

  METHOD ready_decision_offer.

    DATA ls_offer TYPE zabap2ui5_cl_asc_app_inbox=>ty_s_offer.

    ls_offer = zabap2ui5_cl_asc_app_inbox=>offer( status      = `READY`
                                              is_decision = abap_true ).

    cl_abap_unit_assert=>assert_true( ls_offer-decide ).
    " a decision is decided, not completed without one
    cl_abap_unit_assert=>assert_false( ls_offer-complete ).
    cl_abap_unit_assert=>assert_true( ls_offer-reserve ).
    cl_abap_unit_assert=>assert_false( ls_offer-release ).
    cl_abap_unit_assert=>assert_true( ls_offer-forward ).

  ENDMETHOD.

  METHOD reserved_task_offer.

    DATA ls_offer TYPE zabap2ui5_cl_asc_app_inbox=>ty_s_offer.

    ls_offer = zabap2ui5_cl_asc_app_inbox=>offer( status      = `selected`
                                              is_decision = abap_false ).

    cl_abap_unit_assert=>assert_false( ls_offer-decide ).
    cl_abap_unit_assert=>assert_true( ls_offer-complete ).
    " reserved already: it can only be put back
    cl_abap_unit_assert=>assert_false( ls_offer-reserve ).
    cl_abap_unit_assert=>assert_true( ls_offer-release ).
    cl_abap_unit_assert=>assert_true( ls_offer-forward ).

  ENDMETHOD.

  METHOD closed_item_offers_nothing.

    DATA ls_offer TYPE zabap2ui5_cl_asc_app_inbox=>ty_s_offer.

    ls_offer = zabap2ui5_cl_asc_app_inbox=>offer( status      = `COMPLETED`
                                              is_decision = abap_true ).
    cl_abap_unit_assert=>assert_initial( ls_offer ).

    ls_offer = zabap2ui5_cl_asc_app_inbox=>offer( status      = ``
                                              is_decision = abap_false ).
    cl_abap_unit_assert=>assert_initial( ls_offer ).

  ENDMETHOD.

  METHOD offered_by_action.

    cl_abap_unit_assert=>assert_true(
      zabap2ui5_cl_asc_app_inbox=>check_offered( todo        = zabap2ui5_cl_asc_app_inbox=>cs_do-decide
                                             status      = `STARTED`
                                             is_decision = abap_true ) ).
    cl_abap_unit_assert=>assert_false(
      zabap2ui5_cl_asc_app_inbox=>check_offered( todo        = zabap2ui5_cl_asc_app_inbox=>cs_do-decide
                                             status      = `STARTED`
                                             is_decision = abap_false ) ).
    cl_abap_unit_assert=>assert_false(
      zabap2ui5_cl_asc_app_inbox=>check_offered( todo        = zabap2ui5_cl_asc_app_inbox=>cs_do-reserve
                                             status      = `STARTED`
                                             is_decision = abap_false ) ).
    cl_abap_unit_assert=>assert_true(
      zabap2ui5_cl_asc_app_inbox=>check_offered( todo        = zabap2ui5_cl_asc_app_inbox=>cs_do-release
                                             status      = `STARTED`
                                             is_decision = abap_false ) ).
    " an action the app does not know is never offered
    cl_abap_unit_assert=>assert_false(
      zabap2ui5_cl_asc_app_inbox=>check_offered( todo        = `DELETE`
                                             status      = `READY`
                                             is_decision = abap_false ) ).

  ENDMETHOD.

  METHOD alternative_of_a_position.

    DATA lt_alternative TYPE zabap2ui5_cl_utk_util_context=>ty_t_wf_alternative.
    DATA ls_alternative TYPE zabap2ui5_cl_utk_util_context=>ty_s_wf_alternative.

    lt_alternative = alternatives( ).

    ls_alternative = zabap2ui5_cl_asc_app_inbox=>alternative_by_index( index        = 0
                                                                   alternatives = lt_alternative ).
    cl_abap_unit_assert=>assert_equals( act = ls_alternative-key
                                        exp = `0001` ).
    ls_alternative = zabap2ui5_cl_asc_app_inbox=>alternative_by_index( index        = 1
                                                                   alternatives = lt_alternative ).
    cl_abap_unit_assert=>assert_equals( act = ls_alternative-text
                                        exp = `Reject` ).

    " nothing chosen, and a position the browser made up
    ls_alternative = zabap2ui5_cl_asc_app_inbox=>alternative_by_index( index        = -1
                                                                   alternatives = lt_alternative ).
    cl_abap_unit_assert=>assert_initial( ls_alternative ).
    ls_alternative = zabap2ui5_cl_asc_app_inbox=>alternative_by_index( index        = 2
                                                                   alternatives = lt_alternative ).
    cl_abap_unit_assert=>assert_initial( ls_alternative ).

  ENDMETHOD.

  METHOD hook_action_per_action.

    cl_abap_unit_assert=>assert_equals(
      act = zabap2ui5_cl_asc_app_inbox=>auth_action( zabap2ui5_cl_asc_app_inbox=>cs_do-decide )
      exp = zabap2ui5_if_asc_auth=>cs_action-inbox_decide ).
    cl_abap_unit_assert=>assert_equals(
      act = zabap2ui5_cl_asc_app_inbox=>auth_action( zabap2ui5_cl_asc_app_inbox=>cs_do-complete )
      exp = zabap2ui5_if_asc_auth=>cs_action-inbox_decide ).
    cl_abap_unit_assert=>assert_equals(
      act = zabap2ui5_cl_asc_app_inbox=>auth_action( zabap2ui5_cl_asc_app_inbox=>cs_do-release )
      exp = zabap2ui5_if_asc_auth=>cs_action-inbox_reserve ).
    cl_abap_unit_assert=>assert_equals(
      act = zabap2ui5_cl_asc_app_inbox=>auth_action( zabap2ui5_cl_asc_app_inbox=>cs_do-forward )
      exp = zabap2ui5_if_asc_auth=>cs_action-inbox_forward ).
    cl_abap_unit_assert=>assert_initial( zabap2ui5_cl_asc_app_inbox=>auth_action( `DELETE` ) ).

  ENDMETHOD.

ENDCLASS.
