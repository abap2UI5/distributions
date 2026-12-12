"! The description of a new transport of copies - ported from
"! zcl_zabap_toc_description of abapToC (https://github.com/Kaszub09/abapToC,
"! MIT licence, Copyright (c) 2023 Marcin Kaszuba) by way of its abap2UI5
"! fork abap2UI5-addons/fork-abapToC. Three modes:
"!   toc      - `ToC &lt;request&gt;`
"!   original - the description of the request copied
"!   custom   - a text the user typed for the request, numbered `#n` for
"!              every further copy where use_counter is set
"! The fork asked for the custom text in a dynpro from within
"! get_description( ); in the browser the app asks first (check_ask_user( ),
"! a z2ui5_cl_utk_pop_textedit) and hands the answer in with set_custom( ).
CLASS zabap2ui5_cl_asc_toc_descr DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_serializable_object.

    CONSTANTS:
      BEGIN OF cs_mode,
        toc      TYPE i VALUE 0,
        original TYPE i VALUE 1,
        custom   TYPE i VALUE 2,
      END OF cs_mode.

    TYPES:
      BEGIN OF ty_s_description,
        transport   TYPE string,
        description TYPE string,
        use_counter TYPE abap_bool,
        counter     TYPE i,
        ask_user    TYPE abap_bool,
      END OF ty_s_description.
    TYPES ty_t_description TYPE STANDARD TABLE OF ty_s_description WITH DEFAULT KEY.

    METHODS constructor
      IMPORTING
        !mode TYPE i DEFAULT cs_mode-toc.

    "! the description of the next copy of transport - in custom mode the
    "! text set_custom( ) gave it (the original description while none was
    "! given), counted up by one on every call
    METHODS get_description
      IMPORTING
        transport     TYPE clike
        original      TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    "! custom mode: the user is to be asked for the text before the next copy
    "! of transport - no text given yet, or the user wants to be asked every time
    METHODS check_ask_user
      IMPORTING
        transport     TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! custom mode: the text the user gave for the copies of transport.
    "! use_counter: `#n` behind it, n counting the copies; ask_user: ask
    "! again before the next copy
    METHODS set_custom
      IMPORTING
        transport   TYPE clike
        description TYPE clike
        use_counter TYPE abap_bool DEFAULT abap_false
        ask_user    TYPE abap_bool DEFAULT abap_false.

    "! how many copies of transport got a custom description so far
    METHODS get_counter
      IMPORTING
        transport     TYPE clike
      RETURNING
        VALUE(result) TYPE i.

    METHODS get_mode
      RETURNING
        VALUE(result) TYPE i.

  PROTECTED SECTION.
  PRIVATE SECTION.
    " the texts of the upstream text pool (TEXT-001, TEXT-002)
    CONSTANTS mc_text_toc TYPE string VALUE `ToC &1`.
    CONSTANTS mc_text_counter TYPE string VALUE `&1 #&2`.

    DATA mv_mode TYPE i.
    DATA mt_description TYPE ty_t_description.

ENDCLASS.


CLASS zabap2ui5_cl_asc_toc_descr IMPLEMENTATION.

  METHOD constructor.
    mv_mode = mode.
  ENDMETHOD.

  METHOD get_mode.
    result = mv_mode.
  ENDMETHOD.

  METHOD get_description.

    DATA ls_new TYPE ty_s_description.
    DATA lv_transport TYPE string.
    DATA lv_counter TYPE string.
    FIELD-SYMBOLS <description> TYPE ty_s_description.

    lv_transport = transport.

    CASE mv_mode.

      WHEN cs_mode-toc.
        result = replace( val  = mc_text_toc
                          sub  = `&1`
                          with = lv_transport ).

      WHEN cs_mode-original.
        result = original.

      WHEN cs_mode-custom.
        READ TABLE mt_description WITH KEY transport = lv_transport ASSIGNING <description>.
        IF sy-subrc <> 0.
          ls_new-transport   = lv_transport.
          ls_new-description = original.
          ls_new-ask_user    = abap_true.
          INSERT ls_new INTO TABLE mt_description ASSIGNING <description>.
        ENDIF.

        <description>-counter = <description>-counter + 1.

        IF <description>-use_counter = abap_true.
          lv_counter = <description>-counter.
          CONDENSE lv_counter.
          result = replace( val  = mc_text_counter
                            sub  = `&1`
                            with = <description>-description ).
          result = replace( val  = result
                            sub  = `&2`
                            with = lv_counter ).
          CONDENSE result.
        ELSE.
          result = <description>-description.
        ENDIF.

    ENDCASE.

  ENDMETHOD.

  METHOD check_ask_user.

    DATA ls_description TYPE ty_s_description.
    DATA lv_transport TYPE string.

    IF mv_mode <> cs_mode-custom.
      RETURN.
    ENDIF.
    lv_transport = transport.
    READ TABLE mt_description INTO ls_description WITH KEY transport = lv_transport.
    IF sy-subrc <> 0.
      result = abap_true.
    ELSE.
      result = ls_description-ask_user.
    ENDIF.

  ENDMETHOD.

  METHOD set_custom.

    DATA ls_new TYPE ty_s_description.
    DATA lv_transport TYPE string.
    FIELD-SYMBOLS <description> TYPE ty_s_description.

    lv_transport = transport.
    READ TABLE mt_description WITH KEY transport = lv_transport ASSIGNING <description>.
    IF sy-subrc <> 0.
      ls_new-transport = lv_transport.
      INSERT ls_new INTO TABLE mt_description ASSIGNING <description>.
    ENDIF.
    <description>-description = description.
    <description>-use_counter = use_counter.
    <description>-ask_user    = ask_user.

  ENDMETHOD.

  METHOD get_counter.

    DATA ls_description TYPE ty_s_description.
    DATA lv_transport TYPE string.

    lv_transport = transport.
    READ TABLE mt_description INTO ls_description WITH KEY transport = lv_transport.
    IF sy-subrc = 0.
      result = ls_description-counter.
    ENDIF.

  ENDMETHOD.

ENDCLASS.
