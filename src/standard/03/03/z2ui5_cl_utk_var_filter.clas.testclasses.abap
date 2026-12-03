" the labels of the select-options - no client and no database
CLASS ltcl_label DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    TYPES:
      BEGIN OF ty_s_sel,
        jobname TYPE string,
        user    TYPE string,
      END OF ty_s_sel.

    METHODS filter
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_util_context=>ty_t_filter_multi.

    METHODS name_without_label FOR TESTING.
    METHODS label_of_caller FOR TESTING.
    METHODS case_does_not_matter FOR TESTING.
    METHODS unknown_and_empty_ignored FOR TESTING.
    METHODS later_label_replaces FOR TESTING.
    METHODS filter_keeps_names FOR TESTING.
    METHODS no_data_element_no_label FOR TESTING.

ENDCLASS.


CLASS ltcl_label IMPLEMENTATION.

  METHOD filter.

    DATA temp1 TYPE z2ui5_cl_utk_util_context=>ty_t_filter_multi.
    DATA temp2 LIKE LINE OF temp1.
    CLEAR temp1.
    temp2-name = `JOBNAME`.
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `USER`.
    INSERT temp2 INTO TABLE temp1.
    result = temp1.

  ENDMETHOD.

  METHOD name_without_label.

    DATA lo_cut TYPE REF TO z2ui5_cl_utk_var_filter.
    lo_cut = z2ui5_cl_utk_var_filter=>factory_by_filter( filter( ) ).

    cl_abap_unit_assert=>assert_equals( exp = `JOBNAME`
                                        act = lo_cut->label( `JOBNAME` ) ).
    " a field the selection has not: its name as given
    cl_abap_unit_assert=>assert_equals( exp = `Other`
                                        act = lo_cut->label( `Other` ) ).

  ENDMETHOD.

  METHOD label_of_caller.

    DATA temp3 TYPE z2ui5_cl_utk_var_filter=>ty_t_label.
    DATA temp4 LIKE LINE OF temp3.
    DATA lo_cut TYPE REF TO z2ui5_cl_utk_var_filter.
    CLEAR temp3.
    temp4-name = `JOBNAME`.
    temp4-label = `Job Name`.
    INSERT temp4 INTO TABLE temp3.
    lo_cut = z2ui5_cl_utk_var_filter=>factory_by_filter(
                       val     = filter( )
                       t_label = temp3 ).

    cl_abap_unit_assert=>assert_equals( exp = `Job Name`
                                        act = lo_cut->label( `JOBNAME` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `USER`
                                        act = lo_cut->label( `USER` ) ).

  ENDMETHOD.

  METHOD case_does_not_matter.

    DATA temp5 TYPE z2ui5_cl_utk_var_filter=>ty_t_label.
    DATA temp6 LIKE LINE OF temp5.
    DATA lo_cut TYPE REF TO z2ui5_cl_utk_var_filter.
    CLEAR temp5.
    temp6-name = `user`.
    temp6-label = `User`.
    INSERT temp6 INTO TABLE temp5.
    lo_cut = z2ui5_cl_utk_var_filter=>factory_by_filter(
                       val     = filter( )
                       t_label = temp5 ).

    cl_abap_unit_assert=>assert_equals( exp = `User`
                                        act = lo_cut->label( `User` ) ).

  ENDMETHOD.

  METHOD unknown_and_empty_ignored.

    DATA temp7 TYPE z2ui5_cl_utk_var_filter=>ty_t_label.
    DATA temp8 LIKE LINE OF temp7.
    DATA lo_cut TYPE REF TO z2ui5_cl_utk_var_filter.
    DATA temp9 TYPE z2ui5_cl_utk_var_filter=>ty_t_label.
    DATA temp10 LIKE LINE OF temp9.
    CLEAR temp7.
    temp8-name = `JOBNAME`.
    temp8-label = `Job Name`.
    INSERT temp8 INTO TABLE temp7.
    lo_cut = z2ui5_cl_utk_var_filter=>factory_by_filter(
                       val     = filter( )
                       t_label = temp7 ).

    CLEAR temp9.
    temp10-name = `NO_FIELD`.
    temp10-label = `Nothing`.
    INSERT temp10 INTO TABLE temp9.
    temp10-name = `JOBNAME`.
    temp10-label = ``.
    INSERT temp10 INTO TABLE temp9.
    lo_cut->set_labels( temp9 ).

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lo_cut->mt_component ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Job Name`
                                        act = lo_cut->label( `JOBNAME` ) ).

  ENDMETHOD.

  METHOD later_label_replaces.

    DATA temp11 TYPE z2ui5_cl_utk_var_filter=>ty_t_label.
    DATA temp12 LIKE LINE OF temp11.
    DATA lo_cut TYPE REF TO z2ui5_cl_utk_var_filter.
    DATA temp13 TYPE z2ui5_cl_utk_var_filter=>ty_t_label.
    DATA temp14 LIKE LINE OF temp13.
    CLEAR temp11.
    temp12-name = `JOBNAME`.
    temp12-label = `Job`.
    INSERT temp12 INTO TABLE temp11.
    lo_cut = z2ui5_cl_utk_var_filter=>factory_by_filter(
                       val     = filter( )
                       t_label = temp11 ).

    CLEAR temp13.
    temp14-name = `JOBNAME`.
    temp14-label = `Job Name`.
    INSERT temp14 INTO TABLE temp13.
    lo_cut->set_labels( temp13 ).

    cl_abap_unit_assert=>assert_equals( exp = `Job Name`
                                        act = lo_cut->label( `JOBNAME` ) ).

  ENDMETHOD.

  METHOD filter_keeps_names.

    " what a variant stores and the WHERE clause reads is untouched
    DATA temp15 TYPE z2ui5_cl_utk_var_filter=>ty_t_label.
    DATA temp16 LIKE LINE OF temp15.
    DATA lo_cut TYPE REF TO z2ui5_cl_utk_var_filter.
    CLEAR temp15.
    temp16-name = `JOBNAME`.
    temp16-label = `Job Name`.
    INSERT temp16 INTO TABLE temp15.
    lo_cut = z2ui5_cl_utk_var_filter=>factory_by_filter(
                       val     = filter( )
                       t_label = temp15 ).

    cl_abap_unit_assert=>assert_equals( exp = filter( )
                                        act = lo_cut->result( )-t_filter ).

  ENDMETHOD.

  METHOD no_data_element_no_label.

    DATA ls_sel TYPE ty_s_sel.

    cl_abap_unit_assert=>assert_initial( z2ui5_cl_utk_var_filter=>labels_by_data( ls_sel ) ).

  ENDMETHOD.

ENDCLASS.

" the texts of the select-options - no client, no database
CLASS ltcl_texts DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS english_without_texts FOR TESTING.
    METHODS texts_completed FOR TESTING.
    METHODS range_texts_kept FOR TESTING.
ENDCLASS.


CLASS ltcl_texts IMPLEMENTATION.

  METHOD english_without_texts.

    DATA temp17 TYPE z2ui5_cl_utk_util_context=>ty_t_filter_multi.
    DATA temp18 LIKE LINE OF temp17.
    DATA lo_filter TYPE REF TO z2ui5_cl_utk_var_filter.
    CLEAR temp17.
    temp18-name = `MATNR`.
    INSERT temp18 INTO TABLE temp17.
    lo_filter = z2ui5_cl_utk_var_filter=>factory_by_filter( temp17 ).

    cl_abap_unit_assert=>assert_equals( exp = z2ui5_cl_utk_var_filter=>default_texts( )
                                        act = lo_filter->ms_texts ).
    cl_abap_unit_assert=>assert_initial( lo_filter->ms_texts-title ).

  ENDMETHOD.

  METHOD texts_completed.

    DATA temp19 TYPE z2ui5_cl_utk_util_context=>ty_t_filter_multi.
    DATA temp20 LIKE LINE OF temp19.
    DATA temp1 TYPE z2ui5_cl_utk_var_filter=>ty_s_texts.
    DATA lo_filter TYPE REF TO z2ui5_cl_utk_var_filter.
    CLEAR temp19.
    temp20-name = `MATNR`.
    INSERT temp20 INTO TABLE temp19.
    CLEAR temp1.
    temp1-title = `Selection`.
    temp1-clear = `Reset`.
    lo_filter = z2ui5_cl_utk_var_filter=>factory_by_filter(
                          val   = temp19
                          texts = temp1 ).

    cl_abap_unit_assert=>assert_equals( exp = `Selection`
                                        act = lo_filter->ms_texts-title ).
    cl_abap_unit_assert=>assert_equals( exp = `Reset`
                                        act = lo_filter->ms_texts-clear ).
    cl_abap_unit_assert=>assert_equals( exp = z2ui5_cl_utk_var_filter=>default_texts( )-select
                                        act = lo_filter->ms_texts-select ).

  ENDMETHOD.

  METHOD range_texts_kept.

    DATA temp21 TYPE z2ui5_cl_utk_util_context=>ty_t_filter_multi.
    DATA temp22 LIKE LINE OF temp21.
    DATA temp2 TYPE z2ui5_cl_utk_pop_range=>ty_s_texts.
    DATA lo_filter TYPE REF TO z2ui5_cl_utk_var_filter.
    CLEAR temp21.
    temp22-name = `MATNR`.
    INSERT temp22 INTO TABLE temp21.
    CLEAR temp2.
    temp2-ok = `Weiter`.
    lo_filter = z2ui5_cl_utk_var_filter=>factory_by_filter(
                          val         = temp21
                          range_texts = temp2 ).

    cl_abap_unit_assert=>assert_equals( exp = `Weiter`
                                        act = lo_filter->ms_range_texts-ok ).

  ENDMETHOD.

ENDCLASS.
