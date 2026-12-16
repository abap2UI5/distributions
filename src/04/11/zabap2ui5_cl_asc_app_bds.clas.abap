"! Business documents - what transaction OAOR shows in SAP GUI: the documents
"! the Business Document Service keeps for an object of a BDS class (class
"! name, class type, object key). A document chosen is shown below the list
"! when it is an image and downloaded otherwise; the selected ones can be
"! deleted. Without an object key the objects of the class that have
"! documents are listed to choose from. Standard ABAP only - the BDS
"! (CL_BDS_DOCUMENT_SET) is not released for ABAP Cloud.
"!
"! Every access goes through the bds_* methods of ui-toolkit's
"! z2ui5_cl_utk_util_context (vendored from abap-util), which take a document
"! id only as a document of the object named - a id from the browser cannot
"! reach another one.
"!
"! Start with ?app_start=z2ui5_cl_asc_app_bds (start parameters classname,
"! classtype and object_key preset the selection), or nav_app_call(
"! factory( ) ). Embedded like z2ui5_cl_asc_app_maint (mo_parent_view,
"! mv_view_display).
CLASS zabap2ui5_cl_asc_app_bds DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zabap2ui5_if_app.

    TYPES:
      BEGIN OF ty_s_doc,
        selkz       TYPE abap_bool,
        doc_id      TYPE string,
        file_name   TYPE string,
        description TYPE string,
        mime_type   TYPE string,
        "! what the list shows as the type: the file extension, the MIME type
        "! where there is none
        type        TYPE string,
        size        TYPE string,
        created_by  TYPE string,
        created_at  TYPE string,
        changed_by  TYPE string,
        changed_at  TYPE string,
      END OF ty_s_doc.
    TYPES ty_t_doc TYPE STANDARD TABLE OF ty_s_doc WITH DEFAULT KEY.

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

    "! the BDS class, e.g. /ABC/SIGNATURE
    DATA mv_classname   TYPE string.
    "! OT (other objects), BO (business object) or CL (class)
    DATA mv_classtype   TYPE string VALUE `OT`.
    "! the key of the object, e.g. a document number
    DATA mv_object_key  TYPE string.
    DATA mt_doc         TYPE ty_t_doc.
    "! the objects of the class that have documents - when no key was given
    DATA mt_key         TYPE ty_t_suggestion.
    DATA mt_classes     TYPE ty_t_suggestion.
    "! the image shown below the list, as a data URL
    DATA mv_preview_src  TYPE string.
    DATA mv_preview_name TYPE string.

    "! the tool, its selection preset - with a class and an object key it
    "! lists the documents at once
    CLASS-METHODS factory
      IMPORTING
        i_classname   TYPE clike OPTIONAL
        i_classtype   TYPE clike DEFAULT `OT`
        i_object_key  TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO zabap2ui5_cl_asc_app_bds.

    "! the rows of the list from the documents of the BDS, newest first
    CLASS-METHODS to_rows
      IMPORTING
        docs          TYPE zabap2ui5_cl_utk_util_context=>ty_t_bds
      RETURNING
        VALUE(result) TYPE ty_t_doc.

    "! abap_true for a MIME type the browser shows as an image
    CLASS-METHODS check_image
      IMPORTING
        mime_type     TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! A KPro time stamp as it is stored (YYYYMMDDhhmmss, UTC) as the date
    "! and time the other tools show: `yyyy-mm-dd hh:mm:ss`. Anything else
    "! comes back as it is.
    CLASS-METHODS stamp_text
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! a size in bytes as it is read: 512 B, 1.5 KB, 2.3 MB
    CLASS-METHODS size_text
      IMPORTING
        val           TYPE i
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.
    CONSTANTS mc_max_keys TYPE i VALUE 500.

    DATA client TYPE REF TO zabap2ui5_if_client.
    DATA check_initialized TYPE abap_bool.
    DATA mv_check_authorized TYPE abap_bool.
    DATA mv_check_cloud TYPE abap_bool.
    "! the documents asked to delete in the confirmation popup
    DATA mt_delete_id TYPE string_table.

    METHODS on_init.
    METHODS on_event.
    METHODS on_navigated.
    METHODS on_search.
    METHODS on_open
      IMPORTING
        doc_id TYPE string.
    METHODS on_delete_ask.
    METHODS on_delete.
    METHODS load_classes.
    METHODS view_display.

  PRIVATE SECTION.
ENDCLASS.


CLASS zabap2ui5_cl_asc_app_bds IMPLEMENTATION.

  METHOD factory.

    CREATE OBJECT result.
    result->mv_classname  = to_upper( i_classname ).
    result->mv_classtype  = to_upper( i_classtype ).
    result->mv_object_key = i_object_key.

  ENDMETHOD.

  METHOD to_rows.

    DATA ls_doc TYPE zabap2ui5_cl_utk_util_context=>ty_s_bds.
    DATA ls_row TYPE ty_s_doc.

    LOOP AT docs INTO ls_doc.
      CLEAR ls_row.
      ls_row-doc_id      = ls_doc-doc_id.
      ls_row-file_name   = ls_doc-file_name.
      ls_row-description = ls_doc-description.
      ls_row-mime_type   = ls_doc-mime_type.
      " a MIME type runs to sixty characters and more (the Office formats) -
      " the extension says the same in four; the MIME type is the tooltip
      ls_row-type        = to_upper( condense( ls_doc-file_ext ) ).
      IF ls_row-type IS INITIAL.
        ls_row-type = ls_doc-mime_type.
      ENDIF.
      ls_row-size        = size_text( ls_doc-size ).
      ls_row-created_by  = ls_doc-created_by.
      ls_row-created_at  = stamp_text( ls_doc-created_at ).
      ls_row-changed_by  = ls_doc-changed_by.
      ls_row-changed_at  = stamp_text( ls_doc-changed_at ).
      INSERT ls_row INTO TABLE result.
    ENDLOOP.
    SORT result BY created_at DESCENDING file_name.

  ENDMETHOD.

  METHOD stamp_text.

    DATA lv_stamp TYPE string.
    DATA lv_date TYPE d.
    DATA lv_time TYPE t.

    lv_stamp = val.
    CONDENSE lv_stamp.
    result = lv_stamp.
    IF strlen( lv_stamp ) <> 14 OR lv_stamp CN `0123456789`.
      RETURN.
    ENDIF.
    lv_date = lv_stamp(8).
    lv_time = lv_stamp+8(6).
    IF lv_date IS INITIAL.
      CLEAR result.
      RETURN.
    ENDIF.
    result = zabap2ui5_cl_asc_sel=>date_time_text( date = lv_date
                                               time = lv_time ).

  ENDMETHOD.

  METHOD check_image.

    DATA lv_mime TYPE string.

    lv_mime = to_lower( condense( mime_type ) ).
    result = boolc( lv_mime CP `image/*` ).

  ENDMETHOD.

  METHOD size_text.

    DATA lv_value TYPE decfloat34.

    IF val < 1024.
      result = |{ val } B|.
    ELSEIF val < 1048576.
      lv_value = val / 1024.
      result = |{ lv_value DECIMALS = 1 } KB|.
    ELSE.
      lv_value = val / 1048576.
      result = |{ lv_value DECIMALS = 1 } MB|.
    ENDIF.

  ENDMETHOD.

  METHOD zabap2ui5_if_app~main.

    DATA lx_error TYPE REF TO cx_root.

    me->client = client.

    TRY.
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
      mv_check_authorized = zabap2ui5_cl_asc_auth=>check( zabap2ui5_if_asc_auth=>cs_action-bds_display ).
    ENDIF.

    IF mo_parent_view IS NOT BOUND AND mv_classname IS INITIAL.
      mv_classname  = to_upper( client->get_start_param( `classname` ) ).
      mv_object_key = client->get_start_param( `object_key` ).
      IF client->get_start_param( `classtype` ) IS NOT INITIAL.
        mv_classtype = to_upper( client->get_start_param( `classtype` ) ).
      ENDIF.
    ENDIF.

    IF mv_check_authorized = abap_true.
      load_classes( ).
      IF mv_classname IS NOT INITIAL.
        on_search( ).
      ENDIF.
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

      WHEN `BDS_SEARCH`.
        CLEAR mt_key.
        on_search( ).
        view_display( ).

      WHEN `BDS_KEY`.
        mv_object_key = client->get_event_arg( ).
        CLEAR mt_key.
        on_search( ).
        view_display( ).

      WHEN `BDS_OPEN`.
        on_open( client->get_event_arg( ) ).
        view_display( ).

      WHEN `BDS_DELETE`.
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

    IF lo_confirm IS BOUND AND mt_delete_id IS NOT INITIAL.
      IF lo_confirm->check_confirmed( ) = abap_true.
        on_delete( ).
      ENDIF.
      CLEAR mt_delete_id.
    ENDIF.

    view_display( ).

  ENDMETHOD.

  METHOD on_search.

    DATA lt_key TYPE string_table.
    DATA lv_key TYPE string.
    DATA ls_key TYPE ty_s_suggestion.

    CLEAR: mt_doc, mv_preview_src, mv_preview_name.
    mv_classname  = to_upper( condense( mv_classname ) ).
    mv_classtype  = to_upper( condense( mv_classtype ) ).
    mv_object_key = condense( mv_object_key ).

    IF mv_classname IS INITIAL.
      client->message_toast_display( `Enter the BDS class` ).
      RETURN.
    ENDIF.
    IF zabap2ui5_cl_asc_auth=>check( action = zabap2ui5_if_asc_auth=>cs_action-bds_display
                                 object = mv_classname ) = abap_false.
      client->message_box_display( text = |You are not authorized to display the documents of { mv_classname }.|
                                   type = `error` ).
      RETURN.
    ENDIF.

    " without a key: the objects of the class that have documents
    " - one more than is shown: only then are there more
    IF mv_object_key IS INITIAL.
      lt_key = zabap2ui5_cl_utk_util_context=>bds_list_keys( classname = mv_classname
                                                         classtype = mv_classtype
                                                         max_rows  = mc_max_keys + 1 ).
      CLEAR mt_key.
      LOOP AT lt_key INTO lv_key TO mc_max_keys.
        CLEAR ls_key.
        ls_key-value = lv_key.
        INSERT ls_key INTO TABLE mt_key.
      ENDLOOP.
      IF mt_key IS INITIAL.
        client->message_toast_display( |No object of { mv_classname } has documents| ).
      ELSEIF lines( lt_key ) > mc_max_keys.
        client->message_toast_display( |Only the first { mc_max_keys } objects are shown - enter an object key| ).
      ENDIF.
      RETURN.
    ENDIF.

    mt_doc = to_rows( zabap2ui5_cl_utk_util_context=>bds_list( classname  = mv_classname
                                                           classtype  = mv_classtype
                                                           object_key = mv_object_key ) ).
    IF mt_doc IS INITIAL.
      client->message_toast_display( `The object has no documents` ).
    ENDIF.

  ENDMETHOD.

  METHOD on_open.

    DATA ls_doc TYPE ty_s_doc.
    DATA lv_content TYPE xstring.
    DATA lv_url TYPE string.
    DATA lt_arg TYPE string_table.
    DATA lv_mime TYPE string.

    READ TABLE mt_doc INTO ls_doc WITH KEY doc_id = doc_id.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    lv_content = zabap2ui5_cl_utk_util_context=>bds_read( classname  = mv_classname
                                                      classtype  = mv_classtype
                                                      object_key = mv_object_key
                                                      doc_id     = ls_doc-doc_id ).
    lv_mime = ls_doc-mime_type.
    IF lv_mime IS INITIAL.
      lv_mime = `application/octet-stream`.
    ENDIF.
    lv_url = |data:{ lv_mime };base64,{ zabap2ui5_cl_utk_util_context=>conv_encode_x_base64( lv_content ) }|.

    IF check_image( lv_mime ) = abap_true.
      mv_preview_src  = lv_url.
      mv_preview_name = ls_doc-file_name.
      RETURN.
    ENDIF.

    CLEAR: mv_preview_src, mv_preview_name.
    INSERT lv_url INTO TABLE lt_arg.
    INSERT ls_doc-file_name INTO TABLE lt_arg.
    client->follow_up_action( val   = zabap2ui5_if_client=>cs_event-download_b64_file
                              t_arg = lt_arg ).

  ENDMETHOD.

  METHOD on_delete_ask.

    DATA ls_doc TYPE ty_s_doc.

    IF zabap2ui5_cl_asc_auth=>check( action = zabap2ui5_if_asc_auth=>cs_action-bds_delete
                                 object = mv_classname ) = abap_false.
      client->message_box_display( text = |You are not authorized to delete documents of { mv_classname }.|
                                   type = `error` ).
      RETURN.
    ENDIF.

    CLEAR mt_delete_id.
    LOOP AT mt_doc INTO ls_doc WHERE selkz = abap_true.
      INSERT ls_doc-doc_id INTO TABLE mt_delete_id.
    ENDLOOP.
    IF mt_delete_id IS INITIAL.
      client->message_toast_display( `No documents selected` ).
      RETURN.
    ENDIF.

    client->nav_app_call( zabap2ui5_cl_utk_pop_confirm=>factory(
        i_question_text       = |Delete { lines( mt_delete_id ) } documents of { mv_classname } { mv_object_key }? They cannot be restored.|
        i_title               = `Delete Documents`
        i_icon                = `sap-icon://warning`
        i_button_text_confirm = `Delete`
        i_button_text_cancel  = `Cancel` ) ).

  ENDMETHOD.

  METHOD on_delete.

    DATA lv_id TYPE string.
    DATA lv_count TYPE i.

    " asked again: the decision may differ for the object at the time of the
    " deletion, and the event that led here came from the browser
    IF zabap2ui5_cl_asc_auth=>check( action = zabap2ui5_if_asc_auth=>cs_action-bds_delete
                                 object = mv_classname ) = abap_false.
      RETURN.
    ENDIF.

    LOOP AT mt_delete_id INTO lv_id.
      zabap2ui5_cl_utk_util_context=>bds_delete( classname  = mv_classname
                                             classtype  = mv_classtype
                                             object_key = mv_object_key
                                             doc_id     = lv_id ).
      lv_count = lv_count + 1.
    ENDLOOP.

    client->message_toast_display( |{ lv_count } documents deleted| ).
    on_search( ).

  ENDMETHOD.

  METHOD load_classes.

    DATA lt_class TYPE zabap2ui5_cl_utk_util_context=>ty_t_bds_class.
    DATA ls_class TYPE zabap2ui5_cl_utk_util_context=>ty_s_bds_class.
    DATA ls_sugg TYPE ty_s_suggestion.

    CLEAR mt_classes.
    TRY.
        lt_class = zabap2ui5_cl_utk_util_context=>bds_list_classes( ).
      CATCH cx_root ##NO_HANDLER.
        " no value help - the class can still be typed
        RETURN.
    ENDTRY.

    LOOP AT lt_class INTO ls_class.
      CLEAR ls_sugg.
      ls_sugg-value = ls_class-classname.
      ls_sugg-descr = ls_class-classtype.
      INSERT ls_sugg INTO TABLE mt_classes.
    ENDLOOP.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA page TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA content TYPE REF TO zabap2ui5_cl_ui5_view_builder.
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
              )->a( n = `title`          v = `Business Documents`
              )->a( n = `navButtonPress` v = client->_event( `BACK` )
              )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).
    ENDIF.

    content = page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin` ).

    IF mv_check_cloud = abap_true.
      content->tag( `MessageStrip`
          )->a( n = `text`     v = `The Business Document Service is not available on ABAP Cloud.`
          )->a( n = `type`     v = `Warning`
          )->a( n = `showIcon` b = abap_true ).
    ELSEIF mv_check_authorized = abap_false.
      content->tag( `MessageStrip`
          )->a( n = `text`     v = `You are not authorized to display business documents (transaction OAOR).`
          )->a( n = `type`     v = `Error`
          )->a( n = `showIcon` b = abap_true ).
    ELSE.

      content->ele( `HBox`
          )->a( n = `wrap`       v = `Wrap`
          )->a( n = `alignItems` v = `End`
          )->ele( `VBox`
              )->a( n = `class` v = `sapUiSmallMarginEnd`
              )->tag( `Label`
                  )->a( n = `text`     v = `Class Name`
                  )->a( n = `required` b = abap_true
              )->ele( `Input`
                  )->a( n = `value`           v = client->_bind( mv_classname )
                  )->a( n = `placeholder`     v = `e.g. SOFFICEINTEGRATION`
                  )->a( n = `width`           v = `18rem`
                  )->a( n = `submit`          v = client->_event( `BDS_SEARCH` )
                  )->a( n = `showSuggestion`  b = abap_true
                  )->a( n = `suggestionItems` v = client->_bind( mt_classes )
                  )->ele( `suggestionItems`
                      )->tag( `SuggestionItem`
                          )->a( n = `key`         v = `{VALUE}`
                          )->a( n = `text`        v = `{VALUE}`
                          )->a( n = `description` v = `{DESCR}`
                  )->end(
              )->end(
          )->end(
          )->ele( `VBox`
              )->a( n = `class` v = `sapUiSmallMarginEnd`
              )->tag( `Label`
                  )->a( n = `text` v = `Class Type`
              )->tag( `Input`
                  )->a( n = `value`       v = client->_bind( mv_classtype )
                  )->a( n = `placeholder` v = `OT, BO or CL`
                  )->a( n = `width`       v = `6rem`
                  )->a( n = `submit`      v = client->_event( `BDS_SEARCH` )
          )->end(
          )->ele( `VBox`
              )->a( n = `class` v = `sapUiSmallMarginEnd`
              )->tag( `Label`
                  )->a( n = `text` v = `Object Key`
              )->tag( `Input`
                  )->a( n = `value`       v = client->_bind( mv_object_key )
                  )->a( n = `placeholder` v = `empty: list the objects`
                  )->a( n = `width`       v = `18rem`
                  )->a( n = `submit`      v = client->_event( `BDS_SEARCH` )
          )->end(
          )->tag( `Button`
              )->a( n = `text`  v = `Search`
              )->a( n = `icon`  v = `sap-icon://search`
              )->a( n = `type`  v = `Emphasized`
              )->a( n = `press` v = client->_event( `BDS_SEARCH` ) ).

      IF mt_key IS NOT INITIAL.
        " the hint in a text of its own, which wraps - in the header of the
        " list it was cut on a phone
        content->tag( `Text`
            )->a( n = `text`  v = `Choose an object for its documents.`
            )->a( n = `class` v = `sapUiSmallMarginTop` ).

        content->ele( `List`
            )->a( n = `headerText` v = `Objects with Documents`
            )->a( n = `growing`    b = abap_true
            )->a( n = `class`      v = `sapUiTinyMarginTop`
            )->a( n = `items`      v = client->_bind( mt_key )
            )->tag( `StandardListItem`
                )->a( n = `title` v = `{VALUE}`
                )->a( n = `type`  v = `Active`
                )->a( n = `press` v = client->_event( val = `BDS_KEY`
                                                      arg = `${VALUE}` ) ).
      ENDIF.

      list = content->ele( `Table`
          )->a( n = `headerText` v = `Documents`
          )->a( n = `noDataText` v = `No documents - enter a class and an object key and press Search`
          )->a( n = `mode`       v = `MultiSelect`
          )->a( n = `growing`    b = abap_true
          )->a( n = `class`      v = `sapUiSmallMarginTop`
          )->a( n = `items`      v = client->_bind( mt_doc ) ).

      list->ele( `headerToolbar`
          )->ele( `OverflowToolbar`
              )->tag( `Title`
                  )->a( n = `text` v = `Documents`
              )->tag( `ToolbarSpacer`
              )->tag( `Button`
                  )->a( n = `text`  v = `Delete`
                  )->a( n = `icon`  v = `sap-icon://delete`
                  )->a( n = `press` v = client->_event( `BDS_DELETE` ) ).

      list->ele( `columns`
          )->ele( `Column`
              )->tag( `Text`
                  )->a( n = `text` v = `File`
          )->end(
          )->ele( `Column`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Description`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `6rem`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Type`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `7rem`
              )->a( n = `hAlign`         v = `End`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Size`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `8rem`
              )->a( n = `minScreenWidth` v = `Desktop`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Created By`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `11rem`
              )->a( n = `minScreenWidth` v = `Desktop`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Created At (UTC)`
          )->end(
          )->ele( `Column`
              )->a( n = `width` v = `7rem`
              )->tag( `Text`
                  )->a( n = `text` v = `` ).

      list->ele( `items`
          )->ele( `ColumnListItem`
              )->a( n = `selected` v = `{SELKZ}`
              )->ele( `cells`
                  )->tag( `Text`
                      )->a( n = `text` v = `{FILE_NAME}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{DESCRIPTION}`
                  )->tag( `Text`
                      )->a( n = `text`    v = `{TYPE}`
                      )->a( n = `tooltip` v = `{MIME_TYPE}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{SIZE}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{CREATED_BY}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{CREATED_AT}`
                  )->tag( `Button`
                      )->a( n = `text`    v = `Open`
                      )->a( n = `icon`    v = `sap-icon://show`
                      )->a( n = `tooltip` v = `Show an image, download any other file`
                      )->a( n = `press`   v = client->_event( val = `BDS_OPEN`
                                                              arg = `${DOC_ID}` ) ).

      IF mv_preview_src IS NOT INITIAL.
        content->tag( `Title`
            )->a( n = `text`  v = client->_bind( mv_preview_name )
            )->a( n = `class` v = `sapUiMediumMarginTop sapUiSmallMarginBottom` ).
        content->tag( `Image`
            )->a( n = `src`   v = client->_bind( mv_preview_src )
            )->a( n = `width` v = `100%`
            )->a( n = `densityAware` b = abap_false ).
      ENDIF.

    ENDIF.

    IF mo_parent_view IS BOUND.
      mv_view_display = abap_true.
    ELSE.
      client->view_display( view->stringify( ) ).
    ENDIF.

  ENDMETHOD.

ENDCLASS.
