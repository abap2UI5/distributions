CLASS zabap2ui5_cl_asc_app_maint DEFINITION
  PUBLIC
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zabap2ui5_if_app.
    " the embedding: what a view cluster (z2ui5_cl_asc_app_cluster) sets and reads
    " Rerendering needed
    DATA mv_view_display      TYPE abap_bool.
    " View from a view cluster: the element this app renders INTO - normally the
    " sap.m.Page. It used to be the whole view, which the app then searched for a
    " `Page`; the generic view builder cannot look an element up by name, so an
    " embedder now passes the node directly. The embedder sets it on every
    " roundtrip before the view is built, so it need not survive the draft.
    " abap2ui5lint-disable-next-line nonserializable-attribute -- set by the embedder each roundtrip
    DATA mo_parent_view       TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    " The App is in an unsaved state - Message pops up when leaving
    DATA mv_change_active     TYPE abap_bool.

    DATA ms_transport         TYPE zabap2ui5_cl_utk_util_context=>ty_s_transport.

    TYPES:
      "! What a caller sets before the app runs - z2ui5_cl_asc_app_maint=>factory( ),
      "! or ms_config directly on an instance it embeds
      BEGIN OF ty_s_config,
        "! show the entries only: no add, copy, delete, multi-edit, save or
        "! transport, and the row popup opens with every input disabled.
        "! Also the URL parameter (or launchpad startup parameter) readonly=X
        read_only       TYPE abap_bool,
        "! the fourth key (handle04) of the column layouts saved with
        "! ui-toolkit, next to the class name, the table and
        "! SIMPLE_VIEW - e.g. an organisational unit, so that each one keeps
        "! layouts of its own. Empty (the default): one set per table
        layout_handle04 TYPE string,
      END OF ty_s_config.

    " abap2ui5lint-disable-next-line unbound-public-attribute -- set by factory( ) or an embedder
    DATA ms_config            TYPE ty_s_config.

    "! The table to show - for an embedder (a view cluster) that switches it
    METHODS set_main_app_data
      IMPORTING
        tabname TYPE string.

    "! Release the edit lock of the table and switch the session back to
    "! stateless - for an embedder that drops this instance while it holds
    "! the lock (a view cluster on a tab change). Nothing if none is held.
    "! An embedder passes its client of this roundtrip: the instance holds the
    "! client of the last roundtrip it ran in, and the switch to stateless
    "! made there does not reach the current response.
    METHODS release_lock
      IMPORTING
        client TYPE REF TO zabap2ui5_if_client OPTIONAL.

    DATA mo_layout       TYPE REF TO zabap2ui5_cl_utk_layo_manager.
    DATA mv_search_value TYPE string.
    DATA mt_table        TYPE REF TO data.
    DATA mt_table_tmp    TYPE REF TO data.
    " the rows as in the database (read, or after the last successful
    " save), key fields and a hash of the row (mc_row_hash) only: save
    " deletes the keys that are no longer in the table, and refuses to
    " overwrite rows that changed in the database since - the other columns
    " are not needed for that, and the app state is serialized on every
    " roundtrip
    DATA mt_table_org    TYPE REF TO data.
    " the table name typed in when the app was started without one
    DATA mv_table_input  TYPE string.
    " the table input is shown until a table is opened - embedded, it stays
    " in the embedder's page, which the builder cannot remove it from
    DATA mv_check_table_input TYPE abap_bool.

    CONSTANTS mc_row_id TYPE string VALUE `ROW_ID` ##NO_TEXT.
    " the column of mt_table_org with the hash of the row
    CONSTANTS mc_row_hash TYPE string VALUE `TM_ROW_HASH` ##NO_TEXT.

    "! The maintenance of one table, to start with nav_app_call( ) or as the
    "! app of a launchpad tile of your own - next to the start by URL
    "! (?app_start=z2ui5_cl_asc_app_maint&amp;table=...).
    "! @parameter i_table  | the database table - empty: the app opens the
    "!                       selection (z2ui5_cl_asc_app_select) first
    "! @parameter i_config | read-only mode and the layout key handle04 -
    "!                       see ty_s_config
    "! @parameter i_filter | only the rows of this filter are read and
    "!                       maintained - empty: every row of the table
    CLASS-METHODS factory
      IMPORTING
        i_table       TYPE clike
        i_config      TYPE ty_s_config OPTIONAL
        i_filter      TYPE zabap2ui5_cl_utk_util_context=>ty_t_filter_multi OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO zabap2ui5_cl_asc_app_maint.

    "! A text of data element roll - or fallback where the data element is
    "! not on the system or has no text (an EWM or S/4HANA system may lack
    "! the data elements the texts are borrowed from). The app and its popup
    "! (z2ui5_cl_asc_pop_edit) take their texts from here.
    "! @parameter roll     | the data element
    "! @parameter type     | L, M, S or H - the long, medium, short or heading
    "!                       text; any other value: the short text
    "! @parameter fallback | the text where the data element has none
    CLASS-METHODS get_text_by_dtel
      IMPORTING
        roll          TYPE clike
        !type         TYPE clike  OPTIONAL
        fallback      TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    "! The text of message no of class id - or fallback where the message
    "! class or number is not on the system (an EWM or S/4HANA system may
    "! lack the classes the texts are borrowed from; a missing message
    "! answers with its own class and number, or nothing)
    "! @parameter id       | the message class
    "! @parameter no       | the message number
    "! @parameter v1       | the first placeholder
    "! @parameter fallback | the text where the message is missing
    CLASS-METHODS get_text_by_msg
      IMPORTING
        !id           TYPE clike
        !no           TYPE clike
        v1            TYPE clike OPTIONAL
        fallback      TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! The components of a row of mt_table: those of the table, then the
    "! technical columns ROW_ID and SELKZ - behind the fields, because a
    "! default layout shows the first ten components of the row
    CLASS-METHODS add_technical_comp
      IMPORTING
        comp          TYPE abap_component_tab
      RETURNING
        VALUE(result) TYPE abap_component_tab.

    "! The minScreenWidth of the column at this position among the visible
    "! ones: the first two are always shown, each further one from a page
    "! width of 160px per column on (the third from 480px, the eighth from
    "! 1280px) - below it the column moves under its row (demandPopin). What
    "! sap.m.Table's autoPopinMode does from UI5 1.76 on, which 1.71 has not
    CLASS-METHODS column_min_screen_width
      IMPORTING
        position      TYPE i
      RETURNING
        VALUE(result) TYPE string.

    "! The header of a column, and so the label of the column popped in
    "! under its row: the text the layout carries (the long text of the data
    "! element, or the one the user gave the column) - where that is only a
    "! technical name (the field or the data element), the field label of the
    "! dictionary entry (medium, long, field text), and the field name where
    "! the dictionary has none
    CLASS-METHODS column_label
      IMPORTING
        tlabel        TYPE string
        fname         TYPE clike
        rollname      TYPE clike
        dfies         TYPE zabap2ui5_cl_utk_util_context=>ty_t_dfies
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.
    TYPES:
      BEGIN OF ty_s_keys,
        row_id TYPE string,
        key    TYPE string,
      END OF ty_s_keys.
    TYPES ty_t_keys TYPE STANDARD TABLE OF ty_s_keys WITH DEFAULT KEY.
    TYPES:
      BEGIN OF ty_s_row_index,
        row_id TYPE string,
        tabix  TYPE i,
      END OF ty_s_row_index.
    TYPES ty_t_row_index TYPE HASHED TABLE OF ty_s_row_index WITH UNIQUE KEY row_id.

    DATA mv_table          TYPE string.
    " the selection: only its rows are read, saved and deleted - the WHERE
    " clause is built from the filter in on_init( )
    DATA mt_filter         TYPE zabap2ui5_cl_utk_util_context=>ty_t_filter_multi.
    DATA mv_where          TYPE string.
    DATA mt_dfies          TYPE zabap2ui5_cl_utk_util_context=>ty_t_dfies.
    DATA client            TYPE REF TO zabap2ui5_if_client.
    DATA check_initialized TYPE abap_bool.
    DATA mv_multi_edit     TYPE abap_bool.
    " expert mode, switched on in the menu: the save ignores the client
    " settings (SCC4) for every table - kept for the session, also when
    " another table is chosen
    DATA mv_expert_mode    TYPE abap_bool.

    DATA mv_ucomm_tmp      TYPE string.
    " the edit lock is held in a stateful session, from the first change
    " until the changes are saved or dropped - see edit_lock
    DATA mv_lock_active    TYPE abap_bool.

    METHODS on_init.

    METHODS on_event.

    METHODS search.

    METHODS get_data.

    METHODS set_row_id.

    METHODS get_dfies.

    "! The DDIC field list of ABAP Cloud has no data types: the client
    "! column gets the type CLNT here, so that it is left out of the keys,
    "! the row hash and the duplicate check and cannot be edited - as on
    "! Standard ABAP
    METHODS set_client_field.

    METHODS row_select.

    METHODS render_main.

    "! A text of data element roll - or fallback, see get_text_by_dtel
    METHODS get_txt
      IMPORTING
        roll          TYPE string
        !type         TYPE clike  OPTIONAL
        fallback      TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    "! The text of message no of class id - or fallback, see get_text_by_msg
    METHODS get_msg
      IMPORTING
        !id           TYPE clike
        !no           TYPE clike
        v1            TYPE clike OPTIONAL
        fallback      TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS button_save.

    "! MOVE-CORRESPONDING between two tables, row by row - the table form needs
    "! 7.40 SP05 and has no 7.02 downport
    METHODS copy_corresponding
      IMPORTING
        it_source TYPE STANDARD TABLE
      CHANGING
        ct_target TYPE STANDARD TABLE.

    METHODS get_keys
      IMPORTING
        !table        TYPE STANDARD TABLE
      RETURNING
        VALUE(result) TYPE ty_t_keys.

    "! The ROW_ID of every row of table with the index of the first row
    "! that carries it - a lookup by hash instead of a loop over the rows
    METHODS get_row_index
      IMPORTING
        !table        TYPE STANDARD TABLE
      RETURNING
        VALUE(result) TYPE ty_t_row_index.

    "! Whether mt_table has a row for every ROW_ID of the working copy
    "! mt_table_tmp - it has to in multi-edit: the save of multi-edit and its
    "! way back to normal mode take mt_table for the whole table, and the
    "! save deletes the rows missing from it
    METHODS check_rows_complete
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! Whether val names a structured type - a table, a view
    CLASS-METHODS check_table_exists
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS get_comp
      RETURNING
        VALUE(result) TYPE abap_component_tab.

    "! The components of the database snapshot mt_table_org: the key fields
    "! of t_comp - needs mt_dfies, so get_dfies runs before get_data
    METHODS get_comp_key
      IMPORTING
        t_comp        TYPE abap_component_tab
      RETURNING
        VALUE(result) TYPE abap_component_tab.

    "! The database snapshot mt_table_org from the rows of a table that is
    "! the database state now - after the read and after a successful save
    METHODS set_snapshot
      IMPORTING
        !table TYPE STANDARD TABLE.

    "! The rows of the table (a buffered table answers from its buffer),
    "! into a table of the type of mt_table
    "! the rows in the database - of the WHERE clause where_clause, every
    "! row without one
    METHODS get_db_rows
      IMPORTING
        where_clause  TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO data.

    "! the selection (z2ui5_cl_asc_app_select, maintain mode) - the table and
    "! its filter, the current ones preset
    METHODS selection_open.

    "! back from the selection: abap_true when it was the selection - the
    "! table and the filter it chose are open then, or nothing changed
    METHODS on_after_selection
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! with a selection: a row added here whose key is in the database
    "! already, outside the selection, would overwrite that row unseen -
    "! abap_false with a message then
    METHODS check_new_keys_free
      IMPORTING
        rows_shown    TYPE STANDARD TABLE
        snapshot      TYPE STANDARD TABLE
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! the working copy as a file of the format the menu item names -
    "! the columns of the layout, the rows as shown
    METHODS on_event_export.

    "! back from the upload popup: the rows of the file into the working
    "! copy - a row with a key the table has updates it, any other is added;
    "! nothing is saved until Save
    METHODS on_after_import.

    "! the rows of a file into the working copy (on_after_import)
    METHODS import_rows
      IMPORTING
        !rows   TYPE STANDARD TABLE
      EXPORTING
        updated TYPE i
        added   TYPE i.

    "! A hash of the values of a row - every field but the client
    METHODS get_row_hash
      IMPORTING
        !row          TYPE any
      RETURNING
        VALUE(result) TYPE string.

    "! Whether the database still holds what the snapshot says - the
    "! optimistic check of the save: false if another user or program
    "! added, changed or deleted a row since it was read
    METHODS check_db_unchanged
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! ENQUEUE_E_TABLE for the table (and the logon client, if the table has
    "! one) with _scope 1, so a COMMIT WORK does not release it. A message
    "! names the user who holds it if it is taken. Standard ABAP only - on
    "! ABAP Cloud there is no such lock object and result is abap_true.
    METHODS lock
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! DEQUEUE_E_TABLE, the counterpart of lock( )
    METHODS unlock.

    "! The parameters of ENQUEUE_E_TABLE and DEQUEUE_E_TABLE for lock( ) and
    "! unlock( ), as the util's lock_call_function( ) takes them: the table
    "! in exclusive mode and, for a client-dependent table, the logon client
    "! as VARKEY - a table without a client is locked as a whole
    METHODS get_lock_params
      RETURNING
        VALUE(result) TYPE zabap2ui5_cl_utk_util_context=>ty_t_lock_param.

    "! The lock for the changes that start now (add, edit, multi-edit): taken
    "! once and kept in a stateful session until the changes are saved or
    "! dropped. result is abap_false if another user holds it.
    METHODS edit_lock
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! Release the edit lock when nothing is left unsaved
    METHODS edit_unlock_if_idle.

    METHODS render_main_footer
      IMPORTING
        !page TYPE REF TO zabap2ui5_cl_ui5_view_builder.

    "! Show the view the page belongs to - or, embedded, tell the embedder
    METHODS render_main_display
      IMPORTING
        !page TYPE REF TO zabap2ui5_cl_ui5_view_builder.

    METHODS render_main_head
      RETURNING
        VALUE(result) TYPE REF TO zabap2ui5_cl_ui5_view_builder.

    METHODS on_event_main.

    METHODS on_event_layout.

    METHODS get_table_name.

    "! Settings from the URL or the launchpad startup parameters - they can
    "! only restrict what the caller configured (readonly=X)
    METHODS get_config_by_url.

    "! A request may change the table only outside read-only mode - the
    "! buttons are hidden then, this is the guard behind them
    METHODS check_change_allowed
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS render_table_input.

    METHODS on_event_table_input.

    METHODS on_after_layout.

    METHODS get_layout.

    METHODS on_after_transport.

    METHODS transport_all.

    "! The logon client's change option for this table (SCC4,
    "! T000-CCCORACTIV) as SM30 applies it - `1` automatic recording, `2` no
    "! changes allowed, `3` no transports; empty when it does not apply:
    "! ABAP Cloud, a cross-client table (T000-CCNOCLIIND is not checked) or
    "! a table that is no customizing table (delivery class other than C or
    "! G), when T000 or DD02L cannot be read, or in expert mode
    METHODS get_client_change_option
      RETURNING
        VALUE(result) TYPE string.

    METHODS on_event_transport.

    METHODS render_ui_table
      IMPORTING
        !page TYPE REF TO zabap2ui5_cl_ui5_view_builder.

    METHODS render_table
      IMPORTING
        !page TYPE REF TO zabap2ui5_cl_ui5_view_builder.

    METHODS button_delete.
    METHODS check_input.

    METHODS button_copy.
    METHODS on_after_popup.

  PRIVATE SECTION.

ENDCLASS.


CLASS zabap2ui5_cl_asc_app_maint IMPLEMENTATION.

  METHOD get_txt.

    result = get_text_by_dtel( roll     = roll
                               type     = type
                               fallback = fallback ).

  ENDMETHOD.

  METHOD get_msg.

    result = get_text_by_msg( id       = id
                              no       = no
                              v1       = v1
                              fallback = fallback ).

  ENDMETHOD.

  METHOD get_text_by_dtel.
        DATA texts TYPE zabap2ui5_cl_utk_util_context=>ty_s_data_element_text.

    TRY.

        texts = zabap2ui5_cl_utk_util_context=>rtti_get_data_element_texts( roll ).

        CASE type.
          WHEN 'L'.
            result = texts-long.
          WHEN 'M'.
            result = texts-medium.
          WHEN 'S'.
            result = texts-short.
          WHEN 'H'.
            result = texts-header.
          WHEN OTHERS.
            result = texts-short.
        ENDCASE.

      CATCH cx_root.
        CLEAR result.
    ENDTRY.

    IF result IS INITIAL.
      result = fallback.
    ENDIF.

  ENDMETHOD.

  METHOD get_text_by_msg.

    TRY.
        result = zabap2ui5_cl_utk_util_context=>msg_get_by_msg( id = id
                                                      no = no
                                                      v1 = v1 )-text.
      CATCH cx_root.
        CLEAR result.
    ENDTRY.

    IF result IS INITIAL
        OR ( to_upper( result ) CS to_upper( id ) AND result CS no ).
      result = fallback.
    ENDIF.

  ENDMETHOD.

  METHOD button_save.

    DATA t_table     TYPE REF TO data.
    DATA t_table_del TYPE REF TO data.
    TYPES temp11 TYPE HASHED TABLE OF string WITH UNIQUE KEY table_line.
DATA key_set     TYPE temp11.

    FIELD-SYMBOLS <tab>     TYPE STANDARD TABLE.
    FIELD-SYMBOLS <org>     TYPE STANDARD TABLE.
    FIELD-SYMBOLS <tab_org> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <del_org> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <del>     TYPE any.
    FIELD-SYMBOLS <saved>   TYPE STANDARD TABLE.

    " the client setting first, as SM30 does: a client that allows no
    " changes to customizing takes none from here either
    DATA lv_client_option TYPE string.
      DATA keys TYPE zabap2ui5_cl_asc_app_maint=>ty_t_keys.
      DATA key LIKE LINE OF keys.
      DATA comp TYPE abap_component_tab.
          DATA lx_type TYPE REF TO cx_root.
      DATA keys_org TYPE zabap2ui5_cl_asc_app_maint=>ty_t_keys.
      FIELD-SYMBOLS <line_org> TYPE ANY.
        DATA index_org LIKE sy-tabix.
        DATA temp1 TYPE zabap2ui5_cl_asc_app_maint=>ty_s_keys.
        DATA temp2 TYPE zabap2ui5_cl_asc_app_maint=>ty_s_keys.
        DATA key_org LIKE temp1.
        DATA temp3 LIKE sy-subrc.
        DATA temp4 LIKE sy-subrc.
        DATA temp5 LIKE sy-tabix.
        DATA temp8 LIKE sy-subrc.
        DATA temp9 LIKE sy-subrc.
        DATA temp10 LIKE sy-tabix.
      DATA subrc TYPE i.
          DATA temp6 LIKE sy-subrc.
          DATA temp7 LIKE sy-subrc.
          DATA lx_db TYPE REF TO cx_root.
          DATA lx_tr TYPE REF TO cx_root.
      DATA db TYPE REF TO data.
    lv_client_option = get_client_change_option( ).
    IF lv_client_option = `2`.
      CLEAR mv_ucomm_tmp.
      client->message_box_display( text = |Client { sy-mandt } allows no changes to customizing (SCC4) - the changes to { mv_table } were not saved.|
                                   type = `error` ).
      RETURN.
    ENDIF.

    " ABAP Cloud records nothing on a request (popups' bus_tr_add( ) has no
    " Cloud branch, and its request list stays empty) - no popup to ask for
    " one that would not be written
    IF ms_transport IS INITIAL AND zabap2ui5_cl_utk_util_context=>check_abap_cloud( ) = abap_true.
      ms_transport-locl = abap_true.
    ENDIF.

    " a client that records its customizing changes automatically: a
    " request is required, No Transport is not enough
    IF lv_client_option = `1` AND ms_transport-locl = abap_true.
      CLEAR ms_transport.
      client->message_toast_display( |Client { sy-mandt } records customizing changes automatically (SCC4) - choose a transport request.| ).
      mv_ucomm_tmp = `BUTTON_SAVE`.
      client->nav_app_call( app           = zabap2ui5_cl_utk_pop_show_tr=>factory( )
                            keep_messages = abap_true ).
      RETURN.
    ENDIF.

    IF ms_transport IS INITIAL.

      mv_ucomm_tmp = client->get( )-event.
      client->nav_app_call( zabap2ui5_cl_utk_pop_show_tr=>factory( ) ).

    ELSE.

      CLEAR mv_ucomm_tmp.

      IF mv_multi_edit = abap_true.
        " the cell edits of multi-edit are in mt_table only - so it is the
        " table saved, and every row of the working copy has to be in it:
        " a row missing would be deleted below
        IF check_rows_complete( ) = abap_false.
          client->message_box_display( text = |The rows shown are not all rows of { mv_table } - nothing was saved. Refresh the table and enter the changes again.|
                                       type = `error` ).
          RETURN.
        ENDIF.
        ASSIGN mt_table->* TO <tab>.
      ELSE.
        " Filter issue
        ASSIGN mt_table_tmp->* TO <tab>.
      ENDIF.
      ASSIGN mt_table_org->* TO <org>.
      IF <tab> IS NOT ASSIGNED OR <org> IS NOT ASSIGNED.
        RETURN.
      ENDIF.

      " two rows with the same key cannot be saved

      keys = get_keys( <tab> ).

      LOOP AT keys INTO key.
        INSERT key-key INTO TABLE key_set.
        IF sy-subrc <> 0.
          client->message_box_display( text = `Two or more entries have the same key.`
                                       type = `error` ).
          RETURN.
        ENDIF.
      ENDLOOP.

      IF mv_where IS NOT INITIAL AND check_new_keys_free( rows_shown = <tab>
                                                          snapshot   = <org> ) = abap_false.
        RETURN.
      ENDIF.


      comp = zabap2ui5_cl_utk_util_context=>rtti_get_t_attri_by_table_name( mv_table ).

      TRY.

          t_table     = zabap2ui5_cl_utk_util_context=>rtti_create_tab_by_comps( comp ).
          t_table_del = zabap2ui5_cl_utk_util_context=>rtti_create_tab_by_comps( comp ).

        CATCH cx_root INTO lx_type.
          client->message_box_display( text = lx_type->get_text( )
                                       type = `error` ).
          RETURN.
      ENDTRY.

      ASSIGN t_table->* TO <tab_org>.
      ASSIGN t_table_del->* TO <del_org>.

      copy_corresponding( EXPORTING it_source = <tab>
                          CHANGING  ct_target = <tab_org> ).

      " the rows deleted since the last successful save or refresh: the keys
      " of the snapshot that are no longer in the table. Built anew on every
      " attempt - a refused save neither loses nor doubles them, and nothing
      " outside this save ever sees deletions that were not executed

      keys_org = get_keys( <org> ).

      LOOP AT <org> ASSIGNING <line_org>.

        index_org = sy-tabix.

        CLEAR temp1.

        READ TABLE keys_org INTO temp2 INDEX index_org.
        IF sy-subrc = 0.
          temp1 = temp2.
        ENDIF.

        key_org = temp1.



        temp4 = sy-subrc.
        temp5 = sy-tabix.
        READ TABLE keys_org INDEX index_org TRANSPORTING NO FIELDS.
        temp3 = sy-subrc.
        sy-subrc = temp4.
        sy-tabix = temp5.



        temp9 = sy-subrc.
        temp10 = sy-tabix.
        READ TABLE key_set WITH KEY table_line = key_org-key TRANSPORTING NO FIELDS.
        temp8 = sy-subrc.
        sy-subrc = temp9.
        sy-tabix = temp10.
        IF temp3 = 0 AND NOT temp8 = 0.
          " key fields only - enough for the DELETE and the transport keys
          INSERT INITIAL LINE INTO TABLE <del_org> ASSIGNING <del>.
          MOVE-CORRESPONDING <line_org> TO <del>.
        ENDIF.
      ENDLOOP.

      " the save holds the lock itself, whatever the session: in a stateless
      " one the edit lock is gone, in a stateful one this only counts it up
      IF lock( ) = abap_false.
        RETURN.
      ENDIF.

      " optimistic check: what the snapshot says must still be in the
      " database - changes of another user or program since the read are
      " not overwritten
      IF check_db_unchanged( ) = abap_false.
        unlock( ).
        client->message_box_display( text = |The entries of { mv_table } were changed in the database since they were read, by another user or program. | &&
                                            |Your changes were not saved - refresh the table and enter them again.|
                                     type = `error` ).
        RETURN.
      ENDIF.

      " the database first, the transport after it, one COMMIT for both: a
      " request entry written before a save that then failed (and was
      " rolled back) stayed on the request

      subrc = 0.
      TRY.

          IF <del_org> IS NOT INITIAL.
            " sy-subrc 4 only means a row was no longer in the database
            DELETE (mv_table) FROM TABLE <del_org>.
          ENDIF.



          temp7 = sy-subrc.
          READ TABLE mt_dfies WITH KEY keyflag = abap_false TRANSPORTING NO FIELDS.
          temp6 = sy-subrc.
          sy-subrc = temp7.
          IF temp6 = 0.
            MODIFY (mv_table) FROM TABLE <tab_org>.
          ELSE.
            DELETE (mv_table) FROM TABLE <tab_org>.
            INSERT (mv_table) FROM TABLE <tab_org>.
          ENDIF.
          subrc = sy-subrc.


        CATCH cx_root INTO lx_db.
          " a failed write (a duplicate key on INSERT, a value the column
          " does not take): the rows deleted just before are undone with it
          ROLLBACK WORK.
          unlock( ).
          client->message_box_display( text = lx_db->get_text( )
                                       type = `error` ).
          RETURN.
      ENDTRY.

      IF subrc <> 0.
        " not every row could be written - undone instead of left in the
        " LUW for the next commit to write half of it
        ROLLBACK WORK.
        unlock( ).
        client->message_box_display( text = |Not every row could be written to { mv_table } - the changes were not saved|
                                     type = `error` ).
        RETURN.
      ENDIF.

      TRY.

          " the rows of the table and the deletions, as before - without a
          " commit of their own, the COMMIT below takes them with the rows
          zabap2ui5_cl_utk_pop_show_tr=>add_data_to_tranport( ir_data      = t_table
                                                      iv_tabname   = mv_table
                                                      is_transport = ms_transport
                                                      iv_commit    = abap_false ).

          zabap2ui5_cl_utk_pop_show_tr=>add_data_to_tranport( ir_data      = t_table_del
                                                      iv_tabname   = mv_table
                                                      is_transport = ms_transport
                                                      iv_commit    = abap_false ).


        CATCH cx_root INTO lx_tr.
          " no transport, no save: the database changes go back as well
          ROLLBACK WORK.
          unlock( ).
          client->message_box_display( text = |{ get_msg( id       = '42'
                                                          no       = `316`
                                                          fallback = `Transport request error` ) }: { lx_tr->get_text( ) } - the changes were not saved|
                                       type = `error` ).
          RETURN.
      ENDTRY.

      COMMIT WORK AND WAIT.

      " a buffered table would show the old entries until the next buffer
      " synchronisation - here, in the app, after a refresh
      zabap2ui5_cl_utk_util_context=>db_reset_table_buffer( mv_table ).

      " what was saved is the database state the next save compares
      " against - the deletions are done, rows added since can be deleted
      " later. Read back, still under the lock, rather than taken from the
      " rows written: the hash is then the one of what the database holds
      IF mv_where IS NOT INITIAL.
        " with a selection the table is read again: a row saved outside the
        " selection is no longer one of its rows, and the snapshot holds
        " the selection only
        unlock( ).
        get_data( ).
        search( ).
        client->message_toast_display( get_msg( id       = 'i18n'
                                                no       = `002`
                                                fallback = `Data was saved` ) ).
        CLEAR mv_change_active.
        edit_unlock_if_idle( ).
        RETURN.
      ENDIF.


      db = get_db_rows( ).
      IF db IS BOUND.
        ASSIGN db->* TO <saved>.
        set_snapshot( <saved> ).
      ELSE.
        set_snapshot( <tab> ).
      ENDIF.

      unlock( ).

      client->message_toast_display( get_msg( id       = 'i18n'
                                              no       = `002`
                                              fallback = `Data was saved` ) ).

      CLEAR mv_change_active.
      edit_unlock_if_idle( ).

    ENDIF.

  ENDMETHOD.

  METHOD get_keys.

    FIELD-SYMBOLS <line> TYPE any.
      FIELD-SYMBOLS <id> TYPE any.
      DATA temp8 TYPE ty_s_keys.
      DATA keys LIKE temp8.
      DATA value TYPE string.
      DATA dfies LIKE LINE OF mt_dfies.
        FIELD-SYMBOLS <key> TYPE any.

    LOOP AT table ASSIGNING <line>.


      UNASSIGN <id>.
      ASSIGN COMPONENT mc_row_id OF STRUCTURE <line> TO <id>.

      " the snapshot has no ROW_ID - its keys are matched by position

      CLEAR temp8.

      keys = temp8.
      IF <id> IS ASSIGNED.
        keys-row_id = <id>.
      ENDIF.

      value = ``.

      " the client is left out: the rows read are all of the logon client, a row
      " added in the popup has an empty one, and the database writes both to the
      " logon client - with it, an added row never matched the row it overwrites

      LOOP AT mt_dfies INTO dfies WHERE keyflag = abap_true AND datatype <> 'CLNT' AND fieldname <> 'MANDT'.


        ASSIGN COMPONENT dfies-fieldname OF STRUCTURE <line> TO <key>.

        " each value with its length in front: plain concatenation made
        " A + BC and AB + C the same key and reported a duplicate that
        " was none
        value = |{ <key> }|.
        keys-key = |{ keys-key }{ strlen( value ) }:{ value }|.

      ENDLOOP.

      INSERT keys INTO TABLE result.
      CLEAR keys.

    ENDLOOP.

  ENDMETHOD.

  METHOD get_row_index.

    FIELD-SYMBOLS <line> TYPE any.
    FIELD-SYMBOLS <id>   TYPE any.
      DATA index LIKE sy-tabix.
      DATA temp9 TYPE zabap2ui5_cl_asc_app_maint=>ty_s_row_index.

    LOOP AT table ASSIGNING <line>.

      index = sy-tabix.

      UNASSIGN <id>.
      ASSIGN COMPONENT mc_row_id OF STRUCTURE <line> TO <id>.
      IF <id> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.

      " the first row of an id wins - a later one is not inserted

      CLEAR temp9.
      temp9-row_id = <id>.
      temp9-tabix = index.
      INSERT temp9 INTO TABLE result.

    ENDLOOP.

  ENDMETHOD.

  METHOD check_rows_complete.

    FIELD-SYMBOLS <tab>     TYPE STANDARD TABLE.
    FIELD-SYMBOLS <tab_tmp> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line>    TYPE any.
    FIELD-SYMBOLS <id>      TYPE any.
    DATA ids TYPE zabap2ui5_cl_asc_app_maint=>ty_t_row_index.
      DATA temp10 LIKE sy-subrc.

    ASSIGN mt_table->* TO <tab>.
    ASSIGN mt_table_tmp->* TO <tab_tmp>.
    IF <tab> IS NOT ASSIGNED OR <tab_tmp> IS NOT ASSIGNED.
      RETURN.
    ENDIF.


    ids = get_row_index( <tab> ).

    LOOP AT <tab_tmp> ASSIGNING <line>.
      UNASSIGN <id>.
      ASSIGN COMPONENT mc_row_id OF STRUCTURE <line> TO <id>.
      " a check of its own: the 702 downport reads ids before the condition
      " it is in, with <id> as the key
      IF <id> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.

      READ TABLE ids WITH KEY row_id = <id> TRANSPORTING NO FIELDS.
      temp10 = sy-subrc.
      IF NOT temp10 = 0.
        RETURN.
      ENDIF.
    ENDLOOP.

    result = abap_true.

  ENDMETHOD.

  METHOD get_client_change_option.

    DATA lv_contflag TYPE c LENGTH 1.
    DATA lv_option   TYPE c LENGTH 1.
    DATA ls_info     TYPE zabap2ui5_cl_utk_util_context=>ty_s_ddic_table_info.
    DATA ls_client   TYPE zabap2ui5_cl_utk_util_context=>ty_s_client_settings.
    DATA temp11 LIKE sy-subrc.
    DATA temp12 LIKE sy-subrc.

    IF zabap2ui5_cl_utk_util_context=>check_abap_cloud( ) = abap_true.
      RETURN.
    ENDIF.

    " expert mode: the user has switched the client settings off for the
    " session, every table is saved as without them
    IF mv_expert_mode = abap_true.
      RETURN.
    ENDIF.

    " the client-specific setting covers client-dependent tables only


    temp12 = sy-subrc.
    READ TABLE mt_dfies WITH KEY keyflag = abap_true datatype = 'CLNT' TRANSPORTING NO FIELDS.
    temp11 = sy-subrc.
    sy-subrc = temp12.
    IF NOT temp11 = 0.
      RETURN.
    ENDIF.

    " customizing only (delivery class C or G) - application data is not
    " what the client's change option is about. What cannot be read stays
    " empty, and the save goes on as before
    ls_info = zabap2ui5_cl_utk_util_context=>ddic_get_table_info( mv_table ).
    lv_contflag = ls_info-contflag.
    IF lv_contflag <> 'C' AND lv_contflag <> 'G'.
      RETURN.
    ENDIF.

    ls_client = zabap2ui5_cl_utk_util_context=>sys_get_client_settings( ).
    lv_option = ls_client-cccoractiv.
    result = lv_option.

  ENDMETHOD.

  METHOD transport_all.

    DATA t_table TYPE REF TO data.

    FIELD-SYMBOLS <tab>     TYPE STANDARD TABLE.
    FIELD-SYMBOLS <tab_org> TYPE STANDARD TABLE.
      DATA db TYPE REF TO data.
      DATA comp TYPE abap_component_tab.
      DATA text TYPE string.

    IF ms_transport IS INITIAL.

      mv_ucomm_tmp = client->get( )-event.
      client->nav_app_call( zabap2ui5_cl_utk_pop_show_tr=>factory( ) ).

    ELSE.

      IF ms_transport-locl = abap_true.
        RETURN.
      ENDIF.

      CLEAR mv_ucomm_tmp.

      " the entries as they are in the database - not the rows on the
      " screen: a row added or changed and not yet saved is no entry the
      " request can carry, and one deleted and not yet saved still is

      db = get_db_rows( ).
      IF db IS NOT BOUND.
        client->message_toast_display( get_msg( id       = '42'
                                                no       = `316`
                                                fallback = `Transport request error` ) ).
        RETURN.
      ENDIF.
      ASSIGN db->* TO <tab>.


      comp = zabap2ui5_cl_utk_util_context=>rtti_get_t_attri_by_table_name( mv_table ).

      TRY.

          t_table = zabap2ui5_cl_utk_util_context=>rtti_create_tab_by_comps( comp ).

          ASSIGN t_table->* TO <tab_org>.

          copy_corresponding( EXPORTING it_source = <tab>
                              CHANGING  ct_target = <tab_org> ).

        CATCH cx_root ##NO_HANDLER.

      ENDTRY.
      TRY.
          " the entries of the table only - deletions reach the transport
          " with the save that executes them
          zabap2ui5_cl_utk_pop_show_tr=>add_data_to_tranport( ir_data      = t_table
                                                      iv_tabname   = mv_table
                                                      is_transport = ms_transport ).

        CATCH cx_root.
          " MESSAGE e316(42) INTO DATA(msg).  " Transport request error
          client->message_toast_display( get_msg( id       = '42'
                                                  no       = `316`
                                                  fallback = `Transport request error` ) ).
          RETURN.
      ENDTRY.
      " MESSAGE s215(rmps_general) WITH ms_transport-transport INTO msg. "Transporteintrag erfolgreich geschrieben (&1)

      text = get_msg( id       = 'rmps_general'
                            no       = `215`
                            v1       = ms_transport-transport
                            fallback = |Transport entries written ({ ms_transport-transport })| ).
      IF mv_change_active = abap_true.
        text = |{ text } - the changes not saved yet are not on the request|.
      ENDIF.
      client->message_toast_display( text ).

    ENDIF.
  ENDMETHOD.

  METHOD get_comp.

    TRY.
        result = add_technical_comp( zabap2ui5_cl_utk_util_context=>rtti_get_t_attri_by_table_name( mv_table ) ).
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD add_technical_comp.

    " the types of the technical columns, read from a structure of the
    " class - no type description of its own
    DATA:
      BEGIN OF ls_technical,
        row_id TYPE c LENGTH 32,
        selkz  TYPE abap_bool,
      END OF ls_technical.
    DATA lt_technical TYPE abap_component_tab.
    DATA ls_comp TYPE abap_componentdescr.

    " the fields of the table first: a layout nobody saved shows the first
    " ten columns of the row (ui-toolkit's z2ui5_cl_utk_layo_manager), and
    " with ROW_ID and SELKZ in front two of the ten were columns that are
    " never shown - a table with eight fields and a client lost its last one
    result = comp.

    lt_technical = zabap2ui5_cl_utk_util_context=>rtti_get_t_attri_by_any( ls_technical ).
    LOOP AT lt_technical INTO ls_comp.
      " a table with a column of that name of its own is refused by
      " get_table_name - never a second component of the name
      READ TABLE comp WITH KEY name = ls_comp-name TRANSPORTING NO FIELDS.
      IF sy-subrc <> 0.
        INSERT ls_comp INTO TABLE result.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD get_data.
    FIELD-SYMBOLS <table> TYPE STANDARD TABLE.

    DATA t_comp TYPE abap_component_tab.
    FIELD-SYMBOLS <mt_table_tmp> TYPE data.
    t_comp = get_comp( ).
    TRY.


        mt_table     = zabap2ui5_cl_utk_util_context=>rtti_create_tab_by_comps( t_comp ).
        mt_table_tmp = zabap2ui5_cl_utk_util_context=>rtti_create_tab_by_comps( t_comp ).
        mt_table_org = zabap2ui5_cl_utk_util_context=>rtti_create_tab_by_comps( get_comp_key( t_comp ) ).

        ASSIGN mt_table->* TO <table>.

        " the rows of the selection
        SELECT *
          FROM (mv_table) INTO CORRESPONDING FIELDS OF TABLE <table>
          WHERE (mv_where)
          ORDER BY PRIMARY KEY.

        SORT <table>.

      CATCH cx_root ##NO_HANDLER.

    ENDTRY.

    IF <table> IS NOT ASSIGNED.
      RETURN.
    ENDIF.

    set_row_id( ).


    ASSIGN mt_table_tmp->* TO <mt_table_tmp>.

    " For Filter etc.
    <mt_table_tmp> = <table>.
    " For DB alignment before Save
    set_snapshot( <table> ).
  ENDMETHOD.

  METHOD get_comp_key.

    " a string: should the hash fail, the values themselves stand in
    DATA comp LIKE LINE OF t_comp.
      DATA temp19 LIKE sy-subrc.
    DATA:
      BEGIN OF ls_hash,
        row_hash TYPE string,
      END OF ls_hash.
    DATA lt_hash TYPE abap_component_tab.
    DATA temp20 TYPE abap_componentdescr.
    LOOP AT t_comp INTO comp.

      READ TABLE mt_dfies WITH KEY fieldname = comp-name keyflag = abap_true TRANSPORTING NO FIELDS.
      temp19 = sy-subrc.
      IF temp19 = 0.
        INSERT comp INTO TABLE result.
      ENDIF.
    ENDLOOP.


    " the type of the hash, read from a structure of the class
    lt_hash = zabap2ui5_cl_utk_util_context=>rtti_get_t_attri_by_any( ls_hash ).
    READ TABLE lt_hash INTO temp20 INDEX 1.
    temp20-name = mc_row_hash.
    INSERT temp20 INTO TABLE result.

  ENDMETHOD.

  METHOD set_snapshot.

    FIELD-SYMBOLS <org> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line_org> TYPE ANY.
      DATA index LIKE sy-tabix.
      FIELD-SYMBOLS <line> TYPE any.
      FIELD-SYMBOLS <hash> TYPE any.

    ASSIGN mt_table_org->* TO <org>.
    IF <org> IS NOT ASSIGNED.
      RETURN.
    ENDIF.

    copy_corresponding( EXPORTING it_source = table
                        CHANGING  ct_target = <org> ).

    " copy_corresponding keeps the order - row n of <org> is row n of table

    LOOP AT <org> ASSIGNING <line_org>.

      index = sy-tabix.

      READ TABLE table INDEX index ASSIGNING <line>.

      ASSIGN COMPONENT mc_row_hash OF STRUCTURE <line_org> TO <hash>.
      IF sy-subrc = 0 AND <line> IS ASSIGNED.
        <hash> = get_row_hash( <line> ).
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD get_db_rows.

    FIELD-SYMBOLS <tab> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <db>  TYPE STANDARD TABLE.

    ASSIGN mt_table->* TO <tab>.
    IF <tab> IS NOT ASSIGNED.
      RETURN.
    ENDIF.

    CREATE DATA result LIKE <tab>.
    ASSIGN result->* TO <db>.

    TRY.
        SELECT *
          FROM (mv_table) INTO CORRESPONDING FIELDS OF TABLE <db>
          WHERE (where_clause)
          ORDER BY PRIMARY KEY.
      CATCH cx_root.
        CLEAR result.
    ENDTRY.

  ENDMETHOD.

  METHOD get_row_hash.

    DATA values TYPE string.

    DATA dfies LIKE LINE OF mt_dfies.
      FIELD-SYMBOLS <value> TYPE any.
      DATA value TYPE string.
    LOOP AT mt_dfies INTO dfies WHERE datatype <> 'CLNT' AND fieldname <> 'MANDT'.

      ASSIGN COMPONENT dfies-fieldname OF STRUCTURE row TO <value>.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      " each value with its length in front, as in get_keys

      value = |{ <value> }|.
      values = |{ values }{ strlen( value ) }:{ value }|.
    ENDLOOP.

    " where there is no hash the values themselves come back - they
    " compare just as well
    TRY.
        result = zabap2ui5_cl_utk_util_context=>hash_string( values ).
      CATCH cx_root.
        result = values.
    ENDTRY.

  ENDMETHOD.

  METHOD check_db_unchanged.

    TYPES temp12 TYPE SORTED TABLE OF string WITH NON-UNIQUE KEY table_line.
DATA state_db       TYPE temp12.
    TYPES temp13 TYPE SORTED TABLE OF string WITH NON-UNIQUE KEY table_line.
DATA state_snapshot TYPE temp13.

    FIELD-SYMBOLS <db>  TYPE STANDARD TABLE.
    FIELD-SYMBOLS <org> TYPE STANDARD TABLE.

    " the rows of the selection - the snapshot holds those only
    DATA db TYPE REF TO data.
    DATA keys TYPE zabap2ui5_cl_asc_app_maint=>ty_t_keys.
    FIELD-SYMBOLS <line> TYPE ANY.
      DATA temp21 TYPE zabap2ui5_cl_asc_app_maint=>ty_s_keys.
      DATA temp22 TYPE zabap2ui5_cl_asc_app_maint=>ty_s_keys.
      DATA key LIKE temp21.
      DATA temp23 LIKE LINE OF state_db.
    FIELD-SYMBOLS <line_org> TYPE ANY.
      DATA temp24 TYPE zabap2ui5_cl_asc_app_maint=>ty_s_keys.
      DATA temp25 TYPE zabap2ui5_cl_asc_app_maint=>ty_s_keys.
      FIELD-SYMBOLS <hash> TYPE any.
        DATA temp26 LIKE LINE OF state_snapshot.
    DATA temp3 TYPE xsdboolean.
    db = get_db_rows( mv_where ).
    ASSIGN mt_table_org->* TO <org>.
    IF db IS NOT BOUND OR <org> IS NOT ASSIGNED.
      " nothing to compare with - the write itself reports what is wrong
      result = abap_true.
      RETURN.
    ENDIF.
    ASSIGN db->* TO <db>.


    keys = get_keys( <db> ).

    LOOP AT <db> ASSIGNING <line>.
      " get_keys( ) returns one key per row, in the order of the rows

      CLEAR temp21.

      READ TABLE keys INTO temp22 INDEX sy-tabix.
      IF sy-subrc = 0.
        temp21 = temp22.
      ENDIF.

      key = temp21.

      temp23 = |{ key-key }#{ get_row_hash( <line> ) }|.
      INSERT temp23 INTO TABLE state_db.
    ENDLOOP.

    keys = get_keys( <org> ).

    LOOP AT <org> ASSIGNING <line_org>.

      CLEAR temp24.

      READ TABLE keys INTO temp25 INDEX sy-tabix.
      IF sy-subrc = 0.
        temp24 = temp25.
      ENDIF.
      key = temp24.

      ASSIGN COMPONENT mc_row_hash OF STRUCTURE <line_org> TO <hash>.
      IF sy-subrc = 0.

        temp26 = |{ key-key }#{ <hash> }|.
        INSERT temp26 INTO TABLE state_snapshot.
      ENDIF.
    ENDLOOP.


    temp3 = boolc( state_db = state_snapshot ).
    result = temp3.

  ENDMETHOD.

  METHOD lock.

    DATA lv_subrc TYPE i.
    DATA lv_message TYPE string.
    DATA lv_user TYPE string.
    DATA lv_own TYPE string.

    result = abap_true.
    IF zabap2ui5_cl_utk_util_context=>check_abap_cloud( ) = abap_true.
      RETURN.
    ENDIF.

    zabap2ui5_cl_utk_util_context=>lock_call_function( EXPORTING val     = `ENQUEUE_E_TABLE`
                                                             t_param = get_lock_params( )
                                                   IMPORTING subrc   = lv_subrc
                                                             message = lv_message
                                                             owner   = lv_user ).

    CASE lv_subrc.
      WHEN 0.
      WHEN 1.
        " the util names the user holding the lock
        lv_own = sy-uname.
        IF condense( lv_user ) = condense( lv_own ).
          " the own lock of another session: a second browser tab, or the
          " session before a reload, which still runs until it times out
          client->message_box_display( text = |Table { mv_table } is being edited in another session of yours (another browser tab or window). | &&
                                              |Save or leave the table there - a closed session releases it when it times out.|
                                       type = `error` ).
        ELSE.
          client->message_box_display( text = |Table { mv_table } is being edited by user { lv_user }. Try again once that user has saved or left the table.|
                                       type = `error` ).
        ENDIF.
        result = abap_false.
      WHEN 99.
        " the call itself failed - no such module, a parameter it has not
        client->message_box_display( text = |Table { mv_table } could not be locked: { lv_message }|
                                     type = `error` ).
        result = abap_false.
      WHEN OTHERS.
        client->message_box_display( text = |Table { mv_table } could not be locked - the lock server did not answer.|
                                     type = `error` ).
        result = abap_false.
    ENDCASE.

  ENDMETHOD.

  METHOD unlock.

    IF zabap2ui5_cl_utk_util_context=>check_abap_cloud( ) = abap_true.
      RETURN.
    ENDIF.

    " a lock that cannot be released goes with the session
    zabap2ui5_cl_utk_util_context=>lock_call_function( val     = `DEQUEUE_E_TABLE`
                                                   t_param = get_lock_params( ) ).

  ENDMETHOD.

  METHOD get_lock_params.

    DATA ls_param TYPE zabap2ui5_cl_utk_util_context=>ty_s_lock_param.

    ls_param-name  = `MODE_RSTABLE`.
    ls_param-value = `E`.
    INSERT ls_param INTO TABLE result.
    ls_param-name  = `TABNAME`.
    ls_param-value = mv_table.
    INSERT ls_param INTO TABLE result.
    ls_param-name  = `_SCOPE`.
    ls_param-value = `1`.
    INSERT ls_param INTO TABLE result.

    " a client-dependent table is locked in the logon client only: the
    " client is the generic key (VARKEY) - without it the whole table
    READ TABLE mt_dfies WITH KEY keyflag = abap_true datatype = 'CLNT' TRANSPORTING NO FIELDS.
    IF sy-subrc = 0.
      ls_param-name  = `VARKEY`.
      ls_param-value = sy-mandt.
      INSERT ls_param INTO TABLE result.
    ENDIF.

  ENDMETHOD.

  METHOD edit_lock.

    result = abap_true.
    IF mv_lock_active = abap_true
        OR ms_config-read_only = abap_true
        OR zabap2ui5_cl_utk_util_context=>check_abap_cloud( ) = abap_true.
      RETURN.
    ENDIF.

    result = lock( ).
    IF result = abap_false.
      RETURN.
    ENDIF.

    " a lock outlives the request only in a stateful session - kept until
    " edit_unlock_if_idle, release_lock or the end of the session (browser
    " closed, session timeout)
    mv_lock_active = abap_true.
    client->set_session_stateful( abap_true ).

  ENDMETHOD.

  METHOD edit_unlock_if_idle.

    IF mv_change_active = abap_false AND mv_multi_edit = abap_false.
      release_lock( ).
    ENDIF.

  ENDMETHOD.

  METHOD release_lock.

    IF client IS BOUND.
      me->client = client.
    ENDIF.

    IF mv_lock_active = abap_false.
      RETURN.
    ENDIF.

    unlock( ).
    CLEAR mv_lock_active.
    IF me->client IS BOUND.
      me->client->set_session_stateful( abap_false ).
    ENDIF.

  ENDMETHOD.

  METHOD get_dfies.
    DATA temp30 LIKE sy-subrc.
    DATA temp31 LIKE sy-subrc.
    DATA temp32 LIKE LINE OF mt_dfies.
    DATA dfies LIKE REF TO temp32.

    mt_dfies = zabap2ui5_cl_utk_util_context=>rtti_get_t_dfies_by_table_name( mv_table ).

    " every check of the app and of the popup finds the client column by its
    " data type CLNT - ABAP Cloud answers the fields without one


    temp31 = sy-subrc.
    READ TABLE mt_dfies WITH KEY datatype = 'CLNT' TRANSPORTING NO FIELDS.
    temp30 = sy-subrc.
    sy-subrc = temp31.
    IF NOT temp30 = 0.
      set_client_field( ).
    ENDIF.

    " Check if the DB for the F4 Help is released


    LOOP AT mt_dfies REFERENCE INTO dfies WHERE checktable IS NOT INITIAL.
      TRY.
          " raises where there is no such type
          zabap2ui5_cl_utk_util_context=>rtti_describe_by_name( dfies->checktable ).
        CATCH cx_root.
          CLEAR dfies->checktable.
      ENDTRY.
    ENDLOOP.

  ENDMETHOD.

  METHOD set_client_field.

    DATA lt_comp TYPE abap_component_tab.
    DATA ls_comp TYPE abap_componentdescr.

    " the client is the first key field - on ABAP Cloud a column CLIENT (or
    " MANDT) of the built-in type CLNT, which RTTI shows as a CHAR 3
    " ASSIGN, not REF #( ... OPTIONAL ): the 702 downport drops the OPTIONAL
    FIELD-SYMBOLS <dfies> TYPE zabap2ui5_cl_utk_util_context=>ty_s_dfies.
    READ TABLE mt_dfies WITH KEY keyflag = abap_true ASSIGNING <dfies>.
    IF <dfies> IS NOT ASSIGNED OR <dfies>-datatype IS NOT INITIAL.
      RETURN.
    ENDIF.
    IF <dfies>-fieldname <> 'CLIENT' AND <dfies>-fieldname <> 'MANDT'.
      RETURN.
    ENDIF.

    TRY.
        lt_comp = zabap2ui5_cl_utk_util_context=>rtti_get_t_attri_by_table_name( mv_table ).
      CATCH cx_root.
        RETURN.
    ENDTRY.
    READ TABLE lt_comp INTO ls_comp WITH KEY name = <dfies>-fieldname.
    IF sy-subrc <> 0 OR ls_comp-type IS NOT BOUND
        OR ls_comp-type->kind <> zabap2ui5_cl_utk_util_context=>cv_typedescr_kind_elem
        OR ls_comp-type->type_kind <> zabap2ui5_cl_utk_util_context=>cv_typedescr_typekind_char.
      RETURN.
    ENDIF.

    " three characters - the length of a character field is in bytes
    IF ls_comp-type->length = 3 * zabap2ui5_cl_utk_util_context=>cv_char_util_charsize.
      <dfies>-datatype = 'CLNT'.
    ENDIF.

  ENDMETHOD.

  METHOD on_event.
    on_event_main( ).

    on_event_layout( ).

    on_event_transport( ).

  ENDMETHOD.

  METHOD on_init.
    DATA lx_where TYPE REF TO zabap2ui5_cx_utk_util_error.

    get_table_name( ).
    IF mv_table IS INITIAL.
      RETURN.
    ENDIF.

    " a selection that cannot be built is refused - an empty WHERE would
    " read, save and delete the whole table instead of the selection
    TRY.
        mv_where = zabap2ui5_cl_asc_app_select=>get_where( tabname = mv_table
                                                    filter  = mt_filter ).
      CATCH zabap2ui5_cx_utk_util_error INTO lx_where.
        client->message_box_display( text = lx_where->get_text( )
                                     type = `error` ).
        mv_table_input = mv_table.
        CLEAR mv_table.
        RETURN.
    ENDTRY.

    " before get_data - the key fields of the snapshot come from mt_dfies
    get_dfies( ).

    get_data( ).

    get_layout( ).

  ENDMETHOD.

  METHOD check_table_exists.

    " a structured type of that name - the util raises where there is none
    TRY.
        IF zabap2ui5_cl_utk_util_context=>rtti_describe_by_name( val )->kind
            = zabap2ui5_cl_utk_util_context=>cv_typedescr_kind_struct.
          result = abap_true.
        ENDIF.
      CATCH cx_root.
        result = abap_false.
    ENDTRY.

  ENDMETHOD.

  METHOD get_table_name.
      DATA startup_params TYPE zabap2ui5_if_client=>ty_t_name_value.
      DATA temp33 TYPE string.
      DATA temp34 TYPE zabap2ui5_if_client=>ty_s_name_value.
      DATA tab LIKE temp33.
        DATA lt_comp TYPE abap_component_tab.
    DATA temp35 LIKE sy-subrc.
    DATA temp14 LIKE sy-subrc.
    DATA lv_action TYPE string.

    " a table set by factory( ) or set_app_data( ) is checked as well
    IF mv_table IS INITIAL.

      " the launchpad startup parameter first: a tile's table is the scope
      " the administrator gave it, which a URL parameter the user adds must
      " not change; without a tile (no startup parameter) the URL names it

      startup_params = client->get( )-t_comp_params.

      CLEAR temp33.

      READ TABLE startup_params INTO temp34 WITH KEY n = 'table'.
      IF sy-subrc = 0.
        temp33 = temp34-v.
      ENDIF.

      tab = temp33.
      IF tab IS INITIAL.
        " percent-encoded as the browser has it: %2F of a namespace
        tab = zabap2ui5_cl_utk_util_context=>url_decode(
                  zabap2ui5_cl_utk_util_context=>url_param_get( val = 'table'
                                                            url = client->get( )-s_config-search ) ).
      ENDIF.

      " no fallback table: without the parameter the app asks for one
      " (render_table_input) instead of opening a table nobody chose
      mv_table = to_upper( tab ).
      IF mv_table IS INITIAL.
        RETURN.
      ENDIF.

    ENDIF.

    " a name that is no table left get_data without a table to fill - a
    " short dump; the app asks for the table instead, as without the parameter

    IF check_table_exists( mv_table ) = abap_false.
      client->message_toast_display( |Table { mv_table } does not exist.| ).
      mv_table_input = mv_table.
      CLEAR mv_table.
      RETURN.
    ENDIF.

    " ROW_ID and SELKZ are the app's technical columns - the row id and the
    " multi-edit selection. A table with a column of either name of its own
    " had it taken over: the row ids overwrote the real ROW_ID values (and
    " every save was refused as changed in the database), and Delete and
    " Copy acted on the stored SELKZ values. Such a table is refused
    TRY.

        lt_comp = zabap2ui5_cl_utk_util_context=>rtti_get_t_attri_by_table_name( mv_table ).
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

    READ TABLE lt_comp WITH KEY name = mc_row_id TRANSPORTING NO FIELDS.
    temp35 = sy-subrc.

    READ TABLE lt_comp WITH KEY name = `SELKZ` TRANSPORTING NO FIELDS.
    temp14 = sy-subrc.
    IF temp35 = 0 OR temp14 = 0.
      client->message_box_display( text = |Table { mv_table } has a column { mc_row_id } or SELKZ of its own, | &&
                                          |which this app uses for itself - it cannot be maintained here.|
                                   type = `error` ).
      mv_table_input = mv_table.
      CLEAR mv_table.
      RETURN.
    ENDIF.

    " the hook decides who may see and change the rows (z2ui5_if_asc_auth) -
    " read-only mode shows them only
    IF ms_config-read_only = abap_true.
      lv_action = zabap2ui5_if_asc_auth=>cs_action-table_display.
    ELSE.
      lv_action = zabap2ui5_if_asc_auth=>cs_action-table_maintain.
    ENDIF.
    IF zabap2ui5_cl_asc_auth=>check( action = lv_action
                                 object = mv_table ) = abap_false.
      client->message_box_display( text = |You are not authorized for table { mv_table }.|
                                   type = `error` ).
      mv_table_input = mv_table.
      CLEAR mv_table.
    ENDIF.

  ENDMETHOD.

  METHOD render_main.

    DATA page TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    page = render_main_head( ).

    IF mv_expert_mode = abap_true AND ms_config-read_only = abap_false.
      page->tag( `MessageStrip`
          )->a( n = `text` v = `Expert mode: the client settings (SCC4) are ignored - every table is saved, also where the client allows no changes to customizing.`
          )->a( n = `type` v = `Warning`
          )->a( n = `showIcon` b = abap_true
          )->a( n = `class` v = `sapUiSmallMargin` ).
    ENDIF.

    IF mv_multi_edit = abap_false.

      render_table( page ).

    ELSE.

      render_ui_table( page ).

    ENDIF.

    render_main_footer( page ).

  ENDMETHOD.

  METHOD column_min_screen_width.

    IF position > 2.
      result = |{ position * 160 }px|.
    ENDIF.

  ENDMETHOD.

  METHOD column_label.

    DATA ls_dfies LIKE LINE OF dfies.

    result = tlabel.
    IF result IS NOT INITIAL AND result <> fname AND result <> rollname.
      RETURN.
    ENDIF.

    CLEAR result.
    READ TABLE dfies INTO ls_dfies WITH KEY fieldname = fname.
    IF sy-subrc = 0.
      IF ls_dfies-scrtext_m IS NOT INITIAL.
        result = ls_dfies-scrtext_m.
      ELSEIF ls_dfies-scrtext_l IS NOT INITIAL.
        result = ls_dfies-scrtext_l.
      ELSEIF ls_dfies-fieldtext IS NOT INITIAL.
        result = ls_dfies-fieldtext.
      ENDIF.
    ENDIF.

    IF result IS INITIAL.
      result = fname.
    ENDIF.

  ENDMETHOD.

  METHOD render_table.

    FIELD-SYMBOLS <tab> TYPE data.
    DATA table TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA headder TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA columns TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA temp36 LIKE LINE OF mo_layout->ms_layout-t_layout.
    DATA layout LIKE REF TO temp36.
      DATA lv_index LIKE sy-tabix.
      DATA lv_position TYPE i.
      DATA lv_min_width TYPE string.
      DATA lv_label TYPE string.
      DATA lv_fname TYPE string.
      DATA header TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA cells TYPE REF TO zabap2ui5_cl_ui5_view_builder.
        DATA sub_col TYPE string.
        DATA index TYPE i.
        DATA line LIKE LINE OF mo_layout->ms_layout-t_layout.
        DATA subcol LIKE LINE OF layout->t_sub_col.
          DATA temp37 LIKE sy-subrc.
            FIELD-SYMBOLS <temp38> LIKE LINE OF mo_layout->ms_layout-t_layout.
            DATA temp39 LIKE sy-tabix.
          DATA column TYPE string.
      DATA cell TYPE string.
    ASSIGN mt_table->* TO <tab>.


    table = page->ele( `Table`
                      )->a( n = `growing` v = 'true'
                      )->a( n = `growingThreshold` v = '100'
                      )->a( n = `width` v = 'auto'
                      )->a( n = `sticky` v = `ColumnHeaders`
                      )->a( n = `items` v = client->_bind( <tab> )
                      )->a( n = `headerText` t = mv_table ).


    headder = table->ele( `headerToolbar`
                        )->ele( `OverflowToolbar`
                        )->tag( `Title`
                        )->a( n = `text` t = mv_table
                        )->tag( `ToolbarSpacer`
                        )->tag( `SearchField`
                        )->a( n = `value` v = client->_bind( mv_search_value )
                        )->a( n = `search` v = client->_event( 'BUTTON_SEARCH' )
                        )->a( n = `id` v = `SEARCH`
                        )->a( n = `width` v = '17.5rem' ).

    headder->tag( `Button`
        )->a( n = `icon` v = 'sap-icon://action-settings'
        )->a( n = `press` v = client->_event( val = mo_layout->ms_layout-s_head-guid ) ).


    columns = table->ele( `columns` ).



    LOOP AT mo_layout->ms_layout-t_layout REFERENCE INTO layout.

      lv_index = sy-tabix.
      " the position among the columns shown decides from which page width
      " on a column stays in the row
      IF layout->visible = abap_true.
        lv_position = lv_position + 1.
      ENDIF.
      lv_min_width = column_min_screen_width( lv_position ).
      lv_label = column_label( tlabel   = layout->tlabel
                               fname    = layout->fname
                               rollname = layout->rollname
                               dfies    = mt_dfies ).

      header = columns->ele( `Column`
          )->a( n = `minScreenWidth` t = lv_min_width
          )->a( n = `demandPopin` b = boolc( lv_min_width IS NOT INITIAL )
          )->a( n = `visible` v = client->_bind( val       = layout->visible
                                                        tab       = mo_layout->ms_layout-t_layout
                                                        tab_index = lv_index )
          )->a( n = `mergeDuplicates` v = client->_bind( val       = layout->merge
                                                        tab       = mo_layout->ms_layout-t_layout
                                                        tab_index = lv_index )
          )->a( n = `width` v = client->_bind( val       = layout->width
                                                        tab       = mo_layout->ms_layout-t_layout
                                                        tab_index = lv_index )
          )->tag( `Text`
          )->a( n = `text` t = lv_label ).
      " the field name for whoever knows the table by it
      lv_fname = layout->fname.
      IF lv_label <> lv_fname.
        header->a( n = `tooltip` t = lv_fname ).
      ENDIF.

    ENDLOOP.


    cells = columns->end(
                      )->ele( `items`
                      )->ele( `ColumnListItem`
                      )->a( n = `vAlign` v = 'Middle'
                      )->a( n = `type` v = 'Navigation'
                      )->a( n = `press` v = client->_event( val   = 'ROW_SELECT'
                                                                    arg   = `${ROW_ID}` )
                      )->ele( `cells` ).

    LOOP AT mo_layout->ms_layout-t_layout REFERENCE INTO layout.

      IF layout->t_sub_col IS NOT INITIAL.


        sub_col = ``.

        index = 0.



        LOOP AT layout->t_sub_col INTO subcol.

          index = index + 1.

          " a subcolumn that names no position keeps the previous one

          READ TABLE mo_layout->ms_layout-t_layout WITH KEY fname = subcol-fname TRANSPORTING NO FIELDS.
          temp37 = sy-subrc.
          IF temp37 = 0.


            temp39 = sy-tabix.
            READ TABLE mo_layout->ms_layout-t_layout WITH KEY fname = subcol-fname ASSIGNING <temp38>.
            sy-tabix = temp39.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            line = <temp38>.
          ENDIF.

          " relative to the row: a namespaced column (/CWM/XCWMAT) is a
          " level of the row in the model, {CWM/XCWMAT}

          column = |{ line-tlabel }: \{{ zabap2ui5_cl_ui5_view_builder=>component_path( subcol-fname ) }\}|.
          IF line-reference_field IS NOT INITIAL.
            column = |{ column } \{{ zabap2ui5_cl_ui5_view_builder=>component_path( line-reference_field ) }\}|.
          ENDIF.

          IF index = 1.
            sub_col = column.
          ELSE.
            sub_col = |{ sub_col }{ zabap2ui5_cl_utk_util_context=>cv_char_util_cr_lf }{ column }|.
          ENDIF.
        ENDLOOP.
      ENDIF.


      cell = |\{{ zabap2ui5_cl_ui5_view_builder=>component_path( layout->fname ) }\}|.
      IF layout->reference_field IS NOT INITIAL.
        cell = |{ cell } \{{ zabap2ui5_cl_ui5_view_builder=>component_path( layout->reference_field ) }\}|.
      ENDIF.

      IF layout->t_sub_col IS NOT INITIAL.
        cells->ele( `ObjectIdentifier`
            )->a( n = `title` v = cell
            )->a( n = `text` v = sub_col ).
      ELSE.
        cells->ele( `ObjectIdentifier`
            )->a( n = `text` v = cell ).
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD render_main_head.
      DATA view TYPE REF TO zabap2ui5_cl_ui5_view_builder.
        DATA temp40 TYPE string_table.
        DATA temp42 TYPE string.
    IF mo_parent_view IS INITIAL.


      view = zabap2ui5_cl_ui5_view_builder=>factory(
                       )->ele( n = `View` ns = `mvc`
                       )->a( n = `xmlns` v = `sap.m`
                       )->a( n = `xmlns:mvc` v = `sap.ui.core.mvc`
                       )->a( n = `xmlns:core` v = `sap.ui.core`
                       )->a( n = `xmlns:table` v = `sap.ui.table`
                       )->a( n = `displayBlock` v = `true`
                       )->a( n = `height` v = `100%` ).

      IF client->get( )-check_launchpad_active = abap_true.

        result = view->ele( `Page`
                     )->a( n = `showHeader` b = abap_false ).
        " inside the launchpad the shell header carries the title, set once
        " the response has been rendered

        CLEAR temp40.
        INSERT mv_table INTO TABLE temp40.
        client->follow_up_action(
            val   = zabap2ui5_if_client=>cs_event-set_title_launchpad
            t_arg = temp40 ).

      ELSE.

        IF mv_where IS INITIAL.
          temp42 = mv_table.
        ELSE.
          temp42 = |{ mv_table } - selection|.
        ENDIF.
        result = view->ele( `Page`
                     )->a( n = `title` t = temp42
                     )->a( n = `showNavButton` b = abap_false ).
      ENDIF.

    ELSE.

      " embedded in a view cluster: the embedder hands over the node this app
      " renders into. The frozen builder let us search the tree for the `Page`
      " by name; the generic builder has no such lookup, so the node itself is
      " what mo_parent_view carries now
      result = mo_parent_view.

    ENDIF.

    result->ele( `headerContent`
        )->ele( `ScrollContainer`
        )->a( n = `height` v = '70%'
        )->a( n = `vertical` b = abap_true ).
  ENDMETHOD.

  METHOD render_main_footer.
    DATA footer TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA export_menu TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA temp15 TYPE string_table.
    DATA temp43 LIKE temp15.
    DATA lv_format LIKE LINE OF temp43.
      DATA temp44 TYPE string_table.
    DATA menu TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA lv_expert_text TYPE string.
    footer = page->ele( `footer`
                       )->ele( `OverflowToolbar` ).

    " on its own the app chooses its table and rows in the selection -
    " embedded, the embedder decides the table
    IF mo_parent_view IS INITIAL.
      footer->tag( `Button`
          )->a( n = `icon` v = 'sap-icon://filter'
          )->a( n = `text` v = `Selection`
          )->a( n = `press` v = client->_event( 'SELECTION' ) ).
    ENDIF.
    footer->tag( `ToolbarSpacer` ).

    " the rows as shown, as a file - in read-only mode too

    export_menu = footer->ele( `MenuButton`
                              )->a( n = `icon` v = 'sap-icon://download'
                              )->a( n = `text` v = `Export`
                              )->ele( `menu`
                              )->ele( `Menu` ).

    CLEAR temp15.
    INSERT zabap2ui5_cl_asc_file=>cs_format-xlsx INTO TABLE temp15.
    INSERT zabap2ui5_cl_asc_file=>cs_format-csv INTO TABLE temp15.
    INSERT zabap2ui5_cl_asc_file=>cs_format-json INTO TABLE temp15.

    temp43 = temp15.

    LOOP AT temp43 INTO lv_format.

      CLEAR temp44.
      INSERT lv_format INTO TABLE temp44.
      export_menu->tag( `MenuItem`
          )->a( n = `text` t = lv_format
          )->a( n = `press` v = client->_event( val   = 'EXPORT'
                                                t_arg = temp44 ) ).
    ENDLOOP.

    IF mv_multi_edit = abap_true AND ms_config-read_only = abap_false.
      footer->tag( `Button`
          )->a( n = `text` v = get_txt( roll = 'MLCCS_D_XDELETE' fallback = `Delete` )
          )->a( n = `type` v = 'Reject'
          )->a( n = `icon` v = 'sap-icon://delete'
          )->a( n = `press` v = client->_event( val = 'BUTTON_DELETE' )
          )->tag( `Button`
          )->a( n = `text` v = get_txt( roll = '/SCMTMS/COCO_COPY_IND' fallback = `Copy` )
          )->a( n = `icon` v = 'sap-icon://copy'
          )->a( n = `press` v = client->_event( val = 'BUTTON_COPY' ) ).
    ENDIF.

    IF ms_config-read_only = abap_true.
      " display only: refresh and the layout, nothing that changes the
      " table or a transport request
      footer->tag( `Button`
          )->a( n = `icon` v = 'sap-icon://refresh'
          )->a( n = `text` v = get_txt( roll = 'REFRESH_F8' fallback = `Refresh` )
          )->a( n = `press` v = client->_event( 'BUTTON_REFRESH' )
          )->a( n = `type` v = 'Default' ).
      render_main_display( page ).
      RETURN.
    ENDIF.

    " rows from a file into the working copy - saved with Save
    IF mv_multi_edit = abap_false.
      footer->tag( `Button`
          )->a( n = `icon` v = 'sap-icon://upload'
          )->a( n = `text` v = `Import`
          )->a( n = `press` v = client->_event( 'BUTTON_IMPORT' ) ).
    ENDIF.

    footer->tag( `Button`
        )->a( n = `icon` v = 'sap-icon://add'
        )->a( n = `text` v = get_txt( roll = 'RSLPO_GUI_ADDPART' fallback = `Add` )
        )->a( n = `press` v = client->_event( 'BUTTON_ADD' )
        )->a( n = `type` v = 'Default'
        )->tag( `Button`
        )->a( n = `icon` v = 'sap-icon://refresh'
        )->a( n = `text` v = get_txt( roll = 'REFRESH_F8' fallback = `Refresh` )
        )->a( n = `press` v = client->_event( 'BUTTON_REFRESH' )
        )->a( n = `type` v = 'Default'
        )->tag( `Button`
        )->a( n = `enabled` v = client->_bind( mv_change_active )
        )->a( n = `text` v = get_txt( roll = 'SICHERN' fallback = `Save` )
        )->a( n = `press` v = client->_event( 'BUTTON_SAVE' )
        )->a( n = `type` v = 'Emphasized' ).


    menu = footer->ele( `MenuButton`
        )->a( n = `activeIcon` v = 'sap-icon://action-settings'
        )->ele( `menu`
        )->ele( `Menu` ).

    " ABAP Cloud records nothing on a transport request - no menu for it
    IF zabap2ui5_cl_utk_util_context=>check_abap_cloud( ) = abap_false.
      menu->tag( `MenuItem`
          )->a( n = `icon`  v = 'sap-icon://shipping-status'
          )->a( n = `text`  v = get_txt( roll = 'ALLES_FUB' fallback = `Transport All Entries` )
          )->a( n = `press` v = client->_event( 'TRANSPORT_ALL' )
          )->tag( `MenuItem`
          )->a( n = `icon`  v = 'sap-icon://shipping-status'
          )->a( n = `text`  v = get_txt( roll = 'FUNCCHANGE' fallback = `Change Transport Request` )
          )->a( n = `press` v = client->_event( 'TRANSPORT_CHANGE' ) ).
    ENDIF.

    menu->tag( `MenuItem`
        )->a( n = `icon`  v = 'sap-icon://key-user-settings'
        )->a( n = `text`  v = get_txt( roll = 'POWL_ADMIN_TY' fallback = `Multi-Edit` )
        )->a( n = `press` v = client->_event( 'BUTTON_EDIT' ) ).

    " the client settings exist on Standard ABAP only
    IF zabap2ui5_cl_utk_util_context=>check_abap_cloud( ) = abap_false.
      IF mv_expert_mode = abap_true.
        lv_expert_text = `Expert Mode Off`.
      ELSE.
        lv_expert_text = `Expert Mode`.
      ENDIF.
      menu->tag( `MenuItem`
          )->a( n = `icon`  v = 'sap-icon://wrench'
          )->a( n = `text`  t = lv_expert_text
          )->a( n = `press` v = client->_event( 'BUTTON_EXPERT' ) ).
    ENDIF.

    render_main_display( page ).
  ENDMETHOD.

  METHOD render_main_display.

    IF mo_parent_view IS INITIAL.

      client->view_display( page->stringify( ) ).

    ELSE.

      mv_view_display = abap_true.

    ENDIF.

  ENDMETHOD.

  METHOD row_select.

    DATA lt_arg TYPE string_table.
    DATA temp46 LIKE sy-subrc.
    DATA ls_arg LIKE LINE OF lt_arg.
    FIELD-SYMBOLS <temp17> LIKE LINE OF lt_arg.
    DATA temp18 LIKE sy-tabix.
    DATA read_only LIKE ms_config-read_only.
    lt_arg = client->get( )-t_event_arg.

    READ TABLE lt_arg INDEX 1 TRANSPORTING NO FIELDS.
    temp46 = sy-subrc.
    IF NOT temp46 = 0.
      RETURN.
    ENDIF.



    temp18 = sy-tabix.
    READ TABLE lt_arg INDEX 1 ASSIGNING <temp17>.
    sy-tabix = temp18.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_arg = <temp17>.

    " the row is shown in any case - read-only while another user edits
    " the table (edit_lock has said who)

    read_only = ms_config-read_only.
    IF read_only = abap_false AND edit_lock( ) = abap_false.
      read_only = abap_true.
    ENDIF.

    client->nav_app_call( zabap2ui5_cl_asc_pop_edit=>factory( io_table     = mt_table
                                                    iv_row_id    = ls_arg
                                                    it_dfies     = mt_dfies
                                                    is_layout    = mo_layout
                                                    iv_edit_mode = abap_true
                                                    iv_tabname   = mv_table
                                                    iv_read_only = read_only ) ).

  ENDMETHOD.

  METHOD search.
    FIELD-SYMBOLS <tab>     TYPE STANDARD TABLE.
    FIELD-SYMBOLS <tab_tmp> TYPE STANDARD TABLE.
    DATA temp47 TYPE string_table.
    DATA fields LIKE temp47.
    DATA dfies LIKE LINE OF mt_dfies.
        FIELD-SYMBOLS <layout> LIKE LINE OF mo_layout->ms_layout-t_layout.
      DATA temp48 LIKE LINE OF fields.
    FIELD-SYMBOLS <f_row> TYPE ANY.
      DATA lv_row TYPE string.
      DATA field LIKE LINE OF fields.
        FIELD-SYMBOLS <field> TYPE any.

    ASSIGN mt_table->* TO <tab>.
    ASSIGN mt_table_tmp->* TO <tab_tmp>.

    IF <tab_tmp> IS NOT INITIAL.
      <tab> = <tab_tmp>.
    ENDIF.

    IF mv_search_value IS INITIAL.
      RETURN.
    ENDIF.

    " the fields of the table that are shown - not the technical columns
    " ROW_ID (a UUID) and SELKZ, not the client, not a hidden column - each
    " on a line of its own, so a hit never spans two fields

    CLEAR temp47.

    fields = temp47.

    LOOP AT mt_dfies INTO dfies WHERE datatype <> 'CLNT' AND fieldname <> 'MANDT'.
      IF mo_layout IS BOUND.

        UNASSIGN <layout>.
        READ TABLE mo_layout->ms_layout-t_layout WITH KEY fname = dfies-fieldname ASSIGNING <layout>.
        IF <layout> IS ASSIGNED AND <layout>-visible = abap_false.
          CONTINUE.
        ENDIF.
      ENDIF.

      temp48 = dfies-fieldname.
      INSERT temp48 INTO TABLE fields.
    ENDLOOP.


    LOOP AT <tab> ASSIGNING <f_row>.

      lv_row = ``.

      LOOP AT fields INTO field.

        ASSIGN COMPONENT field OF STRUCTURE <f_row> TO <field>.
        IF sy-subrc <> 0.
          CONTINUE.
        ENDIF.
        lv_row = |{ lv_row }{ <field> }{ zabap2ui5_cl_utk_util_context=>cv_char_util_newline }|.
      ENDLOOP.

      IF lv_row NS mv_search_value.
        DELETE <tab>.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD set_row_id.

    FIELD-SYMBOLS <tab>  TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line> TYPE any.
      FIELD-SYMBOLS <row> TYPE any.

    ASSIGN mt_table->* TO <tab>.

    LOOP AT <tab> ASSIGNING <line>.


      UNASSIGN <row>.
      ASSIGN COMPONENT mc_row_id OF STRUCTURE <line> TO <row>.
      IF <row> IS ASSIGNED.

        TRY.
            <row> = zabap2ui5_cl_utk_util_context=>uuid_get_c32( ).
          CATCH cx_root ##NO_HANDLER.
        ENDTRY.

      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD zabap2ui5_if_app~main.
    me->client = client.

    IF check_initialized = abap_false.
      check_initialized = abap_true.

      get_config_by_url( ).

      get_table_name( ).
      IF mv_table IS INITIAL.
        " on its own the app starts with the selection; embedded, the
        " embedder's page has room for the table input only
        IF mo_parent_view IS INITIAL.
          selection_open( ).
        ELSE.
          render_table_input( ).
        ENDIF.
        RETURN.
      ENDIF.

      on_init( ).
      IF mv_table IS INITIAL.
        render_table_input( ).
        RETURN.
      ENDIF.

      render_main( ).

    ENDIF.

    IF on_after_selection( ) = abap_true.
      RETURN.
    ENDIF.

    IF mv_table IS INITIAL.
      on_event_table_input( ).
      RETURN.
    ENDIF.

    on_after_popup( ).

    on_after_import( ).

    on_after_layout( ).

    on_after_transport( ).

    on_event( ).

  ENDMETHOD.

  METHOD on_event_main.
        DATA temp4 TYPE xsdboolean.
        FIELD-SYMBOLS <selkz_column> TYPE zabap2ui5_cl_utk_layo_manager=>ty_s_positions.
          DATA temp5 TYPE xsdboolean.
          FIELD-SYMBOLS <tab_edit> TYPE data.
          FIELD-SYMBOLS <tab_edit_tmp> TYPE data.
    CASE client->get( )-event.

      WHEN 'BACK'.

        release_lock( ).
        client->nav_app_leave( client->get_app( client->get( )-s_draft-id_prev_app_stack ) ).

      WHEN 'BUTTON_REFRESH'.

        " the database state again - nothing left to save
        get_data( ).
        CLEAR mv_change_active.
        edit_unlock_if_idle( ).

      WHEN 'BUTTON_SEARCH'.

        " normal mode only - multi-edit shows no search field, and its
        " mt_table has to stay the whole table: the cell edits of
        " multi-edit live in mt_table alone (search( ) would overwrite them
        " with mt_table_tmp), and its save and its way back to normal mode
        " take mt_table as the whole table (a filtered one would delete
        " every row the filter hid). A search event in multi-edit - a
        " stale or forged request - is ignored
        IF mv_multi_edit = abap_false.
          search( ).
        ENDIF.

      WHEN 'BUTTON_SAVE'.

        IF check_change_allowed( ) = abap_true.
          button_save( ).
        ENDIF.

      WHEN 'BUTTON_DELETE'.

        IF check_change_allowed( ) = abap_true.
          button_delete( ).
        ENDIF.

      WHEN 'BUTTON_ADD'.

        IF check_change_allowed( ) = abap_false OR edit_lock( ) = abap_false.
          RETURN.
        ENDIF.

        client->nav_app_call( zabap2ui5_cl_asc_pop_edit=>factory( io_table     = mt_table
                                                        iv_row_id    = ``
                                                        it_dfies     = mt_dfies
                                                        is_layout    = mo_layout
                                                        iv_edit_mode = abap_false
                                                        iv_tabname   = mv_table ) ).

      WHEN 'BUTTON_EDIT'.

        IF check_change_allowed( ) = abap_false.
          RETURN.
        ENDIF.
        IF mv_multi_edit = abap_false AND edit_lock( ) = abap_false.
          RETURN.
        ENDIF.
        " back to normal mode, mt_table becomes the working copy below -
        " only when it is the whole table, or normal mode's save would
        " delete the rows missing from it
        IF mv_multi_edit = abap_true AND check_rows_complete( ) = abap_false.
          client->message_box_display( text = |The rows shown are not all rows of { mv_table } - refresh the table and enter the changes again.|
                                       type = `error` ).
          RETURN.
        ENDIF.


        temp4 = boolc( mv_multi_edit = abap_false ).
        mv_multi_edit = temp4.
        " ASSIGN, not REF #( ... OPTIONAL ): the 702 downport drops the OPTIONAL

        READ TABLE mo_layout->ms_layout-t_layout WITH KEY fname = 'SELKZ' ASSIGNING <selkz_column>.
        IF <selkz_column> IS ASSIGNED.

          temp5 = boolc( mv_multi_edit = abap_true ).
          <selkz_column>-visible = temp5.
        ENDIF.

        IF mv_multi_edit = abap_true.
          CLEAR mv_search_value.
          search( ).
        ELSE.
          " multi-edit changes mt_table only; normal mode saves and searches
          " from mt_table_tmp, which would drop those changes. mt_table is
          " the whole table here: entering multi-edit cleared the search,
          " no search runs in multi-edit (BUTTON_SEARCH) and
          " check_rows_complete( ) has said so above

          ASSIGN mt_table->* TO <tab_edit>.

          ASSIGN mt_table_tmp->* TO <tab_edit_tmp>.
          " a cell changed without a submit has not set mv_change_active
          IF <tab_edit_tmp> <> <tab_edit>.
            mv_change_active = abap_true.
          ENDIF.
          <tab_edit_tmp> = <tab_edit>.
          edit_unlock_if_idle( ).
        ENDIF.

        get_layout( ).

        render_main( ).

      WHEN 'ROW_SELECT'.

        row_select( ).

      WHEN 'SELECTION'.

        " another table or selection: the changes would go with the rows
        IF mv_change_active = abap_true OR mv_multi_edit = abap_true.
          client->message_toast_display( `Save or refresh first - the changes would be lost.` ).
          RETURN.
        ENDIF.
        selection_open( ).

      WHEN 'EXPORT'.

        on_event_export( ).

      WHEN 'BUTTON_IMPORT'.

        IF check_change_allowed( ) = abap_false OR mv_multi_edit = abap_true OR edit_lock( ) = abap_false.
          RETURN.
        ENDIF.
        client->nav_app_call( zabap2ui5_cl_utk_pop_file_ul=>factory( i_title = `Import - JSON, CSV or XLSX` ) ).

      WHEN 'INPUT'.

        check_input( ).

      WHEN 'BUTTON_COPY'.

        IF check_change_allowed( ) = abap_true.
          button_copy( ).
        ENDIF.

      WHEN 'BUTTON_EXPERT'.

        IF check_change_allowed( ) = abap_false.
          RETURN.
        ENDIF.
        IF mv_expert_mode = abap_true.
          mv_expert_mode = abap_false.
          client->message_toast_display( `Expert mode off - the client settings (SCC4) apply again.` ).
        ELSE.
          mv_expert_mode = abap_true.
          client->message_toast_display( `Expert mode on - the client settings (SCC4) are ignored when saving.` ).
        ENDIF.
        render_main( ).

    ENDCASE.
  ENDMETHOD.

  METHOD selection_open.

    DATA temp49 TYPE string.
    IF mv_table IS NOT INITIAL.
      temp49 = mv_table.
    ELSE.
      temp49 = mv_table_input.
    ENDIF.
    client->nav_app_call( zabap2ui5_cl_asc_app_select=>factory( i_mode   = zabap2ui5_cl_asc_app_select=>cs_mode-maintain
                                                         i_table  = temp49
                                                         i_filter = mt_filter ) ).

  ENDMETHOD.

  METHOD on_after_selection.

    DATA lo_selection TYPE REF TO zabap2ui5_cl_asc_app_select.
    DATA ls_selection TYPE zabap2ui5_cl_asc_app_select=>ty_s_result.

    IF client->get( )-check_on_navigated = abap_false.
      RETURN.
    ENDIF.

    " asked with a cast - IS INSTANCE OF has no 7.02 downport
    TRY.
        lo_selection ?= client->get_app_prev( ).
      CATCH cx_root.
        RETURN.
    ENDTRY.
    IF lo_selection IS NOT BOUND.
      RETURN.
    ENDIF.
    result = abap_true.


    ls_selection = lo_selection->result( ).
    IF ls_selection-check_confirmed = abap_false.
      " back without Maintain: what was shown before
      IF mv_table IS INITIAL.
        render_table_input( ).
      ELSE.
        render_main( ).
      ENDIF.
      RETURN.
    ENDIF.

    " another table or selection - nothing of the one before stays
    release_lock( ).
    CLEAR: mv_change_active, mv_multi_edit, mv_search_value, mo_layout,
           mt_table, mt_table_tmp, mt_table_org, mt_dfies, mv_check_table_input.
    mv_table = ls_selection-table.
    mt_filter = ls_selection-t_filter.

    get_table_name( ).
    IF mv_table IS INITIAL.
      render_table_input( ).
      RETURN.
    ENDIF.

    on_init( ).
    IF mv_table IS INITIAL.
      render_table_input( ).
      RETURN.
    ENDIF.
    render_main( ).

  ENDMETHOD.

  METHOD check_new_keys_free.

    TYPES temp14 TYPE HASHED TABLE OF string WITH UNIQUE KEY table_line.
DATA keys_new TYPE temp14.
    TYPES temp15 TYPE HASHED TABLE OF string WITH UNIQUE KEY table_line.
DATA keys_org TYPE temp15.

    FIELD-SYMBOLS <db> TYPE STANDARD TABLE.
    DATA temp50 TYPE zabap2ui5_cl_asc_app_maint=>ty_t_keys.
    DATA key_org LIKE LINE OF temp50.
    DATA temp51 TYPE zabap2ui5_cl_asc_app_maint=>ty_t_keys.
    DATA key LIKE LINE OF temp51.
      DATA temp52 LIKE sy-subrc.
    DATA db TYPE REF TO data.
    DATA temp53 TYPE zabap2ui5_cl_asc_app_maint=>ty_t_keys.
    DATA key_db LIKE LINE OF temp53.
      DATA temp54 LIKE sy-subrc.

    result = abap_true.


    temp50 = get_keys( snapshot ).

    LOOP AT temp50 INTO key_org.
      INSERT key_org-key INTO TABLE keys_org.
    ENDLOOP.

    temp51 = get_keys( rows_shown ).

    LOOP AT temp51 INTO key.

      READ TABLE keys_org WITH KEY table_line = key-key TRANSPORTING NO FIELDS.
      temp52 = sy-subrc.
      IF NOT temp52 = 0.
        INSERT key-key INTO TABLE keys_new.
      ENDIF.
    ENDLOOP.
    IF keys_new IS INITIAL.
      RETURN.
    ENDIF.

    " every row of the table - the keys outside the selection count

    db = get_db_rows( ).
    IF db IS NOT BOUND.
      RETURN.
    ENDIF.
    ASSIGN db->* TO <db>.


    temp53 = get_keys( <db> ).

    LOOP AT temp53 INTO key_db.

      READ TABLE keys_new WITH KEY table_line = key_db-key TRANSPORTING NO FIELDS.
      temp54 = sy-subrc.
      IF temp54 = 0.
        result = abap_false.
        client->message_box_display( text = |A row added here has the key of an entry of { mv_table } outside the selection - nothing was saved. | &&
                                            |Choose a selection that contains the entry to change it.|
                                     type = `error` ).
        RETURN.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD on_event_export.

    FIELD-SYMBOLS <tab> TYPE STANDARD TABLE.
    DATA fields TYPE string_table.
      DATA dfies LIKE LINE OF mt_dfies.
        DATA temp55 LIKE LINE OF fields.
        DATA lx_error TYPE REF TO cx_root.

    " the rows as shown - the search applied, changes not saved yet included
    ASSIGN mt_table->* TO <tab>.
    IF <tab> IS NOT ASSIGNED.
      RETURN.
    ENDIF.

    " the columns of the layout first, in its order, never the technical
    " ROW_ID and SELKZ - then every other field of the table but the client:
    " the file is what Import reads back, and an import writes every field
    " of a row. A column the layout hides, left out of the file, came back
    " initial and overwrote the value in the table

    fields = zabap2ui5_cl_asc_file=>get_fields_by_layout( mo_layout ).
    DELETE fields WHERE table_line = mc_row_id OR table_line = `SELKZ`.

    LOOP AT mt_dfies INTO dfies WHERE datatype <> 'CLNT' AND fieldname <> 'MANDT'.

      temp55 = dfies-fieldname.
      READ TABLE fields WITH KEY table_line = temp55 TRANSPORTING NO FIELDS.
      IF sy-subrc <> 0.
        INSERT temp55 INTO TABLE fields.
      ENDIF.
    ENDLOOP.

    TRY.
        zabap2ui5_cl_asc_file=>download( client = client
                                    file   = zabap2ui5_cl_asc_file=>get_file( val    = <tab>
                                                                         format = client->get_event_arg( )
                                                                         name   = mv_table
                                                                         fields = fields ) ).

      CATCH cx_root INTO lx_error.
        client->message_box_display( text = lx_error->get_text( )
                                     type = `error` ).
    ENDTRY.

  ENDMETHOD.

  METHOD on_after_import.

    DATA lo_upload TYPE REF TO zabap2ui5_cl_utk_pop_file_ul.

    FIELD-SYMBOLS <rows> TYPE STANDARD TABLE.
    DATA ls_file TYPE zabap2ui5_cl_utk_pop_file_ul=>ty_s_result.
    DATA lv_format TYPE string.
        DATA rows TYPE REF TO data.
        DATA lx_error TYPE REF TO cx_root.
    DATA updated TYPE i.
    DATA added TYPE i.

    IF client->get( )-check_on_navigated = abap_false.
      RETURN.
    ENDIF.
    TRY.
        lo_upload ?= client->get_app_prev( ).
      CATCH cx_root.
        RETURN.
    ENDTRY.
    IF lo_upload IS NOT BOUND.
      RETURN.
    ENDIF.


    ls_file = lo_upload->result( ).
    IF ls_file-check_confirmed = abap_false OR ls_file-content IS INITIAL.
      edit_unlock_if_idle( ).
      render_main( ).
      RETURN.
    ENDIF.

    " lv_, not a plain format: the 702 downport writes `format = ...`, which
    " reads as the FORMAT statement

    lv_format = zabap2ui5_cl_asc_file=>get_format_by_name( ls_file-name ).
    IF lv_format IS INITIAL.
      client->message_box_display( text = |{ ls_file-name } is no .json, .csv or .xlsx file - nothing was imported.|
                                   type = `error` ).
      edit_unlock_if_idle( ).
      render_main( ).
      RETURN.
    ENDIF.

    TRY.

        rows = zabap2ui5_cl_utk_util_context=>rtti_create_tab_by_name( mv_table ).
        ASSIGN rows->* TO <rows>.
        zabap2ui5_cl_asc_file=>get_rows( EXPORTING content = ls_file-content
                                              format  = lv_format
                                    CHANGING  result  = <rows> ).

      CATCH cx_root INTO lx_error.
        client->message_box_display( text = |{ ls_file-name }: { lx_error->get_text( ) } - nothing was imported.|
                                     type = `error` ).
        edit_unlock_if_idle( ).
        render_main( ).
        RETURN.
    ENDTRY.



    import_rows( EXPORTING rows    = <rows>
                 IMPORTING updated = updated
                           added   = added ).
    IF updated > 0 OR added > 0.
      mv_change_active = abap_true.
    ENDIF.

    " every row again - an imported row may not match the search
    CLEAR mv_search_value.
    search( ).
    render_main( ).
    client->message_toast_display( |{ ls_file-name }: { updated } rows updated, { added } added - not saved yet| ).
    edit_unlock_if_idle( ).

  ENDMETHOD.

  METHOD import_rows.

    TYPES:
      BEGIN OF ty_s_key_index,
        key   TYPE string,
        tabix TYPE i,
      END OF ty_s_key_index.
    TYPES temp16 TYPE HASHED TABLE OF ty_s_key_index WITH UNIQUE KEY key.
DATA key_index TYPE temp16.

    FIELD-SYMBOLS <tmp>  TYPE STANDARD TABLE.
    FIELD-SYMBOLS <hit>  TYPE ty_s_key_index.
    FIELD-SYMBOLS <line> TYPE any.
    FIELD-SYMBOLS <id>   TYPE any.
    DATA temp56 TYPE zabap2ui5_cl_asc_app_maint=>ty_t_keys.
    DATA key_tmp LIKE LINE OF temp56.
      DATA temp57 TYPE ty_s_key_index.
    DATA keys TYPE zabap2ui5_cl_asc_app_maint=>ty_t_keys.
    FIELD-SYMBOLS <row> TYPE ANY.
      DATA temp58 TYPE zabap2ui5_cl_asc_app_maint=>ty_s_keys.
      DATA temp59 TYPE zabap2ui5_cl_asc_app_maint=>ty_s_keys.
      DATA key LIKE temp58.
      DATA temp60 TYPE ty_s_key_index.

    CLEAR: updated, added.
    ASSIGN mt_table_tmp->* TO <tmp>.
    IF <tmp> IS NOT ASSIGNED.
      RETURN.
    ENDIF.

    " the rows of the working copy by key - the first of a key wins

    temp56 = get_keys( <tmp> ).

    LOOP AT temp56 INTO key_tmp.

      CLEAR temp57.
      temp57-key = key_tmp-key.
      temp57-tabix = sy-tabix.
      INSERT temp57 INTO TABLE key_index.
    ENDLOOP.


    keys = get_keys( rows ).

    LOOP AT rows ASSIGNING <row>.

      CLEAR temp58.

      READ TABLE keys INTO temp59 INDEX sy-tabix.
      IF sy-subrc = 0.
        temp58 = temp59.
      ENDIF.

      key = temp58.

      UNASSIGN <hit>.
      READ TABLE key_index WITH KEY key = key-key ASSIGNING <hit>.
      IF <hit> IS ASSIGNED.
        UNASSIGN <line>.
        READ TABLE <tmp> INDEX <hit>-tabix ASSIGNING <line>.
        IF <line> IS ASSIGNED.
          " the row id and the selection stay - the file has neither
          MOVE-CORRESPONDING <row> TO <line>.
          updated = updated + 1.
        ENDIF.
        CONTINUE.
      ENDIF.

      INSERT INITIAL LINE INTO TABLE <tmp> ASSIGNING <line>.
      MOVE-CORRESPONDING <row> TO <line>.
      UNASSIGN <id>.
      ASSIGN COMPONENT mc_row_id OF STRUCTURE <line> TO <id>.
      IF <id> IS ASSIGNED.
        <id> = zabap2ui5_cl_utk_util_context=>uuid_get_c32( ).
      ENDIF.

      CLEAR temp60.
      temp60-key = key-key.
      temp60-tabix = lines( <tmp> ).
      INSERT temp60 INTO TABLE key_index.
      added = added + 1.
    ENDLOOP.

  ENDMETHOD.

  METHOD factory.

    CREATE OBJECT result.
    result->mv_table  = to_upper( condense( i_table ) ).
    result->ms_config = i_config.
    result->mt_filter = i_filter.

  ENDMETHOD.

  METHOD get_config_by_url.

    " only ever switched on here, by either source: a URL must not lift the
    " read-only mode a caller or a launchpad tile configured - a URL value
    " that is not X used to hide the tile's startup parameter
    DATA startup_params TYPE zabap2ui5_if_client=>ty_t_name_value.
    DATA temp61 TYPE string_table.
    DATA temp19 TYPE string.
    DATA temp20 TYPE zabap2ui5_if_client=>ty_s_name_value.
    DATA lt_value LIKE temp61.
    DATA value LIKE LINE OF lt_value.
    startup_params = client->get( )-t_comp_params.

    CLEAR temp61.
    INSERT zabap2ui5_cl_utk_util_context=>url_param_get( val = 'readonly'
url = client->get( )-s_config-search ) INTO TABLE temp61.

    CLEAR temp19.

    READ TABLE startup_params INTO temp20 WITH KEY n = 'readonly'.
    IF sy-subrc = 0.
      temp19 = temp20-v.
    ENDIF.
    INSERT temp19 INTO TABLE temp61.

    lt_value = temp61.


    LOOP AT lt_value INTO value.
      value = to_upper( condense( value ) ).
      IF value = `X` OR value = `TRUE` OR value = `1`.
        ms_config-read_only = abap_true.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD check_change_allowed.

    DATA temp6 TYPE xsdboolean.
    temp6 = boolc( ms_config-read_only = abap_false ).
    result = temp6.
    IF result = abap_false.
      client->message_toast_display( `The table is shown in read-only mode.` ).
    ENDIF.

  ENDMETHOD.

  METHOD set_main_app_data.
    mv_table = tabname.
  ENDMETHOD.

  METHOD on_event_layout.
    zabap2ui5_cl_utk_layo_pop=>on_event_layout( client = client
                                        layout = mo_layout ).
  ENDMETHOD.

  METHOD on_after_layout.
        DATA temp63 TYPE REF TO zabap2ui5_cl_utk_layo_pop.
        DATA app LIKE temp63.

    " Kommen wir aus einer anderen APP
    IF client->get( )-check_on_navigated = abap_false.
      RETURN.
    ENDIF.

    TRY.


        temp63 ?= client->get_app( client->get( )-s_draft-id_prev_app ).

        app = temp63.

        mo_layout = app->mo_layout.

        IF app->mv_rerender = abap_true.
          " subcolumns need rerendering to work ..
          render_main( ).
        ENDIF.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD get_layout.

    DATA class TYPE abap_abstypename.
      DATA control LIKE zabap2ui5_cl_utk_layo_manager=>m_table.
    class = zabap2ui5_cl_utk_util_context=>rtti_get_classname_by_ref( me ).

    IF mv_multi_edit = abap_false.

      control = zabap2ui5_cl_utk_layo_manager=>m_table.
    ELSE.
      control = zabap2ui5_cl_utk_layo_manager=>ui_table.
    ENDIF.
    mo_layout = zabap2ui5_cl_utk_layo_manager=>factory( control  = control
                                                data     = mt_table
                                                handle01 = class
                                                handle02 = mv_table
                                                handle03 = 'SIMPLE_VIEW'
                                                handle04 = ms_config-layout_handle04 ).

  ENDMETHOD.

  METHOD on_after_transport.
        DATA temp64 TYPE REF TO zabap2ui5_cl_utk_pop_show_tr.
        DATA app LIKE temp64.
    " Kommen wir aus einer anderen APP
    IF client->get( )-check_on_navigated = abap_false.
      RETURN.
    ENDIF.

    TRY.
        " War es das Layout?

        temp64 ?= client->get_app( client->get( )-s_draft-id_prev_app ).

        app = temp64.

        " a cancelled popup returns no request - the one chosen before stays
        IF app->ms_transport IS NOT INITIAL.
          ms_transport = app->ms_transport.
        ENDIF.

        IF app->ms_transport IS NOT INITIAL.

          CASE mv_ucomm_tmp.
            WHEN 'TRANSPORT_ALL'.
              transport_all( ).
            WHEN 'TRANSPORT_CHANGE'.

              client->message_toast_display( ms_transport-task  ).
              CLEAR mv_ucomm_tmp.

            WHEN 'BUTTON_SAVE'.
              button_save( ).
          ENDCASE.

        ENDIF.


      CATCH cx_root ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD on_event_transport.

    IF ms_config-read_only = abap_true.
      RETURN.
    ENDIF.

    CASE client->get( )-event.
      WHEN 'TRANSPORT_ALL'.

        transport_all( ).

      WHEN 'TRANSPORT_CHANGE'.

        mv_ucomm_tmp = client->get( )-event.
        client->nav_app_call( zabap2ui5_cl_utk_pop_show_tr=>factory( ) ).

    ENDCASE.

  ENDMETHOD.

  METHOD render_ui_table.

    " Set Selkz active!
    " ASSIGN, not REF #( ... OPTIONAL ): the 702 downport drops the OPTIONAL
    FIELD-SYMBOLS <selkz_column> TYPE zabap2ui5_cl_utk_layo_manager=>ty_s_positions.
    FIELD-SYMBOLS <tab> TYPE data.
    DATA table TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA toolbar TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA columns TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA temp65 LIKE LINE OF mo_layout->ms_layout-t_layout.
    DATA layout LIKE REF TO temp65.
      DATA lv_index LIKE sy-tabix.
      DATA path TYPE string.
      DATA lv_label TYPE string.
      DATA lv_fname TYPE string.
      DATA lv_pass TYPE i.
      DATA col TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    READ TABLE mo_layout->ms_layout-t_layout WITH KEY fname = 'SELKZ' ASSIGNING <selkz_column>.
    IF <selkz_column> IS ASSIGNED.
      <selkz_column>-visible = abap_true.
    ENDIF.


    ASSIGN mt_table->* TO <tab>.


    table = page->ele( `FlexBox`
                      )->a( n = `height` v = '85vh'
                      )->ele( n = `Table` ns = `table`
                      )->a( n = `alternateRowColors` v = 'true'
                      )->a( n = `visibleRowCountMode` v = 'Auto'
                      )->a( n = `selectionMode` v = 'None'
                      )->a( n = `selectionBehavior` v = 'RowSelector'
                      )->a( n = `rows` v = client->_bind( <tab> ) ).


    toolbar = table->ele( n = `extension` ns = `table`
                        )->ele( `OverflowToolbar`
                        )->tag( `ToolbarSpacer` ).

    zabap2ui5_cl_utk_layo_pop=>render_layout_function( xml    = toolbar
                                               client = client
                                               layout = mo_layout ).


    columns = table->ele( n = `columns` ns = `table` ).



    " the selection column first, wherever SELKZ stands in the layout - it
    " is the last component of the row (add_technical_comp)
    DO 2 TIMES.
    lv_pass = sy-index.
    LOOP AT mo_layout->ms_layout-t_layout REFERENCE INTO layout.

      lv_index = sy-tabix.
      IF ( lv_pass = 1 AND layout->fname <> 'SELKZ' ) OR ( lv_pass = 2 AND layout->fname = 'SELKZ' ).
        CONTINUE.
      ENDIF.
      " relative to the row: a namespaced column (/CWM/XCWMAT) is a level
      " of the row in the model - the cell, the sorter and the filter read
      " CWM/XCWMAT

      path = zabap2ui5_cl_ui5_view_builder=>component_path( layout->fname ).


      col = columns->ele( n = `Column` ns = `table`
                      )->a( n = `visible` v = client->_bind( val       = layout->visible
                                                      tab       = mo_layout->ms_layout-t_layout
                                                      tab_index = lv_index ) ).
      IF layout->width IS NOT INITIAL.
        col->a( n = `width` v = client->_bind( val       = layout->width
                                               tab       = mo_layout->ms_layout-t_layout
                                               tab_index = lv_index ) ).
      ENDIF.
      lv_label = column_label( tlabel   = layout->tlabel
                               fname    = layout->fname
                               rollname = layout->rollname
                               dfies    = mt_dfies ).
      col = col->a( n = `sortProperty` v = path
                      )->a( n = `filterProperty` v = path
                      )->tag( `Text`
                      )->a( n = `text` t = lv_label ).
      lv_fname = layout->fname.
      IF lv_label <> lv_fname.
        col->a( n = `tooltip` t = lv_fname ).
      ENDIF.
      col = col->ele( n = `template` ns = `table` ).

      IF layout->fname = 'SELKZ'.

        col->tag( `CheckBox`
            )->a( n = `selected` v = |\{{ path }\}| ).

      ELSE.

        col->tag( `Input`
            )->a( n = `submit` v = client->_event( val = 'INPUT' )
            )->a( n = `value` v = |\{{ path }\}| ).

      ENDIF.
    ENDLOOP.
    ENDDO.

  ENDMETHOD.

  METHOD button_delete.

    FIELD-SYMBOLS <tab>     TYPE STANDARD TABLE.
    FIELD-SYMBOLS <tab_tmp> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line> TYPE ANY.
      FIELD-SYMBOLS <selkz> TYPE any.
      FIELD-SYMBOLS <id> TYPE any.
      FIELD-SYMBOLS <line_tmp> TYPE ANY.
        FIELD-SYMBOLS <id_tmp> TYPE any.

    ASSIGN mt_table->* TO <tab>.
    ASSIGN mt_table_tmp->* TO <tab_tmp>.


    LOOP AT <tab> ASSIGNING <line>.


      UNASSIGN <selkz>.
      ASSIGN COMPONENT 'SELKZ' OF STRUCTURE <line> TO <selkz>.

      IF <selkz> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.
      IF <selkz> = abap_false.
        CONTINUE.
      ENDIF.


      UNASSIGN <id>.
      ASSIGN COMPONENT mc_row_id OF STRUCTURE <line> TO <id>.

      IF <id> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.

      " We need to delete this in the tmp table aslwell ..

      LOOP AT <tab_tmp> ASSIGNING <line_tmp>.


        UNASSIGN <id_tmp>.
        ASSIGN COMPONENT mc_row_id OF STRUCTURE <line_tmp> TO <id_tmp>.

        IF <id_tmp> IS NOT ASSIGNED.
          CONTINUE.
        ENDIF.
        IF <id_tmp> = <id>.
          DELETE <tab_tmp>.
        ENDIF.

      ENDLOOP.

      DELETE <tab>.

      mv_change_active = abap_true.

      UNASSIGN <selkz>.

    ENDLOOP.

  ENDMETHOD.

  METHOD check_input.

    FIELD-SYMBOLS <mt_table_tmp> TYPE data.
    FIELD-SYMBOLS <mt_table> TYPE data.
      DATA temp7 TYPE xsdboolean.
    ASSIGN mt_table_tmp->* TO <mt_table_tmp>.

    ASSIGN mt_table->* TO <mt_table>.

    " stays set once set: copies and deletions in multi-edit reach both
    " tables, so an equal comparison does not mean nothing is left to save
    IF mv_change_active = abap_false.

      temp7 = boolc( <mt_table_tmp> <> <mt_table> ).
      mv_change_active = temp7.
    ENDIF.


  ENDMETHOD.

  METHOD button_copy.

    FIELD-SYMBOLS <tab>     TYPE STANDARD TABLE.
    FIELD-SYMBOLS <tab_tmp> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <copy>    TYPE any.
    FIELD-SYMBOLS <copy_id> TYPE any.
    FIELD-SYMBOLS <line> TYPE ANY.
      FIELD-SYMBOLS <selkz> TYPE any.

    ASSIGN mt_table->* TO <tab>.
    ASSIGN mt_table_tmp->* TO <tab_tmp>.


    LOOP AT <tab> ASSIGNING <line>.


      UNASSIGN <selkz>.
      ASSIGN COMPONENT 'SELKZ' OF STRUCTURE <line> TO <selkz>.

      IF <selkz> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.

      IF <selkz> = abap_true.
        <selkz> = abap_false.
        INSERT <line> INTO TABLE <tab> ASSIGNING <copy>.

        " only the copy gets a new id, and it goes to the working copy too:
        " re-keying every row left mt_table_tmp with ids nothing matched
        UNASSIGN <copy_id>.
        ASSIGN COMPONENT mc_row_id OF STRUCTURE <copy> TO <copy_id>.
        IF <copy_id> IS ASSIGNED.
          TRY.
              <copy_id> = zabap2ui5_cl_utk_util_context=>uuid_get_c32( ).
            CATCH cx_root ##NO_HANDLER.
          ENDTRY.
        ENDIF.
        INSERT <copy> INTO TABLE <tab_tmp>.

        mv_change_active = abap_true.


      ENDIF.

    ENDLOOP.

  ENDMETHOD.


  METHOD on_after_popup.

    FIELD-SYMBOLS <tab>         TYPE STANDARD TABLE.
    FIELD-SYMBOLS <tab_tmp>     TYPE STANDARD TABLE.
    FIELD-SYMBOLS <tab_changed> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line>        TYPE any.
    FIELD-SYMBOLS <line_tmp>    TYPE any.
    FIELD-SYMBOLS <row>         TYPE any.
    FIELD-SYMBOLS <index_tmp>   TYPE ty_s_row_index.
        DATA temp67 TYPE REF TO zabap2ui5_cl_asc_pop_edit.
        DATA app LIKE temp67.
          DATA ids_shown TYPE zabap2ui5_cl_asc_app_maint=>ty_t_row_index.
          DATA ids_changed TYPE zabap2ui5_cl_asc_app_maint=>ty_t_row_index.
            DATA temp68 LIKE sy-subrc.
            DATA temp21 LIKE sy-subrc.
            DATA temp22 LIKE sy-subrc.
            DATA temp69 LIKE sy-subrc.
          DATA ids_tmp TYPE zabap2ui5_cl_asc_app_maint=>ty_t_row_index.

    " Kommen wir aus einer anderen APP
    IF client->get( )-check_on_navigated = abap_false.
      RETURN.
    ENDIF.

    TRY.

        temp67 ?= client->get_app( client->get( )-s_draft-id_prev_app ).

        app = temp67.

        ASSIGN mt_table->* TO <tab>.
        ASSIGN app->mt_data->* TO <tab_changed>.

        IF <tab> IS ASSIGNED AND <tab_changed> IS ASSIGNED AND <tab_changed> <> <tab>.
          mv_change_active = abap_true.

          ASSIGN mt_table_tmp->* TO <tab_tmp>.

          " the row ids of the rows shown before the popup and of those it
          " returned, each looked up by hash - a loop over the rows for every
          " row cost rows x rows dynamic ASSIGNs on every return of the popup.
          " A row id is a UUID (set_row_id, button_copy, the popup's add), one
          " row each

          ids_shown = get_row_index( <tab> ).

          ids_changed = get_row_index( <tab_changed> ).

          " deleted lines: shown before, not returned - out of the working
          " copy as well
          LOOP AT <tab_tmp> ASSIGNING <line_tmp>.
            UNASSIGN <row>.
            ASSIGN COMPONENT mc_row_id OF STRUCTURE <line_tmp> TO <row>.
            " a check of its own: the 702 downport reads the table before
            " the condition it is in, with <row> as the key
            IF <row> IS NOT ASSIGNED.
              CONTINUE.
            ENDIF.

            READ TABLE ids_shown WITH KEY row_id = <row> TRANSPORTING NO FIELDS.
            temp68 = sy-subrc.


            temp22 = sy-subrc.
            READ TABLE ids_changed WITH KEY row_id = <row> TRANSPORTING NO FIELDS.
            temp21 = sy-subrc.
            sy-subrc = temp22.
            IF     temp68 = 0
               AND NOT temp21 = 0.
              DELETE <tab_tmp>.
            ENDIF.
          ENDLOOP.

          " added lines: returned, not shown before - into the working copy
          LOOP AT <tab_changed> ASSIGNING <line>.
            UNASSIGN <row>.
            ASSIGN COMPONENT mc_row_id OF STRUCTURE <line> TO <row>.
            IF <row> IS NOT ASSIGNED.
              CONTINUE.
            ENDIF.

            READ TABLE ids_shown WITH KEY row_id = <row> TRANSPORTING NO FIELDS.
            temp69 = sy-subrc.
            IF NOT temp69 = 0.
              INSERT <line> INTO TABLE <tab_tmp>.
            ENDIF.
          ENDLOOP.

          <tab> = <tab_changed>.

          " transfer the changes of TAB to TMP_TAB - to the first row of the
          " working copy with the same id

          ids_tmp = get_row_index( <tab_tmp> ).
          LOOP AT <tab> ASSIGNING <line>.
            UNASSIGN <row>.
            ASSIGN COMPONENT mc_row_id OF STRUCTURE <line> TO <row>.
            IF <row> IS NOT ASSIGNED.
              CONTINUE.
            ENDIF.

            UNASSIGN <index_tmp>.
            READ TABLE ids_tmp WITH KEY row_id = <row> ASSIGNING <index_tmp>.
            IF <index_tmp> IS NOT ASSIGNED.
              CONTINUE.
            ENDIF.

            UNASSIGN <line_tmp>.
            READ TABLE <tab_tmp> INDEX <index_tmp>-tabix ASSIGNING <line_tmp>.
            IF <line_tmp> IS ASSIGNED.
              <line_tmp> = <line>.
            ENDIF.
          ENDLOOP.

        ENDIF.

        " cancelled, or shown read-only: no change - no lock needed
        edit_unlock_if_idle( ).

      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD render_table_input.
      DATA view TYPE REF TO zabap2ui5_cl_ui5_view_builder.
      DATA page TYPE REF TO zabap2ui5_cl_ui5_view_builder.

    IF mo_parent_view IS INITIAL.


      view = zabap2ui5_cl_ui5_view_builder=>factory(
                       )->ele( n = `View` ns = `mvc`
                       )->a( n = `xmlns` v = `sap.m`
                       )->a( n = `xmlns:mvc` v = `sap.ui.core.mvc`
                       )->a( n = `displayBlock` v = `true`
                       )->a( n = `height` v = `100%` ).


      page = view->ele( `Page`
                       )->a( n = `title` v = `Table Maintenance` ).

    ELSE.
      page = mo_parent_view.
    ENDIF.

    mv_check_table_input = abap_true.

    page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin`
        )->a( n = `visible` v = client->_bind( mv_check_table_input )
        )->ele( `items`
        )->tag( `MessageStrip`
        )->a( n = `text` v = `Enter the table to maintain, or start the app with the URL parameter table.`
        )->a( n = `type` v = `Information`
        )->a( n = `showIcon` b = abap_true
        )->a( n = `class` v = `sapUiSmallMarginBottom`
        )->tag( `Input`
        )->a( n = `value` v = client->_bind( mv_table_input )
        )->a( n = `placeholder` v = `Table name`
        )->a( n = `width` v = `20rem`
        )->a( n = `submit` v = client->_event( `TABLE_OPEN` )
        )->tag( `Button`
        )->a( n = `text` v = `Open`
        )->a( n = `type` v = `Emphasized`
        )->a( n = `press` v = client->_event( `TABLE_OPEN` ) ).

    IF mo_parent_view IS INITIAL.
      client->view_display( view->stringify( ) ).
    ELSE.
      mv_view_display = abap_true.
    ENDIF.

  ENDMETHOD.

  METHOD on_event_table_input.
      DATA table TYPE string.

    IF client->get( )-event = `TABLE_OPEN`.


      table = to_upper( condense( mv_table_input ) ).
      IF table IS INITIAL.
        client->message_toast_display( `Enter a table name.` ).
        RETURN.
      ENDIF.

      IF check_table_exists( table ) = abap_false.
        client->message_toast_display( |Table { table } does not exist.| ).
        RETURN.
      ENDIF.

      mv_table = table.
      mv_check_table_input = abap_false.

      on_init( ).
      IF mv_table IS INITIAL.
        render_table_input( ).
        RETURN.
      ENDIF.

      render_main( ).

    ENDIF.

  ENDMETHOD.

  METHOD copy_corresponding.

    FIELD-SYMBOLS <ls_source> TYPE any.
    FIELD-SYMBOLS <ls_target> TYPE any.

    CLEAR ct_target.
    LOOP AT it_source ASSIGNING <ls_source>.
      INSERT INITIAL LINE INTO TABLE ct_target ASSIGNING <ls_target>.
      MOVE-CORRESPONDING <ls_source> TO <ls_target>.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
