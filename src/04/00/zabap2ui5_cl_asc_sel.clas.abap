"! Helpers of the tools' selections: what a select-option of
"! z2ui5_cl_utk_var_filter holds, in the form the z2ui5_cl_utk_util_context
"! methods take - a range table, a single value, a date.
CLASS zabap2ui5_cl_asc_sel DEFINITION
  PUBLIC FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    "! the range of the select-option name (case does not matter) - empty
    "! when the filter has none
    CLASS-METHODS range
      IMPORTING
        filter        TYPE zabap2ui5_cl_utk_util_context=>ty_t_filter_multi
        !name         TYPE clike
      RETURNING
        VALUE(result) TYPE zabap2ui5_cl_utk_util_context=>ty_t_range.

    "! the value of a select-option that holds exactly one row `I EQ value` -
    "! empty for anything else: a method that takes a single value is called
    "! without it then, and the caller filters the result by the range
    CLASS-METHODS single
      IMPORTING
        filter        TYPE zabap2ui5_cl_utk_util_context=>ty_t_filter_multi
        !name         TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! a date typed or picked in the browser - yyyyMMdd or yyyy-MM-dd; initial
    "! for anything that is no date of that form
    CLASS-METHODS date
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE d.

    "! the range of a value as a user types it into an input field: `*` or
    "! `+` make it a pattern (CP), else it is compared as it is (EQ) - empty
    "! for an empty value
    CLASS-METHODS range_by_input
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE zabap2ui5_cl_utk_util_context=>ty_t_range.

    "! the range of several values a user types into one input field,
    "! separated by commas: each one as range_by_input( ) reads it, `A..B`
    "! an interval (BT), a leading `!` excludes what follows
    "! (`VA*, !VA05, ZA..ZC`) - empty for an empty value
    CLASS-METHODS ranges_by_input
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE zabap2ui5_cl_utk_util_context=>ty_t_range.

    "! the value of a select-option that holds exactly one included value
    "! or pattern (`I EQ value`, `I CP pattern`) - empty for anything else.
    "! For a method that takes one generic value (`*`): it is called with
    "! this, and the caller filters the result by the range
    CLASS-METHODS pattern
      IMPORTING
        filter        TYPE zabap2ui5_cl_utk_util_context=>ty_t_filter_multi
        !name         TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! a date and a time as `yyyy-mm-dd hh:mm:ss` - empty for an initial date
    CLASS-METHODS date_time_text
      IMPORTING
        !date         TYPE d
        !time         TYPE t OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS zabap2ui5_cl_asc_sel IMPLEMENTATION.

  METHOD range.

    DATA ls_filter TYPE zabap2ui5_cl_utk_util_context=>ty_s_filter_multi.
    DATA lv_name TYPE string.

    lv_name = to_upper( name ).
    LOOP AT filter INTO ls_filter.
      IF to_upper( ls_filter-name ) = lv_name.
        result = ls_filter-t_range.
        RETURN.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD single.

    DATA lt_range TYPE zabap2ui5_cl_utk_util_context=>ty_t_range.
    DATA ls_range TYPE zabap2ui5_cl_utk_util_context=>ty_s_range.

    lt_range = range( filter = filter
                      name   = name ).
    IF lines( lt_range ) <> 1.
      RETURN.
    ENDIF.
    READ TABLE lt_range INTO ls_range INDEX 1.
    IF ls_range-sign = `I` AND ls_range-option = `EQ`.
      result = ls_range-low.
    ENDIF.

  ENDMETHOD.

  METHOD pattern.

    DATA lt_range TYPE zabap2ui5_cl_utk_util_context=>ty_t_range.
    DATA ls_range TYPE zabap2ui5_cl_utk_util_context=>ty_s_range.

    lt_range = range( filter = filter
                      name   = name ).
    IF lines( lt_range ) <> 1.
      RETURN.
    ENDIF.
    READ TABLE lt_range INTO ls_range INDEX 1.
    IF ls_range-sign = `I` AND ( ls_range-option = `EQ` OR ls_range-option = `CP` ).
      result = ls_range-low.
    ENDIF.

  ENDMETHOD.

  METHOD date_time_text.

    IF date IS INITIAL.
      RETURN.
    ENDIF.
    result = |{ date DATE = ISO } { time TIME = ISO }|.

  ENDMETHOD.

  METHOD date.

    DATA lv_text TYPE string.

    lv_text = val.
    REPLACE ALL OCCURRENCES OF `-` IN lv_text WITH ``.
    CONDENSE lv_text NO-GAPS.
    IF strlen( lv_text ) <> 8 OR lv_text CN `0123456789`.
      RETURN.
    ENDIF.
    result = lv_text.

  ENDMETHOD.

  METHOD range_by_input.

    DATA ls_range TYPE zabap2ui5_cl_utk_util_context=>ty_s_range.
    DATA lv_value TYPE string.

    lv_value = val.
    CONDENSE lv_value.
    IF lv_value IS INITIAL.
      RETURN.
    ENDIF.
    ls_range-sign = `I`.
    IF lv_value CA `*+`.
      ls_range-option = `CP`.
    ELSE.
      ls_range-option = `EQ`.
    ENDIF.
    ls_range-low = lv_value.
    INSERT ls_range INTO TABLE result.

  ENDMETHOD.

  METHOD ranges_by_input.

    DATA lt_part  TYPE string_table.
    DATA lv_part  TYPE string.
    DATA lv_low   TYPE string.
    DATA lv_high  TYPE string.
    DATA lv_sign  TYPE string.
    DATA lt_one   TYPE zabap2ui5_cl_utk_util_context=>ty_t_range.
    DATA ls_range TYPE zabap2ui5_cl_utk_util_context=>ty_s_range.

    SPLIT val AT `,` INTO TABLE lt_part.
    LOOP AT lt_part INTO lv_part.
      CONDENSE lv_part.
      lv_sign = `I`.
      IF strlen( lv_part ) > 1 AND lv_part(1) = `!`.
        lv_sign = `E`.
        lv_part = lv_part+1.
        CONDENSE lv_part.
      ENDIF.
      IF lv_part IS INITIAL.
        CONTINUE.
      ENDIF.

      IF lv_part CS `..`.
        SPLIT lv_part AT `..` INTO lv_low lv_high.
        CONDENSE: lv_low, lv_high.
        IF lv_low IS NOT INITIAL AND lv_high IS NOT INITIAL.
          CLEAR ls_range.
          ls_range-sign   = lv_sign.
          ls_range-option = `BT`.
          ls_range-low    = lv_low.
          ls_range-high   = lv_high.
          INSERT ls_range INTO TABLE result.
          CONTINUE.
        ENDIF.
      ENDIF.

      lt_one = range_by_input( lv_part ).
      LOOP AT lt_one INTO ls_range.
        ls_range-sign = lv_sign.
        INSERT ls_range INTO TABLE result.
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
