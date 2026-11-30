"! The authorization hook of the system cockpit: may the current user run a
"! tool, or an action of a tool, on an object. The addon ships no
"! authorization object - an AUTHORITY-CHECK against an object that does not
"! exist in the customer system is always refused, and a .suso cannot be
"! written by hand for every release the addon runs on. Instead a system
"! decides through a class that implements this interface: the apps find it
"! by its interface (the way abap2UI5 finds its user exit, and ui-toolkit
"! its z2ui5_if_utk_layo_auth), create it and ask it before they show or
"! change anything. Without such a class the shipped default
"! z2ui5_cl_asc_auth applies - see there.
"! Only one implementing class may exist in a system - the lookup takes the
"! first by name and the result is not what two authors intended.
INTERFACE z2ui5_if_asc_auth
  PUBLIC.

  CONSTANTS:
    BEGIN OF cs_action,
      "! display the rows of a table - object: the table, empty for the tool
      table_display    TYPE string VALUE `TABLE_DISPLAY`,
      "! maintain the rows of a table - object: the table, empty for the tool
      table_maintain   TYPE string VALUE `TABLE_MAINTAIN`,
      "! the table transfer: write the rows of a table into a transfer
      "! package - object: the table, empty for the tool
      table_export     TYPE string VALUE `TABLE_EXPORT`,
      "! the table transfer: write the rows of a transfer package into a
      "! table - object: the table
      table_import     TYPE string VALUE `TABLE_IMPORT`,
      "! the table transfer: write into a productive client (T000-CCCATEGORY
      "! = P) - asked once per import, without an object
      table_import_prod TYPE string VALUE `TABLE_IMPORT_PROD`,
      "! the mass transport: record all entries of a table on a transport
      "! request - object: the table, empty for the tool
      table_transport  TYPE string VALUE `TABLE_TRANSPORT`,
      "! the application log (SLG1) - object: the log object, empty for the tool
      log_display      TYPE string VALUE `LOG_DISPLAY`,
      "! the list of requests of the transport of copies tool
      toc_display      TYPE string VALUE `TOC_DISPLAY`,
      "! create, release and import a transport of copies - object: the
      "! source request
      toc_create       TYPE string VALUE `TOC_CREATE`,
      "! background jobs (SM37)
      job_display      TYPE string VALUE `JOB_DISPLAY`,
      "! change documents - object: the change document object class, empty
      "! for the tool
      chdoc_display    TYPE string VALUE `CHDOC_DISPLAY`,
      "! number range intervals (SNRO / SNUM)
      numrange_display TYPE string VALUE `NUMRANGE_DISPLAY`,
      "! lock entries (SM12)
      lock_display     TYPE string VALUE `LOCK_DISPLAY`,
      "! delete lock entries (SM12) - object: the lock object (table) of the entry
      lock_delete      TYPE string VALUE `LOCK_DELETE`,
      "! the documents of the Business Document Service (OAOR) - object: the
      "! BDS class, empty for the tool
      bds_display      TYPE string VALUE `BDS_DISPLAY`,
      "! delete a BDS document - object: the BDS class of the document
      bds_delete       TYPE string VALUE `BDS_DELETE`,
    END OF cs_action.

  "! abap_true when the current user may perform the action (cs_action) on
  "! the object - an empty object asks for the tool as a whole: the start
  "! page shows a tile only where the answer is abap_true. A denial ends in
  "! a message to the user; nothing is shown or written.
  METHODS check_authorized
    IMPORTING
      !action       TYPE string
      !object       TYPE string OPTIONAL
    RETURNING
      VALUE(result) TYPE abap_bool.

ENDINTERFACE.
