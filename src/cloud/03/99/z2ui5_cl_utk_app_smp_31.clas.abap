"! Sample: z2ui5_cl_utk_pop_log - Application Log
CLASS z2ui5_cl_utk_app_smp_31 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES z2ui5_if_app.

    DATA mv_object    TYPE string.
    DATA mv_subobject TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO z2ui5_if_client.

    METHODS view_display.
    METHODS on_event.
    METHODS on_navigation.

  PRIVATE SECTION.
ENDCLASS.


CLASS z2ui5_cl_utk_app_smp_31 IMPLEMENTATION.

  METHOD z2ui5_if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      mv_object = `BCT1`.
      view_display( ).
      RETURN.
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
      " true only on the way back from the popup - not on the first start
      " or on a restore, where get_app_prev( ) is no popup
      IF client->check_on_nav_back( ) IS NOT INITIAL.
        on_navigation( ).
      ENDIF.
      RETURN.
    ENDIF.

    on_event( ).

  ENDMETHOD.


  METHOD on_event.

    CASE client->get( )-event.
      WHEN `POPUP`.
        client->nav_app_call( z2ui5_cl_utk_pop_log=>factory( i_object    = mv_object
                                                             i_subobject = mv_subobject ) ).
      WHEN `POPUP_MSG`.
        " messages the app has at hand - no stored log needed
        client->nav_app_call( z2ui5_cl_utk_pop_log=>factory_by_msg( VALUE #(
            ( type = `E` text = `Material 4711 is locked by user MILLER` )
            ( type = `W` text = `Price is older than 30 days` )
            ( type = `S` text = `12 items checked` )
            ( type = `I` text = `Delivery date moved to next Monday` ) ) ) ).
    ENDCASE.

  ENDMETHOD.


  METHOD on_navigation.

    DATA popup TYPE REF TO z2ui5_cl_utk_pop_log.

    popup ?= client->get_app_prev( ).
    IF popup->check_confirmed( ) = abap_false.
      client->message_toast_display( `Cancelled` ).
      RETURN.
    ENDIF.
    client->message_toast_display( `Log closed` ).

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA page TYPE REF TO z2ui5_cl_ui5_view_builder.

    view = z2ui5_cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%` ).

    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Popup Application Log`
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( )
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).

    page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin`
        )->tag( `Label`
            )->a( n = `text` v = `Log object (SLG0)`
        )->tag( `Input`
            )->a( n = `value` v = client->_bind( mv_object )
            )->a( n = `width` v = `20rem`
        )->tag( `Label`
            )->a( n = `text` v = `Subobject`
        )->tag( `Input`
            )->a( n = `value` v = client->_bind( mv_subobject )
            )->a( n = `width` v = `20rem`
        )->tag( `Button`
            )->a( n = `text`  v = `Open Popup...`
            )->a( n = `press` v = client->_event( `POPUP` )
        )->tag( `Button`
            )->a( n = `text`  v = `Messages of the App...`
            )->a( n = `press` v = client->_event( `POPUP_MSG` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
