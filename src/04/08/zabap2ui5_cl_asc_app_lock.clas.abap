"! Lock entries - what SM12 shows in SAP GUI: the enqueue locks of a lock
"! object (table), user and client, narrowed down by their argument, and the
"! deletion of the selected ones. Standard ABAP only.
"!
"! Ported from the SM12 app of abap2UI5-addons/lock-manager
"! (z2ui5_cl_lock_app_sm12): the utilities are those of ui-toolkit
"! (z2ui5_cl_utk_util_context=>lock_*), the authorization is the hook's
"! (z2ui5_if_asc_auth: lock_display for the list, lock_delete for every entry
"! deleted - by default SM12 and S_ADMI_FCD = ENQA). As there, the entries
"! deleted are taken from the server-side copy of the last read: only the
"! positions of the selected rows come from the browser.
"!
"! Start with ?app_start=z2ui5_cl_asc_app_lock. Embedded like
"! z2ui5_cl_asc_app_maint (mo_parent_view, mv_view_display).
CLASS zabap2ui5_cl_asc_app_lock DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zabap2ui5_if_app.

    TYPES:
      "! the filter of the list
      BEGIN OF ty_s_sel,
        "! the lock object - the table SEQG3-GNAME names, e.g. MARA
        lock_object TYPE string,
        user        TYPE string,
        client      TYPE string,
        "! a pattern for the lock argument (`*` and `+`), applied to the
        "! entries read
        argument    TYPE string,
      END OF ty_s_sel.

    TYPES:
      "! a row as the browser shows it - bound, so it comes back from the
      "! browser on every roundtrip: only its selection is read
      BEGIN OF ty_s_row,
        selkz       TYPE abap_bool,
        lock_object TYPE string,
        argument    TYPE string,
        user        TYPE string,
        mode        TYPE string,
        client      TYPE string,
        date        TYPE d,
        time        TYPE t,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_s_suggestion,
        value TYPE string,
        descr TYPE string,
      END OF ty_s_suggestion.
    TYPES ty_t_suggestion TYPE STANDARD TABLE OF ty_s_suggestion WITH DEFAULT KEY.

    "! the embedding: set by the app, the embedder displays its view again
    "! and clears it
    DATA mv_view_display TYPE abap_bool. " abap2ui5lint-disable-line unbound-public-attribute -- the embedding contract: read by an embedder
    "! the embedding: the node this app renders into - set by the embedder
    "! before every main( ); unbound, the app displays a view of its own
    DATA mo_parent_view TYPE REF TO zabap2ui5_cl_ui5_view_builder. " abap2ui5lint-disable-line nonserializable-attribute -- set by the embedder each roundtrip

    DATA ms_sel TYPE ty_s_sel.
    DATA mt_row TYPE ty_t_row.
    DATA mt_lock_objects TYPE ty_t_suggestion.
    DATA mt_users TYPE ty_t_suggestion.
    DATA mt_clients TYPE ty_t_suggestion.

    "! the entries whose argument matches the pattern - `*` and `+` as in a
    "! select-option, compared as CP does (case does not matter); an empty
    "! pattern keeps every entry
    CLASS-METHODS filter_by_argument
      IMPORTING
        pattern TYPE clike
      CHANGING
        locks   TYPE zabap2ui5_cl_utk_util_context=>ty_t_lock.

  PROTECTED SECTION.
    "! the most lock entries a search shows - the list is bound, so every
    "! row goes to the browser and into the draft on each roundtrip
    CONSTANTS mc_max_locks TYPE i VALUE 1000.

    DATA client TYPE REF TO zabap2ui5_if_client.
    DATA check_initialized TYPE abap_bool.
    DATA mv_check_authorized TYPE abap_bool.
    DATA mv_check_cloud TYPE abap_bool.
    "! the filter of the last search - Refresh reads with it again
    DATA ms_sel_read TYPE ty_s_sel.
    "! the entries of the last search as lock_read returned them, in the
    "! order of mt_row - never bound: never sent to the browser and never
    "! taken from it. ENQUE_DELETE identifies an entry by its owner
    "! (GUSR/GUSRVB), which only this copy carries
    DATA mt_lock_read TYPE zabap2ui5_cl_utk_util_context=>ty_t_lock.
    "! the positions of the rows to delete, asked for in the confirmation
    DATA mt_delete_index TYPE string_table.

    METHODS on_init.
    METHODS on_event.
    METHODS on_navigated.
    METHODS read_locks
      IMPORTING
        sel TYPE ty_s_sel.
    METHODS on_delete_ask.
    METHODS on_delete.
    METHODS load_suggestions.
    METHODS view_display.

  PRIVATE SECTION.
ENDCLASS.


CLASS zabap2ui5_cl_asc_app_lock IMPLEMENTATION.

  METHOD filter_by_argument.

    DATA lv_pattern TYPE string.
    DATA ls_lock TYPE zabap2ui5_cl_utk_util_context=>ty_s_lock.
    DATA lv_index TYPE i.

    lv_pattern = pattern.
    CONDENSE lv_pattern.
    IF lv_pattern IS INITIAL.
      RETURN.
    ENDIF.
    " without a wildcard the argument contains the text
    IF lv_pattern NA `*+`.
      lv_pattern = |*{ lv_pattern }*|.
    ENDIF.

    LOOP AT locks INTO ls_lock.
      lv_index = sy-tabix.
      IF ls_lock-argument NP lv_pattern.
        DELETE locks INDEX lv_index.
      ENDIF.
    ENDLOOP.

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
      mv_check_authorized = zabap2ui5_cl_asc_auth=>check( zabap2ui5_if_asc_auth=>cs_action-lock_display ).
    ENDIF.

    ms_sel-client = zabap2ui5_cl_utk_util_context=>context_get_sy( )-mandt.
    " the suggestions list users, clients and lock tables - only for whoever
    " may display lock entries at all
    IF mv_check_authorized = abap_true.
      load_suggestions( ).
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

      WHEN `LOCK_SEARCH`.
        read_locks( ms_sel ).
        view_display( ).

      WHEN `LOCK_REFRESH`.
        " the filter of the last search, not what is typed in now
        read_locks( ms_sel_read ).
        view_display( ).

      WHEN `LOCK_DELETE`.
        on_delete_ask( ).

      WHEN `BACK`.
        client->nav_app_leave( ).

    ENDCASE.

  ENDMETHOD.

  METHOD on_navigated.

    DATA lo_confirm TYPE REF TO zabap2ui5_cl_utk_pop_confirm.

    TRY.
        lo_confirm ?= client->get_app_prev( ).
      CATCH cx_sy_move_cast_error.
        CLEAR lo_confirm.
    ENDTRY.

    IF lo_confirm IS BOUND AND mt_delete_index IS NOT INITIAL.
      IF lo_confirm->check_confirmed( ) = abap_true.
        on_delete( ).
      ENDIF.
      CLEAR mt_delete_index.
    ENDIF.

    view_display( ).

  ENDMETHOD.

  METHOD read_locks.

    DATA lt_lock TYPE zabap2ui5_cl_utk_util_context=>ty_t_lock.
    DATA ls_lock TYPE zabap2ui5_cl_utk_util_context=>ty_s_lock.
    DATA ls_row TYPE ty_s_row.
    DATA lv_count TYPE i.

    CLEAR: mt_row, mt_lock_read.
    ms_sel_read = sel.

    lt_lock = zabap2ui5_cl_utk_util_context=>lock_read( lock_object = to_upper( sel-lock_object )
                                                    user        = to_upper( sel-user )
                                                    client      = sel-client ).
    filter_by_argument( EXPORTING pattern = sel-argument
                        CHANGING  locks   = lt_lock ).
    lv_count = lines( lt_lock ).

    LOOP AT lt_lock INTO ls_lock TO mc_max_locks.
      INSERT ls_lock INTO TABLE mt_lock_read.
      CLEAR ls_row.
      ls_row-lock_object = ls_lock-lock_object.
      ls_row-argument    = ls_lock-argument.
      ls_row-user        = ls_lock-user.
      ls_row-mode        = ls_lock-mode.
      ls_row-client      = ls_lock-client.
      ls_row-date        = ls_lock-date.
      ls_row-time        = ls_lock-time.
      INSERT ls_row INTO TABLE mt_row.
    ENDLOOP.

    IF lv_count > mc_max_locks.
      client->message_box_display(
          text = |{ lv_count } locks match the filter, only the first { mc_max_locks } are shown. Refine the filter.|
          type = `warning` ).
    ELSE.
      client->message_toast_display( |{ lv_count } lock(s) found| ).
    ENDIF.

  ENDMETHOD.

  METHOD on_delete_ask.

    DATA ls_row TYPE ty_s_row.
    DATA lv_index TYPE string.

    " the browser sends mt_row back with every roundtrip; a list that no
    " longer has the rows of the last search cannot say which entries the
    " user selected
    IF lines( mt_row ) <> lines( mt_lock_read ).
      client->message_box_display( text = `The lock list changed - search again, then select the locks to delete.`
                                   type = `error` ).
      RETURN.
    ENDIF.

    CLEAR mt_delete_index.
    LOOP AT mt_row INTO ls_row WHERE selkz = abap_true.
      lv_index = sy-tabix.
      INSERT lv_index INTO TABLE mt_delete_index.
    ENDLOOP.
    IF mt_delete_index IS INITIAL.
      client->message_toast_display( `No locks selected` ).
      RETURN.
    ENDIF.

    client->nav_app_call( zabap2ui5_cl_utk_pop_confirm=>factory(
        i_question_text       = |Delete { lines( mt_delete_index ) } lock entries? The programs holding them may lose data.|
        i_title               = `Delete Locks`
        i_icon                = `sap-icon://warning`
        i_button_text_confirm = `Delete`
        i_button_text_cancel  = `Cancel` ) ).

  ENDMETHOD.

  METHOD on_delete.

    DATA lt_lock TYPE zabap2ui5_cl_utk_util_context=>ty_t_lock.
    DATA ls_lock TYPE zabap2ui5_cl_utk_util_context=>ty_s_lock.
    DATA lv_index TYPE string.
    DATA lv_tabix TYPE i.
    DATA lt_tabix TYPE STANDARD TABLE OF i WITH DEFAULT KEY.

    " only the positions came from the browser, the entries come from the
    " server-side copy
    LOOP AT mt_delete_index INTO lv_index.
      lv_tabix = lv_index.
      READ TABLE mt_lock_read INTO ls_lock INDEX lv_tabix.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      IF zabap2ui5_cl_asc_auth=>check( action = zabap2ui5_if_asc_auth=>cs_action-lock_delete
                                   object = ls_lock-lock_object ) = abap_false.
        client->message_box_display( text = |You are not authorized to delete lock entries of { ls_lock-lock_object } (S_ADMI_FCD = ENQA).|
                                     type = `error` ).
        RETURN.
      ENDIF.
      INSERT ls_lock INTO TABLE lt_lock.
      INSERT lv_tabix INTO TABLE lt_tabix.
    ENDLOOP.

    IF lt_lock IS INITIAL.
      RETURN.
    ENDIF.

    IF zabap2ui5_cl_utk_util_context=>lock_delete_entries( lt_lock ) = abap_false.
      client->message_box_display( text = `Lock deletion failed.`
                                   type = `error` ).
      RETURN.
    ENDIF.

    " highest position first, so a deletion keeps the positions below valid
    SORT lt_tabix DESCENDING.
    LOOP AT lt_tabix INTO lv_tabix.
      DELETE mt_row INDEX lv_tabix.
      DELETE mt_lock_read INDEX lv_tabix.
    ENDLOOP.
    client->message_toast_display( |{ lines( lt_lock ) } lock(s) deleted| ).

  ENDMETHOD.

  METHOD load_suggestions.

    DATA lt_object TYPE zabap2ui5_cl_utk_util_context=>ty_t_lock_object.
    DATA ls_object TYPE zabap2ui5_cl_utk_util_context=>ty_s_lock_object.
    DATA lt_client TYPE zabap2ui5_cl_utk_util_context=>ty_t_client.
    DATA ls_client TYPE zabap2ui5_cl_utk_util_context=>ty_s_client.
    DATA lt_user TYPE zabap2ui5_cl_utk_util_context=>ty_t_user.
    DATA ls_user TYPE zabap2ui5_cl_utk_util_context=>ty_s_user.
    DATA ls_suggestion TYPE ty_s_suggestion.

    CLEAR: mt_lock_objects, mt_clients, mt_users.

    " the tables of the lock objects (MARA, VBAK) - SEQG3-GNAME, which the
    " lock object filter compares with, is the table name
    TRY.
        lt_object = zabap2ui5_cl_utk_util_context=>lock_get_objects( max_rows = 500 ).
        LOOP AT lt_object INTO ls_object WHERE tabname IS NOT INITIAL.
          ls_suggestion-value = ls_object-tabname.
          ls_suggestion-descr = ls_object-name.
          INSERT ls_suggestion INTO TABLE mt_lock_objects.
        ENDLOOP.
        SORT mt_lock_objects BY value descr.
        DELETE ADJACENT DUPLICATES FROM mt_lock_objects COMPARING value descr.
      CATCH cx_root.
        " a suggestion list stays empty - the filter works without it
        CLEAR mt_lock_objects.
    ENDTRY.

    TRY.
        lt_client = zabap2ui5_cl_utk_util_context=>sys_get_clients( ).
        LOOP AT lt_client INTO ls_client.
          ls_suggestion-value = ls_client-client.
          ls_suggestion-descr = ls_client-text.
          INSERT ls_suggestion INTO TABLE mt_clients.
        ENDLOOP.
      CATCH cx_root.
        CLEAR mt_clients.
    ENDTRY.

    " users that can log on (not locked, within their validity)
    TRY.
        lt_user = zabap2ui5_cl_utk_util_context=>user_get_list( max_rows = 200 ).
        LOOP AT lt_user INTO ls_user.
          ls_suggestion-value = ls_user-name.
          ls_suggestion-descr = ls_user-full_name.
          INSERT ls_suggestion INTO TABLE mt_users.
        ENDLOOP.
      CATCH cx_root.
        CLEAR mt_users.
    ENDTRY.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA page TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA content TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA filter TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA list TYPE REF TO zabap2ui5_cl_ui5_view_builder.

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
              )->a( n = `title`          v = `Lock Entries`
              )->a( n = `navButtonPress` v = client->_event( `BACK` )
              )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).
    ENDIF.

    content = page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin` ).

    IF mv_check_cloud = abap_true.
      content->tag( `MessageStrip`
          )->a( n = `text`     v = `Lock entries cannot be read on ABAP Cloud.`
          )->a( n = `type`     v = `Warning`
          )->a( n = `showIcon` b = abap_true ).
    ELSEIF mv_check_authorized = abap_false.
      content->tag( `MessageStrip`
          )->a( n = `text`     v = `You are not authorized to display lock entries (transaction SM12).`
          )->a( n = `type`     v = `Error`
          )->a( n = `showIcon` b = abap_true ).
    ELSE.

      filter = content->ele( `HBox`
          )->a( n = `wrap`       v = `Wrap`
          )->a( n = `alignItems` v = `End` ).

      " the suggestions are sap.m.SuggestionItem: sap.ui.core.ListItem needs a
      " namespace the root of an embedder's view may not declare
      filter->ele( `VBox`
          )->a( n = `class` v = `sapUiSmallMarginEnd`
          )->tag( `Label`
              )->a( n = `text` v = `Lock Object (Table)`
          )->ele( `Input`
              )->a( n = `value`           v = client->_bind( ms_sel-lock_object )
              )->a( n = `width`           v = `12rem`
              )->a( n = `submit`          v = client->_event( `LOCK_SEARCH` )
              )->a( n = `showSuggestion`  b = abap_true
              )->a( n = `suggestionItems` v = client->_bind( mt_lock_objects )
              )->ele( `suggestionItems`
                  )->tag( `SuggestionItem`
                      )->a( n = `key`         v = `{VALUE}`
                      )->a( n = `text`        v = `{VALUE}`
                      )->a( n = `description` v = `{DESCR}` ).
      filter->ele( `VBox`
          )->a( n = `class` v = `sapUiSmallMarginEnd`
          )->tag( `Label`
              )->a( n = `text` v = `User`
          )->ele( `Input`
              )->a( n = `value`           v = client->_bind( ms_sel-user )
              )->a( n = `width`           v = `12rem`
              )->a( n = `submit`          v = client->_event( `LOCK_SEARCH` )
              )->a( n = `showSuggestion`  b = abap_true
              )->a( n = `suggestionItems` v = client->_bind( mt_users )
              )->ele( `suggestionItems`
                  )->tag( `SuggestionItem`
                      )->a( n = `key`         v = `{VALUE}`
                      )->a( n = `text`        v = `{VALUE}`
                      )->a( n = `description` v = `{DESCR}` ).
      filter->ele( `VBox`
          )->a( n = `class` v = `sapUiSmallMarginEnd`
          )->tag( `Label`
              )->a( n = `text` v = `Client`
          )->ele( `Input`
              )->a( n = `value`           v = client->_bind( ms_sel-client )
              )->a( n = `width`           v = `6rem`
              )->a( n = `submit`          v = client->_event( `LOCK_SEARCH` )
              )->a( n = `showSuggestion`  b = abap_true
              )->a( n = `suggestionItems` v = client->_bind( mt_clients )
              )->ele( `suggestionItems`
                  )->tag( `SuggestionItem`
                      )->a( n = `key`         v = `{VALUE}`
                      )->a( n = `text`        v = `{VALUE}`
                      )->a( n = `description` v = `{DESCR}` ).
      filter->ele( `VBox`
          )->a( n = `class` v = `sapUiSmallMarginEnd`
          )->tag( `Label`
              )->a( n = `text` v = `Argument`
          )->tag( `Input`
              )->a( n = `value`       v = client->_bind( ms_sel-argument )
              )->a( n = `width`       v = `16rem`
              )->a( n = `placeholder` v = `part of the key, or a pattern with *`
              )->a( n = `submit`      v = client->_event( `LOCK_SEARCH` ) ).
      filter->tag( `Button`
          )->a( n = `text`  v = `Search`
          )->a( n = `icon`  v = `sap-icon://search`
          )->a( n = `type`  v = `Emphasized`
          )->a( n = `press` v = client->_event( `LOCK_SEARCH` ) ).

      list = content->ele( `Table`
          )->a( n = `mode`       v = `MultiSelect`
          )->a( n = `growing`    b = abap_true
          )->a( n = `class`      v = `sapUiSmallMarginTop`
          )->a( n = `noDataText` v = `No lock entries - choose a filter and press Search`
          )->a( n = `items`      v = client->_bind( mt_row ) ).

      list->ele( `headerToolbar`
          )->ele( `OverflowToolbar`
              )->tag( `Title`
                  )->a( n = `text` v = `Lock Entries`
              )->tag( `ToolbarSpacer`
              )->tag( `Button`
                  )->a( n = `icon`  v = `sap-icon://refresh`
                  )->a( n = `text`  v = `Refresh`
                  )->a( n = `press` v = client->_event( `LOCK_REFRESH` )
              )->tag( `Button`
                  )->a( n = `icon`  v = `sap-icon://delete`
                  )->a( n = `text`  v = `Delete Selected`
                  )->a( n = `type`  v = `Reject`
                  )->a( n = `press` v = client->_event( `LOCK_DELETE` ) ).

      list->ele( `columns`
          )->ele( `Column`
              )->tag( `Text`
                  )->a( n = `text` v = `Lock Object`
          )->end(
          )->ele( `Column`
              )->tag( `Text`
                  )->a( n = `text` v = `Argument`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `8rem`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `User`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `5rem`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Mode`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `5rem`
              )->a( n = `minScreenWidth` v = `Desktop`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Client`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `7rem`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Date`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `6rem`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Time` ).

      list->ele( `items`
          )->ele( `ColumnListItem`
              )->a( n = `selected` v = `{SELKZ}`
              )->ele( `cells`
                  )->tag( `Text`
                      )->a( n = `text` v = `{LOCK_OBJECT}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{ARGUMENT}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{USER}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{MODE}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{CLIENT}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{DATE}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{TIME}` ).

    ENDIF.

    IF mo_parent_view IS BOUND.
      mv_view_display = abap_true.
    ELSE.
      client->view_display( view->stringify( ) ).
    ENDIF.

  ENDMETHOD.

ENDCLASS.
