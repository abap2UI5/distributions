"! The authorization decision of the system cockpit, and the default when the
"! system has not made one of its own. check( ) is what the apps ask; it goes
"! to the instance set with set_instance( ), else to the one class in the
"! system that implements z2ui5_if_asc_auth (found by its interface, like
"! abap2UI5's user exit and ui-toolkit's z2ui5_cl_utk_layo_auth), else to
"! this class.
"!
"! The default, Standard ABAP: a tool is allowed when the user may start the
"! SAP transaction it stands for (S_TCODE, get_tcode( )) - SLG1 the
"! application log, SE01 the transport of copies, SM37 the jobs, SCDO the
"! change documents (the report RSSCD100 has no transaction of its own; SCDO
"! is the transaction of the change document objects on every release),
"! SNRO the number ranges, SM12 the locks, OAOR the documents of the
"! Business Document Service (displayed and deleted), SM58 the tRFC and qRFC
"! monitor, WE02 the IDocs, ST22 the short dumps, SBWP the approval inbox
"! (displayed and worked on - the inbox is the user's own; the inbox of
"! another user, inbox_other_user, is refused). Scheduling a job needs SM36;
"! cancelling one SM37 and S_BTCH_JOB with the job action DELE. Deleting a lock entry needs
"! S_ADMI_FCD = ENQA on top, the check SM12 makes. The table tools keep what
"! they did before the hook: a table is displayed and maintained where the
"! user may display it (S_TABU_DIS / S_TABU_NAM, the check of SE16); the
"! tools as a whole (no object) are open to every user. The table transfer
"! exports a table the user may display, and imports only into a table of
"! the customer (check_customer_table( )) the user may change - S_TABU_DIS
"! or S_TABU_NAM with the activity 02, and S_TABU_CLI for a cross-client
"! table, the checks of SM30. An import into a productive client
"! (table_import_prod) is refused. The mass transport needs the start
"! authorization of SE09, the transport organizer, and records a table the
"! user may change - the change authorization of SM30 as for an import, for
"! a table of SAP as well (table_transport).
"!
"! ABAP Cloud has no transaction codes: the tools that work there
"! (cloud_supported( )) are allowed - access is given by the business
"! catalog that launches the app -, the others are refused.
CLASS z2ui5_cl_asc_auth DEFINITION
  PUBLIC FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES z2ui5_if_asc_auth.

    "! the decision for the current user - see z2ui5_if_asc_auth=&gt;cs_action
    CLASS-METHODS check
      IMPORTING
        !action       TYPE string
        !object       TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! a tool can run on this system (cloud_supported( ) on ABAP Cloud) and
    "! the current user may use it (check( ) without object) - what the
    "! start page shows a tile for
    CLASS-METHODS check_available
      IMPORTING
        !action       TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! abap_true for the actions whose tool works on ABAP Cloud - the others
    "! read tables or call modules that are not released there
    CLASS-METHODS cloud_supported
      IMPORTING
        !action       TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! the SAP transaction whose start authorization the default asks for an
    "! action - empty for an action without one
    CLASS-METHODS get_tcode
      IMPORTING
        !action       TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! abap_true for a table of the customer: a name in Z or Y, or a name
    "! in a namespace whose table was not delivered by SAP (the original
    "! system of its directory entry, TADIR-SRCSYSTEM, is not SAP). The
    "! default lets the table transfer import into such a table only
    CLASS-METHODS check_customer_table
      IMPORTING
        tabname       TYPE clike
        srcsystem     TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! the active implementation: the one set, else the one found, else this class
    CLASS-METHODS get_instance
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_if_asc_auth.

    "! replaces the lookup - for a test, or for an installation that wants to
    "! choose the class itself instead of being found. An unbound reference
    "! restores the lookup
    CLASS-METHODS set_instance
      IMPORTING
        val TYPE REF TO z2ui5_if_asc_auth OPTIONAL.

  PROTECTED SECTION.

  PRIVATE SECTION.
    CLASS-DATA gi_instance TYPE REF TO z2ui5_if_asc_auth.
    CLASS-DATA gv_looked_up TYPE abap_bool.

    "! the name of the class implementing the interface, empty when there is
    "! none but the shipped one; never raises
    CLASS-METHODS lookup_class
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS type_name_of
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    "! the default for an import into a table on Standard ABAP: a table of
    "! the customer (customer_only), and the change authorization SM30 asks
    "! for
    METHODS check_table_change
      IMPORTING
        !object        TYPE string
        customer_only  TYPE abap_bool DEFAULT abap_true
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! the default on Standard ABAP - may raise z2ui5_cx_utk_util_error,
    "! the caller catches
    METHODS check_standard
      IMPORTING
        !action       TYPE string
        !object       TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

ENDCLASS.


CLASS z2ui5_cl_asc_auth IMPLEMENTATION.

  METHOD check.

    DATA li_auth TYPE REF TO z2ui5_if_asc_auth.
    DATA lv_object TYPE string.

    lv_object = object.
    li_auth = get_instance( ).
    result = li_auth->check_authorized( action = action
                                        object = lv_object ).

  ENDMETHOD.

  METHOD check_available.

    IF z2ui5_cl_utk_util_context=>check_abap_cloud( ) = abap_true
        AND cloud_supported( action ) = abap_false.
      result = abap_false.
      RETURN.
    ENDIF.
    result = check( action ).

  ENDMETHOD.

  METHOD cloud_supported.

    CASE action.
      WHEN z2ui5_if_asc_auth=>cs_action-table_display
          OR z2ui5_if_asc_auth=>cs_action-table_maintain
          OR z2ui5_if_asc_auth=>cs_action-table_export
          OR z2ui5_if_asc_auth=>cs_action-table_import
          OR z2ui5_if_asc_auth=>cs_action-log_display
          OR z2ui5_if_asc_auth=>cs_action-chdoc_display
          OR z2ui5_if_asc_auth=>cs_action-job_display
          OR z2ui5_if_asc_auth=>cs_action-job_cancel
          OR z2ui5_if_asc_auth=>cs_action-job_schedule.
        result = abap_true.
      WHEN OTHERS.
        result = abap_false.
    ENDCASE.

  ENDMETHOD.

  METHOD get_tcode.

    CASE action.
      WHEN z2ui5_if_asc_auth=>cs_action-log_display.
        result = `SLG1`.
      WHEN z2ui5_if_asc_auth=>cs_action-toc_display
          OR z2ui5_if_asc_auth=>cs_action-toc_create.
        result = `SE01`.
      WHEN z2ui5_if_asc_auth=>cs_action-job_display
          OR z2ui5_if_asc_auth=>cs_action-job_cancel.
        result = `SM37`.
      WHEN z2ui5_if_asc_auth=>cs_action-job_schedule.
        result = `SM36`.
      WHEN z2ui5_if_asc_auth=>cs_action-rfc_display.
        result = `SM58`.
      WHEN z2ui5_if_asc_auth=>cs_action-idoc_display.
        result = `WE02`.
      WHEN z2ui5_if_asc_auth=>cs_action-dump_display.
        result = `ST22`.
      WHEN z2ui5_if_asc_auth=>cs_action-inbox_display
          OR z2ui5_if_asc_auth=>cs_action-inbox_decide
          OR z2ui5_if_asc_auth=>cs_action-inbox_reserve
          OR z2ui5_if_asc_auth=>cs_action-inbox_forward.
        result = `SBWP`.
      WHEN z2ui5_if_asc_auth=>cs_action-chdoc_display.
        result = `SCDO`.
      WHEN z2ui5_if_asc_auth=>cs_action-numrange_display.
        result = `SNRO`.
      WHEN z2ui5_if_asc_auth=>cs_action-lock_display
          OR z2ui5_if_asc_auth=>cs_action-lock_delete.
        result = `SM12`.
      WHEN z2ui5_if_asc_auth=>cs_action-table_transport.
        result = `SE09`.
      WHEN z2ui5_if_asc_auth=>cs_action-bds_display
          OR z2ui5_if_asc_auth=>cs_action-bds_delete.
        result = `OAOR`.
      WHEN OTHERS.
        CLEAR result.
    ENDCASE.

  ENDMETHOD.

  METHOD get_instance.

    DATA li_auth TYPE REF TO z2ui5_if_asc_auth.
    DATA lv_class TYPE string.

    IF gi_instance IS BOUND.
      result = gi_instance.
      RETURN.
    ENDIF.

    " the lookup is a repository read - once per session is enough, and a
    " system without an implementation answers the same every time
    IF gv_looked_up = abap_false.
      gv_looked_up = abap_true.
      lv_class = lookup_class( ).
      IF lv_class IS NOT INITIAL.
        TRY.
            CREATE OBJECT li_auth TYPE (lv_class).
            gi_instance = li_auth.
          CATCH cx_root ##NO_HANDLER.
            " a class that cannot be created (abstract, no public constructor)
            " leaves the default in place
        ENDTRY.
      ENDIF.
    ENDIF.

    IF gi_instance IS NOT BOUND.
      CREATE OBJECT gi_instance TYPE z2ui5_cl_asc_auth.
    ENDIF.

    result = gi_instance.

  ENDMETHOD.

  METHOD set_instance.

    gi_instance = val.
    " an unbound reference restores the lookup
    gv_looked_up = abap_false.

  ENDMETHOD.

  METHOD lookup_class.

    " the names come from typed, unbound references and not from literals:
    " the compiler checks them, and the namespace rename rewrites them - a
    " literal survives the rename and then names an interface that no
    " longer exists
    DATA li_auth    TYPE REF TO z2ui5_if_asc_auth.
    DATA lo_shipped TYPE REF TO z2ui5_cl_asc_auth.
    DATA lv_intf    TYPE string.
    DATA lv_shipped TYPE string.
    DATA lt_class   TYPE z2ui5_cl_utk_util_context=>ty_t_classes.
    DATA ls_class   TYPE z2ui5_cl_utk_util_context=>ty_s_class_descr.

    TRY.
        lv_intf    = type_name_of( li_auth ).
        lv_shipped = type_name_of( lo_shipped ).

        lt_class = z2ui5_cl_utk_util_context=>rtti_get_classes_impl_intf( lv_intf ).
        DELETE lt_class WHERE classname = lv_shipped.

        " reproducible when a system carries more than one: the first by name
        SORT lt_class BY classname.
        READ TABLE lt_class INTO ls_class INDEX 1.
        IF sy-subrc = 0.
          result = ls_class-classname.
        ENDIF.

      CATCH cx_root ##NO_HANDLER.
        " no repository access, no implementation: the default applies
    ENDTRY.

  ENDMETHOD.

  METHOD type_name_of.

    DATA lo_descr TYPE REF TO cl_abap_typedescr.
    DATA lo_ref   TYPE REF TO cl_abap_refdescr.

    lo_descr = cl_abap_typedescr=>describe_by_data( val ).
    lo_ref ?= lo_descr.
    result = lo_ref->get_referenced_type( )->get_relative_name( ).

  ENDMETHOD.

  METHOD z2ui5_if_asc_auth~check_authorized.

    TRY.
        IF z2ui5_cl_utk_util_context=>check_abap_cloud( ) = abap_true.
          " no transaction codes: the business catalog decides who launches
          " the app; a table is checked by its name all the same
          result = cloud_supported( action ).
          IF result = abap_true AND object IS NOT INITIAL
              AND ( action = z2ui5_if_asc_auth=>cs_action-table_display
                 OR action = z2ui5_if_asc_auth=>cs_action-table_maintain
                 OR action = z2ui5_if_asc_auth=>cs_action-table_export
                 OR action = z2ui5_if_asc_auth=>cs_action-table_import ).
            result = z2ui5_cl_utk_util_context=>auth_check_table_display( object ).
          ENDIF.
          RETURN.
        ENDIF.

        result = check_standard( action = action
                                 object = object ).

      CATCH cx_root.
        " a check that cannot be made is no permission
        result = abap_false.
    ENDTRY.

  ENDMETHOD.

  METHOD check_customer_table.

    DATA lv_name TYPE string.
    DATA lv_srcsystem TYPE string.

    lv_name = tabname.
    lv_name = to_upper( condense( lv_name ) ).
    IF lv_name = ``.
      RETURN.
    ENDIF.

    IF lv_name(1) = `Z` OR lv_name(1) = `Y`.
      result = abap_true.
      RETURN.
    ENDIF.

    " a namespace is the customer's, a partner's - or SAP's (/SCWM/,
    " /SAPAPO/): the original system of the table tells them apart
    lv_srcsystem = srcsystem.
    lv_srcsystem = to_upper( condense( lv_srcsystem ) ).
    IF lv_name(1) = `/` AND lv_srcsystem <> `` AND lv_srcsystem <> `SAP`.
      result = abap_true.
    ENDIF.

  ENDMETHOD.

  METHOD check_table_change.

    TYPES:
      BEGIN OF ty_s_dd02l,
        clidep TYPE c LENGTH 1,
      END OF ty_s_dd02l.

    DATA lv_name TYPE string.
    DATA lv_table TYPE c LENGTH 40.
    DATA lv_tabname TYPE c LENGTH 30.
    DATA lv_group TYPE c LENGTH 4.
    DATA lv_srcsystem TYPE c LENGTH 10.
    DATA lv_tab TYPE string.
    DATA ls_dd02l TYPE ty_s_dd02l.
    DATA lv_cross_client TYPE abap_bool.

    " the name goes into FROM ( ... ) as it is - a plain name only
    lv_name = to_upper( condense( object ) ).
    IF lv_name = `` OR strlen( lv_name ) > 30.
      RETURN.
    ENDIF.
    IF lv_name CN `ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_/`.
      RETURN.
    ENDIF.
    lv_table   = lv_name.
    lv_tabname = lv_name.

    " by name: the dictionary tables are not released for ABAP Cloud, where
    " the class has to compile as well. What cannot be read stays empty -
    " an original system that is not known is no table of the customer
    TRY.
        lv_tab = `TADIR`.
        SELECT SINGLE srcsystem
          FROM (lv_tab)
          WHERE pgmid    = 'R3TR'
            AND object   = 'TABL'
            AND obj_name = @lv_table
          INTO @lv_srcsystem.
        IF sy-subrc <> 0.
          CLEAR lv_srcsystem.
        ENDIF.
      CATCH cx_root.
        CLEAR lv_srcsystem.
    ENDTRY.
    IF customer_only = abap_true
        AND check_customer_table( tabname   = lv_name
                                  srcsystem = lv_srcsystem ) = abap_false.
      RETURN.
    ENDIF.

    TRY.
        lv_tab = `TDDAT`.
        SELECT SINGLE cclass
          FROM (lv_tab)
          WHERE tabname = @lv_tabname
          INTO @lv_group.
        IF sy-subrc <> 0.
          CLEAR lv_group.
        ENDIF.
      CATCH cx_root.
        CLEAR lv_group.
    ENDTRY.
    IF lv_group IS INITIAL.
      lv_group = `&NC&`.
    ENDIF.

    result = z2ui5_cl_utk_util_context=>auth_check( object   = `S_TABU_DIS`
                                                    field    = `DICBERCLS`
                                                    value    = lv_group
                                                    activity = `02` ).
    IF result = abap_false.
      result = z2ui5_cl_utk_util_context=>auth_check( object   = `S_TABU_NAM`
                                                      field    = `TABLE`
                                                      value    = lv_tabname
                                                      activity = `02` ).
    ENDIF.
    IF result = abap_false.
      RETURN.
    ENDIF.

    " a cross-client table needs S_TABU_CLI on top, as in SM30 - an object
    " without ACTVT, so the activity stays empty. A table the dictionary
    " does not answer for counts as cross-client
    lv_cross_client = abap_true.
    TRY.
        lv_tab = `DD02L`.
        SELECT SINGLE clidep
          FROM (lv_tab)
          WHERE tabname  = @lv_tabname
            AND as4local = 'A'
            AND as4vers  = '0000'
          INTO CORRESPONDING FIELDS OF @ls_dd02l.
        IF sy-subrc = 0 AND ls_dd02l-clidep = abap_true.
          lv_cross_client = abap_false.
        ENDIF.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.
    IF lv_cross_client = abap_true.
      result = z2ui5_cl_utk_util_context=>auth_check( object   = `S_TABU_CLI`
                                                      field    = `CLIIDMAINT`
                                                      value    = `X`
                                                      activity = `` ).
    ENDIF.

  ENDMETHOD.

  METHOD check_standard.

    DATA lv_tcode TYPE string.

    CASE action.

      WHEN z2ui5_if_asc_auth=>cs_action-table_display
          OR z2ui5_if_asc_auth=>cs_action-table_maintain
          OR z2ui5_if_asc_auth=>cs_action-table_export.
        " as before the hook: the tools are open, a table is shown where the
        " user may display it
        IF object IS INITIAL.
          result = abap_true.
        ELSE.
          result = z2ui5_cl_utk_util_context=>auth_check_table_display( object ).
        ENDIF.
        RETURN.

      WHEN z2ui5_if_asc_auth=>cs_action-table_import.
        " the tool is the one of the export; a table is written where it
        " is the customer's and the user may change it
        IF object IS INITIAL.
          result = abap_true.
        ELSE.
          result = check_table_change( object ).
        ENDIF.
        RETURN.

      WHEN z2ui5_if_asc_auth=>cs_action-table_transport.
        " the tool: the transport organizer; a table: changed where the
        " user may change it - customizing of SAP is recorded as well
        IF object IS INITIAL.
          result = z2ui5_cl_utk_util_context=>auth_check_tcode( get_tcode( action ) ).
        ELSE.
          result = check_table_change( object        = object
                                       customer_only = abap_false ).
        ENDIF.
        RETURN.

      WHEN z2ui5_if_asc_auth=>cs_action-table_import_prod.
        " a productive client takes no rows from a file - a system that
        " wants it says so in a class of its own
        result = abap_false.
        RETURN.

      WHEN z2ui5_if_asc_auth=>cs_action-lock_delete.
        " SM12 deletes an entry only with S_ADMI_FCD = ENQA - an object
        " without ACTVT, so the activity stays empty
        IF z2ui5_cl_utk_util_context=>auth_check_tcode( get_tcode( action ) ) = abap_false.
          result = abap_false.
          RETURN.
        ENDIF.
        result = z2ui5_cl_utk_util_context=>auth_check( object   = `S_ADMI_FCD`
                                                        field    = `S_ADMI_FCD`
                                                        value    = `ENQA`
                                                        activity = `` ).
        RETURN.

      WHEN z2ui5_if_asc_auth=>cs_action-job_cancel.
        " SM37 deletes or aborts a job with S_BTCH_JOB, job action DELE - an
        " object without ACTVT, so the activity stays empty
        IF z2ui5_cl_utk_util_context=>auth_check_tcode( get_tcode( action ) ) = abap_false.
          result = abap_false.
          RETURN.
        ENDIF.
        result = z2ui5_cl_utk_util_context=>auth_check( object   = `S_BTCH_JOB`
                                                        field    = `JOBACTION`
                                                        value    = `DELE`
                                                        activity = `` ).
        RETURN.

    ENDCASE.

    lv_tcode = get_tcode( action ).
    IF lv_tcode IS INITIAL.
      " an action this class does not know is refused
      result = abap_false.
      RETURN.
    ENDIF.
    result = z2ui5_cl_utk_util_context=>auth_check_tcode( lv_tcode ).

  ENDMETHOD.

ENDCLASS.
