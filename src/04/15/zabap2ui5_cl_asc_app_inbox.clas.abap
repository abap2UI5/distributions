"! The approval inbox - the work items of SAP Business Workflow the current
"! user has to work on, as the Business Workplace (SBWP) lists them: newest
"! first, each with its subject, status, priority and deadline. A work item
"! chosen shows its description, the values of its container, the objects
"! attached and, for a user decision, the alternatives to choose from.
"! Standard ABAP only.
"!
"! What can be done with the item chosen (offer( )): decide a user decision
"! with one of its alternatives and an optional note, complete an item that
"! is no decision, reserve an item or put it back, forward it to another
"! user. A decision and a completion are confirmed first; after every
"! action the list is read again, and what a method refuses is shown as its
"! message.
"!
"! The inbox is the user's own: wf_get_worklist is called without a user,
"! and before an action the work item is looked up in a fresh read of that
"! worklist - an id that is not in it is refused, whatever the browser
"! sent. The hook is asked for the list (inbox_display) and again for each
"! action with the task of the item (inbox_decide for a decision and a
"! completion, inbox_reserve for reserve and put back, inbox_forward).
"!
"! The data comes from z2ui5_cl_utk_util_context=&gt;wf_get_worklist,
"! wf_get_detail, wf_decide, wf_complete, wf_reserve, wf_release and
"! wf_forward.
"!
"! Start with ?app_start=z2ui5_cl_asc_app_inbox. Embedded like
"! z2ui5_cl_asc_app_maint (mo_parent_view, mv_view_display).
CLASS zabap2ui5_cl_asc_app_inbox DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zabap2ui5_if_app.

    CONSTANTS:
      "! what is done with a work item
      BEGIN OF cs_do,
        decide   TYPE string VALUE `DECIDE`,
        complete TYPE string VALUE `COMPLETE`,
        reserve  TYPE string VALUE `RESERVE`,
        release  TYPE string VALUE `RELEASE`,
        forward  TYPE string VALUE `FORWARD`,
      END OF cs_do.

    TYPES:
      BEGIN OF ty_s_row,
        workitem_id   TYPE string,
        task_id       TYPE string,
        text          TYPE string,
        status        TYPE string,
        status_text   TYPE string,
        "! the ValueState of the status
        state         TYPE string,
        priority_text TYPE string,
        created       TYPE string,
        "! the latest end - empty for an item without a deadline
        due           TYPE string,
        "! who started the workflow, and who forwarded the item
        sender        TYPE string,
        "! Decision or Task
        type_text     TYPE string,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

    TYPES:
      "! what the detail offers for a work item
      BEGIN OF ty_s_offer,
        decide   TYPE abap_bool,
        complete TYPE abap_bool,
        reserve  TYPE abap_bool,
        release  TYPE abap_bool,
        forward  TYPE abap_bool,
      END OF ty_s_offer.

    "! the embedding: set by the app, the embedder displays its view again
    "! and clears it
    DATA mv_view_display TYPE abap_bool. " abap2ui5lint-disable-line unbound-public-attribute -- the embedding contract: read by an embedder
    "! the embedding: the node this app renders into - set by the embedder
    "! before every main( ); unbound, the app displays a view of its own
    DATA mo_parent_view TYPE REF TO zabap2ui5_cl_ui5_view_builder. " abap2ui5lint-disable-line nonserializable-attribute -- set by the embedder each roundtrip

    DATA mt_row TYPE ty_t_row.
    "! the detail of the work item chosen
    DATA mv_detail_title   TYPE string.
    DATA mv_description    TYPE string.
    DATA mt_container      TYPE zabap2ui5_cl_utk_util_context=>ty_t_name_value.
    DATA mt_object         TYPE zabap2ui5_cl_utk_util_context=>ty_t_wf_object.
    DATA mv_decision_title TYPE string.
    DATA mt_alternative    TYPE zabap2ui5_cl_utk_util_context=>ty_t_wf_alternative.
    "! the position of the alternative chosen, 0 the first - -1 for none
    DATA mv_decision_index TYPE i.
    "! the note that goes with a decision
    DATA mv_note           TYPE string.

    "! the status of a work item as the inbox names it
    CLASS-METHODS status_text
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! the ValueState that colours a status: reserved and in process
    "! Information, executed and waiting Warning, error Error, completed
    "! Success, ready None
    CLASS-METHODS status_state
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! the priority 1 (highest) to 9 (lowest) in words
    CLASS-METHODS priority_text
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS row_by_item
      IMPORTING
        val           TYPE zabap2ui5_cl_utk_util_context=>ty_s_wf_item
      RETURNING
        VALUE(result) TYPE ty_s_row.

    "! What is offered for a work item of a status: nothing for an item that
    "! is not open (READY, SELECTED, STARTED). An open decision is decided,
    "! an open item that is none is completed; an item that is ready is
    "! reserved, a reserved or started one put back; every open item can be
    "! forwarded.
    CLASS-METHODS offer
      IMPORTING
        status        TYPE clike
        is_decision   TYPE abap_bool
      RETURNING
        VALUE(result) TYPE ty_s_offer.

    "! abap_true when offer( ) offers the action (cs_do) for the item
    CLASS-METHODS check_offered
      IMPORTING
        todo          TYPE clike
        status        TYPE clike
        is_decision   TYPE abap_bool
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! the alternative at a position of the list, 0 the first - empty for a
    "! position the list does not have
    CLASS-METHODS alternative_by_index
      IMPORTING
        !index        TYPE i
        alternatives  TYPE zabap2ui5_cl_utk_util_context=>ty_t_wf_alternative
      RETURNING
        VALUE(result) TYPE zabap2ui5_cl_utk_util_context=>ty_s_wf_alternative.

    "! the hook action (z2ui5_if_asc_auth=&gt;cs_action) asked for an action
    "! on a work item (cs_do) - empty for one that is none
    CLASS-METHODS auth_action
      IMPORTING
        todo          TYPE clike
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.
    CONSTANTS mc_max_rows TYPE i VALUE 200.

    TYPES:
      "! the action a confirmation or the user popup stands for
      BEGIN OF ty_s_pending,
        todo         TYPE string,
        workitem_id  TYPE string,
        decision_key TYPE string,
        note         TYPE string,
        user         TYPE string,
      END OF ty_s_pending.

    DATA client TYPE REF TO zabap2ui5_if_client.
    DATA check_initialized TYPE abap_bool.
    DATA mv_check_authorized TYPE abap_bool.
    DATA mv_check_cloud TYPE abap_bool.
    "! the work item of the detail as the worklist gave it - never bound:
    "! the id, the task and the status of an action come from here
    DATA ms_item TYPE zabap2ui5_cl_utk_util_context=>ty_s_wf_item.
    "! the alternatives as wf_get_detail gave them - never bound
    DATA mt_alternative_read TYPE zabap2ui5_cl_utk_util_context=>ty_t_wf_alternative.
    DATA ms_offer TYPE ty_s_offer.
    DATA ms_pending TYPE ty_s_pending.

    METHODS on_init.
    METHODS on_event.
    METHODS on_navigated.
    "! the worklist of the current user
    METHODS read_worklist
      RETURNING
        VALUE(result) TYPE zabap2ui5_cl_utk_util_context=>ty_t_wf_item.
    METHODS read_list.
    METHODS show_detail
      IMPORTING
        item TYPE zabap2ui5_cl_utk_util_context=>ty_s_wf_item.
    METHODS clear_detail.
    METHODS on_detail.
    "! the item of the detail is in the inbox of the user, the action is
    "! offered for it and the hook allows it - else a message, and abap_false
    METHODS check_action
      IMPORTING
        todo          TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.
    METHODS on_decide_ask.
    METHODS on_complete_ask.
    METHODS on_forward_ask.
    METHODS on_do
      IMPORTING
        todo TYPE string.
    "! what ms_pending says, then the list and the detail again
    METHODS execute.
    METHODS view_display.
    METHODS view_detail
      IMPORTING
        content TYPE REF TO zabap2ui5_cl_ui5_view_builder.

  PRIVATE SECTION.
ENDCLASS.


CLASS zabap2ui5_cl_asc_app_inbox IMPLEMENTATION.

  METHOD status_text.

    DATA temp1 TYPE string.
    temp1 = to_upper( val ).
    CASE temp1.
      WHEN `READY`.
        result = `Ready`.
      WHEN `SELECTED`.
        result = `Reserved`.
      WHEN `STARTED`.
        result = `In Process`.
      WHEN `COMMITTED`.
        result = `Executed`.
      WHEN `COMPLETED`.
        result = `Completed`.
      WHEN `WAITING`.
        result = `Waiting`.
      WHEN `ERROR`.
        result = `Error`.
      WHEN `CANCELLED`.
        result = `Cancelled`.
      WHEN OTHERS.
        result = val.
    ENDCASE.

  ENDMETHOD.

  METHOD status_state.

    DATA temp1 TYPE string.
    temp1 = to_upper( val ).
    CASE temp1.
      WHEN `SELECTED` OR `STARTED`.
        result = `Information`.
      WHEN `COMMITTED` OR `WAITING`.
        result = `Warning`.
      WHEN `ERROR`.
        result = `Error`.
      WHEN `COMPLETED`.
        result = `Success`.
      WHEN OTHERS.
        result = `None`.
    ENDCASE.

  ENDMETHOD.

  METHOD priority_text.

    CASE val.
      WHEN `1`.
        result = `1 - Highest`.
      WHEN `2` OR `3`.
        result = |{ val } - High|.
      WHEN `4` OR `5` OR `6`.
        result = |{ val } - Normal|.
      WHEN `7` OR `8`.
        result = |{ val } - Low|.
      WHEN `9`.
        result = `9 - Lowest`.
      WHEN OTHERS.
        result = val.
    ENDCASE.

  ENDMETHOD.

  METHOD row_by_item.

    result-workitem_id   = val-workitem_id.
    result-task_id       = val-task_id.
    result-text          = val-text.
    result-status        = val-status.
    result-status_text   = status_text( val-status ).
    result-state         = status_state( val-status ).
    result-priority_text = priority_text( val-priority ).
    result-created       = zabap2ui5_cl_asc_sel=>date_time_text( date = val-created_date
                                                             time = val-created_time ).
    result-due           = zabap2ui5_cl_asc_sel=>date_time_text( date = val-due_date
                                                             time = val-due_time ).
    result-sender        = val-creator.
    IF val-forwarded_by IS NOT INITIAL.
      result-sender = |{ val-creator } (forwarded by { val-forwarded_by })|.
      CONDENSE result-sender.
    ENDIF.
    IF val-is_decision = abap_true.
      result-type_text = `Decision`.
    ELSE.
      result-type_text = `Task`.
    ENDIF.

  ENDMETHOD.

  METHOD offer.

    DATA lv_status TYPE string.

    lv_status = to_upper( status ).
    CONDENSE lv_status.
    IF lv_status <> `READY` AND lv_status <> `SELECTED` AND lv_status <> `STARTED`.
      RETURN.
    ENDIF.

    result-decide   = is_decision.
    result-complete = boolc( is_decision = abap_false ).
    result-reserve  = boolc( lv_status = `READY` ).
    result-release  = boolc( lv_status = `SELECTED` OR lv_status = `STARTED` ).
    result-forward  = abap_true.

  ENDMETHOD.

  METHOD check_offered.

    DATA ls_offer TYPE ty_s_offer.

    ls_offer = offer( status      = status
                      is_decision = is_decision ).
    CASE todo.
      WHEN cs_do-decide.
        result = ls_offer-decide.
      WHEN cs_do-complete.
        result = ls_offer-complete.
      WHEN cs_do-reserve.
        result = ls_offer-reserve.
      WHEN cs_do-release.
        result = ls_offer-release.
      WHEN cs_do-forward.
        result = ls_offer-forward.
      WHEN OTHERS.
        result = abap_false.
    ENDCASE.

  ENDMETHOD.

  METHOD alternative_by_index.

    DATA lv_tabix TYPE i.

    IF index < 0.
      RETURN.
    ENDIF.
    lv_tabix = index + 1.
    READ TABLE alternatives INTO result INDEX lv_tabix.
    IF sy-subrc <> 0.
      CLEAR result.
    ENDIF.

  ENDMETHOD.

  METHOD auth_action.

    CASE todo.
      WHEN cs_do-decide OR cs_do-complete.
        result = zabap2ui5_if_asc_auth=>cs_action-inbox_decide.
      WHEN cs_do-reserve OR cs_do-release.
        result = zabap2ui5_if_asc_auth=>cs_action-inbox_reserve.
      WHEN cs_do-forward.
        result = zabap2ui5_if_asc_auth=>cs_action-inbox_forward.
      WHEN OTHERS.
        CLEAR result.
    ENDCASE.

  ENDMETHOD.

  METHOD zabap2ui5_if_app~main.

    DATA lx_error TYPE REF TO cx_root.

    me->client = client.

    TRY.
        " a flag, not check_on_init( ): embedded, the first roundtrip of
        " this instance is not the first of the session
        IF check_initialized = abap_false.
          check_initialized = abap_true.
          on_init( ).
          RETURN.
        ENDIF.

        IF client->check_on_navigated( ) = abap_true.
          on_navigated( ).
          RETURN.
        ENDIF.

        on_event( ).

      CATCH cx_root INTO lx_error.
        client->message_box_display( text = lx_error->get_text( )
                                     type = `error` ).
    ENDTRY.

  ENDMETHOD.

  METHOD on_init.

    mv_check_cloud = zabap2ui5_cl_utk_util_context=>check_abap_cloud( ).
    IF mv_check_cloud = abap_false.
      mv_check_authorized = zabap2ui5_cl_asc_auth=>check( zabap2ui5_if_asc_auth=>cs_action-inbox_display ).
    ENDIF.

    clear_detail( ).
    IF mv_check_authorized = abap_true.
      read_list( ).
    ENDIF.

    view_display( ).

  ENDMETHOD.

  METHOD on_event.

    IF mv_check_authorized = abap_false.
      IF client->get_event( ) = `BACK`.
        client->nav_app_leave( ).
      ENDIF.
      RETURN.
    ENDIF.

    CASE client->get_event( ).

      WHEN `INBOX_REFRESH`.
        clear_detail( ).
        read_list( ).
        client->message_toast_display( |{ lines( mt_row ) } work item(s)| ).
        view_display( ).

      WHEN `INBOX_DETAIL`.
        on_detail( ).
        view_display( ).

      WHEN `INBOX_CLOSE`.
        clear_detail( ).
        view_display( ).

      WHEN `INBOX_DECIDE`.
        on_decide_ask( ).

      WHEN `INBOX_COMPLETE`.
        on_complete_ask( ).

      WHEN `INBOX_FORWARD`.
        on_forward_ask( ).

      WHEN `INBOX_RESERVE`.
        on_do( cs_do-reserve ).
        view_display( ).

      WHEN `INBOX_RELEASE`.
        on_do( cs_do-release ).
        view_display( ).

      WHEN `BACK`.
        client->nav_app_leave( ).

    ENDCASE.

  ENDMETHOD.

  METHOD on_navigated.

    DATA lo_prev TYPE REF TO zabap2ui5_if_app.
    DATA lo_confirm TYPE REF TO zabap2ui5_cl_utk_pop_confirm.
    DATA lo_input TYPE REF TO zabap2ui5_cl_utk_pop_input.

    IF mv_check_authorized = abap_false OR ms_pending IS INITIAL.
      view_display( ).
      RETURN.
    ENDIF.

    lo_prev = client->get_app_prev( ).

    IF ms_pending-todo = cs_do-forward.
      " the popup that asked for the user
      TRY.
          lo_input ?= lo_prev.
        CATCH cx_sy_move_cast_error.
          CLEAR lo_input.
      ENDTRY.
      IF lo_input IS BOUND AND lo_input->check_confirmed( ) = abap_true.
        ms_pending-user = to_upper( condense( lo_input->value_string( ) ) ).
        IF ms_pending-user IS NOT INITIAL.
          execute( ).
        ENDIF.
      ENDIF.
    ELSE.
      TRY.
          lo_confirm ?= lo_prev.
        CATCH cx_sy_move_cast_error.
          CLEAR lo_confirm.
      ENDTRY.
      IF lo_confirm IS BOUND AND lo_confirm->check_confirmed( ) = abap_true.
        execute( ).
      ENDIF.
    ENDIF.

    CLEAR ms_pending.
    view_display( ).

  ENDMETHOD.

  METHOD read_worklist.

    " no user: the worklist of the current user - the inbox of another
    " user is not offered (z2ui5_if_asc_auth=>cs_action-inbox_other_user)
    result = zabap2ui5_cl_utk_util_context=>wf_get_worklist( max_rows = mc_max_rows ).

  ENDMETHOD.

  METHOD read_list.

    DATA lt_item TYPE zabap2ui5_cl_utk_util_context=>ty_t_wf_item.
    DATA ls_item TYPE zabap2ui5_cl_utk_util_context=>ty_s_wf_item.

    CLEAR mt_row.
    lt_item = read_worklist( ).
    LOOP AT lt_item INTO ls_item.
      INSERT row_by_item( ls_item ) INTO TABLE mt_row.
    ENDLOOP.

  ENDMETHOD.

  METHOD clear_detail.

    CLEAR: ms_item, ms_offer, mt_alternative_read,
           mv_detail_title, mv_description, mt_container, mt_object,
           mv_decision_title, mt_alternative, mv_note.
    mv_decision_index = -1.

  ENDMETHOD.

  METHOD show_detail.

    DATA ls_detail TYPE zabap2ui5_cl_utk_util_context=>ty_s_wf_detail.
    DATA lx_error TYPE REF TO cx_root.

    clear_detail( ).

    TRY.
        ls_detail = zabap2ui5_cl_utk_util_context=>wf_get_detail( item-workitem_id ).
      CATCH cx_root INTO lx_error.
        client->message_box_display( text = lx_error->get_text( )
                                     type = `error` ).
        RETURN.
    ENDTRY.

    ms_item = item.
    " a decision task of the customer's own is recognized by its alternatives
    IF ls_detail-is_decision = abap_true.
      ms_item-is_decision = abap_true.
    ENDIF.

    mv_detail_title     = |Work item { item-workitem_id } - { item-text }|.
    mv_description      = ls_detail-description.
    mt_container        = ls_detail-t_container.
    mt_object           = ls_detail-t_object.
    mv_decision_title   = ls_detail-decision_title.
    mt_alternative      = ls_detail-t_alternative.
    mt_alternative_read = ls_detail-t_alternative.
    ms_offer            = offer( status      = ms_item-status
                                 is_decision = ms_item-is_decision ).

  ENDMETHOD.

  METHOD on_detail.

    DATA lt_item TYPE zabap2ui5_cl_utk_util_context=>ty_t_wf_item.
    DATA ls_item TYPE zabap2ui5_cl_utk_util_context=>ty_s_wf_item.
    DATA lv_id TYPE string.

    " the browser names the item - it is one of the user's worklist
    lv_id = client->get_event_arg( ).
    lt_item = read_worklist( ).
    READ TABLE lt_item INTO ls_item WITH KEY workitem_id = lv_id.
    IF sy-subrc <> 0.
      clear_detail( ).
      read_list( ).
      client->message_box_display( text = `The work item is not in your inbox any more.`
                                   type = `error` ).
      RETURN.
    ENDIF.

    show_detail( ls_item ).

  ENDMETHOD.

  METHOD check_action.

    DATA lt_item TYPE zabap2ui5_cl_utk_util_context=>ty_t_wf_item.
    DATA ls_item TYPE zabap2ui5_cl_utk_util_context=>ty_s_wf_item.
    DATA lv_action TYPE string.

    IF ms_item-workitem_id IS INITIAL.
      client->message_toast_display( `Choose a work item first` ).
      RETURN.
    ENDIF.

    " the own inbox, read now: an item that left it is not worked on
    lt_item = read_worklist( ).
    READ TABLE lt_item INTO ls_item WITH KEY workitem_id = ms_item-workitem_id.
    IF sy-subrc <> 0.
      clear_detail( ).
      read_list( ).
      client->message_box_display( text = `The work item is not in your inbox any more.`
                                   type = `error` ).
      RETURN.
    ENDIF.
    " the status of now; what the detail found out about a decision stays
    ms_item-status = ls_item-status.

    IF check_offered( todo        = todo
                      status      = ms_item-status
                      is_decision = ms_item-is_decision ) = abap_false.
      ms_offer = offer( status      = ms_item-status
                        is_decision = ms_item-is_decision ).
      client->message_box_display(
          text = |This is not possible for a work item with the status { status_text( ms_item-status ) }.|
          type = `error` ).
      RETURN.
    ENDIF.

    lv_action = auth_action( todo ).
    IF lv_action IS INITIAL
        OR zabap2ui5_cl_asc_auth=>check( action = lv_action
                                     object = ms_item-task_id ) = abap_false.
      client->message_box_display( text = |You are not authorized for this action on work items of the task { ms_item-task_id }.|
                                   type = `error` ).
      RETURN.
    ENDIF.

    result = abap_true.

  ENDMETHOD.

  METHOD on_decide_ask.

    DATA ls_alternative TYPE zabap2ui5_cl_utk_util_context=>ty_s_wf_alternative.

    IF check_action( cs_do-decide ) = abap_false.
      view_display( ).
      RETURN.
    ENDIF.

    " the position comes from the browser, the alternative from the detail
    " read on the server
    ls_alternative = alternative_by_index( index        = mv_decision_index
                                           alternatives = mt_alternative_read ).
    IF ls_alternative-key IS INITIAL.
      client->message_toast_display( `Choose one of the alternatives` ).
      RETURN.
    ENDIF.

    CLEAR ms_pending.
    ms_pending-todo         = cs_do-decide.
    ms_pending-workitem_id  = ms_item-workitem_id.
    ms_pending-decision_key = ls_alternative-key.
    ms_pending-note         = mv_note.

    client->nav_app_call( zabap2ui5_cl_utk_pop_confirm=>factory(
        i_question_text       = |Decide "{ ls_alternative-text }" for the work item { ms_item-workitem_id } - { ms_item-text }? The decision cannot be taken back here.|
        i_title               = `Confirm Decision`
        i_button_text_confirm = `Decide`
        i_button_text_cancel  = `Cancel` ) ).

  ENDMETHOD.

  METHOD on_complete_ask.

    IF check_action( cs_do-complete ) = abap_false.
      view_display( ).
      RETURN.
    ENDIF.

    CLEAR ms_pending.
    ms_pending-todo        = cs_do-complete.
    ms_pending-workitem_id = ms_item-workitem_id.

    client->nav_app_call( zabap2ui5_cl_utk_pop_confirm=>factory(
        i_question_text       = |Complete the work item { ms_item-workitem_id } - { ms_item-text }? It leaves your inbox and the workflow goes on.|
        i_title               = `Complete Work Item`
        i_button_text_confirm = `Complete`
        i_button_text_cancel  = `Cancel` ) ).

  ENDMETHOD.

  METHOD on_forward_ask.

    IF check_action( cs_do-forward ) = abap_false.
      view_display( ).
      RETURN.
    ENDIF.

    CLEAR ms_pending.
    ms_pending-todo        = cs_do-forward.
    ms_pending-workitem_id = ms_item-workitem_id.

    client->nav_app_call( zabap2ui5_cl_utk_pop_input=>factory(
        text                = |Forward the work item { ms_item-workitem_id } to the user|
        title               = `Forward Work Item`
        button_text_confirm = `Forward` ) ).

  ENDMETHOD.

  METHOD on_do.

    CLEAR ms_pending.
    ms_pending-todo        = todo.
    ms_pending-workitem_id = ms_item-workitem_id.
    execute( ).
    CLEAR ms_pending.

  ENDMETHOD.

  METHOD execute.

    DATA lx_error TYPE REF TO cx_root.
    DATA lt_item TYPE zabap2ui5_cl_utk_util_context=>ty_t_wf_item.
    DATA ls_item TYPE zabap2ui5_cl_utk_util_context=>ty_s_wf_item.
    DATA lv_id TYPE string.

    " the popup was a roundtrip of its own: the item on the screen has to be
    " the one asked about, and inbox, offer and hook are checked again
    IF ms_pending-workitem_id IS INITIAL OR ms_pending-workitem_id <> ms_item-workitem_id.
      RETURN.
    ENDIF.
    IF check_action( ms_pending-todo ) = abap_false.
      RETURN.
    ENDIF.

    lv_id = ms_item-workitem_id.
    TRY.
        CASE ms_pending-todo.
          WHEN cs_do-decide.
            zabap2ui5_cl_utk_util_context=>wf_decide( workitem_id  = lv_id
                                                  decision_key = ms_pending-decision_key
                                                  note         = ms_pending-note ).
            client->message_toast_display( `Decision made` ).
          WHEN cs_do-complete.
            zabap2ui5_cl_utk_util_context=>wf_complete( workitem_id = lv_id ).
            client->message_toast_display( `Work item completed` ).
          WHEN cs_do-reserve.
            zabap2ui5_cl_utk_util_context=>wf_reserve( workitem_id = lv_id ).
            client->message_toast_display( `Work item reserved` ).
          WHEN cs_do-release.
            zabap2ui5_cl_utk_util_context=>wf_release( workitem_id = lv_id ).
            client->message_toast_display( `Work item put back` ).
          WHEN cs_do-forward.
            zabap2ui5_cl_utk_util_context=>wf_forward( workitem_id = lv_id
                                                   user        = ms_pending-user ).
            client->message_toast_display( |Work item forwarded to { ms_pending-user }| ).
        ENDCASE.
      CATCH cx_root INTO lx_error.
        " what the workflow refuses is said, not a failure of the app
        client->message_box_display( text = lx_error->get_text( )
                                     type = `error` ).
    ENDTRY.

    " the inbox again, and the detail if the item is still in it
    lt_item = read_worklist( ).
    CLEAR mt_row.
    LOOP AT lt_item INTO ls_item.
      INSERT row_by_item( ls_item ) INTO TABLE mt_row.
    ENDLOOP.
    READ TABLE lt_item INTO ls_item WITH KEY workitem_id = lv_id.
    IF sy-subrc = 0.
      show_detail( ls_item ).
    ELSE.
      clear_detail( ).
    ENDIF.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA page TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA content TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA list TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA lt_arg TYPE string_table.

    IF mo_parent_view IS BOUND.
      page = mo_parent_view.
    ELSE.
      view = zabap2ui5_cl_ui5_view_builder=>factory(
          )->ele( n = `View` ns = `mvc`
              )->a( n = `xmlns`        v = `sap.m`
              )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
              )->a( n = `displayBlock` v = `true`
              )->a( n = `height`       v = `100%` ).
      page = view->ele( `Shell`
          )->ele( `Page`
              )->a( n = `title`          v = `Approval Inbox`
              )->a( n = `navButtonPress` v = client->_event( `BACK` )
              )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).
    ENDIF.

    content = page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin` ).

    IF mv_check_cloud = abap_true.
      content->tag( `MessageStrip`
          )->a( n = `text`     v = `The workflow inbox cannot be read on ABAP Cloud.`
          )->a( n = `type`     v = `Warning`
          )->a( n = `showIcon` b = abap_true ).
    ELSEIF mv_check_authorized = abap_false.
      content->tag( `MessageStrip`
          )->a( n = `text`     v = `You are not authorized to display the workflow inbox (transaction SBWP).`
          )->a( n = `type`     v = `Error`
          )->a( n = `showIcon` b = abap_true ).
    ELSE.

      INSERT `${WORKITEM_ID}` INTO TABLE lt_arg.

      list = content->ele( `Table`
          )->a( n = `noDataText` v = `No work items in your inbox`
          )->a( n = `growing`    b = abap_true
          )->a( n = `items`      v = client->_bind( mt_row ) ).

      list->ele( `headerToolbar`
          )->ele( `OverflowToolbar`
              )->tag( `Title`
                  )->a( n = `text` v = `My Work Items - choose one for its detail`
              )->tag( `ToolbarSpacer`
              )->tag( `Button`
                  )->a( n = `icon`  v = `sap-icon://refresh`
                  )->a( n = `text`  v = `Refresh`
                  )->a( n = `press` v = client->_event( `INBOX_REFRESH` ) ).

      list->ele( `columns`
          )->ele( `Column`
              )->tag( `Text`
                  )->a( n = `text` v = `Work Item`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `6rem`
              )->a( n = `minScreenWidth` v = `Desktop`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Type`
          )->end(
          )->ele( `Column`
              )->a( n = `width` v = `7rem`
              )->tag( `Text`
                  )->a( n = `text` v = `Status`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `7rem`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Priority`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `11rem`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Created`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `11rem`
              )->a( n = `minScreenWidth` v = `Desktop`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Due`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `12rem`
              )->a( n = `minScreenWidth` v = `Desktop`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `From` ).

      list->ele( `items`
          )->ele( `ColumnListItem`
              )->a( n = `type`  v = `Active`
              )->a( n = `press` v = client->_event( val   = `INBOX_DETAIL`
                                                    t_arg = lt_arg )
              )->ele( `cells`
                  )->tag( `ObjectIdentifier`
                      )->a( n = `title` v = `{TEXT}`
                      )->a( n = `text`  v = `{WORKITEM_ID} {TASK_ID}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{TYPE_TEXT}`
                  )->tag( `ObjectStatus`
                      )->a( n = `text`  v = `{STATUS_TEXT}`
                      )->a( n = `state` v = `{STATE}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{PRIORITY_TEXT}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{CREATED}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{DUE}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{SENDER}` ).

      IF ms_item-workitem_id IS NOT INITIAL.
        view_detail( content ).
      ENDIF.

    ENDIF.

    IF mo_parent_view IS BOUND.
      mv_view_display = abap_true.
    ELSE.
      client->view_display( view->stringify( ) ).
    ENDIF.

  ENDMETHOD.

  METHOD view_detail.

    DATA panel TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA bar TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA decision TYPE REF TO zabap2ui5_cl_ui5_view_builder.

    panel = content->ele( `Panel`
        )->a( n = `class` v = `sapUiSmallMarginTop` ).

    bar = panel->ele( `headerToolbar`
        )->ele( `OverflowToolbar` ).
    bar->tag( `Title`
        )->a( n = `text` v = client->_bind( mv_detail_title ) ).
    bar->tag( `ToolbarSpacer` ).
    IF ms_offer-reserve = abap_true.
      bar->tag( `Button`
          )->a( n = `text`  v = `Reserve`
          )->a( n = `icon`  v = `sap-icon://locked`
          )->a( n = `press` v = client->_event( `INBOX_RESERVE` ) ).
    ENDIF.
    IF ms_offer-release = abap_true.
      bar->tag( `Button`
          )->a( n = `text`  v = `Put Back`
          )->a( n = `icon`  v = `sap-icon://unlocked`
          )->a( n = `press` v = client->_event( `INBOX_RELEASE` ) ).
    ENDIF.
    IF ms_offer-forward = abap_true.
      bar->tag( `Button`
          )->a( n = `text`  v = `Forward`
          )->a( n = `icon`  v = `sap-icon://forward`
          )->a( n = `press` v = client->_event( `INBOX_FORWARD` ) ).
    ENDIF.
    IF ms_offer-complete = abap_true.
      bar->tag( `Button`
          )->a( n = `text`  v = `Complete`
          )->a( n = `icon`  v = `sap-icon://accept`
          )->a( n = `type`  v = `Emphasized`
          )->a( n = `press` v = client->_event( `INBOX_COMPLETE` ) ).
    ENDIF.
    bar->tag( `Button`
        )->a( n = `text`  v = `Close`
        )->a( n = `press` v = client->_event( `INBOX_CLOSE` ) ).

    panel->tag( `Text`
        )->a( n = `text`             v = client->_bind( mv_description )
        )->a( n = `renderWhitespace` b = abap_true ).

    IF ms_offer-decide = abap_true.
      decision = panel->ele( `VBox`
          )->a( n = `class` v = `sapUiSmallMarginTop` ).
      decision->tag( `Label`
          )->a( n = `text`   v = client->_bind( mv_decision_title )
          )->a( n = `design` v = `Bold` ).
      " sap.m only: a Select needs sap.ui.core.Item, a namespace the root of
      " an embedder's view may not declare
      decision->ele( `RadioButtonGroup`
          )->a( n = `selectedIndex` v = client->_bind( mv_decision_index )
          )->a( n = `buttons`       v = client->_bind( mt_alternative )
          )->tag( `RadioButton`
              )->a( n = `text` v = `{TEXT}` ).
      decision->tag( `TextArea`
          )->a( n = `value`       v = client->_bind( mv_note )
          )->a( n = `placeholder` v = `Note for the decision (optional)`
          )->a( n = `rows`        v = `2`
          )->a( n = `width`       v = `100%` ).
      decision->tag( `Button`
          )->a( n = `text`  v = `Decide`
          )->a( n = `icon`  v = `sap-icon://accept`
          )->a( n = `type`  v = `Emphasized`
          )->a( n = `press` v = client->_event( `INBOX_DECIDE` ) ).
    ENDIF.

    IF mt_object IS NOT INITIAL.
      panel->ele( `List`
          )->a( n = `headerText` v = `Attached Objects`
          )->a( n = `class`      v = `sapUiSmallMarginTop`
          )->a( n = `items`      v = client->_bind( mt_object )
          )->tag( `DisplayListItem`
              )->a( n = `label` v = `{CATEGORY} {TYPE}`
              )->a( n = `value` v = `{KEY}` ).
    ENDIF.

    IF mt_container IS NOT INITIAL.
      panel->ele( `List`
          )->a( n = `headerText` v = `Container Values`
          )->a( n = `class`      v = `sapUiSmallMarginTop`
          )->a( n = `items`      v = client->_bind( mt_container )
          )->tag( `DisplayListItem`
              )->a( n = `label` v = `{N}`
              )->a( n = `value` v = `{V}` ).
    ENDIF.

  ENDMETHOD.

ENDCLASS.
