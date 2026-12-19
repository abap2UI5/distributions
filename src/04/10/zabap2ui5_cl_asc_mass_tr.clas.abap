"! The engine of the mass transport (z2ui5_cl_asc_app_mass_tr): the tables
"! of name patterns, whether all their entries can go on a transport
"! request, and the entries recorded - per table one object R3TR TABU and the table name
"! (E071) with the generic key `*` (E071K), the client and `*` for a
"! client-dependent table: every entry of the table, of the logon client,
"! as the table is when the request is released.
"!
"! Nothing here asks the authorization hook, and nothing commits: the app
"! checks z2ui5_if_asc_auth for every table and ends the LUW of a recording
"! with COMMIT WORK or ROLLBACK WORK (README, "Commits"). Standard ABAP
"! only: ABAP Cloud records no table entries on a transport request.
CLASS zabap2ui5_cl_asc_mass_tr DEFINITION
  PUBLIC FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    "! the most tables one selection may find
    CONSTANTS mc_max_tables TYPE i VALUE 1000.

    "! a select-option on DD02L-TABNAME - the one of the table transfer,
    "! which reads the dictionary with it
    TYPES ty_s_range TYPE zabap2ui5_cl_asc_transfer=>ty_s_name_range.
    TYPES ty_t_range TYPE zabap2ui5_cl_asc_transfer=>ty_t_name_range.

    TYPES:
      "! what stands between a table and the request
      BEGIN OF ty_s_check,
        "! the table cannot be recorded - message says why
        check_error   TYPE abap_bool,
        "! it can, but message says what to look at
        check_warning TYPE abap_bool,
        message       TYPE string,
      END OF ty_s_check.

    TYPES:
      "! a table to record
      BEGIN OF ty_s_table,
        tabname          TYPE string,
        client_dependent TYPE abap_bool,
      END OF ty_s_table.
    TYPES ty_t_table TYPE STANDARD TABLE OF ty_s_table WITH DEFAULT KEY.

    "! The select-option of a text, one entry per line (or separated by a
    "! comma, a semicolon or a blank): `ZTAB` the table, `/ABC/TAB*` a
    "! pattern (`*` any characters, `+` one), `-ZTAB_LOG` or `-ZTAB*`
    "! excluded. Upper case, an entry named twice is taken once. Raises
    "! z2ui5_cx_utk_util_error for an entry that is no table name or pattern
    "! and for a text without any table to include.
    CLASS-METHODS parse_selection
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE ty_t_range.

    "! the names a selection takes as they are (I EQ) - a table named so
    "! that is no transparent table is listed with the reason
    CLASS-METHODS get_names
      IMPORTING
        !range        TYPE ty_t_range
      RETURNING
        VALUE(result) TYPE string_table.

    "! the generic key of all entries of a table: `*`, or the client and `*`
    "! for a client-dependent one (E071K-TABKEY)
    CLASS-METHODS get_tabkey
      IMPORTING
        client_dependent TYPE abap_bool
        mandt            TYPE clike
      RETURNING
        VALUE(result)    TYPE string.

    "! Whether all entries of a table can go on a request - pure: a
    "! transparent table only (DD02L-TABCLASS = TRANSP, as the report it
    "! replaces), no delivery class L (temporary data), and for client-
    "! dependent customizing (delivery class C or G) the client settings of
    "! SCC4 as SM30 applies them: neither "no changes allowed" (2) nor "no
    "! transports allowed" (3). Application data (A) and the tables of SAP
    "! (S, W) are a warning.
    CLASS-METHODS check_table
      IMPORTING
        info          TYPE zabap2ui5_cl_asc_transfer=>ty_s_info
        client        TYPE zabap2ui5_cl_asc_transfer=>ty_s_client
      RETURNING
        VALUE(result) TYPE ty_s_check.

    "! The transparent tables of a selection, sorted by name - at most
    "! mc_max_tables + 1, so the caller can tell that there are more.
    "! Raises z2ui5_cx_utk_util_error when DD02L cannot be read.
    CLASS-METHODS find_tables
      IMPORTING
        !range        TYPE ty_t_range
      RETURNING
        VALUE(result) TYPE string_table.

    "! Records all entries of the tables on the task of the request -
    "! E071 and E071K through TR_APPEND_TO_COMM_OBJS_KEYS, then
    "! TR_SORT_AND_COMPRESS_COMM. No COMMIT WORK: the caller commits, or
    "! rolls back. Raises z2ui5_cx_utk_util_error when the request refuses.
    CLASS-METHODS record
      IMPORTING
        tables    TYPE ty_t_table
        transport TYPE zabap2ui5_cl_utk_util_context=>ty_s_transport.

  PROTECTED SECTION.
  PRIVATE SECTION.
    CLASS-METHODS raise
      IMPORTING
        val TYPE string.

ENDCLASS.


CLASS zabap2ui5_cl_asc_mass_tr IMPLEMENTATION.

  METHOD raise.

    RAISE EXCEPTION TYPE zabap2ui5_cx_utk_util_error
      EXPORTING
        val = val.

  ENDMETHOD.

  METHOD parse_selection.

    DATA lv_text TYPE string.
    DATA lt_entry TYPE string_table.
    DATA lv_entry TYPE string.
    DATA ls_range TYPE ty_s_range.
    DATA lv_include TYPE abap_bool.

    lv_text = val.
    lv_text = to_upper( lv_text ).
    REPLACE ALL OCCURRENCES OF zabap2ui5_cl_utk_util_context=>cv_char_util_cr_lf IN lv_text WITH ` `.
    REPLACE ALL OCCURRENCES OF zabap2ui5_cl_utk_util_context=>cv_char_util_newline IN lv_text WITH ` `.
    REPLACE ALL OCCURRENCES OF zabap2ui5_cl_utk_util_context=>cv_char_util_horizontal_tab IN lv_text WITH ` `.
    REPLACE ALL OCCURRENCES OF `,` IN lv_text WITH ` `.
    REPLACE ALL OCCURRENCES OF `;` IN lv_text WITH ` `.
    CONDENSE lv_text.
    IF lv_text = ``.
      raise( `Enter the tables - a name, or a pattern such as /ABC/TAB*` ).
    ENDIF.
    SPLIT lv_text AT ` ` INTO TABLE lt_entry.

    LOOP AT lt_entry INTO lv_entry.

      CLEAR ls_range.
      ls_range-sign = `I`.
      IF lv_entry(1) = `-`.
        ls_range-sign = `E`.
        lv_entry = substring( val = lv_entry
                              off = 1 ).
      ENDIF.

      " the characters of a table name and the two of a pattern - nothing
      " else reaches the WHERE of the dictionary read
      IF lv_entry = `` OR strlen( lv_entry ) > 30
          OR lv_entry CN `ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_/*+`.
        raise( |{ lv_entry } is no table name or pattern| ).
      ENDIF.

      IF lv_entry CA `*+`.
        ls_range-option = `CP`.
      ELSE.
        ls_range-option = `EQ`.
      ENDIF.
      ls_range-low = lv_entry.

      READ TABLE result WITH KEY sign = ls_range-sign option = ls_range-option low = ls_range-low
           TRANSPORTING NO FIELDS.
      IF sy-subrc = 0.
        CONTINUE.
      ENDIF.
      INSERT ls_range INTO TABLE result.
      IF ls_range-sign = `I`.
        lv_include = abap_true.
      ENDIF.

    ENDLOOP.

    " exclusions alone would select every table of the system
    IF lv_include = abap_false.
      raise( `Name at least one table or pattern to include - an entry with - excludes` ).
    ENDIF.

  ENDMETHOD.

  METHOD get_names.

    DATA ls_range TYPE ty_s_range.
    DATA lv_name TYPE string.

    LOOP AT range INTO ls_range WHERE sign = `I` AND option = `EQ`.
      lv_name = ls_range-low.
      " a name excluded as well is not asked for
      IF lv_name IN range.
        INSERT lv_name INTO TABLE result.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD get_tabkey.

    IF client_dependent = abap_true.
      result = |{ mandt }*|.
    ELSE.
      result = `*`.
    ENDIF.

  ENDMETHOD.

  METHOD check_table.

    DATA lv_customizing TYPE abap_bool.

    IF info-check_exists = abap_false OR info-tabclass <> `TRANSP`.
      result-check_error = abap_true.
      result-message     = `No transparent table of this system`.
      RETURN.
    ENDIF.

    CASE info-contflag.
      WHEN `L`.
        result-check_error = abap_true.
        result-message     = `Delivery class L - temporary data is not transported`.
        RETURN.
      WHEN `C` OR `G`.
        lv_customizing = abap_true.
    ENDCASE.

    " as SM30: the change option of the client is about client-dependent
    " customizing
    IF lv_customizing = abap_true AND info-client_dependent = abap_true.
      CASE client-change_option.
        WHEN `2`.
          result-check_error = abap_true.
          result-message     = `The client allows no changes to customizing (SCC4)`.
          RETURN.
        WHEN `3`.
          result-check_error = abap_true.
          result-message     = `The client allows no transports of customizing (SCC4)`.
          RETURN.
      ENDCASE.
    ENDIF.

    CASE info-contflag.
      WHEN `A`.
        result-check_warning = abap_true.
        result-message       = `Delivery class A - application data, normally not transported`.
      WHEN `S` OR `W`.
        result-check_warning = abap_true.
        result-message       = |Delivery class { info-contflag } - a table of SAP, its entries come with SAP's transports|.
    ENDCASE.

  ENDMETHOD.

  METHOD find_tables.

    " one read of the dictionary for both tools - the table transfer has it
    result = zabap2ui5_cl_asc_transfer=>find_tables( range      = range
                                                 max_tables = mc_max_tables + 1 ).

  ENDMETHOD.

  METHOD record.

    DATA lt_key TYPE zabap2ui5_cl_utk_util_context=>ty_t_tr_table_key.
    DATA ls_key TYPE zabap2ui5_cl_utk_util_context=>ty_s_tr_table_key.
    DATA ls_table TYPE ty_s_table.

    IF zabap2ui5_cl_utk_util_context=>check_abap_cloud( ) = abap_true.
      raise( `ABAP Cloud records no table entries on a transport request` ).
    ENDIF.
    IF transport-locl = abap_true OR transport-task IS INITIAL.
      raise( `Choose a transport request` ).
    ENDIF.
    IF tables IS INITIAL.
      RETURN.
    ENDIF.

    LOOP AT tables INTO ls_table.
      CLEAR ls_key.
      ls_key-tabname = ls_table-tabname.
      ls_key-tabkey  = get_tabkey( client_dependent = ls_table-client_dependent
                                   mandt            = sy-mandt ).
      INSERT ls_key INTO TABLE lt_key.
    ENDLOOP.

    " E071 and E071K through the util - it raises z2ui5_cx_utk_util_error
    " when the request refuses the entries
    zabap2ui5_cl_utk_util_context=>tr_add_table_keys( task  = transport-task
                                                  t_key = lt_key ).

  ENDMETHOD.

ENDCLASS.
