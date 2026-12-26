"! Change documents - what RSSCD100 shows in SAP GUI: the changes of an
"! object of a change document object class in a time span, newest first -
"! who changed which field of which table, with the old and the new value.
"! Read-only; Standard ABAP and ABAP Cloud (changdoc_read calls the
"! function module CHANGEDOCUMENT_READ on Standard ABAP and
"! CL_CHDO_READ_TOOLS on ABAP Cloud).
"!
"! Start with ?app_start=z2ui5_cl_asc_app_chdoc (start parameters
"! objectclass and objectid preset the selection), or nav_app_call(
"! factory( ) ). Embedded like z2ui5_cl_asc_app_maint (mo_parent_view,
"! mv_view_display).
CLASS zabap2ui5_cl_asc_app_chdoc DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zabap2ui5_if_app.

    "! the embedding: set by the app, the embedder displays its view again
    "! and clears it
    DATA mv_view_display TYPE abap_bool. " abap2ui5lint-disable-line unbound-public-attribute -- the embedding contract: read by an embedder
    "! the embedding: the node this app renders into - set by the embedder
    "! before every main( ); unbound, the app displays a view of its own
    DATA mo_parent_view TYPE REF TO zabap2ui5_cl_ui5_view_builder. " abap2ui5lint-disable-line nonserializable-attribute -- set by the embedder each roundtrip

    "! the change document object class (SCDO), e.g. MATERIAL
    DATA mv_objectclass TYPE string.
    "! the object, e.g. a material number - as the class keys it
    DATA mv_objectid    TYPE string.
    "! the time span, as the DatePicker writes it (yyyyMMdd)
    DATA mv_date_from   TYPE string.
    DATA mv_date_to     TYPE string.
    DATA mt_row         TYPE zabap2ui5_cl_utk_util_context=>ty_t_changdoc.

    "! the tool, its selection preset with an object class and an object
    CLASS-METHODS factory
      IMPORTING
        i_objectclass TYPE clike OPTIONAL
        i_objectid    TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO zabap2ui5_cl_asc_app_chdoc.

    "! the changes newest first, at most max_rows; more: there were more
    CLASS-METHODS sort_rows
      IMPORTING
        max_rows TYPE i DEFAULT 1000
      EXPORTING
        more     TYPE abap_bool
      CHANGING
        rows     TYPE zabap2ui5_cl_utk_util_context=>ty_t_changdoc.

  PROTECTED SECTION.
    CONSTANTS mc_max_rows TYPE i VALUE 1000.

    DATA client TYPE REF TO zabap2ui5_if_client.
    DATA check_initialized TYPE abap_bool.
    DATA mv_check_authorized TYPE abap_bool.

    METHODS on_init.
    METHODS on_event.
    METHODS on_search.
    METHODS view_display.

  PRIVATE SECTION.
ENDCLASS.


CLASS zabap2ui5_cl_asc_app_chdoc IMPLEMENTATION.

  METHOD factory.

    CREATE OBJECT result.
    result->mv_objectclass = to_upper( i_objectclass ).
    result->mv_objectid    = i_objectid.

  ENDMETHOD.

  METHOD sort_rows.

    DATA lv_from TYPE i.

    more = abap_false.
    SORT rows BY udate DESCENDING utime DESCENDING changenr DESCENDING tabname fieldname.
    IF max_rows > 0 AND lines( rows ) > max_rows.
      lv_from = max_rows + 1.
      DELETE rows FROM lv_from.
      more = abap_true.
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

    DATA lv_from TYPE d.

    mv_check_authorized = zabap2ui5_cl_asc_auth=>check( zabap2ui5_if_asc_auth=>cs_action-chdoc_display ).

    IF mo_parent_view IS NOT BOUND AND mv_objectclass IS INITIAL.
      mv_objectclass = to_upper( client->get_start_param( `objectclass` ) ).
      mv_objectid    = client->get_start_param( `objectid` ).
    ENDIF.

    " the last month
    lv_from = zabap2ui5_cl_utk_util_context=>sy_get( )-datum - 30.
    mv_date_from = lv_from.
    mv_date_to   = zabap2ui5_cl_utk_util_context=>sy_get( )-datum.

    IF mv_check_authorized = abap_true AND mv_objectclass IS NOT INITIAL AND mv_objectid IS NOT INITIAL.
      on_search( ).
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

      WHEN `CHDOC_SEARCH`.
        on_search( ).
        view_display( ).

      WHEN `BACK`.
        client->nav_app_leave( ).

    ENDCASE.

  ENDMETHOD.

  METHOD on_search.

    DATA lv_from TYPE d.
    DATA lv_to TYPE d.
    DATA lv_more TYPE abap_bool.

    CLEAR mt_row.
    mv_objectclass = to_upper( condense( mv_objectclass ) ).
    IF mv_objectclass IS INITIAL.
      client->message_toast_display( `Enter the object class` ).
      RETURN.
    ENDIF.
    IF zabap2ui5_cl_asc_auth=>check( action = zabap2ui5_if_asc_auth=>cs_action-chdoc_display
                                 object = mv_objectclass ) = abap_false.
      client->message_box_display( text = |You are not authorized to display the change documents of { mv_objectclass }.|
                                   type = `error` ).
      RETURN.
    ENDIF.

    lv_from = zabap2ui5_cl_asc_sel=>date( mv_date_from ).
    IF lv_from IS INITIAL.
      lv_from = '19000101'.
    ENDIF.
    lv_to = zabap2ui5_cl_asc_sel=>date( mv_date_to ).
    IF lv_to IS INITIAL.
      lv_to = '99991231'.
    ENDIF.

    mt_row = zabap2ui5_cl_utk_util_context=>changdoc_read( objectclass = mv_objectclass
                                                       objectid    = mv_objectid
                                                       date_from   = lv_from
                                                       date_to     = lv_to ).
    sort_rows( EXPORTING max_rows = mc_max_rows
               IMPORTING more     = lv_more
               CHANGING  rows     = mt_row ).
    IF lv_more = abap_true.
      client->message_toast_display( |Only the newest { mc_max_rows } changes are shown| ).
    ELSEIF mt_row IS INITIAL.
      client->message_toast_display( `No changes in the time span` ).
    ENDIF.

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
              )->a( n = `title`          v = `Change Documents`
              )->a( n = `navButtonPress` v = client->_event( `BACK` )
              )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).
    ENDIF.

    content = page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin` ).

    IF mv_check_authorized = abap_false.
      content->tag( `MessageStrip`
          )->a( n = `text`     v = `You are not authorized to display change documents (transaction SCDO).`
          )->a( n = `type`     v = `Error`
          )->a( n = `showIcon` b = abap_true ).
    ELSE.

      content->ele( `HBox`
          )->a( n = `wrap`       v = `Wrap`
          )->a( n = `alignItems` v = `End`
          )->ele( `VBox`
              )->a( n = `class` v = `sapUiSmallMarginEnd`
              )->tag( `Label`
                  )->a( n = `text`     v = `Object Class`
                  )->a( n = `required` b = abap_true
              )->tag( `Input`
                  )->a( n = `value`       v = client->_bind( mv_objectclass )
                  )->a( n = `placeholder` v = `e.g. MATERIAL`
                  )->a( n = `width`       v = `12rem`
                  )->a( n = `submit`      v = client->_event( `CHDOC_SEARCH` )
          )->end(
          )->ele( `VBox`
              )->a( n = `class` v = `sapUiSmallMarginEnd`
              )->tag( `Label`
                  )->a( n = `text` v = `Object ID`
              )->tag( `Input`
                  )->a( n = `value`       v = client->_bind( mv_objectid )
                  )->a( n = `placeholder` v = `the key of the object`
                  )->a( n = `width`       v = `16rem`
                  )->a( n = `submit`      v = client->_event( `CHDOC_SEARCH` )
          )->end(
          )->ele( `VBox`
              )->a( n = `class` v = `sapUiSmallMarginEnd`
              )->tag( `Label`
                  )->a( n = `text` v = `From`
              )->tag( `DatePicker`
                  )->a( n = `value`         v = client->_bind( mv_date_from )
                  )->a( n = `valueFormat`   v = `yyyyMMdd`
                  )->a( n = `displayFormat` v = `medium`
                  )->a( n = `width`         v = `12rem`
          )->end(
          )->ele( `VBox`
              )->a( n = `class` v = `sapUiSmallMarginEnd`
              )->tag( `Label`
                  )->a( n = `text` v = `To`
              )->tag( `DatePicker`
                  )->a( n = `value`         v = client->_bind( mv_date_to )
                  )->a( n = `valueFormat`   v = `yyyyMMdd`
                  )->a( n = `displayFormat` v = `medium`
                  )->a( n = `width`         v = `12rem`
          )->end(
          )->tag( `Button`
              )->a( n = `text`  v = `Search`
              )->a( n = `icon`  v = `sap-icon://search`
              )->a( n = `type`  v = `Emphasized`
              )->a( n = `press` v = client->_event( `CHDOC_SEARCH` ) ).

      list = content->ele( `Table`
          )->a( n = `headerText` v = `Changes`
          )->a( n = `noDataText` v = `No changes - enter an object class and an object and press Search`
          )->a( n = `growing`    b = abap_true
          )->a( n = `class`      v = `sapUiSmallMarginTop`
          )->a( n = `items`      v = client->_bind( mt_row ) ).

      list->ele( `columns`
          )->ele( `Column`
              )->a( n = `width`          v = `8rem`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `User`
          )->end(
          )->ele( `Column`
              )->a( n = `width` v = `7rem`
              )->tag( `Text`
                  )->a( n = `text` v = `Date`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `6rem`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Time`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `9rem`
              )->a( n = `minScreenWidth` v = `Desktop`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Transaction`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `12rem`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Table`
          )->end(
          )->ele( `Column`
              )->tag( `Text`
                  )->a( n = `text` v = `Field`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `10rem`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `Old Value`
          )->end(
          )->ele( `Column`
              )->a( n = `width`          v = `10rem`
              )->a( n = `minScreenWidth` v = `Tablet`
              )->a( n = `demandPopin`    b = abap_true
              )->tag( `Text`
                  )->a( n = `text` v = `New Value` ).

      list->ele( `items`
          )->ele( `ColumnListItem`
              )->ele( `cells`
                  )->tag( `Text`
                      )->a( n = `text` v = `{USERNAME}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{UDATE}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{UTIME}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{TCODE}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{TABNAME}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{FIELDNAME}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{OLD_VALUE}`
                  )->tag( `Text`
                      )->a( n = `text` v = `{NEW_VALUE}` ).

    ENDIF.

    IF mo_parent_view IS BOUND.
      mv_view_display = abap_true.
    ELSE.
      client->view_display( view->stringify( ) ).
    ENDIF.

  ENDMETHOD.

ENDCLASS.
