CLASS ltcl_select DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS add
      IMPORTING
        fieldname TYPE clike
        keyflag   TYPE abap_bool OPTIONAL
        datatype  TYPE clike OPTIONAL
        leng      TYPE i OPTIONAL
      CHANGING
        dfies     TYPE zabap2ui5_cl_utk_util_context=>ty_t_dfies.

    METHODS client_by_type FOR TESTING.
    METHODS client_by_name FOR TESTING.
    METHODS no_client FOR TESTING.
ENDCLASS.


CLASS ltcl_select IMPLEMENTATION.

  METHOD add.

    DATA ls_dfies TYPE zabap2ui5_cl_utk_util_context=>ty_s_dfies.

    ls_dfies-fieldname = fieldname.
    ls_dfies-keyflag   = keyflag.
    ls_dfies-datatype  = datatype.
    ls_dfies-leng      = leng.
    INSERT ls_dfies INTO TABLE dfies.

  ENDMETHOD.

  METHOD client_by_type.

    DATA lt_dfies TYPE zabap2ui5_cl_utk_util_context=>ty_t_dfies.

    add( EXPORTING fieldname = `CLNT_FIELD` keyflag = abap_true datatype = `CLNT` leng = 3
         CHANGING  dfies     = lt_dfies ).
    add( EXPORTING fieldname = `PLANT` keyflag = abap_true datatype = `CHAR` leng = 4
         CHANGING  dfies     = lt_dfies ).

    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_select=>get_client_field( lt_dfies )
                                        exp = `CLNT_FIELD` ).

  ENDMETHOD.

  METHOD client_by_name.

    DATA lt_dfies TYPE zabap2ui5_cl_utk_util_context=>ty_t_dfies.

    " ABAP Cloud names no dictionary type
    add( EXPORTING fieldname = `CLIENT` keyflag = abap_true leng = 3
         CHANGING  dfies     = lt_dfies ).
    add( EXPORTING fieldname = `PLANT` keyflag = abap_true leng = 4
         CHANGING  dfies     = lt_dfies ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_select=>get_client_field( lt_dfies )
                                        exp = `CLIENT` ).

    CLEAR lt_dfies.
    add( EXPORTING fieldname = `MANDT` keyflag = abap_true datatype = `CHAR` leng = 3
         CHANGING  dfies     = lt_dfies ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_select=>get_client_field( lt_dfies )
                                        exp = `MANDT` ).

  ENDMETHOD.

  METHOD no_client.

    DATA lt_dfies TYPE zabap2ui5_cl_utk_util_context=>ty_t_dfies.

    " a table without a client: the first key field is no client, and a
    " field MANDT that is no key is a field like any other
    add( EXPORTING fieldname = `PLANT` keyflag = abap_true datatype = `CHAR` leng = 4
         CHANGING  dfies     = lt_dfies ).
    add( EXPORTING fieldname = `MANDT` datatype = `CHAR` leng = 3
         CHANGING  dfies     = lt_dfies ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_select=>get_client_field( lt_dfies )
                                        exp = `` ).

    CLEAR lt_dfies.
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_select=>get_client_field( lt_dfies )
                                        exp = `` ).

  ENDMETHOD.

ENDCLASS.
