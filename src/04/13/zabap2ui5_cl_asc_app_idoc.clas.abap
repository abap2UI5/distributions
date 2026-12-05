"! IDocs - what WE02 and WE05 show in SAP GUI: the control records of a
"! number, status, direction, message type, partner and creation date,
"! newest first; an IDoc chosen shows its status records, oldest first, each
"! with its message. Read-only: nothing is reprocessed, edited or deleted.
"! Standard ABAP only.
"!
"! The data comes from z2ui5_cl_utk_util_context=&gt;idoc_search and
"! idoc_get_status.
"!
"! Start with ?app_start=z2ui5_cl_asc_app_idoc. Embedded like
"! z2ui5_cl_asc_app_maint (mo_parent_view, mv_view_display).
CLASS zabap2ui5_cl_asc_app_idoc DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zabap2ui5_if_app.

    TYPES:
      "! the select-options - idoc_search takes them as ranges. direction:
      "! 1 outbound, 2 inbound; partner: the sender or the receiver
      BEGIN OF ty_s_sel,
        docnum       TYPE string,
        status       TYPE string,
        direction    TYPE string,
        message_type TYPE string,
        partner      TYPE string,
      END OF ty_s_sel.

    TYPES:
      BEGIN OF ty_s_row,
        docnum         TYPE string,
        status         TYPE string,
        status_text    TYPE string,
        "! the ValueState of the status
        state          TYPE string,
        direction_text TYPE string,
        message_type   TYPE string,
        basic_type     TYPE string,
        "! partner type, number and port
        sender         TYPE string,
        receiver       TYPE string,
        created        TYPE string,
        changed        TYPE string,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

    TYPES:
      "! a status record of the IDoc chosen
      BEGIN OF ty_s_status,
        created     TYPE string,
        status      TYPE string,
        status_text TYPE string,
        state       TYPE string,
        text        TYPE string,
        "! message id and number
        message     TYPE string,
        user        TYPE string,
        program     TYPE string,
        segment     TYPE string,
      END OF ty_s_status.
    TYPES ty_t_status TYPE STANDARD TABLE OF ty_s_status WITH DEFAULT KEY.

    "! the embedding: set by the app, the embedder displays its view again
    "! and clears it
    DATA mv_view_display TYPE abap_bool. " abap2ui5lint-disable-line unbound-public-attribute -- the embedding contract: read by an embedder
    "! the embedding: the node this app renders into - set by the embedder
    "! before every main( ); unbound, the app displays a view of its own
    DATA mo_parent_view TYPE REF TO zabap2ui5_cl_ui5_view_builder. " abap2ui5lint-disable-line nonserializable-attribute -- set by the embedder each roundtrip

    DATA mo_filter    TYPE REF TO zabap2ui5_cl_utk_var_filter.
    "! the time span of the creation, as the DatePicker writes it (yyyyMMdd)
    DATA mv_date_from TYPE string.
    DATA mv_date_to   TYPE string.
    DATA mt_row       TYPE ty_t_row.
    "! the status records of the IDoc chosen
    DATA mv_status_title TYPE string.
    DATA mt_status    TYPE ty_t_status.

    "! the status of an IDoc (EDIDC-STATUS) in words - the code itself for
    "! one this list does not know
    CLASS-METHODS status_text
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! the ValueState that colours a status: an error status Error, one
    "! that went on despite an error or waits Warning, a step that worked
    "! Success, the others None
    CLASS-METHODS status_state
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! 1 Outbound, 2 Inbound
    CLASS-METHODS direction_text
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! a partner as `type number (port)` - the parts it has
    CLASS-METHODS partner_text
      IMPORTING
        !type         TYPE clike
        partner       TYPE clike
        !port         TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS row_by_idoc
      IMPORTING
        val           TYPE zabap2ui5_cl_utk_util_context=>ty_s_idoc
      RETURNING
        VALUE(result) TYPE ty_s_row.

    "! a status record as the detail shows it: coloured by the type of its
    "! message, else by its status
    CLASS-METHODS row_by_status
      IMPORTING
        val           TYPE zabap2ui5_cl_utk_util_context=>ty_s_idoc_status
      RETURNING
        VALUE(result) TYPE ty_s_status.

  PROTECTED SECTION.
    CONSTANTS mc_max_rows TYPE i VALUE 500.

    DATA client TYPE REF TO zabap2ui5_if_client.
    DATA mv_check_authorized TYPE abap_bool.
    DATA mv_check_cloud TYPE abap_bool.

    METHODS on_init.
    METHODS on_event.
    METHODS on_search.
    METHODS on_status.
    METHODS view_display.
    METHODS view_status
      IMPORTING
        content TYPE REF TO zabap2ui5_cl_ui5_view_builder.

  PRIVATE SECTION.
ENDCLASS.


CLASS zabap2ui5_cl_asc_app_idoc IMPLEMENTATION.

  METHOD status_text.

    CASE val.
      WHEN `01`.
        result = `IDoc generated`.
      WHEN `02`.
        result = `Error passing data to port`.
      WHEN `03`.
        result = `Data passed to port`.
      WHEN `04`.
        result = `Error in control information of EDI subsystem`.
      WHEN `05`.
        result = `Error during translation`.
      WHEN `06`.
        result = `Translation OK`.
      WHEN `07`.
        result = `Error during syntax check`.
      WHEN `08`.
        result = `Syntax check OK`.
      WHEN `09`.
        result = `Error during interchange handling`.
      WHEN `10`.
        result = `Interchange handling OK`.
      WHEN `11`.
        result = `Error during dispatch`.
      WHEN `12`.
        result = `Dispatch OK`.
      WHEN `18`.
        result = `Triggering EDI subsystem OK`.
      WHEN `20`.
        result = `Error triggering EDI subsystem`.
      WHEN `25`.
        result = `Processing despite syntax error (outbound)`.
      WHEN `26`.
        result = `Error during syntax check of IDoc (outbound)`.
      WHEN `29`.
        result = `Error in ALE service`.
      WHEN `30`.
        result = `IDoc ready for dispatch (ALE service)`.
      WHEN `31`.
        result = `Error - no further processing`.
      WHEN `32`.
        result = `IDoc was edited`.
      WHEN `33`.
        result = `Original of an IDoc which was edited`.
      WHEN `37`.
        result = `IDoc added incorrectly`.
      WHEN `39`.
        result = `IDoc is in the target system (ALE service)`.
      WHEN `40`.
        result = `Application document not created in target system`.
      WHEN `41`.
        result = `Application document created in target system`.
      WHEN `50`.
        result = `IDoc added`.
      WHEN `51`.
        result = `Application document not posted`.
      WHEN `52`.
        result = `Application document not fully posted`.
      WHEN `53`.
        result = `Application document posted`.
      WHEN `56`.
        result = `IDoc with errors added`.
      WHEN `60`.
        result = `Error during syntax check of IDoc (inbound)`.
      WHEN `61`.
        result = `Processing despite syntax error (inbound)`.
      WHEN `62`.
        result = `IDoc passed to application`.
      WHEN `63`.
        result = `Error passing IDoc to application`.
      WHEN `64`.
        result = `IDoc ready to be transferred to application`.
      WHEN `65`.
        result = `Error in ALE service`.
      WHEN `66`.
        result = `IDoc is waiting for predecessor IDoc (serialization)`.
      WHEN `68`.
        result = `Error - no further processing`.
      WHEN `69`.
        result = `IDoc was edited`.
      WHEN `70`.
        result = `Original of an IDoc which was edited`.
      WHEN `75`.
        result = `IDoc is in inbound queue`.
      WHEN OTHERS.
        result = val.
    ENDCASE.

  ENDMETHOD.

  METHOD status_state.

    CASE val.
      WHEN `02` OR `04` OR `05` OR `07` OR `09` OR `11` OR `15` OR `17` OR `20` OR `26` OR `29`
          OR `31` OR `37` OR `40` OR `51` OR `54` OR `56` OR `60` OR `63` OR `65` OR `68`.
        result = `Error`.
      WHEN `25` OR `52` OR `61` OR `66`.
        result = `Warning`.
      WHEN `03` OR `06` OR `08` OR `10` OR `12` OR `13` OR `14` OR `16` OR `18` OR `41` OR `53` OR `55`.
        result = `Success`.
      WHEN OTHERS.
        result = `None`.
    ENDCASE.

  ENDMETHOD.

  METHOD direction_text.

    CASE val.
      WHEN `1`.
        result = `Outbound`.
      WHEN `2`.
        result = `Inbound`.
      WHEN OTHERS.
        result = val.
    ENDCASE.

  ENDMETHOD.

  METHOD partner_text.

    DATA lv_port TYPE string.

    result = |{ type } { partner }|.
    CONDENSE result.
    lv_port = port.
    CONDENSE lv_port.
    IF lv_port IS NOT INITIAL.
      result = |{ result } ({ lv_port })|.
      CONDENSE result.
    ENDIF.

  ENDMETHOD.

  METHOD row_by_idoc.

    result-docnum         = val-docnum.
    result-status         = val-status.
    result-status_text    = status_text( val-status ).
    result-state          = status_state( val-status ).
    result-direction_text = direction_text( val-direction ).
    result-message_type   = val-message_type.
    result-basic_type     = val-basic_type.
    IF val-extension IS NOT INITIAL.
      result-basic_type = |{ val-basic_type } / { val-extension }|.
    ENDIF.
    result-sender         = partner_text( type    = val-sender_type
                                          partner = val-sender_partner
                                          port    = val-sender_port ).
    result-receiver       = partner_text( type    = val-receiver_type
                                          partner = val-receiver_partner
                                          port    = val-receiver_port ).
    result-created        = zabap2ui5_cl_asc_sel=>date_time_text( date = val-created_date
                                                              time = val-created_time ).
    result-changed        = zabap2ui5_cl_asc_sel=>date_time_text( date = val-changed_date
                                                              time = val-changed_time ).

  ENDMETHOD.

  METHOD row_by_status.

    result-created     = zabap2ui5_cl_asc_sel=>date_time_text( date = val-date
                                                           time = val-time ).
    result-status      = val-status.
    result-status_text = val-status_text.
    IF result-status_text IS INITIAL.
      result-status_text = status_text( val-status ).
    ENDIF.
    result-text        = val-text.
    result-message     = |{ val-msgid } { val-msgno }|.
    CONDENSE result-message.
    result-user        = val-user.
    result-program     = val-program.
    result-segment     = val-segment.
    IF val-field IS NOT INITIAL.
      result-segment = |{ val-segment } { val-field }|.
      CONDENSE result-segment.
    ENDIF.

    CASE val-msgtype.
      WHEN `E` OR `A` OR `X`.
        result-state = `Error`.
      WHEN `W`.
        result-state = `Warning`.
      WHEN `S`.
        result-state = `Success`.
      WHEN OTHERS.
        result-state = status_state( val-status ).
    ENDCASE.

  ENDMETHOD.

  METHOD zabap2ui5_if_app~main.

    DATA lx_error TYPE REF TO cx_root.

    me->client = client.

    TRY.
        IF mo_filter IS NOT BOUND.
          on_init( ).
          RETURN.
        ENDIF.

        IF mo_filter->main( client ) = abap_true.
          IF client->check_on_navigated( ) = abap_true.
            view_display( ).
          ENDIF.
          RETURN.
        ENDIF.

        IF client->check_on_navigated( ) = abap_true.
          view_display( ).
          RETURN.
        ENDIF.

        on_event( ).

      CATCH cx_root INTO lx_error.
        client->message_box_display( text = lx_error->get_text( )
                                     type = `error` ).
    ENDTRY.

  ENDMETHOD.

  METHOD on_init.

    DATA ls_sel TYPE ty_s_sel.
    DATA ls_variant TYPE zabap2ui5_cl_utk_var_db=>ty_s_db.
    DATA temp1 TYPE zabap2ui5_cl_utk_var_filter=>ty_t_label.
    DATA temp2 LIKE LINE OF temp1.

    mv_check_cloud = zabap2ui5_cl_utk_util_context=>check_abap_cloud( ).
    IF mv_check_cloud = abap_false.
      mv_check_authorized = zabap2ui5_cl_asc_auth=>check( zabap2ui5_if_asc_auth=>cs_action-idoc_display ).
    ENDIF.

    ls_variant-handle01 = `ZASC_IDOC`.
    " the Name column of the select-options: a label, the field under it
    CLEAR temp1.
    temp2-name = `DOCNUM`.
    temp2-label = `IDoc Number`.
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `STATUS`.
    temp2-label = `Status`.
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `DIRECTION`.
    temp2-label = `Direction`.
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `MESSAGE_TYPE`.
    temp2-label = `Message Type`.
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `PARTNER`.
    temp2-label = `Partner`.
    INSERT temp2 INTO TABLE temp1.
    mo_filter = zabap2ui5_cl_utk_var_filter=>factory_by_data( val       = ls_sel
                                                          s_variant = ls_variant
                                                          t_label   = temp1 ).
    mo_filter->ms_result-tab_name = `IDocs`.

    " the default of WE02: the IDocs created today
    mv_date_from = zabap2ui5_cl_utk_util_context=>sy_get( )-datum.
    mv_date_to   = mv_date_from.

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

      WHEN `IDOC_SEARCH`.
        on_search( ).
        view_display( ).

      WHEN `IDOC_STATUS`.
        on_status( ).
        view_display( ).

      WHEN `BACK`.
        client->nav_app_leave( ).

    ENDCASE.

  ENDMETHOD.

  METHOD on_search.

    DATA lt_filter TYPE zabap2ui5_cl_utk_util_context=>ty_t_filter_multi.
    DATA lt_idoc TYPE zabap2ui5_cl_utk_util_context=>ty_t_idoc.
    DATA ls_idoc TYPE zabap2ui5_cl_utk_util_context=>ty_s_idoc.

    lt_filter = mo_filter->ms_result-t_filter.
    CLEAR: mt_row, mt_status, mv_status_title.

    " one row more than shown: only then are there more
    lt_idoc = zabap2ui5_cl_utk_util_context=>idoc_search(
                  t_docnum       = zabap2ui5_cl_asc_sel=>range( filter = lt_filter
                                                            name   = `DOCNUM` )
                  t_status       = zabap2ui5_cl_asc_sel=>range( filter = lt_filter
                                                            name   = `STATUS` )
                  t_direction    = zabap2ui5_cl_asc_sel=>range( filter = lt_filter
                                                            name   = `DIRECTION` )
                  t_message_type = zabap2ui5_cl_asc_sel=>range( filter = lt_filter
                                                            name   = `MESSAGE_TYPE` )
                  t_partner      = zabap2ui5_cl_asc_sel=>range( filter = lt_filter
                                                            name   = `PARTNER` )
                  date_from      = zabap2ui5_cl_asc_sel=>date( mv_date_from )
                  date_to        = zabap2ui5_cl_asc_sel=>date( mv_date_to )
                  max_rows       = mc_max_rows + 1 ).

    LOOP AT lt_idoc INTO ls_idoc TO mc_max_rows.
      INSERT row_by_idoc( ls_idoc ) INTO TABLE mt_row.
    ENDLOOP.

    IF lines( lt_idoc ) > mc_max_rows.
      client->message_toast_display( |Only the newest { mc_max_rows } IDocs are shown| ).
    ELSEIF mt_row IS INITIAL.
      client->message_toast_display( `No IDocs match the selection` ).
    ENDIF.

  ENDMETHOD.

  METHOD on_status.

    DATA ls_row TYPE ty_s_row.
    DATA lt_status TYPE zabap2ui5_cl_utk_util_context=>ty_t_idoc_status.
    DATA ls_status TYPE zabap2ui5_cl_utk_util_context=>ty_s_idoc_status.
    DATA lv_docnum TYPE string.

    CLEAR: mt_status, mv_status_title.

    " the browser names the row, the IDoc comes from the list read here
    lv_docnum = client->get_event_arg( ).
    READ TABLE mt_row INTO ls_row WITH KEY docnum = lv_docnum.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    lt_status = zabap2ui5_cl_utk_util_context=>idoc_get_status( ls_row-docnum ).
    IF lt_status IS INITIAL.
      client->message_toast_display( |No status records for IDoc { ls_row-docnum }| ).
      RETURN.
    ENDIF.

    LOOP AT lt_status INTO ls_status.
      INSERT row_by_status( ls_status ) INTO TABLE mt_status.
    ENDLOOP.
    mv_status_title = |Status records of IDoc { ls_row-docnum } - { ls_row-message_type }, { ls_row-direction_text }|.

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
              )->a( n = `title`          v = `IDocs`
              )->a( n = `navButtonPress` v = client->_event( `BACK` )
              )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).
    ENDIF.

    content = page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin` ).

    IF mv_check_cloud = abap_true.
      content->tag( `MessageStrip`
          )->a( n = `text`     v = `IDocs cannot be read on ABAP Cloud.`
          )->a( n = `type`     v = `Warning`
          )->a( n = `showIcon` b = abap_true ).
    ELSEIF mv_check_authorized = abap_false.
      content->tag( `MessageStrip`
          )->a( n = `text`     v = `You are not authorized to display IDocs (transaction WE02).`
          )->a( n = `type`     v = `Error`
          )->a( n = `showIcon` b = abap_true ).
    ELSE.

      " a label and its pickers wrap together on a narrow page
      content->ele( `HBox`
          )->a( n = `alignItems` v = `Center`
          )->a( n = `wrap`       v = `Wrap`
          )->ele( `HBox`
              )->a( n = `alignItems` v = `Center`
              )->a( n = `wrap`       v = `Wrap`
              )->tag( `Label`
                  )->a( n = `text`  v = `Created from`
                  )->a( n = `class` v = `sapUiTinyMarginEnd`
              )->tag( `DatePicker`
                  )->a( n = `value`         v = client->_bind( mv_date_from )
                  )->a( n = `valueFormat`   v = `yyyyMMdd`
                  )->a( n = `displayFormat` v = `medium`
                  )->a( n = `width`         v = `12rem`
                  )->a( n = `class`         v = `sapUiSmallMarginEnd`
          )->end(
          )->ele( `HBox`
              )->a( n = `alignItems` v = `Center`
              )->a( n = `wrap`       v = `Wrap`
              )->tag( `Label`
                  )->a( n = `text`  v = `To`
                  )->a( n = `class` v = `sapUiTinyMarginEnd`
              )->tag( `DatePicker`
                  )->a( n = `value`         v = client->_bind( mv_date_to )
                  )->a( n = `valueFormat`   v = `yyyyMMdd`
                  )->a( n = `displayFormat` v = `medium`
                  )->a( n = `width`         v = `12rem`
                  )->a( n = `class`         v = `sapUiSmallMarginEnd`
          )->end(
          )->tag( `Button`
              )->a( n = `text`  v = `Search`
              )->a( n = `icon`  v = `sap-icon://search`
              )->a( n = `type`  v = `Emphasized`
              )->a( n = `class` v = `sapUiSmallMarginEnd`
              )->a( n = `press` v = client->_event( `IDOC_SEARCH` )
          )->tag( `Text`
              )->a( n = `text` v = `Direction: 1 outbound, 2 inbound. Partner: the sender or the receiver.` ).

      mo_filter->set_output( client = client
                             view   = content ).

      INSERT `${DOCNUM}` INTO TABLE lt_arg.

      " the hint in a text of its own, which wraps - in the header of the
      " list it was cut on a phone
      content->tag( `Text`
          )->a( n = `text`  v = `Choose an IDoc for its status records.`
          )->a( n = `class` v = `sapUiSmallMarginTop` ).

      list = content->ele( `Table`
          )->a( n = `headerText` v = `IDocs Found`
          )->a( n = `noDataText` v = `No IDocs - choose a selection and press Search`
          )->a( n = `growing`    b = abap_true
          )->a( n = `items`      v = client->_bind( mt_row ) ).

      list->ele( `columns`
          )->ele( `Column`
              )->a( n = `width` v = `10rem`
              )->tag( `Text`
                  )->a( n = `text` v = `IDoc`
          )->end(
          )->ele( `Column`
              )->tag( `Text`
                  )->a( n = `text` v = `Status`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `10rem`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Message Type`
          )->end(
          )->ele( `Column`
              )->a( n = `minScreenWidth` v = `Desktop`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Sender`
          )->end(
          )->ele( `Column`
              )->a( n = `minScreenWidth` v = `Desktop`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Receiver`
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
                  )->a( n = `text` v = `Changed` ).

      list->ele( `items`
          )->ele( `ColumnListItem`
              )->a( n = `type`  v = `Active`
              )->a( n = `press` v = client->_event( val   = `IDOC_STATUS`
                                                    t_arg = lt_arg )
              )->ele( `cells`
                  )->tag( `ObjectIdentifier`
                      )->a( n = `title` v = `{DOCNUM}`
                      )->a( n = `text`  v = `{DIRECTION_TEXT}`
                  )->tag( `ObjectStatus`
                      )->a( n = `title` v = `{STATUS}`
                      )->a( n = `text`  v = `{STATUS_TEXT}`
                      )->a( n = `state` v = `{STATE}`
                  )->tag( `ObjectIdentifier`
                      )->a( n = `title` v = `{MESSAGE_TYPE}`
                      )->a( n = `text`  v = `{BASIC_TYPE}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{SENDER}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{RECEIVER}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{CREATED}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{CHANGED}` ).

      IF mt_status IS NOT INITIAL.
        view_status( content ).
      ENDIF.

    ENDIF.

    IF mo_parent_view IS BOUND.
      mv_view_display = abap_true.
    ELSE.
      client->view_display( view->stringify( ) ).
    ENDIF.

  ENDMETHOD.

  METHOD view_status.

    DATA list TYPE REF TO zabap2ui5_cl_ui5_view_builder.

    list = content->ele( `Panel`
        )->a( n = `headerText` v = client->_bind( mv_status_title )
        )->a( n = `class`      v = `sapUiSmallMarginTop`
        )->ele( `Table`
            )->a( n = `growing` b = abap_true
            )->a( n = `items`   v = client->_bind( mt_status ) ).

    list->ele( `columns`
        )->ele( `Column`
            )->a( n = `width` v = `11rem`
            )->tag( `Text`
                )->a( n = `text` v = `Created`
        )->end(
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text` v = `Status`
        )->end(
        )->ele( `Column`
            )->a( n = `minScreenWidth` v = `Tablet`
            )->a( n = `demandPopin`    b = abap_true
            )->tag( `Text`
                )->a( n = `text` v = `Message`
        )->end(
        )->ele( `Column`
            )->a( n = `width`          v = `8rem`
            )->a( n = `minScreenWidth` v = `Desktop`
            )->a( n = `demandPopin`    b = abap_true
            )->tag( `Text`
                )->a( n = `text` v = `User`
        )->end(
        )->ele( `Column`
            )->a( n = `width`          v = `14rem`
            )->a( n = `minScreenWidth` v = `Desktop`
            )->a( n = `demandPopin`    b = abap_true
            )->tag( `Text`
                )->a( n = `text` v = `Program`
        )->end(
        )->ele( `Column`
            )->a( n = `width`          v = `10rem`
            )->a( n = `minScreenWidth` v = `Desktop`
            )->a( n = `demandPopin`    b = abap_true
            )->tag( `Text`
                )->a( n = `text` v = `Segment` ).

    list->ele( `items`
        )->ele( `ColumnListItem`
            )->ele( `cells`
                )->tag( `Text`
                    )->a( n = `text` v = `{CREATED}`
                )->tag( `ObjectStatus`
                    )->a( n = `title` v = `{STATUS}`
                    )->a( n = `text`  v = `{STATUS_TEXT}`
                    )->a( n = `state` v = `{STATE}`
                )->tag( `ObjectIdentifier`
                    )->a( n = `title` v = `{TEXT}`
                    )->a( n = `text`  v = `{MESSAGE}`
                )->tag( `Text`
                    )->a( n = `text` v = `{USER}`
                )->tag( `Text`
                    )->a( n = `text` v = `{PROGRAM}`
                )->tag( `Text`
                    )->a( n = `text` v = `{SEGMENT}` ).

  ENDMETHOD.

ENDCLASS.
