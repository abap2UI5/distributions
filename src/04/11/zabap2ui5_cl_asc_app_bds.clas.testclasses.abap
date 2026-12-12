CLASS ltcl_bds DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS image_by_mime_type FOR TESTING.
    METHODS size_in_units FOR TESTING.
    METHODS rows_newest_first FOR TESTING.
    METHODS factory_presets FOR TESTING.
    METHODS stamp_as_date_and_time FOR TESTING.
    METHODS type_is_the_extension FOR TESTING.
ENDCLASS.


CLASS ltcl_bds IMPLEMENTATION.

  METHOD image_by_mime_type.

    cl_abap_unit_assert=>assert_true( zabap2ui5_cl_asc_app_bds=>check_image( `image/png` ) ).
    cl_abap_unit_assert=>assert_true( zabap2ui5_cl_asc_app_bds=>check_image( ` IMAGE/JPEG ` ) ).
    cl_abap_unit_assert=>assert_false( zabap2ui5_cl_asc_app_bds=>check_image( `application/pdf` ) ).
    cl_abap_unit_assert=>assert_false( zabap2ui5_cl_asc_app_bds=>check_image( `` ) ).

  ENDMETHOD.

  METHOD size_in_units.

    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_bds=>size_text( 512 )
                                        exp = `512 B` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_bds=>size_text( 1536 )
                                        exp = `1.5 KB` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_bds=>size_text( 2097152 )
                                        exp = `2.0 MB` ).

  ENDMETHOD.

  METHOD rows_newest_first.

    DATA lt_docs TYPE zabap2ui5_cl_utk_util_context=>ty_t_bds.
    DATA ls_doc TYPE zabap2ui5_cl_utk_util_context=>ty_s_bds.
    DATA lt_row TYPE zabap2ui5_cl_asc_app_bds=>ty_t_doc.
    DATA ls_row TYPE zabap2ui5_cl_asc_app_bds=>ty_s_doc.

    ls_doc-doc_id     = `1`.
    ls_doc-file_name  = `OLD.PNG`.
    ls_doc-size       = 100.
    ls_doc-created_at = `20260101120000`.
    INSERT ls_doc INTO TABLE lt_docs.
    ls_doc-doc_id     = `2`.
    ls_doc-file_name  = `NEW.PNG`.
    ls_doc-size       = 2048.
    ls_doc-created_at = `20261130120000`.
    INSERT ls_doc INTO TABLE lt_docs.

    lt_row = zabap2ui5_cl_asc_app_bds=>to_rows( lt_docs ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_row )
                                        exp = 2 ).
    READ TABLE lt_row INTO ls_row INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_row-doc_id
                                        exp = `2` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-size
                                        exp = `2.0 KB` ).
    cl_abap_unit_assert=>assert_false( ls_row-selkz ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-created_at
                                        exp = `2026-11-30 12:00:00` ).

  ENDMETHOD.

  METHOD stamp_as_date_and_time.

    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_bds=>stamp_text( `20260312091502` )
                                        exp = `2026-03-12 09:15:02` ).
    " no stamp: empty, and what is no stamp as it is
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_bds=>stamp_text( `` )
                                        exp = `` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_bds=>stamp_text( `00000000000000` )
                                        exp = `` ).
    cl_abap_unit_assert=>assert_equals( act = zabap2ui5_cl_asc_app_bds=>stamp_text( `12.03.2026` )
                                        exp = `12.03.2026` ).

  ENDMETHOD.

  METHOD type_is_the_extension.

    DATA lt_docs TYPE zabap2ui5_cl_utk_util_context=>ty_t_bds.
    DATA ls_doc TYPE zabap2ui5_cl_utk_util_context=>ty_s_bds.
    DATA lt_row TYPE zabap2ui5_cl_asc_app_bds=>ty_t_doc.
    DATA ls_row TYPE zabap2ui5_cl_asc_app_bds=>ty_s_doc.

    ls_doc-doc_id     = `1`.
    ls_doc-file_name  = `A.XLSX`.
    ls_doc-file_ext   = `xlsx`.
    ls_doc-mime_type  = `application/vnd.openxmlformats-officedocument.spreadsheetml.sheet`.
    ls_doc-created_at = `20260102120000`.
    INSERT ls_doc INTO TABLE lt_docs.
    CLEAR ls_doc.
    ls_doc-doc_id     = `2`.
    ls_doc-file_name  = `B`.
    ls_doc-mime_type  = `text/plain`.
    ls_doc-created_at = `20260101120000`.
    INSERT ls_doc INTO TABLE lt_docs.

    lt_row = zabap2ui5_cl_asc_app_bds=>to_rows( lt_docs ).

    READ TABLE lt_row INTO ls_row INDEX 1.
    cl_abap_unit_assert=>assert_equals( act = ls_row-type
                                        exp = `XLSX` ).
    READ TABLE lt_row INTO ls_row INDEX 2.
    cl_abap_unit_assert=>assert_equals( act = ls_row-type
                                        exp = `text/plain` ).

  ENDMETHOD.

  METHOD factory_presets.

    DATA lo_app TYPE REF TO zabap2ui5_cl_asc_app_bds.

    lo_app = zabap2ui5_cl_asc_app_bds=>factory( i_classname  = `/abc/signature`
                                            i_classtype  = `ot`
                                            i_object_key = `0000123` ).

    cl_abap_unit_assert=>assert_equals( act = lo_app->mv_classname
                                        exp = `/ABC/SIGNATURE` ).
    cl_abap_unit_assert=>assert_equals( act = lo_app->mv_classtype
                                        exp = `OT` ).
    cl_abap_unit_assert=>assert_equals( act = lo_app->mv_object_key
                                        exp = `0000123` ).

  ENDMETHOD.

ENDCLASS.
