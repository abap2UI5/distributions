"! The engine of the table transfer (z2ui5_cl_asc_app_transfer): the rows of
"! database tables as a transfer package, and a package written into the
"! tables of another system.
"!
"! A package is a ZIP archive: manifest.json (the source system, client and
"! user, the time, and per table its name, its file, its number of rows, the
"! condition it was read with and its fields) and one text file per table.
"! A table file has a header line with the field names and one line per row;
"! the cells are separated by a tab, a line ends with a line feed, and the
"! values are written as ABAP converts them to text (a date as YYYYMMDD, a
"! packed number with a decimal point and a leading sign, a raw field in
"! hex) - never through a conversion exit. An empty value is `~e`, a tilde,
"! tab, line feed or carriage return inside a value `~~`, `~t`, `~n`, `~r`:
"! no cell and no line of the file is ever empty. The client column is not
"! part of a file - an import writes into the logon client.
"!
"! Nothing here asks the authorization hook, and nothing commits: the app
"! checks z2ui5_if_asc_auth for every table and ends the LUW of an import
"! with COMMIT WORK or ROLLBACK WORK (README, "Commits").
CLASS z2ui5_cl_asc_transfer DEFINITION
  PUBLIC FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    CONSTANTS:
      "! what an import does with the rows of a package
      BEGIN OF cs_mode,
        "! rows whose key is not in the table are inserted, every other
        "! row of the table stays as it is
        insert_new  TYPE string VALUE `INSERT`,
        "! rows are inserted or, where the key exists, updated
        upsert      TYPE string VALUE `UPDATE`,
        "! as upsert, and the rows of the table (of the logon client) that
        "! are not in the package are deleted
        replace_all TYPE string VALUE `REPLACE`,
      END OF cs_mode.

    CONSTANTS:
      "! what the client settings (SCC4) ask of an import into a table
      BEGIN OF cs_client_rule,
        "! nothing
        free      TYPE string VALUE ``,
        "! automatic recording: a transport request is required
        recording TYPE string VALUE `RECORDING`,
        "! no changes to customizing allowed
        locked    TYPE string VALUE `LOCKED`,
      END OF cs_client_rule.

    "! manifest-kind of a package of this class
    CONSTANTS mc_kind TYPE string VALUE `abap2UI5-table-transfer`.
    "! the version of the package layout this class writes and reads
    CONSTANTS mc_version TYPE i VALUE 1.
    "! the name of the manifest in the archive
    CONSTANTS mc_manifest TYPE string VALUE `manifest.json`.
    "! the most tables the patterns of an export may find
    CONSTANTS mc_max_tables TYPE i VALUE 1000.

    TYPES:
      BEGIN OF ty_s_field,
        name      TYPE string,
        is_key    TYPE abap_bool,
        "! the client column - never part of a package
        is_client TYPE abap_bool,
        "! the ABAP type kind (C, N, D, T, X, P, I, ...), the internal
        "! length and the decimals, as RTTI names them
        inttype   TYPE string,
        length    TYPE i,
        decimals  TYPE i,
        "! the dictionary type (CHAR, DEC, ...), empty where the dictionary
        "! does not tell
        datatype  TYPE string,
      END OF ty_s_field.
    TYPES ty_t_field TYPE STANDARD TABLE OF ty_s_field WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_s_info,
        tabname          TYPE string,
        "! a table (or view) of this name can be read
        check_exists     TYPE abap_bool,
        client_dependent TYPE abap_bool,
        "! DD02L-TABCLASS and -CONTFLAG, empty where DD02L cannot be read
        tabclass         TYPE string,
        contflag         TYPE string,
        fields           TYPE ty_t_field,
      END OF ty_s_info.

    TYPES:
      "! a table to export, and the WHERE condition to read it with (empty:
      "! every row of the logon client)
      BEGIN OF ty_s_request,
        tabname   TYPE string,
        condition TYPE string,
      END OF ty_s_request.
    TYPES ty_t_request TYPE STANDARD TABLE OF ty_s_request WITH DEFAULT KEY.

    TYPES:
      "! a select-option on the name of a table (DD02L-TABNAME)
      BEGIN OF ty_s_name_range,
        sign   TYPE c LENGTH 1,
        option TYPE c LENGTH 2,
        low    TYPE c LENGTH 30,
        high   TYPE c LENGTH 30,
      END OF ty_s_name_range.
    TYPES ty_t_name_range TYPE STANDARD TABLE OF ty_s_name_range WITH DEFAULT KEY.

    TYPES:
      "! a table of a package, as the manifest lists it
      BEGIN OF ty_s_content,
        tabname   TYPE string,
        filename  TYPE string,
        row_count TYPE i,
        condition TYPE string,
        fields    TYPE ty_t_field,
      END OF ty_s_content.
    TYPES ty_t_content TYPE STANDARD TABLE OF ty_s_content WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_s_manifest,
        kind       TYPE string,
        version    TYPE i,
        sysid      TYPE string,
        mandt      TYPE string,
        uname      TYPE string,
        "! UTC, YYYYMMDDHHMMSS
        created_at TYPE string,
        contents   TYPE ty_t_content,
      END OF ty_s_manifest.

    TYPES:
      BEGIN OF ty_s_package,
        manifest TYPE ty_s_manifest,
        files    TYPE z2ui5_cl_utk_util_context=>ty_t_zip_file,
      END OF ty_s_package.

    TYPES:
      "! what an import of one table does - of a test run, or of the import
      BEGIN OF ty_s_plan,
        tabname     TYPE string,
        mode        TYPE string,
        rows_file   TYPE i,
        rows_db     TYPE i,
        to_insert   TYPE i,
        to_update   TYPE i,
        to_delete   TYPE i,
        unchanged   TYPE i,
        "! insert_new only: rows whose key exists with other values
        skipped     TYPE i,
        "! the table cannot be imported - messages says why
        check_error TYPE abap_bool,
        messages    TYPE string_table,
      END OF ty_s_plan.

    TYPES:
      BEGIN OF ty_s_client,
        "! T000-CCCATEGORY - P is a productive client
        role          TYPE string,
        "! T000-CCCORACTIV - 1 automatic recording, 2 no changes allowed
        change_option TYPE string,
      END OF ty_s_client.

    TYPES ty_t_index TYPE STANDARD TABLE OF i WITH DEFAULT KEY.

    CLASS-METHODS class_constructor.

    "! The tables of a text, one per line (or separated by a comma or a
    "! semicolon): `ZTAB` or `ZTAB WHERE LAND1 = 'DE'`. Names in upper case,
    "! a table named twice is taken once. A pattern (`ZTAB*`) and an entry
    "! to leave out (`-ZTAB_LOG`) come back as they are typed -
    "! resolve_requests( ) makes tables of them.
    CLASS-METHODS parse_requests
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE ty_t_request.

    "! abap_true for a plain table name - letters, digits, _ and /, 30
    "! characters at most: the name goes into FROM ( ... ) as it is
    CLASS-METHODS check_name
      IMPORTING
        tabname       TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! abap_true for a name pattern: the characters of a table name with at
    "! least one `*` (any characters) or `+` (one character), 30 at most
    CLASS-METHODS check_pattern
      IMPORTING
        tabname       TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! The patterns of the requests as a select-option on the table name:
    "! `ZTAB*` included (I CP), an entry with a leading `-` excluded
    "! (`-ZTAB_LOG` E EQ, `-ZTAB_T*` E CP). Empty when no request is a
    "! pattern to include - then the dictionary is not asked.
    CLASS-METHODS get_pattern_range
      IMPORTING
        requests      TYPE ty_t_request
      RETURNING
        VALUE(result) TYPE ty_t_name_range.

    "! The requests with every pattern replaced by the tables of found that
    "! match it, in their order and with the condition of the pattern, and
    "! without the entries to leave out and the tables they name. A table
    "! named itself is taken once, where it is named and with its own
    "! condition. A pattern nothing of found matches stays as it is, and so
    "! does an entry that is neither a name nor a pattern: the caller says
    "! so. Pure - found comes from find_tables( ).
    CLASS-METHODS expand_requests
      IMPORTING
        requests      TYPE ty_t_request
        found         TYPE string_table
      RETURNING
        VALUE(result) TYPE ty_t_request.

    "! The transparent tables of a select-option, sorted by name - at most
    "! max_tables (0: all of them). Raises z2ui5_cx_utk_util_error when
    "! DD02L cannot be read (ABAP Cloud).
    CLASS-METHODS find_tables
      IMPORTING
        !range        TYPE ty_t_name_range
        max_tables    TYPE i DEFAULT 0
      RETURNING
        VALUE(result) TYPE string_table.

    "! The requests of parse_requests( ) with their patterns resolved
    "! against the dictionary - expand_requests( ) with the transparent
    "! tables of get_pattern_range( ). Raises z2ui5_cx_utk_util_error when
    "! the dictionary cannot be read and when the patterns match more than
    "! mc_max_tables tables.
    CLASS-METHODS resolve_requests
      IMPORTING
        requests      TYPE ty_t_request
      RETURNING
        VALUE(result) TYPE ty_t_request.

    "! abap_true for a condition that names no other table: a subquery in a
    "! dynamic WHERE would read tables nobody was asked about
    CLASS-METHODS check_condition
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! the name of the file of a table in a package - / of a namespace is #
    CLASS-METHODS get_filename
      IMPORTING
        tabname       TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! the rows as the text of a table file - the columns of fields without
    "! the client, in their order
    CLASS-METHODS serialize
      IMPORTING
        rows          TYPE STANDARD TABLE
        fields        TYPE ty_t_field
      RETURNING
        VALUE(result) TYPE string.

    "! The rows of a table file into rows (replaced). A column goes to the
    "! component of its name, a column without one is left out, a component
    "! without a column stays initial. A value that does not fit its
    "! component is an entry in errors (the first ten, then their number),
    "! and its row is left out.
    CLASS-METHODS deserialize
      IMPORTING
        content TYPE string
      EXPORTING
        errors  TYPE string_table
      CHANGING
        rows    TYPE STANDARD TABLE.

    "! What the fields of a package and of the target table differ in.
    "! check_error: the rows cannot be told apart (a key field is missing on
    "! one side). keep: the fields the package does not carry - an import
    "! leaves them as they are in a row that exists.
    CLASS-METHODS compare_fields
      IMPORTING
        fields_file   TYPE ty_t_field
        fields_target TYPE ty_t_field
      EXPORTING
        messages      TYPE string_table
        check_error   TYPE abap_bool
        keep          TYPE string_table.

    "! The rows of a package against the rows of the table, by key: the
    "! positions of the rows of rows_file that are new and that are changed,
    "! the number of those that are the same, the positions of the rows of
    "! rows_db that the package does not have, and the number of rows whose
    "! key the package carries twice. For a row that exists, the components
    "! of keep are taken from the table first.
    CLASS-METHODS compare
      IMPORTING
        rows_db       TYPE STANDARD TABLE
        fields        TYPE ty_t_field
        keep          TYPE string_table OPTIONAL
      EXPORTING
        new_index     TYPE ty_t_index
        changed_index TYPE ty_t_index
        missing_index TYPE ty_t_index
        same_count    TYPE i
        duplicates    TYPE i
      CHANGING
        rows_file     TYPE STANDARD TABLE.

    "! what the client settings ask of an import into a table - cs_client_rule
    CLASS-METHODS get_client_rule
      IMPORTING
        info          TYPE ty_s_info
        client        TYPE ty_s_client
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS pack
      IMPORTING
        package       TYPE ty_s_package
      RETURNING
        VALUE(result) TYPE xstring.

    "! raises z2ui5_cx_utk_util_error for data that is no package of this class
    CLASS-METHODS unpack
      IMPORTING
        val           TYPE xstring
      RETURNING
        VALUE(result) TYPE ty_s_package.

    "! the table as this system knows it - check_exists is abap_false for a
    "! name that is no table
    CLASS-METHODS get_info
      IMPORTING
        tabname       TYPE clike
      RETURNING
        VALUE(result) TYPE ty_s_info.

    "! role and change option of the logon client - empty where T000 cannot
    "! be read (ABAP Cloud)
    CLASS-METHODS get_client
      RETURNING
        VALUE(result) TYPE ty_s_client.

    "! raises z2ui5_cx_utk_util_error when the table cannot be read
    CLASS-METHODS count_rows
      IMPORTING
        tabname       TYPE clike
        condition     TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE i.

    "! The rows of the logon client, sorted by key - a standard table of the
    "! line type of the table. max_rows 0: all of them. Raises
    "! z2ui5_cx_utk_util_error when the table cannot be read.
    CLASS-METHODS read_rows
      IMPORTING
        tabname       TYPE clike
        condition     TYPE clike OPTIONAL
        max_rows      TYPE i DEFAULT 0
      RETURNING
        VALUE(result) TYPE REF TO data.

    "! The tables as a package. Raises z2ui5_cx_utk_util_error for a name
    "! that is no table, a condition that cannot be read with, and a table
    "! with more than max_rows rows (0: no limit).
    CLASS-METHODS export_tables
      IMPORTING
        requests      TYPE ty_t_request
        max_rows      TYPE i DEFAULT 0
      RETURNING
        VALUE(result) TYPE ty_s_package.

    "! what an import of a table of the package would do - nothing is written
    CLASS-METHODS simulate_table
      IMPORTING
        package       TYPE ty_s_package
        tabname       TYPE clike
        mode          TYPE clike
      RETURNING
        VALUE(result) TYPE ty_s_plan.

    "! Writes a table of the package - without a COMMIT WORK, and without a
    "! ROLLBACK WORK when it fails: the caller ends the LUW. Raises
    "! z2ui5_cx_utk_util_error when the table cannot be imported, when the
    "! write fails, and when the import would no longer do what expected
    "! says (the plan of the test run the user confirmed). With a transport
    "! request the keys of the rows written and deleted are recorded on it -
    "! with record_unchanged also the keys of the rows of the package the
    "! table has already, unchanged: the request then carries every row of
    "! the package that is in the table after the import. Never the rows
    "! insert_new skipped - the table keeps other values for them.
    CLASS-METHODS import_table
      IMPORTING
        package          TYPE ty_s_package
        tabname          TYPE clike
        mode             TYPE clike
        expected         TYPE ty_s_plan OPTIONAL
        transport        TYPE z2ui5_cl_utk_util_context=>ty_s_transport OPTIONAL
        record_unchanged TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result)    TYPE ty_s_plan.

    "! Locks the whole table for this session (E_TABLE, in the logon client
    "! for a client-dependent table), as the maintenance does. Empty when
    "! the lock is set - and on ABAP Cloud, which has no such lock -, else
    "! the message why not.
    CLASS-METHODS lock_table
      IMPORTING
        info          TYPE ty_s_info
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS unlock_table
      IMPORTING
        info TYPE ty_s_info.

  PROTECTED SECTION.

  PRIVATE SECTION.

    CLASS-DATA gv_tab TYPE string.
    CLASS-DATA gv_lf TYPE string.
    CLASS-DATA gv_cr TYPE string.

    "! the names of the columns of a file: the fields without the client
    CLASS-METHODS get_names
      IMPORTING
        fields        TYPE ty_t_field
        only_keys     TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE string_table.

    "! the components of a row as a line of a file
    CLASS-METHODS get_line
      IMPORTING
        row           TYPE any
        names         TYPE string_table
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS escape
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS unescape
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! the cells of a line of a file - never an empty one
    CLASS-METHODS split_line
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string_table.

    "! abap_false when the text is no value of the component, or would lose
    "! a part of it
    CLASS-METHODS set_value
      IMPORTING
        val    TYPE string
        kind   TYPE clike
      EXPORTING
        result TYPE abap_bool
      CHANGING
        target TYPE any.

    CLASS-METHODS field_text
      IMPORTING
        field         TYPE ty_s_field
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS raise
      IMPORTING
        val TYPE string.

    "! the plan of an import and the rows it writes and deletes - and, when
    "! asked for, the rows of the package the table has already, unchanged
    CLASS-METHODS prepare
      IMPORTING
        package     TYPE ty_s_package
        tabname     TYPE clike
        mode        TYPE clike
      EXPORTING
        plan        TYPE ty_s_plan
        info        TYPE ty_s_info
        rows_write  TYPE REF TO data
        rows_delete TYPE REF TO data
        rows_same   TYPE REF TO data.

    "! the line of a select-option an entry of the export list stands for:
    "! a pattern I CP, an entry with a leading `-` E EQ or E CP - initial
    "! for a plain name and for what is neither
    CLASS-METHODS get_range_line
      IMPORTING
        tabname       TYPE string
      RETURNING
        VALUE(result) TYPE ty_s_name_range.

    CLASS-METHODS lock_params
      IMPORTING
        info          TYPE ty_s_info
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_util_context=>ty_t_lock_param.

ENDCLASS.


CLASS z2ui5_cl_asc_transfer IMPLEMENTATION.

  METHOD class_constructor.

    gv_tab = |\t|.
    gv_lf  = |\n|.
    gv_cr  = |\r|.

  ENDMETHOD.

  METHOD raise.

    RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
      EXPORTING
        val = val.

  ENDMETHOD.

  METHOD parse_requests.

    DATA lv_text TYPE string.
    DATA lt_line TYPE string_table.
    DATA lv_line TYPE string.
    DATA lv_upper TYPE string.
    DATA lv_pos TYPE i.
    DATA ls_request TYPE ty_s_request.

    lv_text = val.
    lv_text = replace( val  = lv_text
                       sub  = gv_cr
                       with = ``
                       occ  = 0 ).
    lv_text = replace( val  = lv_text
                       sub  = gv_tab
                       with = ` `
                       occ  = 0 ).
    lv_text = replace( val  = lv_text
                       sub  = `;`
                       with = gv_lf
                       occ  = 0 ).
    SPLIT lv_text AT gv_lf INTO TABLE lt_line.

    LOOP AT lt_line INTO lv_line.

      CLEAR ls_request.
      lv_line = condense( lv_line ).
      IF lv_line = ``.
        CONTINUE.
      ENDIF.

      " a condition keeps its commas: a line with WHERE is one table
      lv_upper = to_upper( lv_line ).
      lv_pos = find( val = lv_upper
                     sub = ` WHERE ` ).
      IF lv_pos > 0.
        ls_request-tabname   = condense( substring( val = lv_upper
                                                    len = lv_pos ) ).
        ls_request-condition = condense( substring( val = lv_line
                                                    off = lv_pos + 7 ) ).
        READ TABLE result WITH KEY tabname = ls_request-tabname TRANSPORTING NO FIELDS.
        IF sy-subrc <> 0.
          INSERT ls_request INTO TABLE result.
        ENDIF.
        CONTINUE.
      ENDIF.

      " without one: names, separated by a comma or a blank
      lv_upper = replace( val  = lv_upper
                          sub  = `,`
                          with = ` `
                          occ  = 0 ).
      DO.
        lv_upper = condense( lv_upper ).
        IF lv_upper = ``.
          EXIT.
        ENDIF.
        lv_pos = find( val = lv_upper
                       sub = ` ` ).
        IF lv_pos < 0.
          ls_request-tabname = lv_upper.
          lv_upper = ``.
        ELSE.
          ls_request-tabname = substring( val = lv_upper
                                          len = lv_pos ).
          lv_upper = substring( val = lv_upper
                                off = lv_pos ).
        ENDIF.
        READ TABLE result WITH KEY tabname = ls_request-tabname TRANSPORTING NO FIELDS.
        IF sy-subrc <> 0.
          INSERT ls_request INTO TABLE result.
        ENDIF.
      ENDDO.

    ENDLOOP.

  ENDMETHOD.

  METHOD check_name.

    DATA lv_name TYPE string.

    lv_name = tabname.
    IF lv_name = `` OR strlen( lv_name ) > 30.
      RETURN.
    ENDIF.
    IF lv_name CO `ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_/`.
      result = abap_true.
    ENDIF.

  ENDMETHOD.

  METHOD check_pattern.

    DATA lv_name TYPE string.

    lv_name = tabname.
    IF lv_name = `` OR strlen( lv_name ) > 30.
      RETURN.
    ENDIF.
    " the characters of a table name and the two of a pattern - nothing
    " else reaches the WHERE of the dictionary read
    IF lv_name CO `ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_/*+` AND lv_name CA `*+`.
      result = abap_true.
    ENDIF.

  ENDMETHOD.

  METHOD get_range_line.

    DATA lv_name TYPE string.

    lv_name = tabname.
    IF lv_name = ``.
      RETURN.
    ENDIF.

    IF lv_name(1) <> `-`.
      IF check_pattern( lv_name ) = abap_true.
        result-sign   = `I`.
        result-option = `CP`.
        result-low    = lv_name.
      ENDIF.
      RETURN.
    ENDIF.

    lv_name = substring( val = lv_name
                         off = 1 ).
    IF check_pattern( lv_name ) = abap_true.
      result-option = `CP`.
    ELSEIF check_name( lv_name ) = abap_true.
      result-option = `EQ`.
    ELSE.
      RETURN.
    ENDIF.
    result-sign = `E`.
    result-low  = lv_name.

  ENDMETHOD.

  METHOD get_pattern_range.

    DATA ls_request TYPE ty_s_request.
    DATA ls_range TYPE ty_s_name_range.
    DATA lv_include TYPE abap_bool.

    LOOP AT requests INTO ls_request.
      ls_range = get_range_line( ls_request-tabname ).
      IF ls_range IS INITIAL.
        CONTINUE.
      ENDIF.
      INSERT ls_range INTO TABLE result.
      IF ls_range-sign = `I`.
        lv_include = abap_true.
      ENDIF.
    ENDLOOP.

    " exclusions alone would select every table of the system
    IF lv_include = abap_false.
      CLEAR result.
    ENDIF.

  ENDMETHOD.

  METHOD expand_requests.

    DATA ls_request TYPE ty_s_request.
    DATA ls_new TYPE ty_s_request.
    DATA lt_exclude TYPE ty_t_name_range.
    DATA ls_range TYPE ty_s_name_range.
    DATA lt_named TYPE string_table.
    DATA lv_found TYPE string.
    DATA lv_matched TYPE abap_bool.

    " first what is left out, and what is named itself: a table named keeps
    " its place and its condition, whatever pattern matches it as well
    LOOP AT requests INTO ls_request.
      ls_range = get_range_line( ls_request-tabname ).
      IF ls_range-sign = `E`.
        INSERT ls_range INTO TABLE lt_exclude.
      ELSEIF ls_range IS INITIAL AND check_name( ls_request-tabname ) = abap_true.
        INSERT ls_request-tabname INTO TABLE lt_named.
      ENDIF.
    ENDLOOP.

    LOOP AT requests INTO ls_request.

      ls_range = get_range_line( ls_request-tabname ).
      IF ls_range-sign = `E`.
        CONTINUE.
      ENDIF.

      IF ls_range IS INITIAL.
        " a name - or what is neither a name nor a pattern, which stays in
        " the list: the caller says so. A range of exclusions only: IN is
        " true for what none of them names
        IF ls_request-tabname IN lt_exclude.
          READ TABLE result WITH KEY tabname = ls_request-tabname TRANSPORTING NO FIELDS.
          IF sy-subrc <> 0.
            INSERT ls_request INTO TABLE result.
          ENDIF.
        ENDIF.
        CONTINUE.
      ENDIF.

      lv_matched = abap_false.
      LOOP AT found INTO lv_found.
        IF lv_found NP ls_request-tabname OR lv_found NOT IN lt_exclude.
          CONTINUE.
        ENDIF.
        lv_matched = abap_true.
        READ TABLE lt_named WITH KEY table_line = lv_found TRANSPORTING NO FIELDS.
        IF sy-subrc = 0.
          CONTINUE.
        ENDIF.
        READ TABLE result WITH KEY tabname = lv_found TRANSPORTING NO FIELDS.
        IF sy-subrc = 0.
          CONTINUE.
        ENDIF.
        CLEAR ls_new.
        ls_new-tabname   = lv_found.
        ls_new-condition = ls_request-condition.
        INSERT ls_new INTO TABLE result.
      ENDLOOP.
      " a pattern without a table: listed as it is
      IF lv_matched = abap_false.
        INSERT ls_request INTO TABLE result.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.

  METHOD find_tables.

    DATA lv_dd02l TYPE string.
    DATA lt_name TYPE STANDARD TABLE OF ty_s_name_range-low WITH DEFAULT KEY.
    DATA lv_name TYPE ty_s_name_range-low.
    DATA lv_text TYPE string.
    DATA lx_error TYPE REF TO cx_root.

    IF range IS INITIAL.
      RETURN.
    ENDIF.

    " by name: DD02L is not released for ABAP Cloud, where the class has to
    " compile as well
    lv_dd02l = `DD02L`.
    TRY.
        SELECT tabname
          FROM (lv_dd02l)
          WHERE tabname  IN @range
            AND tabclass = 'TRANSP'
            AND as4local = 'A'
            AND as4vers  = '0000'
          ORDER BY tabname
          INTO TABLE @lt_name
          UP TO @max_tables ROWS.
      CATCH cx_root INTO lx_error.
        raise( |The dictionary cannot be read: { lx_error->get_text( ) }| ).
    ENDTRY.

    LOOP AT lt_name INTO lv_name.
      lv_text = lv_name.
      INSERT lv_text INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD resolve_requests.

    DATA lt_range TYPE ty_t_name_range.
    DATA lt_found TYPE string_table.

    lt_range = get_pattern_range( requests ).
    IF lt_range IS NOT INITIAL.
      " one more than the limit: only then are there more tables than that
      lt_found = find_tables( range      = lt_range
                              max_tables = mc_max_tables + 1 ).
      IF lines( lt_found ) > mc_max_tables.
        raise( |The patterns match more than { mc_max_tables } tables - narrow them down| ).
      ENDIF.
    ENDIF.
    result = expand_requests( requests = requests
                              found    = lt_found ).

  ENDMETHOD.

  METHOD check_condition.

    DATA lv_upper TYPE string.

    lv_upper = val.
    lv_upper = to_upper( lv_upper ).
    IF lv_upper NS `SELECT`.
      result = abap_true.
    ENDIF.

  ENDMETHOD.

  METHOD get_filename.

    DATA lv_name TYPE string.

    lv_name = tabname.
    lv_name = to_upper( lv_name ).
    result = replace( val  = lv_name
                      sub  = `/`
                      with = `#`
                      occ  = 0 ) && `.txt`.

  ENDMETHOD.

  METHOD get_names.

    DATA ls_field TYPE ty_s_field.

    LOOP AT fields INTO ls_field WHERE is_client = abap_false.
      IF only_keys = abap_true AND ls_field-is_key = abap_false.
        CONTINUE.
      ENDIF.
      INSERT ls_field-name INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD escape.

    IF val = ``.
      result = `~e`.
      RETURN.
    ENDIF.

    result = val.
    IF result NS `~` AND result NS gv_tab AND result NS gv_lf AND result NS gv_cr.
      RETURN.
    ENDIF.

    result = replace( val  = result
                      sub  = `~`
                      with = `~~`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = gv_tab
                      with = `~t`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = gv_lf
                      with = `~n`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = gv_cr
                      with = `~r`
                      occ  = 0 ).

  ENDMETHOD.

  METHOD unescape.

    DATA lv_len TYPE i.
    DATA lv_pos TYPE i.
    DATA lv_next_pos TYPE i.
    DATA lv_char TYPE string.
    DATA lv_next TYPE string.

    IF val = `~e`.
      RETURN.
    ENDIF.
    IF val NS `~`.
      result = val.
      RETURN.
    ENDIF.

    lv_len = strlen( val ).
    WHILE lv_pos < lv_len.

      lv_char = substring( val = val
                           off = lv_pos
                           len = 1 ).
      lv_next_pos = lv_pos + 1.
      IF lv_char <> `~` OR lv_next_pos >= lv_len.
        result = result && lv_char.
        lv_pos = lv_next_pos.
        CONTINUE.
      ENDIF.

      lv_next = substring( val = val
                           off = lv_next_pos
                           len = 1 ).
      CASE lv_next.
        WHEN `~`.
          result = result && `~`.
        WHEN `t`.
          result = result && gv_tab.
        WHEN `n`.
          result = result && gv_lf.
        WHEN `r`.
          result = result && gv_cr.
        WHEN `e`.
          " the empty value - nothing
        WHEN OTHERS.
          result = result && lv_char && lv_next.
      ENDCASE.
      lv_pos = lv_pos + 2.

    ENDWHILE.

  ENDMETHOD.

  METHOD get_line.

    DATA lv_name TYPE string.
    DATA lv_value TYPE string.
    DATA lt_cell TYPE string_table.
    FIELD-SYMBOLS <value> TYPE any.

    LOOP AT names INTO lv_name.
      CLEAR lv_value.
      UNASSIGN <value>.
      ASSIGN COMPONENT lv_name OF STRUCTURE row TO <value>.
      IF <value> IS ASSIGNED.
        lv_value = |{ <value> }|.
      ENDIF.
      lv_value = escape( lv_value ).
      INSERT lv_value INTO TABLE lt_cell.
    ENDLOOP.

    result = concat_lines_of( table = lt_cell
                              sep   = gv_tab ).

  ENDMETHOD.

  METHOD split_line.

    SPLIT val AT gv_tab INTO TABLE result.
    " a cell is never empty (the empty value is ~e) - what is, is no cell
    DELETE result WHERE table_line = ``.

  ENDMETHOD.

  METHOD serialize.

    DATA lt_name TYPE string_table.
    DATA lv_name TYPE string.
    DATA lt_cell TYPE string_table.
    DATA lt_line TYPE string_table.
    DATA lv_line TYPE string.
    FIELD-SYMBOLS <row> TYPE any.

    lt_name = get_names( fields ).
    LOOP AT lt_name INTO lv_name.
      lv_name = escape( lv_name ).
      INSERT lv_name INTO TABLE lt_cell.
    ENDLOOP.
    lv_line = concat_lines_of( table = lt_cell
                               sep   = gv_tab ).
    INSERT lv_line INTO TABLE lt_line.

    LOOP AT rows ASSIGNING <row>.
      lv_line = get_line( row   = <row>
                          names = lt_name ).
      INSERT lv_line INTO TABLE lt_line.
    ENDLOOP.

    result = concat_lines_of( table = lt_line
                              sep   = gv_lf ).

  ENDMETHOD.

  METHOD set_value.

    DATA lv_back TYPE string.
    DATA lv_val TYPE string.
    DATA lv_len TYPE i.
    DATA lv_number TYPE decfloat34.
    DATA lv_number_back TYPE decfloat34.

    CLEAR result.

    TRY.
        target = val.
      CATCH cx_root.
        RETURN.
    ENDTRY.

    " what the assignment takes without a word: a text cut at the length of
    " the component, a number without its leading digits or rounded to the
    " decimals of the component, hex up to the first other character
    CASE kind.

      WHEN `P` OR `I` OR `b` OR `s` OR `8` OR `a` OR `e`.
        TRY.
            lv_number      = val.
            lv_back        = |{ target }|.
            lv_number_back = lv_back.
          CATCH cx_root.
            RETURN.
        ENDTRY.
        IF lv_number <> lv_number_back.
          RETURN.
        ENDIF.

      WHEN `C`.
        lv_val = val.
        lv_len = strlen( lv_val ).
        WHILE lv_len > 0.
          lv_len = lv_len - 1.
          lv_back = substring( val = lv_val
                               off = lv_len
                               len = 1 ).
          IF lv_back <> ` `.
            lv_len = lv_len + 1.
            EXIT.
          ENDIF.
        ENDWHILE.
        lv_back = target.
        lv_val = substring( val = lv_val
                            len = lv_len ).
        IF lv_back <> lv_val.
          RETURN.
        ENDIF.

      WHEN `N`.
        IF val CN ` 0123456789`.
          RETURN.
        ENDIF.
        lv_back = |{ target }|.
        IF strlen( val ) > strlen( lv_back ).
          RETURN.
        ENDIF.

      WHEN `X`.
        IF val CN `0123456789ABCDEF`.
          RETURN.
        ENDIF.
        lv_back = |{ target }|.
        IF strlen( val ) > strlen( lv_back ).
          RETURN.
        ENDIF.

      WHEN `y`.
        IF val CN `0123456789ABCDEF`.
          RETURN.
        ENDIF.

      WHEN `D`.
        IF strlen( val ) <> 8 AND val <> ``.
          RETURN.
        ENDIF.

      WHEN `T`.
        IF strlen( val ) <> 6 AND val <> ``.
          RETURN.
        ENDIF.

    ENDCASE.

    result = abap_true.

  ENDMETHOD.

  METHOD deserialize.

    TYPES:
      BEGIN OF ty_s_column,
        position TYPE i,
        name     TYPE string,
        kind     TYPE c LENGTH 1,
      END OF ty_s_column.

    DATA lv_content TYPE string.
    DATA lt_line TYPE string_table.
    DATA lv_line TYPE string.
    DATA lv_row TYPE i.
    DATA lt_cell TYPE string_table.
    DATA lv_cell TYPE string.
    DATA lv_columns TYPE i.
    DATA lt_column TYPE STANDARD TABLE OF ty_s_column WITH DEFAULT KEY.
    DATA ls_column TYPE ty_s_column.
    DATA lr_line TYPE REF TO data.
    DATA lv_errors TYPE i.
    DATA lv_error TYPE string.
    DATA lv_ok TYPE abap_bool.
    DATA lv_header TYPE abap_bool.
    FIELD-SYMBOLS <line> TYPE any.
    FIELD-SYMBOLS <target> TYPE any.

    CLEAR errors.
    CLEAR rows.

    " a carriage return is never part of a file as this class writes it -
    " one that an editor added goes
    lv_content = replace( val  = content
                          sub  = gv_cr
                          with = ``
                          occ  = 0 ).
    SPLIT lv_content AT gv_lf INTO TABLE lt_line.
    DELETE lt_line WHERE table_line = ``.

    CREATE DATA lr_line LIKE LINE OF rows.
    ASSIGN lr_line->* TO <line>.

    LOOP AT lt_line INTO lv_line.

      lt_cell = split_line( lv_line ).

      IF lv_header = abap_false.
        " the header: the columns that have a component
        lv_header = abap_true.
        lv_columns = lines( lt_cell ).
        LOOP AT lt_cell INTO lv_cell.
          CLEAR ls_column.
          ls_column-position = sy-tabix.
          lv_cell = unescape( lv_cell ).
          ls_column-name     = to_upper( lv_cell ).
          UNASSIGN <target>.
          ASSIGN COMPONENT ls_column-name OF STRUCTURE <line> TO <target>.
          IF <target> IS NOT ASSIGNED.
            CONTINUE.
          ENDIF.
          ls_column-kind = cl_abap_typedescr=>describe_by_data( <target> )->type_kind.
          INSERT ls_column INTO TABLE lt_column.
        ENDLOOP.
        CONTINUE.
      ENDIF.

      lv_row = lv_row + 1.
      CLEAR lv_error.

      IF lines( lt_cell ) <> lv_columns.
        lv_error = |Row { lv_row }: { lines( lt_cell ) } values for { lv_columns } columns|.
      ELSE.
        CLEAR <line>.
        LOOP AT lt_column INTO ls_column.
          READ TABLE lt_cell INTO lv_cell INDEX ls_column-position.
          UNASSIGN <target>.
          ASSIGN COMPONENT ls_column-name OF STRUCTURE <line> TO <target>.
          lv_cell = unescape( lv_cell ).
          set_value( EXPORTING val    = lv_cell
                               kind   = ls_column-kind
                     IMPORTING result = lv_ok
                     CHANGING  target = <target> ).
          IF lv_ok = abap_false.
            lv_error = |Row { lv_row }, column { ls_column-name }: "{ lv_cell }" does not fit the field|.
            EXIT.
          ENDIF.
        ENDLOOP.
      ENDIF.

      IF lv_error IS INITIAL.
        INSERT <line> INTO TABLE rows.
        CONTINUE.
      ENDIF.
      lv_errors = lv_errors + 1.
      IF lv_errors <= 10.
        INSERT lv_error INTO TABLE errors.
      ENDIF.

    ENDLOOP.

    IF lv_errors > 10.
      lv_error = |{ lv_errors } rows with errors - the first 10 are listed|.
      INSERT lv_error INTO TABLE errors.
    ENDIF.

  ENDMETHOD.

  METHOD field_text.

    IF field-datatype IS NOT INITIAL.
      result = |{ field-datatype } |.
    ENDIF.
    result = |{ result }{ field-inttype }({ field-length })|.
    IF field-decimals > 0.
      result = |{ result } with { field-decimals } decimals|.
    ENDIF.

  ENDMETHOD.

  METHOD compare_fields.

    DATA ls_file TYPE ty_s_field.
    DATA ls_target TYPE ty_s_field.
    DATA lv_message TYPE string.

    CLEAR: messages, check_error, keep.

    LOOP AT fields_file INTO ls_file WHERE is_client = abap_false.

      READ TABLE fields_target INTO ls_target WITH KEY name = ls_file-name.
      IF sy-subrc <> 0 OR ls_target-is_client = abap_true.
        IF ls_file-is_key = abap_true.
          check_error = abap_true.
          lv_message = |The key field { ls_file-name } of the package is no field of the table|.
        ELSE.
          lv_message = |The field { ls_file-name } of the package is no field of the table - its values are not imported|.
        ENDIF.
        INSERT lv_message INTO TABLE messages.
        CONTINUE.
      ENDIF.

      IF ls_file-is_key <> ls_target-is_key.
        check_error = abap_true.
        IF ls_file-is_key = abap_true.
          lv_message = |The field { ls_file-name } is a key field in the package and none in the table|.
        ELSE.
          lv_message = |The field { ls_file-name } is a key field in the table and none in the package|.
        ENDIF.
        INSERT lv_message INTO TABLE messages.
        CONTINUE.
      ENDIF.

      IF ls_file-inttype <> ls_target-inttype
          OR ls_file-length <> ls_target-length
          OR ls_file-decimals <> ls_target-decimals.
        lv_message = |The field { ls_file-name } is { field_text( ls_file ) } in the package and | &&
                     |{ field_text( ls_target ) } in the table - every value is converted and checked|.
        INSERT lv_message INTO TABLE messages.
      ENDIF.

    ENDLOOP.

    LOOP AT fields_target INTO ls_target WHERE is_client = abap_false.

      READ TABLE fields_file WITH KEY name = ls_target-name TRANSPORTING NO FIELDS.
      IF sy-subrc = 0.
        CONTINUE.
      ENDIF.
      IF ls_target-is_key = abap_true.
        check_error = abap_true.
        lv_message = |The key field { ls_target-name } of the table is no field of the package|.
      ELSE.
        INSERT ls_target-name INTO TABLE keep.
        lv_message = |The field { ls_target-name } of the table is no field of the package - | &&
                     |it stays as it is in a row that exists and is initial in a new row|.
      ENDIF.
      INSERT lv_message INTO TABLE messages.

    ENDLOOP.

    READ TABLE fields_target WITH KEY is_key    = abap_true
                                      is_client = abap_false TRANSPORTING NO FIELDS.
    IF sy-subrc <> 0.
      check_error = abap_true.
      lv_message = `The table has no key field the rows could be told apart by`.
      INSERT lv_message INTO TABLE messages.
    ENDIF.

  ENDMETHOD.

  METHOD compare.

    TYPES:
      BEGIN OF ty_s_key,
        key   TYPE string,
        tabix TYPE i,
        found TYPE abap_bool,
      END OF ty_s_key.
    TYPES ty_t_key TYPE HASHED TABLE OF ty_s_key WITH UNIQUE KEY key.

    DATA lt_key_name TYPE string_table.
    DATA lt_all_name TYPE string_table.
    DATA lt_db TYPE ty_t_key.
    DATA lt_file TYPE ty_t_key.
    DATA ls_key TYPE ty_s_key.
    DATA lv_tabix TYPE i.
    DATA lv_name TYPE string.
    FIELD-SYMBOLS <row> TYPE any.
    FIELD-SYMBOLS <db_row> TYPE any.
    FIELD-SYMBOLS <db_key> TYPE ty_s_key.
    FIELD-SYMBOLS <from> TYPE any.
    FIELD-SYMBOLS <to> TYPE any.

    CLEAR: new_index, changed_index, missing_index, same_count, duplicates.

    lt_key_name = get_names( fields    = fields
                             only_keys = abap_true ).
    lt_all_name = get_names( fields ).

    LOOP AT rows_db ASSIGNING <db_row>.
      CLEAR ls_key.
      ls_key-tabix = sy-tabix.
      ls_key-key   = get_line( row   = <db_row>
                               names = lt_key_name ).
      INSERT ls_key INTO TABLE lt_db.
    ENDLOOP.

    LOOP AT rows_file ASSIGNING <row>.

      lv_tabix = sy-tabix.
      CLEAR ls_key.
      ls_key-tabix = lv_tabix.
      ls_key-key   = get_line( row   = <row>
                               names = lt_key_name ).
      INSERT ls_key INTO TABLE lt_file.
      IF sy-subrc <> 0.
        duplicates = duplicates + 1.
        CONTINUE.
      ENDIF.

      UNASSIGN <db_key>.
      READ TABLE lt_db WITH TABLE KEY key = ls_key-key ASSIGNING <db_key>.
      IF <db_key> IS NOT ASSIGNED.
        INSERT lv_tabix INTO TABLE new_index.
        CONTINUE.
      ENDIF.
      <db_key>-found = abap_true.

      UNASSIGN <db_row>.
      READ TABLE rows_db INDEX <db_key>-tabix ASSIGNING <db_row>.
      IF <db_row> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.

      " what the package does not carry stays as it is in the table
      LOOP AT keep INTO lv_name.
        UNASSIGN: <from>, <to>.
        ASSIGN COMPONENT lv_name OF STRUCTURE <db_row> TO <from>.
        ASSIGN COMPONENT lv_name OF STRUCTURE <row> TO <to>.
        IF <from> IS ASSIGNED AND <to> IS ASSIGNED.
          <to> = <from>.
        ENDIF.
      ENDLOOP.

      IF get_line( row   = <row>
                   names = lt_all_name ) = get_line( row   = <db_row>
                                                     names = lt_all_name ).
        same_count = same_count + 1.
      ELSE.
        INSERT lv_tabix INTO TABLE changed_index.
      ENDIF.

    ENDLOOP.

    LOOP AT lt_db INTO ls_key WHERE found = abap_false.
      INSERT ls_key-tabix INTO TABLE missing_index.
    ENDLOOP.
    SORT missing_index BY table_line.

  ENDMETHOD.

  METHOD get_client_rule.

    " as SM30: the change option of the client is about client-dependent
    " customizing (delivery class C or G)
    IF info-client_dependent = abap_false.
      RETURN.
    ENDIF.
    IF info-contflag <> `C` AND info-contflag <> `G`.
      RETURN.
    ENDIF.

    CASE client-change_option.
      WHEN `1`.
        result = cs_client_rule-recording.
      WHEN `2`.
        result = cs_client_rule-locked.
    ENDCASE.

  ENDMETHOD.

  METHOD pack.

    DATA lt_file TYPE z2ui5_cl_utk_util_context=>ty_t_zip_file.
    DATA ls_file TYPE z2ui5_cl_utk_util_context=>ty_s_zip_file.

    ls_file-name    = mc_manifest.
    ls_file-content = z2ui5_cl_utk_util_context=>conv_get_xstring_by_string(
                          z2ui5_cl_utk_util_context=>json_stringify( package-manifest ) ).
    INSERT ls_file INTO TABLE lt_file.
    INSERT LINES OF package-files INTO TABLE lt_file.

    result = z2ui5_cl_utk_util_context=>zip_pack( lt_file ).

  ENDMETHOD.

  METHOD unpack.

    DATA ls_file TYPE z2ui5_cl_utk_util_context=>ty_s_zip_file.
    DATA lv_json TYPE string.
    DATA lx_error TYPE REF TO cx_root.

    result-files = z2ui5_cl_utk_util_context=>zip_unpack( val ).

    READ TABLE result-files INTO ls_file WITH KEY name = mc_manifest.
    IF sy-subrc <> 0.
      raise( |The archive has no { mc_manifest } - it is no table transfer package| ).
    ENDIF.
    DELETE result-files WHERE name = mc_manifest.

    TRY.
        lv_json = z2ui5_cl_utk_util_context=>conv_get_string_by_xstring( ls_file-content ).
        z2ui5_cl_utk_util_context=>json_parse( EXPORTING val  = lv_json
                                               CHANGING  data = result-manifest ).
      CATCH cx_root INTO lx_error.
        raise( |The { mc_manifest } of the archive cannot be read: { lx_error->get_text( ) }| ).
    ENDTRY.

    IF result-manifest-kind <> mc_kind.
      raise( `The archive is no table transfer package` ).
    ENDIF.
    IF result-manifest-version > mc_version.
      raise( |The package has the layout version { result-manifest-version }, | &&
             |this system reads version { mc_version } - update app-system-cockpit| ).
    ENDIF.

  ENDMETHOD.

  METHOD get_info.

    TYPES:
      BEGIN OF ty_s_dd02l,
        tabclass TYPE c LENGTH 8,
        contflag TYPE c LENGTH 1,
        clidep   TYPE c LENGTH 1,
      END OF ty_s_dd02l.

    DATA lv_name TYPE string.
    DATA lo_type TYPE REF TO cl_abap_typedescr.
    DATA lt_comp TYPE abap_component_tab.
    DATA ls_comp TYPE abap_componentdescr.
    DATA lt_dfies TYPE z2ui5_cl_utk_util_context=>ty_t_dfies.
    DATA ls_dfies TYPE z2ui5_cl_utk_util_context=>ty_s_dfies.
    DATA ls_field TYPE ty_s_field.
    DATA lv_dd02l TYPE string.
    DATA ls_dd02l TYPE ty_s_dd02l.
    DATA lv_tabname TYPE c LENGTH 30.
    DATA lv_dictionary TYPE abap_bool.
    FIELD-SYMBOLS <field> TYPE ty_s_field.

    lv_name = tabname.
    lv_name = to_upper( condense( lv_name ) ).
    result-tabname = lv_name.
    IF check_name( lv_name ) = abap_false.
      RETURN.
    ENDIF.

    " type_not_found is a classic exception - the functional call dumps
    cl_abap_typedescr=>describe_by_name( EXPORTING  p_name         = lv_name
                                         RECEIVING  p_descr_ref    = lo_type
                                         EXCEPTIONS type_not_found = 1
                                                    OTHERS         = 2 ).
    IF sy-subrc <> 0 OR lo_type->kind <> cl_abap_typedescr=>kind_struct.
      RETURN.
    ENDIF.

    " a structure, an append or a view of the dictionary is no table to
    " read rows from and write rows to. By name: DD02L is not released for
    " ABAP Cloud, where the class has to compile as well - there, and
    " wherever it cannot be read, the first SELECT tells
    lv_dd02l   = `DD02L`.
    lv_tabname = lv_name.
    TRY.
        SELECT SINGLE tabclass, contflag, clidep
          FROM (lv_dd02l)
          WHERE tabname  = @lv_tabname
            AND as4local = 'A'
            AND as4vers  = '0000'
          INTO CORRESPONDING FIELDS OF @ls_dd02l.
        IF sy-subrc = 0.
          lv_dictionary   = abap_true.
          result-tabclass = ls_dd02l-tabclass.
          result-contflag = ls_dd02l-contflag.
          IF result-tabclass <> `TRANSP` AND result-tabclass <> `POOL` AND result-tabclass <> `CLUSTER`.
            RETURN.
          ENDIF.
        ENDIF.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

    TRY.
        lt_comp  = z2ui5_cl_utk_util_context=>rtti_get_t_attri_by_table_name( lv_name ).
        lt_dfies = z2ui5_cl_utk_util_context=>rtti_get_t_dfies_by_table_name( lv_name ).
      CATCH cx_root.
        RETURN.
    ENDTRY.

    LOOP AT lt_comp INTO ls_comp.
      IF ls_comp-type IS NOT BOUND OR ls_comp-type->kind <> cl_abap_typedescr=>kind_elem.
        CONTINUE.
      ENDIF.
      CLEAR ls_field.
      ls_field-name     = ls_comp-name.
      ls_field-inttype  = ls_comp-type->type_kind.
      ls_field-length   = ls_comp-type->length.
      ls_field-decimals = ls_comp-type->decimals.
      CLEAR ls_dfies.
      READ TABLE lt_dfies INTO ls_dfies WITH KEY fieldname = ls_comp-name.
      IF sy-subrc = 0.
        ls_field-is_key   = ls_dfies-keyflag.
        ls_field-datatype = ls_dfies-datatype.
      ENDIF.
      INSERT ls_field INTO TABLE result-fields.
    ENDLOOP.

    IF result-fields IS INITIAL.
      RETURN.
    ENDIF.

    " The client is the first field of a client-dependent table. Whether
    " the table is one, the dictionary says (DD02L-CLIDEP) - T000 has a
    " first key field of the type CLNT and is cross-client all the same.
    " Where DD02L cannot be read (ABAP Cloud), the field has to tell: the
    " first key field, CLIENT or MANDT, three characters long
    READ TABLE result-fields INDEX 1 ASSIGNING <field>.
    IF lv_dictionary = abap_true.
      result-client_dependent = ls_dd02l-clidep.
    ELSEIF <field>-is_key = abap_true AND <field>-inttype = `C`
        AND ( <field>-name = `CLIENT` OR <field>-name = `MANDT` )
        AND <field>-length = 3 * cl_abap_char_utilities=>charsize.
      result-client_dependent = abap_true.
    ENDIF.
    <field>-is_client = result-client_dependent.

    result-check_exists = abap_true.

  ENDMETHOD.

  METHOD get_client.

    TYPES:
      BEGIN OF ty_s_t000,
        cccategory TYPE c LENGTH 1,
        cccoractiv TYPE c LENGTH 1,
      END OF ty_s_t000.

    DATA lv_t000 TYPE string.
    DATA lv_where TYPE string.
    DATA ls_t000 TYPE ty_s_t000.

    " by name: T000 is not released for ABAP Cloud. It is cross-client: its
    " MANDT is the key to read, not the client handling of the statement
    lv_t000  = `T000`.
    lv_where = |MANDT = '{ sy-mandt }'|.
    TRY.
        SELECT SINGLE cccategory, cccoractiv
          FROM (lv_t000)
          WHERE (lv_where)
          INTO CORRESPONDING FIELDS OF @ls_t000.
        IF sy-subrc = 0.
          result-role          = ls_t000-cccategory.
          result-change_option = ls_t000-cccoractiv.
        ENDIF.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD count_rows.

    DATA lv_tabname TYPE string.
    DATA lv_where TYPE string.
    DATA lx_error TYPE REF TO cx_root.

    lv_tabname = tabname.
    lv_where   = condition.
    IF check_name( lv_tabname ) = abap_false.
      raise( |{ lv_tabname } is no table name| ).
    ENDIF.
    IF check_condition( lv_where ) = abap_false.
      raise( |{ lv_tabname }: a condition with SELECT in it is not read with| ).
    ENDIF.

    TRY.
        SELECT COUNT(*)
          FROM (lv_tabname)
          WHERE (lv_where)
          INTO @result.
      CATCH cx_root INTO lx_error.
        raise( |{ lv_tabname } cannot be read: { lx_error->get_text( ) }| ).
    ENDTRY.

  ENDMETHOD.

  METHOD read_rows.

    DATA lv_tabname TYPE string.
    DATA lv_where TYPE string.
    DATA lx_error TYPE REF TO cx_root.
    FIELD-SYMBOLS <rows> TYPE STANDARD TABLE.

    lv_tabname = tabname.
    lv_where   = condition.
    IF check_name( lv_tabname ) = abap_false.
      raise( |{ lv_tabname } is no table name| ).
    ENDIF.
    IF check_condition( lv_where ) = abap_false.
      raise( |{ lv_tabname }: a condition with SELECT in it is not read with| ).
    ENDIF.

    result = z2ui5_cl_utk_util_context=>rtti_create_tab_by_name( lv_tabname ).
    IF result IS NOT BOUND.
      raise( |{ lv_tabname } is no table of this system| ).
    ENDIF.
    ASSIGN result->* TO <rows>.

    " past the table buffer: what is exported, compared and backed up is
    " what the database holds
    TRY.
        SELECT *
          FROM (lv_tabname)
          WHERE (lv_where)
          ORDER BY PRIMARY KEY
          INTO TABLE @<rows>
          UP TO @max_rows ROWS
          BYPASSING BUFFER.
      CATCH cx_root INTO lx_error.
        raise( |{ lv_tabname } cannot be read: { lx_error->get_text( ) }| ).
    ENDTRY.

  ENDMETHOD.

  METHOD export_tables.

    DATA ls_request TYPE ty_s_request.
    DATA ls_info TYPE ty_s_info.
    DATA ls_content TYPE ty_s_content.
    DATA ls_file TYPE z2ui5_cl_utk_util_context=>ty_s_zip_file.
    DATA lr_rows TYPE REF TO data.
    DATA lv_read TYPE i.
    DATA lv_stamp TYPE timestamp.
    FIELD-SYMBOLS <rows> TYPE STANDARD TABLE.

    lv_stamp = z2ui5_cl_utk_util_context=>time_get_timestamp( ).
    result-manifest-kind       = mc_kind.
    result-manifest-version    = mc_version.
    result-manifest-sysid      = sy-sysid.
    result-manifest-mandt      = sy-mandt.
    result-manifest-uname      = sy-uname.
    result-manifest-created_at = |{ lv_stamp }|.

    LOOP AT requests INTO ls_request.

      ls_info = get_info( ls_request-tabname ).
      IF ls_info-check_exists = abap_false.
        raise( |{ ls_request-tabname } is no table of this system| ).
      ENDIF.

      " one row more than the limit: only then are there more rows than that
      lv_read = 0.
      IF max_rows > 0.
        lv_read = max_rows + 1.
      ENDIF.
      lr_rows = read_rows( tabname   = ls_info-tabname
                           condition = ls_request-condition
                           max_rows  = lv_read ).
      ASSIGN lr_rows->* TO <rows>.
      IF max_rows > 0 AND lines( <rows> ) > max_rows.
        raise( |{ ls_info-tabname } has more than { max_rows } rows - raise the limit or narrow the table down with a condition| ).
      ENDIF.

      CLEAR ls_content.
      ls_content-tabname   = ls_info-tabname.
      ls_content-filename  = get_filename( ls_info-tabname ).
      ls_content-row_count = lines( <rows> ).
      ls_content-condition = ls_request-condition.
      ls_content-fields    = ls_info-fields.
      DELETE ls_content-fields WHERE is_client = abap_true.
      INSERT ls_content INTO TABLE result-manifest-contents.

      CLEAR ls_file.
      ls_file-name    = ls_content-filename.
      ls_file-content = z2ui5_cl_utk_util_context=>conv_get_xstring_by_string(
                            serialize( rows   = <rows>
                                       fields = ls_info-fields ) ).
      INSERT ls_file INTO TABLE result-files.

      CLEAR <rows>.

    ENDLOOP.

  ENDMETHOD.

  METHOD prepare.

    DATA lv_tabname TYPE string.
    DATA ls_content TYPE ty_s_content.
    DATA ls_file TYPE z2ui5_cl_utk_util_context=>ty_s_zip_file.
    DATA lt_keep TYPE string_table.
    DATA lt_error TYPE string_table.
    DATA lv_message TYPE string.
    DATA lv_error TYPE abap_bool.
    DATA lr_file TYPE REF TO data.
    DATA lr_db TYPE REF TO data.
    DATA lt_new TYPE ty_t_index.
    DATA lt_changed TYPE ty_t_index.
    DATA lt_missing TYPE ty_t_index.
    DATA lv_same TYPE i.
    DATA lv_duplicates TYPE i.
    DATA lv_index TYPE i.
    DATA lt_differs TYPE ty_t_index.
    DATA lx_error TYPE REF TO cx_root.
    FIELD-SYMBOLS <file> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <db> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <write> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <delete> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <same> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <row> TYPE any.

    CLEAR: plan, info, rows_write, rows_delete, rows_same.

    lv_tabname = tabname.
    lv_tabname = to_upper( lv_tabname ).
    plan-tabname = lv_tabname.
    plan-mode    = mode.

    IF plan-mode <> cs_mode-insert_new AND plan-mode <> cs_mode-upsert AND plan-mode <> cs_mode-replace_all.
      plan-check_error = abap_true.
      lv_message = |{ plan-mode } is no import mode|.
      INSERT lv_message INTO TABLE plan-messages.
      RETURN.
    ENDIF.

    READ TABLE package-manifest-contents INTO ls_content WITH KEY tabname = lv_tabname.
    IF sy-subrc <> 0.
      plan-check_error = abap_true.
      lv_message = `The table is not part of the package`.
      INSERT lv_message INTO TABLE plan-messages.
      RETURN.
    ENDIF.
    plan-rows_file = ls_content-row_count.

    info = get_info( lv_tabname ).
    IF info-check_exists = abap_false.
      plan-check_error = abap_true.
      lv_message = `No table of this name in this system`.
      INSERT lv_message INTO TABLE plan-messages.
      RETURN.
    ENDIF.

    compare_fields( EXPORTING fields_file   = ls_content-fields
                              fields_target = info-fields
                    IMPORTING messages      = plan-messages
                              check_error   = lv_error
                              keep          = lt_keep ).
    IF lv_error = abap_true.
      plan-check_error = abap_true.
      RETURN.
    ENDIF.

    " a package with a part of the rows does not say which of the other
    " rows of the table would have to go
    IF plan-mode = cs_mode-replace_all AND ls_content-condition IS NOT INITIAL.
      plan-check_error = abap_true.
      lv_message = |The package holds only the rows WHERE { ls_content-condition } - the table cannot be replaced with it|.
      INSERT lv_message INTO TABLE plan-messages.
      RETURN.
    ENDIF.

    READ TABLE package-files INTO ls_file WITH KEY name = ls_content-filename.
    IF sy-subrc <> 0.
      plan-check_error = abap_true.
      lv_message = |The package has no file { ls_content-filename }|.
      INSERT lv_message INTO TABLE plan-messages.
      RETURN.
    ENDIF.

    TRY.

        lr_file = z2ui5_cl_utk_util_context=>rtti_create_tab_by_name( lv_tabname ).
        ASSIGN lr_file->* TO <file>.
        deserialize( EXPORTING content = z2ui5_cl_utk_util_context=>conv_get_string_by_xstring( ls_file-content )
                     IMPORTING errors  = lt_error
                     CHANGING  rows    = <file> ).
        IF lt_error IS NOT INITIAL.
          plan-check_error = abap_true.
          INSERT LINES OF lt_error INTO TABLE plan-messages.
          RETURN.
        ENDIF.
        " a file that was cut off, or edited by hand
        IF lines( <file> ) <> ls_content-row_count.
          plan-check_error = abap_true.
          lv_message = |The file { ls_content-filename } has { lines( <file> ) } rows, | &&
                       |the manifest says { ls_content-row_count } - the package is damaged|.
          INSERT lv_message INTO TABLE plan-messages.
          RETURN.
        ENDIF.

        lr_db = read_rows( lv_tabname ).
        ASSIGN lr_db->* TO <db>.
        plan-rows_db = lines( <db> ).

        compare( EXPORTING rows_db       = <db>
                           fields        = info-fields
                           keep          = lt_keep
                 IMPORTING new_index     = lt_new
                           changed_index = lt_changed
                           missing_index = lt_missing
                           same_count    = lv_same
                           duplicates    = lv_duplicates
                 CHANGING  rows_file     = <file> ).

      CATCH cx_root INTO lx_error.
        plan-check_error = abap_true.
        lv_message = lx_error->get_text( ).
        INSERT lv_message INTO TABLE plan-messages.
        RETURN.
    ENDTRY.

    IF lv_duplicates > 0.
      plan-check_error = abap_true.
      lv_message = |{ lv_duplicates } rows of the package have a key another row of it has as well|.
      INSERT lv_message INTO TABLE plan-messages.
      RETURN.
    ENDIF.

    plan-to_insert = lines( lt_new ).
    plan-unchanged = lv_same.
    IF plan-mode = cs_mode-insert_new.
      plan-skipped = lines( lt_changed ).
    ELSE.
      plan-to_update = lines( lt_changed ).
    ENDIF.
    IF plan-mode = cs_mode-replace_all.
      plan-to_delete = lines( lt_missing ).
    ENDIF.

    rows_write  = z2ui5_cl_utk_util_context=>rtti_create_tab_by_name( lv_tabname ).
    rows_delete = z2ui5_cl_utk_util_context=>rtti_create_tab_by_name( lv_tabname ).
    ASSIGN rows_write->* TO <write>.
    ASSIGN rows_delete->* TO <delete>.

    LOOP AT lt_new INTO lv_index.
      READ TABLE <file> INDEX lv_index ASSIGNING <row>.
      INSERT <row> INTO TABLE <write>.
    ENDLOOP.
    IF plan-mode <> cs_mode-insert_new.
      LOOP AT lt_changed INTO lv_index.
        READ TABLE <file> INDEX lv_index ASSIGNING <row>.
        INSERT <row> INTO TABLE <write>.
      ENDLOOP.
    ENDIF.
    IF plan-mode = cs_mode-replace_all.
      LOOP AT lt_missing INTO lv_index.
        READ TABLE <db> INDEX lv_index ASSIGNING <row>.
        INSERT <row> INTO TABLE <delete>.
      ENDLOOP.
    ENDIF.

    " the rows of the package that are neither new nor changed
    IF rows_same IS REQUESTED.
      rows_same = z2ui5_cl_utk_util_context=>rtti_create_tab_by_name( lv_tabname ).
      ASSIGN rows_same->* TO <same>.
      lt_differs = lt_new.
      INSERT LINES OF lt_changed INTO TABLE lt_differs.
      SORT lt_differs BY table_line.
      LOOP AT <file> ASSIGNING <row>.
        lv_index = sy-tabix.
        READ TABLE lt_differs WITH KEY table_line = lv_index BINARY SEARCH TRANSPORTING NO FIELDS.
        IF sy-subrc <> 0.
          INSERT <row> INTO TABLE <same>.
        ENDIF.
      ENDLOOP.
    ENDIF.

  ENDMETHOD.

  METHOD simulate_table.

    prepare( EXPORTING package = package
                       tabname = tabname
                       mode    = mode
             IMPORTING plan    = result ).

  ENDMETHOD.

  METHOD import_table.

    DATA ls_info TYPE ty_s_info.
    DATA lr_write TYPE REF TO data.
    DATA lr_delete TYPE REF TO data.
    DATA lr_same TYPE REF TO data.
    DATA lv_tabname TYPE string.
    DATA lv_message TYPE string.
    DATA lv_subrc TYPE i.
    DATA lx_error TYPE REF TO cx_root.
    FIELD-SYMBOLS <write> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <delete> TYPE STANDARD TABLE.

    prepare( EXPORTING package     = package
                       tabname     = tabname
                       mode        = mode
             IMPORTING plan        = result
                       info        = ls_info
                       rows_write  = lr_write
                       rows_delete = lr_delete
                       rows_same   = lr_same ).
    lv_tabname = result-tabname.

    IF result-check_error = abap_true.
      READ TABLE result-messages INTO lv_message INDEX lines( result-messages ).
      raise( |{ lv_tabname }: { lv_message }| ).
    ENDIF.

    " the rows of the table may have changed since the test run the user
    " confirmed - then this is no longer the import that was confirmed
    IF expected IS SUPPLIED
        AND ( expected-to_insert <> result-to_insert
           OR expected-to_update <> result-to_update
           OR expected-to_delete <> result-to_delete
           OR expected-unchanged <> result-unchanged
           OR expected-skipped   <> result-skipped ).
      raise( |{ lv_tabname }: the rows of the table or the package changed since the test run - run it again| ).
    ENDIF.

    ASSIGN lr_write->* TO <write>.
    ASSIGN lr_delete->* TO <delete>.

    TRY.

        IF <delete> IS NOT INITIAL.
          " sy-subrc 4 only means a row was no longer in the database
          DELETE (lv_tabname) FROM TABLE @<delete>.
        ENDIF.

        IF <write> IS NOT INITIAL.
          IF result-mode = cs_mode-insert_new.
            INSERT (lv_tabname) FROM TABLE @<write>.
          ELSE.
            MODIFY (lv_tabname) FROM TABLE @<write>.
          ENDIF.
          lv_subrc = sy-subrc.
        ENDIF.

      CATCH cx_root INTO lx_error.
        raise( |{ lv_tabname }: { lx_error->get_text( ) }| ).
    ENDTRY.

    IF lv_subrc <> 0.
      raise( |{ lv_tabname }: not every row could be written| ).
    ENDIF.

    IF transport-task IS INITIAL OR transport-locl = abap_true.
      RETURN.
    ENDIF.

    TRY.
        z2ui5_cl_utk_pop_show_tr=>add_data_to_tranport( ir_data      = lr_write
                                                        iv_tabname   = lv_tabname
                                                        is_transport = transport
                                                        iv_commit    = abap_false ).
        z2ui5_cl_utk_pop_show_tr=>add_data_to_tranport( ir_data      = lr_delete
                                                        iv_tabname   = lv_tabname
                                                        is_transport = transport
                                                        iv_commit    = abap_false ).
        IF record_unchanged = abap_true.
          z2ui5_cl_utk_pop_show_tr=>add_data_to_tranport( ir_data      = lr_same
                                                          iv_tabname   = lv_tabname
                                                          is_transport = transport
                                                          iv_commit    = abap_false ).
        ENDIF.
      CATCH cx_root INTO lx_error.
        raise( |{ lv_tabname }: the transport request did not take the rows - { lx_error->get_text( ) }| ).
    ENDTRY.

  ENDMETHOD.

  METHOD lock_params.

    DATA ls_param TYPE z2ui5_cl_utk_util_context=>ty_s_lock_param.

    ls_param-name  = `MODE_RSTABLE`.
    ls_param-value = `E`.
    INSERT ls_param INTO TABLE result.
    ls_param-name  = `TABNAME`.
    ls_param-value = info-tabname.
    INSERT ls_param INTO TABLE result.
    IF info-client_dependent = abap_true.
      ls_param-name  = `VARKEY`.
      ls_param-value = sy-mandt.
      INSERT ls_param INTO TABLE result.
    ENDIF.
    " the lock stays with this session whatever a COMMIT WORK does - it is
    " released by unlock_table( )
    ls_param-name  = `_SCOPE`.
    ls_param-value = `1`.
    INSERT ls_param INTO TABLE result.

  ENDMETHOD.

  METHOD lock_table.

    DATA lv_ok TYPE abap_bool.
    DATA lv_message TYPE string.

    IF z2ui5_cl_utk_util_context=>check_abap_cloud( ) = abap_true.
      RETURN.
    ENDIF.

    z2ui5_cl_utk_util_context=>lock_call_function( EXPORTING val     = `ENQUEUE_E_TABLE`
                                                             t_param = lock_params( info )
                                                   IMPORTING result  = lv_ok
                                                             message = lv_message ).
    IF lv_ok = abap_true.
      RETURN.
    ENDIF.
    result = lv_message.
    IF result IS INITIAL.
      result = |{ info-tabname } could not be locked|.
    ENDIF.

  ENDMETHOD.

  METHOD unlock_table.

    DATA lt_param TYPE z2ui5_cl_utk_util_context=>ty_t_lock_param.

    IF z2ui5_cl_utk_util_context=>check_abap_cloud( ) = abap_true.
      RETURN.
    ENDIF.

    lt_param = lock_params( info ).
    z2ui5_cl_utk_util_context=>lock_call_function( val     = `DEQUEUE_E_TABLE`
                                                   t_param = lt_param ).

  ENDMETHOD.

ENDCLASS.
