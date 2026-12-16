"! The start page of the basis tools: one tile per tool - display a table
"! (z2ui5_cl_asc_app_select), maintain one (z2ui5_cl_asc_app_maint), move
"! tables to another system (z2ui5_cl_asc_app_transfer), record all entries
"! of tables on a transport request (z2ui5_cl_asc_app_mass_tr), the application
"! log, transports of copies, background jobs, change documents, number
"! ranges, lock entries, the documents of the Business Document Service
"! (z2ui5_cl_asc_app_bds), the tRFC and qRFC monitor (z2ui5_cl_asc_app_rfc),
"! IDocs (z2ui5_cl_asc_app_idoc), short dumps (z2ui5_cl_asc_app_dump) and the
"! approval inbox (z2ui5_cl_asc_app_inbox). A tile is shown only where
"! the tool runs on this system and the authorization hook lets the user
"! use it (z2ui5_cl_asc_auth=&gt;check_available( )).
CLASS zabap2ui5_cl_asc_app_start DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zabap2ui5_if_app.

    TYPES:
      BEGIN OF ty_s_tool,
        "! the event of its tile
        event    TYPE string,
        "! z2ui5_if_asc_auth=&gt;cs_action - the hook decides with it
        action   TYPE string,
        header   TYPE string,
        subtitle TYPE string,
        icon     TYPE string,
      END OF ty_s_tool.
    TYPES ty_t_tool TYPE STANDARD TABLE OF ty_s_tool WITH DEFAULT KEY.

    "! every tool, in the order of the tiles
    CLASS-METHODS get_tools
      RETURNING
        VALUE(result) TYPE ty_t_tool.

  PROTECTED SECTION.
    DATA client TYPE REF TO zabap2ui5_if_client.

    METHODS view_display.

    "! the tool of a tile event, when it is available here - empty else
    METHODS get_tool
      IMPORTING
        !event        TYPE string
      RETURNING
        VALUE(result) TYPE ty_s_tool.

  PRIVATE SECTION.
ENDCLASS.


CLASS zabap2ui5_cl_asc_app_start IMPLEMENTATION.

  METHOD get_tools.

    DATA ls_tool TYPE ty_s_tool.

    ls_tool-event    = `DISPLAY`.
    ls_tool-action   = zabap2ui5_if_asc_auth=>cs_action-table_display.
    ls_tool-header   = `Display Table`.
    ls_tool-subtitle = `Select, show and export rows`.
    ls_tool-icon     = `sap-icon://table-view`.
    INSERT ls_tool INTO TABLE result.

    ls_tool-event    = `MAINTAIN`.
    ls_tool-action   = zabap2ui5_if_asc_auth=>cs_action-table_maintain.
    ls_tool-header   = `Maintain Table`.
    ls_tool-subtitle = `Change, import and export rows`.
    ls_tool-icon     = `sap-icon://edit`.
    INSERT ls_tool INTO TABLE result.

    ls_tool-event    = `TRANSFER`.
    ls_tool-action   = zabap2ui5_if_asc_auth=>cs_action-table_export.
    ls_tool-header   = `Table Transfer`.
    ls_tool-subtitle = `Tables as a file`.
    ls_tool-icon     = `sap-icon://journey-change`.
    INSERT ls_tool INTO TABLE result.

    ls_tool-event    = `MASS_TR`.
    ls_tool-action   = zabap2ui5_if_asc_auth=>cs_action-table_transport.
    ls_tool-header   = `Mass Transport`.
    ls_tool-subtitle = `All entries of tables on a request`.
    ls_tool-icon     = `sap-icon://cargo-train`.
    INSERT ls_tool INTO TABLE result.

    ls_tool-event    = `LOG`.
    ls_tool-action   = zabap2ui5_if_asc_auth=>cs_action-log_display.
    ls_tool-header   = `Application Log`.
    ls_tool-subtitle = `Logs and their messages (SLG1)`.
    ls_tool-icon     = `sap-icon://message-information`.
    INSERT ls_tool INTO TABLE result.

    ls_tool-event    = `TOC`.
    ls_tool-action   = zabap2ui5_if_asc_auth=>cs_action-toc_display.
    ls_tool-header   = `Transport of Copies`.
    ls_tool-subtitle = `Create, release and import`.
    ls_tool-icon     = `sap-icon://shipping-status`.
    INSERT ls_tool INTO TABLE result.

    ls_tool-event    = `JOB`.
    ls_tool-action   = zabap2ui5_if_asc_auth=>cs_action-job_display.
    ls_tool-header   = `Background Jobs`.
    ls_tool-subtitle = `Jobs, their logs, schedule (SM37)`.
    ls_tool-icon     = `sap-icon://past`.
    INSERT ls_tool INTO TABLE result.

    ls_tool-event    = `CHDOC`.
    ls_tool-action   = zabap2ui5_if_asc_auth=>cs_action-chdoc_display.
    ls_tool-header   = `Change Documents`.
    ls_tool-subtitle = `Who changed what, and when`.
    ls_tool-icon     = `sap-icon://history`.
    INSERT ls_tool INTO TABLE result.

    ls_tool-event    = `NUMRANGE`.
    ls_tool-action   = zabap2ui5_if_asc_auth=>cs_action-numrange_display.
    ls_tool-header   = `Number Ranges`.
    ls_tool-subtitle = `Intervals and their levels (SNRO)`.
    ls_tool-icon     = `sap-icon://number-sign`.
    INSERT ls_tool INTO TABLE result.

    ls_tool-event    = `LOCK`.
    ls_tool-action   = zabap2ui5_if_asc_auth=>cs_action-lock_display.
    ls_tool-header   = `Lock Entries`.
    ls_tool-subtitle = `Show and delete locks (SM12)`.
    ls_tool-icon     = `sap-icon://locked`.
    INSERT ls_tool INTO TABLE result.

    ls_tool-event    = `BDS`.
    ls_tool-action   = zabap2ui5_if_asc_auth=>cs_action-bds_display.
    ls_tool-header   = `Business Documents`.
    ls_tool-subtitle = `Documents of an object (OAOR)`.
    ls_tool-icon     = `sap-icon://documents`.
    INSERT ls_tool INTO TABLE result.

    ls_tool-event    = `RFC`.
    ls_tool-action   = zabap2ui5_if_asc_auth=>cs_action-rfc_display.
    ls_tool-header   = `tRFC and qRFC`.
    ls_tool-subtitle = `Failed calls and queues (SM58)`.
    ls_tool-icon     = `sap-icon://connected`.
    INSERT ls_tool INTO TABLE result.

    ls_tool-event    = `IDOC`.
    ls_tool-action   = zabap2ui5_if_asc_auth=>cs_action-idoc_display.
    ls_tool-header   = `IDocs`.
    ls_tool-subtitle = `IDocs and their status (WE02)`.
    ls_tool-icon     = `sap-icon://email`.
    INSERT ls_tool INTO TABLE result.

    ls_tool-event    = `DUMP`.
    ls_tool-action   = zabap2ui5_if_asc_auth=>cs_action-dump_display.
    ls_tool-header   = `Short Dumps`.
    ls_tool-subtitle = `Runtime errors (ST22)`.
    ls_tool-icon     = `sap-icon://error`.
    INSERT ls_tool INTO TABLE result.

    ls_tool-event    = `INBOX`.
    ls_tool-action   = zabap2ui5_if_asc_auth=>cs_action-inbox_display.
    ls_tool-header   = `Approval Inbox`.
    ls_tool-subtitle = `Decide your work items (SBWP)`.
    ls_tool-icon     = `sap-icon://inbox`.
    INSERT ls_tool INTO TABLE result.

  ENDMETHOD.

  METHOD get_tool.

    DATA lt_tool TYPE ty_t_tool.
    DATA ls_tool TYPE ty_s_tool.

    lt_tool = get_tools( ).
    READ TABLE lt_tool INTO ls_tool WITH KEY event = event.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    " the event comes from the browser - a tile that is not shown is no way in
    IF zabap2ui5_cl_asc_auth=>check_available( ls_tool-action ) = abap_true.
      result = ls_tool.
    ENDIF.

  ENDMETHOD.

  METHOD zabap2ui5_if_app~main.

    DATA ls_tool TYPE ty_s_tool.
    DATA lo_toc TYPE REF TO zabap2ui5_cl_asc_app_toc.
    DATA lo_job TYPE REF TO zabap2ui5_cl_asc_app_job.
    DATA lo_numrange TYPE REF TO zabap2ui5_cl_asc_app_numrange.
    DATA lo_lock TYPE REF TO zabap2ui5_cl_asc_app_lock.
    DATA lo_bds TYPE REF TO zabap2ui5_cl_asc_app_bds.
    DATA lo_transfer TYPE REF TO zabap2ui5_cl_asc_app_transfer.
    DATA lo_mass_tr TYPE REF TO zabap2ui5_cl_asc_app_mass_tr.
    DATA lo_rfc TYPE REF TO zabap2ui5_cl_asc_app_rfc.
    DATA lo_idoc TYPE REF TO zabap2ui5_cl_asc_app_idoc.
    DATA lo_dump TYPE REF TO zabap2ui5_cl_asc_app_dump.
    DATA lo_inbox TYPE REF TO zabap2ui5_cl_asc_app_inbox.

    me->client = client.

    IF client->check_on_init( ) = abap_true OR client->check_on_navigated( ) = abap_true.
      view_display( ).
      RETURN.
    ENDIF.

    IF client->get_event( ) = `BACK`.
      client->nav_app_leave( ).
      RETURN.
    ENDIF.

    ls_tool = get_tool( client->get_event( ) ).
    IF ls_tool IS INITIAL.
      RETURN.
    ENDIF.

    " one branch per tile: static references follow a namespace rename - a
    " literal class name would not
    CASE ls_tool-event.

      WHEN `DISPLAY`.
        client->nav_app_call( zabap2ui5_cl_asc_app_select=>factory( ) ).

      WHEN `MAINTAIN`.
        client->nav_app_call( zabap2ui5_cl_asc_app_maint=>factory( `` ) ).

      WHEN `TRANSFER`.
        CREATE OBJECT lo_transfer.
        client->nav_app_call( lo_transfer ).

      WHEN `MASS_TR`.
        CREATE OBJECT lo_mass_tr.
        client->nav_app_call( lo_mass_tr ).

      WHEN `LOG`.
        client->nav_app_call( zabap2ui5_cl_asc_app_log=>factory( ) ).

      WHEN `TOC`.
        CREATE OBJECT lo_toc.
        client->nav_app_call( lo_toc ).

      WHEN `JOB`.
        CREATE OBJECT lo_job.
        client->nav_app_call( lo_job ).

      WHEN `CHDOC`.
        client->nav_app_call( zabap2ui5_cl_asc_app_chdoc=>factory( ) ).

      WHEN `NUMRANGE`.
        CREATE OBJECT lo_numrange.
        client->nav_app_call( lo_numrange ).

      WHEN `LOCK`.
        CREATE OBJECT lo_lock.
        client->nav_app_call( lo_lock ).

      WHEN `BDS`.
        CREATE OBJECT lo_bds.
        client->nav_app_call( lo_bds ).

      WHEN `RFC`.
        CREATE OBJECT lo_rfc.
        client->nav_app_call( lo_rfc ).

      WHEN `IDOC`.
        CREATE OBJECT lo_idoc.
        client->nav_app_call( lo_idoc ).

      WHEN `DUMP`.
        CREATE OBJECT lo_dump.
        client->nav_app_call( lo_dump ).

      WHEN `INBOX`.
        CREATE OBJECT lo_inbox.
        client->nav_app_call( lo_inbox ).

    ENDCASE.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA page TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA tiles TYPE REF TO zabap2ui5_cl_ui5_view_builder.
    DATA lt_tool TYPE ty_t_tool.
    DATA ls_tool TYPE ty_s_tool.

    view = zabap2ui5_cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `xmlns:core`   v = `sap.ui.core`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%` ).

    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `Basis Tools`
            )->a( n = `navButtonPress` v = client->_event( `BACK` )
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).

    page->ele( `headerContent`
        )->tag( `Link`
            )->a( n = `text`   v = `Project on GitHub`
            )->a( n = `target` v = `_blank`
            )->a( n = `href`   v = `https://github.com/abap2UI5-addons/app-basis-tools` ).

    tiles = page->ele( `HBox`
        )->a( n = `wrap` v = `Wrap` ).

    lt_tool = get_tools( ).
    LOOP AT lt_tool INTO ls_tool.
      IF zabap2ui5_cl_asc_auth=>check_available( ls_tool-action ) = abap_false.
        CONTINUE.
      ENDIF.
      " The icon stands under the subtitle, not as the tile's headerImage:
      " that one floats beside the title without a gap, so a title that
      " fills its line ("tRFC and qRFC") ran into the icon. The title has
      " the whole width of the tile now and wraps
      tiles->ele( `GenericTile`
          )->a( n = `class`  v = `sapUiTinyMarginBegin sapUiTinyMarginTop`
          )->a( n = `header` t = ls_tool-header
          )->a( n = `press`  v = client->_event( ls_tool-event )
          )->ele( `TileContent`
              )->ele( `VBox`
                  )->tag( `Text`
                      )->a( n = `text`     t = ls_tool-subtitle
                      )->a( n = `maxLines` v = `2`
                  )->tag( n = `Icon` ns = `core`
                      )->a( n = `src`   v = ls_tool-icon
                      )->a( n = `size`  v = `2rem`
                      )->a( n = `class` v = `sapUiTinyMarginTop` ).
    ENDLOOP.

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
