CLASS /ca2ui5/cl_ui5_ajs_rilib DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    CLASS-METHODS create_path_refs_init
      IMPORTING
        !it_data_refs       TYPE /ca2ui5/if_ui5_ajs_rinit=>tty_data_refs
      RETURNING
        VALUE(ri_refs_init) TYPE REF TO /ca2ui5/if_ui5_ajs_rinit
      RAISING
        /ca2ui5/cx_ui5_ajs_error.

ENDCLASS.



CLASS /ca2ui5/cl_ui5_ajs_rilib IMPLEMENTATION.


  METHOD create_path_refs_init.
    CREATE OBJECT ri_refs_init TYPE lcl_path_refs_init
      EXPORTING
        it_data_refs = it_data_refs.
  ENDMETHOD.
ENDCLASS.
