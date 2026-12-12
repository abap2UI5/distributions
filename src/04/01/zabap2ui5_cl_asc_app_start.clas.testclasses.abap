CLASS ltcl_start DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS one_tile_per_tool FOR TESTING.
    METHODS every_tool_known_to_hook FOR TESTING.
ENDCLASS.


CLASS ltcl_start IMPLEMENTATION.

  METHOD one_tile_per_tool.

    DATA lt_tool TYPE zabap2ui5_cl_asc_app_start=>ty_t_tool.
    DATA lt_event TYPE string_table.
    DATA ls_tool TYPE zabap2ui5_cl_asc_app_start=>ty_s_tool.

    lt_tool = zabap2ui5_cl_asc_app_start=>get_tools( ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_tool )
                                        exp = 15 ).

    " every event once - the tile names its tool by it
    LOOP AT lt_tool INTO ls_tool.
      READ TABLE lt_event WITH KEY table_line = ls_tool-event TRANSPORTING NO FIELDS.
      cl_abap_unit_assert=>assert_subrc( exp = 4 ).
      INSERT ls_tool-event INTO TABLE lt_event.
    ENDLOOP.

  ENDMETHOD.

  METHOD every_tool_known_to_hook.

    DATA lt_tool TYPE zabap2ui5_cl_asc_app_start=>ty_t_tool.
    DATA ls_tool TYPE zabap2ui5_cl_asc_app_start=>ty_s_tool.
    DATA lv_known TYPE abap_bool.

    lt_tool = zabap2ui5_cl_asc_app_start=>get_tools( ).
    LOOP AT lt_tool INTO ls_tool.
      " a transaction to check, or a table tool
      lv_known = boolc( zabap2ui5_cl_asc_auth=>get_tcode( ls_tool-action ) IS NOT INITIAL
                     OR ls_tool-action = zabap2ui5_if_asc_auth=>cs_action-table_display
                     OR ls_tool-action = zabap2ui5_if_asc_auth=>cs_action-table_maintain
                     OR ls_tool-action = zabap2ui5_if_asc_auth=>cs_action-table_export ).
      cl_abap_unit_assert=>assert_true( act = lv_known
                                        msg = ls_tool-event ).
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
