CLASS ltd_auth DEFINITION FINAL FOR TESTING.
  PUBLIC SECTION.
    INTERFACES z2ui5_if_asc_auth.
ENDCLASS.


CLASS ltd_auth IMPLEMENTATION.

  METHOD z2ui5_if_asc_auth~check_authorized.
    " every log object but ZSECRET
    result = boolc( object <> `ZSECRET` ).
  ENDMETHOD.

ENDCLASS.


CLASS ltcl_log DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    DATA mt_log TYPE z2ui5_cl_utk_util_context=>ty_t_bal_header.

    METHODS setup.
    METHODS teardown.
    METHODS range_applied FOR TESTING.
    METHODS denied_object_left_out FOR TESTING.
    METHODS newest_first_and_cut FOR TESTING.
ENDCLASS.


CLASS ltcl_log IMPLEMENTATION.

  METHOD setup.

    DATA lo_auth TYPE REF TO ltd_auth.
    DATA ls_log TYPE z2ui5_cl_utk_util_context=>ty_s_bal_header.

    CREATE OBJECT lo_auth.
    z2ui5_cl_asc_auth=>set_instance( lo_auth ).

    ls_log-log_handle = `1`.
    ls_log-object     = `ZAPP`.
    ls_log-subobject  = `IMPORT`.
    ls_log-log_date   = '20261101'.
    INSERT ls_log INTO TABLE mt_log.
    ls_log-log_handle = `2`.
    ls_log-subobject  = `EXPORT`.
    ls_log-log_date   = '20261103'.
    INSERT ls_log INTO TABLE mt_log.
    ls_log-log_handle = `3`.
    ls_log-object     = `ZSECRET`.
    ls_log-log_date   = '20261102'.
    INSERT ls_log INTO TABLE mt_log.

  ENDMETHOD.

  METHOD teardown.
    z2ui5_cl_asc_auth=>set_instance( ).
  ENDMETHOD.

  METHOD range_applied.

    DATA lt_filter TYPE z2ui5_cl_utk_util_context=>ty_t_filter_multi.
    DATA ls_filter TYPE z2ui5_cl_utk_util_context=>ty_s_filter_multi.
    DATA ls_log TYPE z2ui5_cl_utk_util_context=>ty_s_bal_header.

    ls_filter-name = `SUBOBJECT`.
    ls_filter-t_range = z2ui5_cl_asc_sel=>range_by_input( `IMP*` ).
    INSERT ls_filter INTO TABLE lt_filter.

    z2ui5_cl_asc_app_log=>filter_logs( EXPORTING filter = lt_filter
                                       CHANGING  logs   = mt_log ).

    cl_abap_unit_assert=>assert_equals( act = lines( mt_log )
                                        exp = 1 ).
    READ TABLE mt_log INTO ls_log INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_log-log_handle
                                        exp = `1` ).

  ENDMETHOD.

  METHOD denied_object_left_out.

    DATA lt_filter TYPE z2ui5_cl_utk_util_context=>ty_t_filter_multi.

    z2ui5_cl_asc_app_log=>filter_logs( EXPORTING filter = lt_filter
                                       CHANGING  logs   = mt_log ).

    cl_abap_unit_assert=>assert_equals( act = lines( mt_log )
                                        exp = 2 ).
    READ TABLE mt_log WITH KEY object = `ZSECRET` TRANSPORTING NO FIELDS.
    cl_abap_unit_assert=>assert_subrc( exp = 4 ).

  ENDMETHOD.

  METHOD newest_first_and_cut.

    DATA lt_filter TYPE z2ui5_cl_utk_util_context=>ty_t_filter_multi.
    DATA lv_more TYPE abap_bool.
    DATA ls_log TYPE z2ui5_cl_utk_util_context=>ty_s_bal_header.

    z2ui5_cl_asc_app_log=>filter_logs( EXPORTING filter   = lt_filter
                                                 max_rows = 1
                                       IMPORTING more     = lv_more
                                       CHANGING  logs     = mt_log ).

    cl_abap_unit_assert=>assert_true( lv_more ).
    cl_abap_unit_assert=>assert_equals( act = lines( mt_log )
                                        exp = 1 ).
    READ TABLE mt_log INTO ls_log INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_log-log_handle
                                        exp = `2` ).

  ENDMETHOD.

ENDCLASS.


CLASS ltcl_condense DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    DATA ms_sel TYPE z2ui5_cl_asc_app_log=>ty_s_cond_sel.

    METHODS setup.
    METHODS msg
      IMPORTING
        !type         TYPE clike
        id            TYPE clike OPTIONAL
        !no           TYPE clike OPTIONAL
        v1            TYPE clike OPTIONAL
        !text         TYPE clike
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_util_context=>ty_s_msg.
    METHODS head
      IMPORTING
        handle        TYPE clike
        tcode         TYPE clike OPTIONAL
        !program      TYPE clike OPTIONAL
        !mode         TYPE clike OPTIONAL
        probclass     TYPE clike OPTIONAL
        cnt_e         TYPE i OPTIONAL
        cnt_w         TYPE i OPTIONAL
        cnt_s         TYPE i OPTIONAL
        cnt_x         TYPE i OPTIONAL
      RETURNING
        VALUE(result) TYPE z2ui5_cl_asc_app_log=>ty_s_head.

    METHODS categories FOR TESTING.
    METHODS same_message_counted FOR TESTING.
    METHODS variables_keep_apart FOR TESTING.
    METHODS variables_left_out FOR TESTING.
    METHODS text_without_variables FOR TESTING.
    METHODS logs_first_and_last FOR TESTING.
    METHODS types_not_selected_left_out FOR TESTING.
    METHODS list_filter_and_sort FOR TESTING.
    METHODS heads_by_tcode_and_program FOR TESTING.
    METHODS heads_by_probclass_and_mode FOR TESTING.
    METHODS heads_by_message_counts FOR TESTING.
ENDCLASS.


CLASS ltcl_condense IMPLEMENTATION.

  METHOD setup.
    ms_sel-error   = abap_true.
    ms_sel-warning = abap_true.
    ms_sel-info    = abap_true.
    ms_sel-success = abap_true.
  ENDMETHOD.

  METHOD msg.
    result-type = type.
    result-id   = id.
    result-no   = no.
    result-v1   = v1.
    result-text = text.
  ENDMETHOD.

  METHOD head.
    result-log_handle = handle.
    result-tcode      = tcode.
    result-program    = program.
    result-mode       = mode.
    result-probclass  = probclass.
    result-cnt_e      = cnt_e.
    result-cnt_w      = cnt_w.
    result-cnt_s      = cnt_s.
    " cnt_x: messages of a type without a counter of its own (X)
    result-cnt_all    = cnt_e + cnt_w + cnt_s + cnt_x.
  ENDMETHOD.

  METHOD categories.

    DATA ls_cat TYPE z2ui5_cl_asc_app_log=>ty_s_cond.

    ls_cat = z2ui5_cl_asc_app_log=>category( `A` ).
    cl_abap_unit_assert=>assert_equals( act = ls_cat-category
                                        exp = `Error` ).
    ls_cat = z2ui5_cl_asc_app_log=>category( `X` ).
    cl_abap_unit_assert=>assert_equals( act = ls_cat-rank
                                        exp = 1 ).
    ls_cat = z2ui5_cl_asc_app_log=>category( `W` ).
    cl_abap_unit_assert=>assert_equals( act = ls_cat-category
                                        exp = `Warning` ).
    ls_cat = z2ui5_cl_asc_app_log=>category( `I` ).
    cl_abap_unit_assert=>assert_equals( act = ls_cat-category
                                        exp = `Info` ).
    cl_abap_unit_assert=>assert_equals( act = ls_cat-state
                                        exp = `Information` ).
    ls_cat = z2ui5_cl_asc_app_log=>category( `S` ).
    cl_abap_unit_assert=>assert_equals( act = ls_cat-category
                                        exp = `Success` ).

  ENDMETHOD.

  METHOD same_message_counted.

    DATA lt_msg TYPE z2ui5_cl_utk_util_context=>ty_t_msg.
    DATA lt_key TYPE z2ui5_cl_asc_app_log=>ty_t_cond_key.
    DATA ls_cond TYPE z2ui5_cl_asc_app_log=>ty_s_cond.

    INSERT msg( type = `E` id = `ZMSG` no = `001` v1 = `A` text = `Order A failed` ) INTO TABLE lt_msg.
    INSERT msg( type = `E` id = `ZMSG` no = `001` v1 = `A` text = `Order A failed` ) INTO TABLE lt_msg.

    " two logs: the same message in both
    z2ui5_cl_asc_app_log=>condense_log( EXPORTING messages  = lt_msg
                                                  sel       = ms_sel
                                        CHANGING  condensed = lt_key ).
    z2ui5_cl_asc_app_log=>condense_log( EXPORTING messages  = lt_msg
                                                  sel       = ms_sel
                                        CHANGING  condensed = lt_key ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_key )
                                        exp = 1 ).
    READ TABLE lt_key INTO ls_cond INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_cond-count
                                        exp = 4 ).
    cl_abap_unit_assert=>assert_equals( act = ls_cond-category
                                        exp = `Error` ).
    cl_abap_unit_assert=>assert_equals( act = ls_cond-msgno
                                        exp = `ZMSG 001` ).

  ENDMETHOD.

  METHOD variables_left_out.

    DATA lt_msg TYPE z2ui5_cl_utk_util_context=>ty_t_msg.
    DATA lt_key TYPE z2ui5_cl_asc_app_log=>ty_t_cond_key.
    DATA ls_cond TYPE z2ui5_cl_asc_app_log=>ty_s_cond.

    ms_sel-no_vars = abap_true.
    INSERT msg( type = `E` id = `ZMSG` no = `001` v1 = `4711` text = `HU 4711 is locked` ) INTO TABLE lt_msg.
    INSERT msg( type = `E` id = `ZMSG` no = `001` v1 = `4712` text = `HU 4712 is locked` ) INTO TABLE lt_msg.
    " another number of the class, and another type, stay rows of their own
    INSERT msg( type = `E` id = `ZMSG` no = `002` v1 = `4711` text = `HU 4711 is empty` ) INTO TABLE lt_msg.
    INSERT msg( type = `W` id = `ZMSG` no = `001` v1 = `4711` text = `HU 4711 is locked` ) INTO TABLE lt_msg.
    " free texts have nothing but their text
    INSERT msg( type = `I` text = `Done 1` ) INTO TABLE lt_msg.
    INSERT msg( type = `I` text = `Done 2` ) INTO TABLE lt_msg.

    z2ui5_cl_asc_app_log=>condense_log( EXPORTING messages  = lt_msg
                                                  sel       = ms_sel
                                        CHANGING  condensed = lt_key ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_key )
                                        exp = 5 ).
    READ TABLE lt_key INTO ls_cond WITH KEY type = `E` id = `ZMSG` no = `001`.
    cl_abap_unit_assert=>assert_equals( act = ls_cond-count
                                        exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = ls_cond-text
                                        exp = `HU &1 is locked` ).

  ENDMETHOD.

  METHOD text_without_variables.

    DATA ls_msg TYPE z2ui5_cl_utk_util_context=>ty_s_msg.

    ls_msg-text = `Task 10 of order 1000 failed`.
    ls_msg-v1   = `10`.
    ls_msg-v2   = `1000`.
    " the longer variable first: 10 does not cut into 1000
    cl_abap_unit_assert=>assert_equals( act = z2ui5_cl_asc_app_log=>text_without_vars( ls_msg )
                                        exp = `Task &1 of order &2 failed` ).

    " a variable that is not in the text, and no variable at all
    ls_msg-text = `Nothing to do`.
    cl_abap_unit_assert=>assert_equals( act = z2ui5_cl_asc_app_log=>text_without_vars( ls_msg )
                                        exp = `Nothing to do` ).
    CLEAR: ls_msg-v1, ls_msg-v2.
    cl_abap_unit_assert=>assert_equals( act = z2ui5_cl_asc_app_log=>text_without_vars( ls_msg )
                                        exp = `Nothing to do` ).

  ENDMETHOD.

  METHOD logs_first_and_last.

    DATA lt_msg TYPE z2ui5_cl_utk_util_context=>ty_t_msg.
    DATA lt_key TYPE z2ui5_cl_asc_app_log=>ty_t_cond_key.
    DATA ls_cond TYPE z2ui5_cl_asc_app_log=>ty_s_cond.
    DATA ls_log TYPE z2ui5_cl_utk_util_context=>ty_s_bal_header.

    " twice in the first log, once in an older one
    INSERT msg( type = `E` id = `ZMSG` no = `001` v1 = `A` text = `Order A failed` ) INTO TABLE lt_msg.
    INSERT msg( type = `E` id = `ZMSG` no = `001` v1 = `A` text = `Order A failed` ) INTO TABLE lt_msg.
    ls_log-log_handle = `LOG2`.
    ls_log-log_date   = '20240305'.
    ls_log-log_time   = '101500'.
    z2ui5_cl_asc_app_log=>condense_log( EXPORTING messages  = lt_msg
                                                  sel       = ms_sel
                                                  log       = ls_log
                                        CHANGING  condensed = lt_key ).
    CLEAR lt_msg.
    INSERT msg( type = `E` id = `ZMSG` no = `001` v1 = `A` text = `Order A failed` ) INTO TABLE lt_msg.
    ls_log-log_handle = `LOG1`.
    ls_log-log_date   = '20240301'.
    ls_log-log_time   = '080000'.
    z2ui5_cl_asc_app_log=>condense_log( EXPORTING messages  = lt_msg
                                                  sel       = ms_sel
                                                  log       = ls_log
                                        CHANGING  condensed = lt_key ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_key )
                                        exp = 1 ).
    READ TABLE lt_key INTO ls_cond INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_cond-count
                                        exp = 3 ).
    cl_abap_unit_assert=>assert_equals( act = ls_cond-logs
                                        exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = ls_cond-first
                                        exp = `2024-03-01 08:00:00` ).
    cl_abap_unit_assert=>assert_equals( act = ls_cond-last
                                        exp = `2024-03-05 10:15:00` ).

  ENDMETHOD.

  METHOD variables_keep_apart.

    DATA lt_msg TYPE z2ui5_cl_utk_util_context=>ty_t_msg.
    DATA lt_key TYPE z2ui5_cl_asc_app_log=>ty_t_cond_key.

    INSERT msg( type = `E` id = `ZMSG` no = `001` v1 = `A` text = `Order A failed` ) INTO TABLE lt_msg.
    INSERT msg( type = `E` id = `ZMSG` no = `001` v1 = `B` text = `Order B failed` ) INTO TABLE lt_msg.
    " the same message, another type
    INSERT msg( type = `W` id = `ZMSG` no = `001` v1 = `A` text = `Order A failed` ) INTO TABLE lt_msg.
    " a free text
    INSERT msg( type = `I` text = `Done` ) INTO TABLE lt_msg.

    z2ui5_cl_asc_app_log=>condense_log( EXPORTING messages  = lt_msg
                                                  sel       = ms_sel
                                        CHANGING  condensed = lt_key ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_key )
                                        exp = 4 ).

  ENDMETHOD.

  METHOD types_not_selected_left_out.

    DATA lt_msg TYPE z2ui5_cl_utk_util_context=>ty_t_msg.
    DATA lt_key TYPE z2ui5_cl_asc_app_log=>ty_t_cond_key.
    DATA ls_cond TYPE z2ui5_cl_asc_app_log=>ty_s_cond.

    INSERT msg( type = `A` text = `Abort` ) INTO TABLE lt_msg.
    INSERT msg( type = `W` text = `Careful` ) INTO TABLE lt_msg.
    INSERT msg( type = `I` text = `Note` ) INTO TABLE lt_msg.
    INSERT msg( type = `S` text = `Saved` ) INTO TABLE lt_msg.

    ms_sel-warning = abap_false.
    ms_sel-info    = abap_false.
    ms_sel-success = abap_false.
    z2ui5_cl_asc_app_log=>condense_log( EXPORTING messages  = lt_msg
                                                  sel       = ms_sel
                                        CHANGING  condensed = lt_key ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_key )
                                        exp = 1 ).
    READ TABLE lt_key INTO ls_cond INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_cond-text
                                        exp = `Abort` ).

  ENDMETHOD.

  METHOD list_filter_and_sort.

    DATA lt_msg TYPE z2ui5_cl_utk_util_context=>ty_t_msg.
    DATA lt_key TYPE z2ui5_cl_asc_app_log=>ty_t_cond_key.
    DATA lt_all TYPE z2ui5_cl_asc_app_log=>ty_t_cond.
    DATA lt_list TYPE z2ui5_cl_asc_app_log=>ty_t_cond.
    DATA ls_cond TYPE z2ui5_cl_asc_app_log=>ty_s_cond.

    INSERT msg( type = `S` text = `Saved` ) INTO TABLE lt_msg.
    INSERT msg( type = `S` text = `Saved` ) INTO TABLE lt_msg.
    INSERT msg( type = `S` text = `Saved` ) INTO TABLE lt_msg.
    INSERT msg( type = `E` id = `ZMSG` no = `002` text = `Locked` ) INTO TABLE lt_msg.
    INSERT msg( type = `W` text = `Almost full` ) INTO TABLE lt_msg.
    INSERT msg( type = `W` text = `Almost full` ) INTO TABLE lt_msg.
    z2ui5_cl_asc_app_log=>condense_log( EXPORTING messages  = lt_msg
                                                  sel       = ms_sel
                                        CHANGING  condensed = lt_key ).
    lt_all = lt_key.

    " the default: the most frequent first
    lt_list = z2ui5_cl_asc_app_log=>condensed_list( lt_all ).
    READ TABLE lt_list INTO ls_cond INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_cond-text
                                        exp = `Saved` ).

    " by category: the errors first
    lt_list = z2ui5_cl_asc_app_log=>condensed_list(
                  condensed = lt_all
                  sort      = z2ui5_cl_asc_app_log=>cs_sort-category ).
    READ TABLE lt_list INTO ls_cond INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_cond-text
                                        exp = `Locked` ).

    " by text
    lt_list = z2ui5_cl_asc_app_log=>condensed_list(
                  condensed = lt_all
                  sort      = z2ui5_cl_asc_app_log=>cs_sort-text ).
    READ TABLE lt_list INTO ls_cond INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_cond-text
                                        exp = `Almost full` ).

    " a category
    lt_list = z2ui5_cl_asc_app_log=>condensed_list( condensed = lt_all
                                                    category  = `Warning` ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_list )
                                        exp = 1 ).

    " a text - in the message class too, case does not matter
    lt_list = z2ui5_cl_asc_app_log=>condensed_list( condensed = lt_all
                                                    search    = `zmsg` ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_list )
                                        exp = 1 ).
    READ TABLE lt_list INTO ls_cond INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_cond-count
                                        exp = 1 ).

  ENDMETHOD.

  METHOD heads_by_tcode_and_program.

    DATA lt_head TYPE z2ui5_cl_asc_app_log=>ty_t_head.
    DATA ls_head TYPE z2ui5_cl_asc_app_log=>ty_s_head.

    INSERT head( handle = `1` tcode = `VA01` program = `SAPMV45A` cnt_e = 1 ) INTO TABLE lt_head.
    INSERT head( handle = `2` tcode = `VA02` program = `SAPMV45A` cnt_e = 1 ) INTO TABLE lt_head.
    INSERT head( handle = `3` tcode = `ME21N` program = `SAPLMEGUI` cnt_e = 1 ) INTO TABLE lt_head.

    ms_sel-tcode = `va*`.
    z2ui5_cl_asc_app_log=>filter_heads( EXPORTING sel   = ms_sel
                                        CHANGING  heads = lt_head ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_head )
                                        exp = 2 ).

    CLEAR ms_sel-tcode.
    ms_sel-program = `SAPMV45A`.
    INSERT head( handle = `4` tcode = `VA03` program = `ZOTHER` cnt_e = 1 ) INTO TABLE lt_head.
    z2ui5_cl_asc_app_log=>filter_heads( EXPORTING sel   = ms_sel
                                        CHANGING  heads = lt_head ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_head )
                                        exp = 2 ).
    LOOP AT lt_head INTO ls_head.
      cl_abap_unit_assert=>assert_equals( act = ls_head-program
                                          exp = `SAPMV45A` ).
    ENDLOOP.

  ENDMETHOD.

  METHOD heads_by_probclass_and_mode.

    DATA lt_head TYPE z2ui5_cl_asc_app_log=>ty_t_head.
    DATA lt_all TYPE z2ui5_cl_asc_app_log=>ty_t_head.

    INSERT head( handle = `1` probclass = `1` mode = `D` cnt_e = 1 ) INTO TABLE lt_all.
    INSERT head( handle = `2` probclass = `2` mode = `B` cnt_e = 1 ) INTO TABLE lt_all.
    INSERT head( handle = `3` probclass = `3` mode = `B` cnt_e = 1 ) INTO TABLE lt_all.
    INSERT head( handle = `4` probclass = `4` mode = `I` cnt_e = 1 ) INTO TABLE lt_all.
    INSERT head( handle = `5` mode = `D` cnt_e = 1 ) INTO TABLE lt_all.

    lt_head = lt_all.
    z2ui5_cl_asc_app_log=>filter_heads( EXPORTING sel   = ms_sel
                                        CHANGING  heads = lt_head ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_head )
                                        exp = 5 ).

    ms_sel-probclass = `1`.
    lt_head = lt_all.
    z2ui5_cl_asc_app_log=>filter_heads( EXPORTING sel   = ms_sel
                                        CHANGING  heads = lt_head ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_head )
                                        exp = 1 ).

    " also the important ones - a log without a class is the least important
    ms_sel-probclass = `2`.
    lt_head = lt_all.
    z2ui5_cl_asc_app_log=>filter_heads( EXPORTING sel   = ms_sel
                                        CHANGING  heads = lt_head ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_head )
                                        exp = 2 ).

    ms_sel-probclass = `3`.
    ms_sel-mode      = `B`.
    lt_head = lt_all.
    z2ui5_cl_asc_app_log=>filter_heads( EXPORTING sel   = ms_sel
                                        CHANGING  heads = lt_head ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_head )
                                        exp = 2 ).

  ENDMETHOD.

  METHOD heads_by_message_counts.

    DATA lt_head TYPE z2ui5_cl_asc_app_log=>ty_t_head.

    INSERT head( handle = `1` cnt_e = 2 cnt_s = 1 ) INTO TABLE lt_head.
    INSERT head( handle = `2` cnt_s = 3 ) INTO TABLE lt_head.
    INSERT head( handle = `3` cnt_w = 1 ) INTO TABLE lt_head.
    " no messages at all
    INSERT head( handle = `4` ) INTO TABLE lt_head.
    " a message without a counter of its type: it may be one selected
    INSERT head( handle = `5` cnt_s = 1 cnt_x = 1 ) INTO TABLE lt_head.

    ms_sel-warning = abap_false.
    ms_sel-info    = abap_false.
    ms_sel-success = abap_false.
    z2ui5_cl_asc_app_log=>filter_heads( EXPORTING sel   = ms_sel
                                        CHANGING  heads = lt_head ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_head )
                                        exp = 2 ).
    READ TABLE lt_head WITH KEY log_handle = `1` TRANSPORTING NO FIELDS.
    cl_abap_unit_assert=>assert_subrc( ).
    READ TABLE lt_head WITH KEY log_handle = `5` TRANSPORTING NO FIELDS.
    cl_abap_unit_assert=>assert_subrc( ).

  ENDMETHOD.

ENDCLASS.
