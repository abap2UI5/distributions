" the tests of zcl_zabap_toc_description of abapToC
" (https://github.com/Kaszub09/abapToC, MIT licence), ported: the state the
" upstream tests wrote through LOCAL FRIENDS is set with set_custom( ) here
CLASS ltcl_toc_description DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS increment_counter FOR TESTING.
    METHODS counter_description FOR TESTING.
    METHODS custom_description FOR TESTING.
    METHODS original_description FOR TESTING.
    METHODS toc_description FOR TESTING.
    METHODS ask_user_first_time FOR TESTING.
    METHODS ask_user_every_time FOR TESTING.
    METHODS no_asking_outside_custom FOR TESTING.
ENDCLASS.


CLASS ltcl_toc_description IMPLEMENTATION.

  METHOD increment_counter.

    DATA lo_cut TYPE REF TO zabap2ui5_cl_asc_toc_descr.
    CREATE OBJECT lo_cut EXPORTING mode = zabap2ui5_cl_asc_toc_descr=>cs_mode-custom.
    lo_cut->set_custom( transport   = ``
                        description = `` ).
    lo_cut->get_description( `` ).
    lo_cut->get_description( `` ).
    lo_cut->get_description( `` ).

    cl_abap_unit_assert=>assert_equals( act = lo_cut->get_counter( `` )
                                        exp = 3 ).

  ENDMETHOD.

  METHOD counter_description.

    DATA lo_cut TYPE REF TO zabap2ui5_cl_asc_toc_descr.
    CREATE OBJECT lo_cut EXPORTING mode = zabap2ui5_cl_asc_toc_descr=>cs_mode-custom.
    lo_cut->set_custom( transport   = ``
                        description = `TEST`
                        use_counter = abap_true ).
    lo_cut->get_description( `` ).
    lo_cut->get_description( `` ).

    cl_abap_unit_assert=>assert_equals( act = lo_cut->get_description( `` )
                                        exp = `TEST #3` ).

  ENDMETHOD.

  METHOD custom_description.

    DATA lo_cut TYPE REF TO zabap2ui5_cl_asc_toc_descr.
    CREATE OBJECT lo_cut EXPORTING mode = zabap2ui5_cl_asc_toc_descr=>cs_mode-custom.
    lo_cut->set_custom( transport   = ``
                        description = `Custom` ).

    cl_abap_unit_assert=>assert_equals( act = lo_cut->get_description( `` )
                                        exp = `Custom` ).

  ENDMETHOD.

  METHOD original_description.

    DATA lo_cut TYPE REF TO zabap2ui5_cl_asc_toc_descr.
    CREATE OBJECT lo_cut EXPORTING mode = zabap2ui5_cl_asc_toc_descr=>cs_mode-original.
    lo_cut->set_custom( transport   = ``
                        description = `ABC` ).

    cl_abap_unit_assert=>assert_equals( act = lo_cut->get_description( transport = ``
                                                                       original  = `TEST` )
                                        exp = `TEST` ).

  ENDMETHOD.

  METHOD toc_description.

    DATA lo_cut TYPE REF TO zabap2ui5_cl_asc_toc_descr.
    CREATE OBJECT lo_cut EXPORTING mode = zabap2ui5_cl_asc_toc_descr=>cs_mode-toc.

    cl_abap_unit_assert=>assert_equals( act = lo_cut->get_description( `TR1234` )
                                        exp = `ToC TR1234` ).

  ENDMETHOD.

  METHOD ask_user_first_time.

    DATA lo_cut TYPE REF TO zabap2ui5_cl_asc_toc_descr.
    CREATE OBJECT lo_cut EXPORTING mode = zabap2ui5_cl_asc_toc_descr=>cs_mode-custom.

    cl_abap_unit_assert=>assert_true( lo_cut->check_ask_user( `TR1234` ) ).
    lo_cut->set_custom( transport   = `TR1234`
                        description = `Fix` ).
    cl_abap_unit_assert=>assert_false( lo_cut->check_ask_user( `TR1234` ) ).

  ENDMETHOD.

  METHOD ask_user_every_time.

    DATA lo_cut TYPE REF TO zabap2ui5_cl_asc_toc_descr.
    CREATE OBJECT lo_cut EXPORTING mode = zabap2ui5_cl_asc_toc_descr=>cs_mode-custom.
    lo_cut->set_custom( transport   = `TR1234`
                        description = `Fix`
                        ask_user    = abap_true ).

    cl_abap_unit_assert=>assert_true( lo_cut->check_ask_user( `TR1234` ) ).

  ENDMETHOD.

  METHOD no_asking_outside_custom.

    DATA lo_cut TYPE REF TO zabap2ui5_cl_asc_toc_descr.
    CREATE OBJECT lo_cut EXPORTING mode = zabap2ui5_cl_asc_toc_descr=>cs_mode-original.

    cl_abap_unit_assert=>assert_false( lo_cut->check_ask_user( `TR1234` ) ).

  ENDMETHOD.

ENDCLASS.
