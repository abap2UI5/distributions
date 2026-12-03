CLASS ltcl_maint DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    TYPES:
      BEGIN OF ty_s_row,
        mandt      TYPE c LENGTH 3,
        plant      TYPE c LENGTH 4,
        name       TYPE c LENGTH 30,
        city       TYPE c LENGTH 25,
        country    TYPE c LENGTH 3,
        currency   TYPE c LENGTH 5,
        calendar   TYPE c LENGTH 2,
        active     TYPE c LENGTH 1,
        valid_from TYPE d,
      END OF ty_s_row.
    TYPES:
      BEGIN OF ty_s_own,
        plant  TYPE c LENGTH 4,
        selkz  TYPE c LENGTH 1,
        row_id TYPE c LENGTH 10,
      END OF ty_s_own.

    METHODS technical_behind_the_fields FOR TESTING.
    METHODS nine_fields_within_first_ten FOR TESTING.
    METHODS own_column_not_twice FOR TESTING.
ENDCLASS.


CLASS ltcl_maint IMPLEMENTATION.

  METHOD technical_behind_the_fields.

    DATA ls_row TYPE ty_s_row.
    DATA lt_comp TYPE abap_component_tab.
    DATA lt_result TYPE abap_component_tab.
    DATA ls_comp TYPE abap_componentdescr.

    lt_comp = z2ui5_cl_utk_util_context=>rtti_get_t_attri_by_any( ls_row ).
    lt_result = z2ui5_cl_asc_app_maint=>add_technical_comp( lt_comp ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_result )
                                        exp = 11 ).
    READ TABLE lt_result INTO ls_comp INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_comp-name
                                        exp = `MANDT` ).
    READ TABLE lt_result INTO ls_comp INDEX 10.
    cl_abap_unit_assert=>assert_equals( act = ls_comp-name
                                        exp = `ROW_ID` ).
    cl_abap_unit_assert=>assert_bound( ls_comp-type ).
    READ TABLE lt_result INTO ls_comp INDEX 11.
    cl_abap_unit_assert=>assert_equals( act = ls_comp-name
                                        exp = `SELKZ` ).
    cl_abap_unit_assert=>assert_bound( ls_comp-type ).

  ENDMETHOD.

  METHOD nine_fields_within_first_ten.

    " a default layout shows the first ten components: every field of a
    " table with a client and eight fields is one of them - with the
    " technical columns in front the date was the eleventh, and hidden
    DATA ls_row TYPE ty_s_row.
    DATA lt_result TYPE abap_component_tab.
    DATA lv_index TYPE i.

    lt_result = z2ui5_cl_asc_app_maint=>add_technical_comp(
                    z2ui5_cl_utk_util_context=>rtti_get_t_attri_by_any( ls_row ) ).

    READ TABLE lt_result WITH KEY name = `VALID_FROM` TRANSPORTING NO FIELDS.
    IF sy-subrc = 0.
      lv_index = sy-tabix.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( act = lv_index
                                        exp = 9 ).

  ENDMETHOD.

  METHOD own_column_not_twice.

    " such a table is refused before it is read - but never a structure
    " with two components of one name
    DATA ls_own TYPE ty_s_own.
    DATA lt_result TYPE abap_component_tab.

    lt_result = z2ui5_cl_asc_app_maint=>add_technical_comp(
                    z2ui5_cl_utk_util_context=>rtti_get_t_attri_by_any( ls_own ) ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_result )
                                        exp = 3 ).

  ENDMETHOD.

ENDCLASS.
