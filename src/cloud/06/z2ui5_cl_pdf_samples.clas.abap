CLASS z2ui5_cl_pdf_samples DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " The forms the editor starts from: for each the definition of a class -
    " the model somebody would maintain - and the form that prints it. None
    " of the classes exists; a sample is its source, like a class somebody
    " imports.
    "
    " The documents of the processes a form is printed in - sales (SD): a
    " delivery note, a quotation, an order confirmation, an invoice;
    " finance (FI): a dunning letter, a statement of account, a payment
    " advice; the warehouse: a pick list, a goods receipt, the label of a
    " pallet and that of a storage bin, a parcel, a packing list; and three
    " of an office. With barcodes to scan (Code 128, GS1-128 for the SSCC,
    " EAN-13, QR, Data Matrix) and the logo of abap2UI5, which the form
    " carries as bytes - and what a form can do besides: sums and subtotals
    " of a table, header and footer areas, a block per row, conditions,
    " formats, markup, a background page, a turned watermark. The names of the fields are those of
    " SAP where a reader knows them: VBELN, KUNNR, BELNR, NETWR.

    CONSTANTS:
      BEGIN OF cs_id,
        delivery        TYPE string VALUE `DELIVERY`,
        delivery_canvas TYPE string VALUE `DELIVERY_CANVAS`,
        invoice         TYPE string VALUE `INVOICE`,
        letter          TYPE string VALUE `LETTER`,
        certificate     TYPE string VALUE `CERTIFICATE`,
        quotation       TYPE string VALUE `QUOTATION`,
        order_confirm   TYPE string VALUE `ORDER_CONFIRMATION`,
        dunning         TYPE string VALUE `DUNNING`,
        statement       TYPE string VALUE `STATEMENT`,
        payment_advice  TYPE string VALUE `PAYMENT_ADVICE`,
        pick_list       TYPE string VALUE `PICK_LIST`,
        goods_receipt   TYPE string VALUE `GOODS_RECEIPT`,
        pallet_label    TYPE string VALUE `PALLET_LABEL`,
        bin_label       TYPE string VALUE `BIN_LABEL`,
        invoice_totals  TYPE string VALUE `INVOICE_TOTALS`,
        shipping_label  TYPE string VALUE `SHIPPING_LABEL`,
        packing_list    TYPE string VALUE `PACKING_LIST`,
        letterhead      TYPE string VALUE `LETTERHEAD`,
      END OF cs_id.

    CONSTANTS:
      BEGIN OF cs_group,
        sales     TYPE string VALUE `Sales`,
        finance   TYPE string VALUE `Finance`,
        logistics TYPE string VALUE `Logistics`,
        office    TYPE string VALUE `Office`,
      END OF cs_group.

    TYPES:
      BEGIN OF ty_s_sample,
        id    TYPE string,
        title TYPE string,
        info  TYPE string,
        "! one of cs_group
        group TYPE string,
      END OF ty_s_sample.
    TYPES ty_t_sample TYPE STANDARD TABLE OF ty_s_sample WITH DEFAULT KEY.

    CLASS-METHODS list
      RETURNING
        VALUE(result) TYPE ty_t_sample.

    "! The logo of abap2UI5 as a PNG, what the samples print in their corner
    CLASS-METHODS logo
      RETURNING
        VALUE(result) TYPE xstring.

    "! The definition part of the class of a sample
    "! @parameter id | one of cs_id; any other is the first sample
    CLASS-METHODS definition
      IMPORTING
        id            TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! The form of a sample
    "! @parameter id | one of cs_id; any other is the first sample
    CLASS-METHODS form
      IMPORTING
        id            TYPE clike
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.

  PROTECTED SECTION.

  PRIVATE SECTION.

    "! A definition: the head every sample has, its declarations, the end
    CLASS-METHODS class_of
      IMPORTING
        name          TYPE string
        declarations  TYPE string
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS form_delivery
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    CLASS-METHODS form_delivery_canvas
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    CLASS-METHODS form_invoice
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    CLASS-METHODS form_letter
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    CLASS-METHODS form_certificate
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    CLASS-METHODS form_quotation
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    CLASS-METHODS form_order_confirmation
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    CLASS-METHODS form_dunning
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    CLASS-METHODS form_statement
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    CLASS-METHODS form_payment_advice
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    CLASS-METHODS form_pick_list
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    CLASS-METHODS form_goods_receipt
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    CLASS-METHODS form_pallet_label
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    CLASS-METHODS form_bin_label
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    CLASS-METHODS form_invoice_totals
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    CLASS-METHODS form_shipping_label
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    CLASS-METHODS form_packing_list
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    CLASS-METHODS form_letterhead
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    "! The paper a letter is printed on: a PDF of one page, made here
    CLASS-METHODS letterhead_paper
      RETURNING
        VALUE(result) TYPE xstring.

ENDCLASS.


CLASS z2ui5_cl_pdf_samples IMPLEMENTATION.

  METHOD list.

    DATA temp16 TYPE z2ui5_cl_pdf_samples=>ty_t_sample.
    DATA temp17 LIKE LINE OF temp16.
    CLEAR temp16.
    temp17-id = cs_id-delivery.
    temp17-title = `Delivery note`.
    temp17-group = cs_group-sales.
    temp17-info = `Flow: texts and a table follow each other down the page`.
    INSERT temp17 INTO TABLE temp16.
    temp17-id = cs_id-delivery_canvas.
    temp17-title = `Delivery note, drawn`.
    temp17-group = cs_group-sales.
    temp17-info = `Canvas: the same note with every element at its position`.
    INSERT temp17 INTO TABLE temp16.
    temp17-id = cs_id-quotation.
    temp17-title = `Quotation`.
    temp17-group = cs_group-sales.
    temp17-info = `Flow: prices and values of the items, the total, validity and terms`.
    INSERT temp17 INTO TABLE temp16.
    temp17-id = cs_id-order_confirm.
    temp17-title = `Order confirmation`.
    temp17-group = cs_group-sales.
    temp17-info = `Canvas: sold-to and ship-to, the dates of delivery, totals below the table`.
    INSERT temp17 INTO TABLE temp16.
    temp17-id = cs_id-invoice.
    temp17-title = `Invoice`.
    temp17-group = cs_group-sales.
    temp17-info = `Canvas: a logo, a table of amounts, and totals that follow where it ends`.
    INSERT temp17 INTO TABLE temp16.
    temp17-id = cs_id-invoice_totals.
    temp17-title = `Invoice with totals`.
    temp17-group = cs_group-sales.
    temp17-info = `Flow: subtotals per order, a total, header and footer areas, formats - e-invoice ready`.
    INSERT temp17 INTO TABLE temp16.
    temp17-id = cs_id-dunning.
    temp17-title = `Dunning letter`.
    temp17-group = cs_group-finance.
    temp17-info = `Flow: the overdue items with their days in arrears, fees and the amount due`.
    INSERT temp17 INTO TABLE temp16.
    temp17-id = cs_id-statement.
    temp17-title = `Statement of account`.
    temp17-group = cs_group-finance.
    temp17-info = `Canvas: the postings of a period between the opening and the closing balance`.
    INSERT temp17 INTO TABLE temp16.
    temp17-id = cs_id-payment_advice.
    temp17-title = `Payment advice`.
    temp17-group = cs_group-finance.
    temp17-info = `Flow: the invoices a payment settles, cash discount, the barcode of the payment`.
    INSERT temp17 INTO TABLE temp16.
    temp17-id = cs_id-pick_list.
    temp17-title = `Pick list`.
    temp17-group = cs_group-logistics.
    temp17-info = `Canvas: bins in the order of the way, barcodes of the list and the delivery`.
    INSERT temp17 INTO TABLE temp16.
    temp17-id = cs_id-goods_receipt.
    temp17-title = `Goods receipt and put-away`.
    temp17-group = cs_group-logistics.
    temp17-info = `Flow: a barcode in the flow, handling units and their destination bins`.
    INSERT temp17 INTO TABLE temp16.
    temp17-id = cs_id-pallet_label.
    temp17-title = `Pallet label (SSCC)`.
    temp17-group = cs_group-logistics.
    temp17-info = `Canvas: A5, sender and ship-to, GS1-128 barcodes of the SSCC and the content`.
    INSERT temp17 INTO TABLE temp16.
    temp17-id = cs_id-bin_label.
    temp17-title = `Storage bin label`.
    temp17-group = cs_group-logistics.
    temp17-info = `Canvas: A5 landscape, the bin large and as a barcode to scan`.
    INSERT temp17 INTO TABLE temp16.
    temp17-id = cs_id-shipping_label.
    temp17-title = `Parcel label`.
    temp17-group = cs_group-logistics.
    temp17-info = `Canvas: QR code to track, Data Matrix to route, EAN-13, FRAGILE only when it is`.
    INSERT temp17 INTO TABLE temp16.
    temp17-id = cs_id-packing_list.
    temp17-title = `Packing list`.
    temp17-group = cs_group-logistics.
    temp17-info = `Flow: a block per package with its barcode, then all packages with the total weight`.
    INSERT temp17 INTO TABLE temp16.
    temp17-id = cs_id-letter.
    temp17-title = `Business letter`.
    temp17-group = cs_group-office.
    temp17-info = `Flow: an address window and paragraphs, no table`.
    INSERT temp17 INTO TABLE temp16.
    temp17-id = cs_id-certificate.
    temp17-title = `Certificate`.
    temp17-group = cs_group-office.
    temp17-info = `Canvas: A4 landscape, a frame, centred texts in several sizes`.
    INSERT temp17 INTO TABLE temp16.
    temp17-id = cs_id-letterhead.
    temp17-title = `Letter on letterhead`.
    temp17-group = cs_group-office.
    temp17-info = `Flow: a PDF as the paper, bold and italic words, justified paragraphs, a COPY stamp`.
    INSERT temp17 INTO TABLE temp16.
    result = temp16.

  ENDMETHOD.

  METHOD class_of.

    DATA li_data TYPE REF TO z2ui5_if_utk_pdf_data.

    " the name of the interface from a reference typed with it: in a renamed
    " installation it is the renamed interface
    DATA lv_interface TYPE string.
    lv_interface = to_lower( z2ui5_cl_utk_util_context=>rtti_get_ref_type_name( li_data ) ).
    result = |CLASS { name } DEFINITION\n  PUBLIC\n  FINAL\n  CREATE PUBLIC.\n\n| &&
             |  PUBLIC SECTION.\n\n| &&
             |    INTERFACES { lv_interface }.\n\n| &&
             declarations &&
             |\n  PROTECTED SECTION.\n  PRIVATE SECTION.\nENDCLASS.|.

  ENDMETHOD.

  METHOD definition.

    " the two delivery notes print the same data
    DATA lv_delivery TYPE string.
    DATA temp1 TYPE string.
    lv_delivery =
      |    TYPES:\n| &&
      |      BEGIN OF ty_s_address,\n| &&
      |        street   TYPE string,\n| &&
      |        postcode TYPE string,\n| &&
      |        city     TYPE string,\n| &&
      |      END OF ty_s_address.\n| &&
      |    TYPES:\n| &&
      |      BEGIN OF ty_s_item,\n| &&
      |        posnr TYPE i,\n| &&
      |        matnr TYPE string,\n| &&
      |        arktx TYPE string,\n| &&
      |        lfimg TYPE p LENGTH 8 DECIMALS 2,\n| &&
      |        meins TYPE string,\n| &&
      |      END OF ty_s_item.\n| &&
      |    TYPES ty_t_item TYPE STANDARD TABLE OF ty_s_item WITH DEFAULT KEY.\n\n| &&
      |    " what is PUBLIC is what the form can print\n| &&
      |    DATA vbeln   TYPE string.\n| &&
      |    DATA name    TYPE string.\n| &&
      |    DATA address TYPE ty_s_address.\n| &&
      |    DATA bstnk   TYPE string.\n| &&
      |    DATA bstdk   TYPE string.\n| &&
      |    DATA t_items TYPE ty_t_item.\n|.

    temp1 = to_upper( id ).
    CASE temp1.

      WHEN cs_id-delivery_canvas.
        result = class_of( name         = `zcl_delivery_note_drawn`
                           declarations = lv_delivery ).

      WHEN cs_id-invoice.
        result = class_of(
            name         = `zcl_invoice`
            declarations =
              |    TYPES:\n| &&
              |      BEGIN OF ty_s_customer,\n| &&
              |        name     TYPE string,\n| &&
              |        street   TYPE string,\n| &&
              |        postcode TYPE string,\n| &&
              |        city     TYPE string,\n| &&
              |      END OF ty_s_customer.\n| &&
              |    TYPES:\n| &&
              |      BEGIN OF ty_s_item,\n| &&
              |        pos      TYPE i,\n| &&
              |        text     TYPE string,\n| &&
              |        quantity TYPE p LENGTH 8 DECIMALS 2,\n| &&
              |        price    TYPE p LENGTH 8 DECIMALS 2,\n| &&
              |        amount   TYPE p LENGTH 8 DECIMALS 2,\n| &&
              |      END OF ty_s_item.\n| &&
              |    TYPES ty_t_item TYPE STANDARD TABLE OF ty_s_item WITH DEFAULT KEY.\n\n| &&
              |    DATA invoice_no   TYPE string.\n| &&
              |    DATA invoice_date TYPE string.\n| &&
              |    DATA due_date     TYPE string.\n| &&
              |    DATA customer     TYPE ty_s_customer.\n| &&
              |    DATA t_items      TYPE ty_t_item.\n| &&
              |    DATA net          TYPE p LENGTH 8 DECIMALS 2.\n| &&
              |    DATA tax          TYPE p LENGTH 8 DECIMALS 2.\n| &&
              |    DATA gross        TYPE p LENGTH 8 DECIMALS 2.\n| &&
              |    DATA currency     TYPE string.\n| &&
              |    DATA iban         TYPE string.\n| ).

      WHEN cs_id-letter.
        result = class_of(
            name         = `zcl_letter`
            declarations =
              |    TYPES:\n| &&
              |      BEGIN OF ty_s_recipient,\n| &&
              |        name     TYPE string,\n| &&
              |        street   TYPE string,\n| &&
              |        postcode TYPE string,\n| &&
              |        city     TYPE string,\n| &&
              |      END OF ty_s_recipient.\n\n| &&
              |    DATA sender_line TYPE string.\n| &&
              |    DATA recipient   TYPE ty_s_recipient.\n| &&
              |    DATA place       TYPE string.\n| &&
              |    DATA letter_date TYPE string.\n| &&
              |    DATA subject     TYPE string.\n| &&
              |    DATA salutation  TYPE string.\n| &&
              |    DATA text        TYPE string.\n| &&
              |    DATA signature   TYPE string.\n| ).

      WHEN cs_id-certificate.
        result = class_of(
            name         = `zcl_certificate`
            declarations =
              |    DATA participant    TYPE string.\n| &&
              |    DATA course         TYPE string.\n| &&
              |    DATA hours          TYPE i.\n| &&
              |    DATA course_date    TYPE string.\n| &&
              |    DATA issuer         TYPE string.\n| &&
              |    DATA certificate_no TYPE string.\n| ).

      WHEN cs_id-quotation.
        result = class_of(
            name         = `zcl_quotation`
            declarations =
              |    TYPES:\n| &&
              |      BEGIN OF ty_s_partner,\n| &&
              |        name     TYPE string,\n| &&
              |        street   TYPE string,\n| &&
              |        postcode TYPE string,\n| &&
              |        city     TYPE string,\n| &&
              |      END OF ty_s_partner.\n| &&
              |    TYPES:\n| &&
              |      BEGIN OF ty_s_item,\n| &&
              |        posnr  TYPE i,\n| &&
              |        matnr  TYPE string,\n| &&
              |        arktx  TYPE string,\n| &&
              |        kwmeng TYPE p LENGTH 8 DECIMALS 2,\n| &&
              |        vrkme  TYPE string,\n| &&
              |        netpr  TYPE p LENGTH 8 DECIMALS 2,\n| &&
              |        netwr  TYPE p LENGTH 8 DECIMALS 2,\n| &&
              |      END OF ty_s_item.\n| &&
              |    TYPES ty_t_item TYPE STANDARD TABLE OF ty_s_item WITH DEFAULT KEY.\n\n| &&
              |    " the quotation, valid from ANGDT to BNDDT\n| &&
              |    DATA vbeln    TYPE string.\n| &&
              |    DATA angdt    TYPE d.\n| &&
              |    DATA bnddt    TYPE d.\n| &&
              |    DATA kunnr    TYPE string.\n| &&
              |    DATA customer TYPE ty_s_partner.\n| &&
              |    DATA contact  TYPE string.\n| &&
              |    DATA t_items  TYPE ty_t_item.\n| &&
              |    DATA netwr    TYPE p LENGTH 8 DECIMALS 2.\n| &&
              |    DATA waerk    TYPE string.\n| &&
              |    DATA terms    TYPE string.\n| &&
              |    DATA incoterm TYPE string.\n| ).

      WHEN cs_id-order_confirm.
        result = class_of(
            name         = `zcl_order_confirmation`
            declarations =
              |    TYPES:\n| &&
              |      BEGIN OF ty_s_partner,\n| &&
              |        name     TYPE string,\n| &&
              |        street   TYPE string,\n| &&
              |        postcode TYPE string,\n| &&
              |        city     TYPE string,\n| &&
              |      END OF ty_s_partner.\n| &&
              |    TYPES:\n| &&
              |      BEGIN OF ty_s_item,\n| &&
              |        posnr  TYPE i,\n| &&
              |        matnr  TYPE string,\n| &&
              |        arktx  TYPE string,\n| &&
              |        kwmeng TYPE p LENGTH 8 DECIMALS 2,\n| &&
              |        vrkme  TYPE string,\n| &&
              |        edatu  TYPE d,\n| &&
              |        netwr  TYPE p LENGTH 8 DECIMALS 2,\n| &&
              |      END OF ty_s_item.\n| &&
              |    TYPES ty_t_item TYPE STANDARD TABLE OF ty_s_item WITH DEFAULT KEY.\n\n| &&
              |    " the sales order, and the order of the customer it confirms\n| &&
              |    DATA vbeln   TYPE string.\n| &&
              |    DATA audat   TYPE d.\n| &&
              |    DATA bstnk   TYPE string.\n| &&
              |    DATA bstdk   TYPE d.\n| &&
              |    DATA kunnr   TYPE string.\n| &&
              |    DATA sold_to TYPE ty_s_partner.\n| &&
              |    DATA ship_to TYPE ty_s_partner.\n| &&
              |    DATA t_items TYPE ty_t_item.\n| &&
              |    DATA netwr   TYPE p LENGTH 8 DECIMALS 2.\n| &&
              |    DATA mwsbp   TYPE p LENGTH 8 DECIMALS 2.\n| &&
              |    DATA total   TYPE p LENGTH 8 DECIMALS 2.\n| &&
              |    DATA waerk   TYPE string.\n| ).

      WHEN cs_id-dunning.
        result = class_of(
            name         = `zcl_dunning_letter`
            declarations =
              |    TYPES:\n| &&
              |      BEGIN OF ty_s_partner,\n| &&
              |        name     TYPE string,\n| &&
              |        street   TYPE string,\n| &&
              |        postcode TYPE string,\n| &&
              |        city     TYPE string,\n| &&
              |      END OF ty_s_partner.\n| &&
              |    TYPES:\n| &&
              |      BEGIN OF ty_s_item,\n| &&
              |        belnr TYPE string,\n| &&
              |        bldat TYPE d,\n| &&
              |        faedt TYPE d,\n| &&
              |        verzn TYPE i,\n| &&
              |        wrbtr TYPE p LENGTH 8 DECIMALS 2,\n| &&
              |      END OF ty_s_item.\n| &&
              |    TYPES ty_t_item TYPE STANDARD TABLE OF ty_s_item WITH DEFAULT KEY.\n\n| &&
              |    " the open items of a customer, dunned on LAUFD at level MAHNS\n| &&
              |    DATA kunnr     TYPE string.\n| &&
              |    DATA customer  TYPE ty_s_partner.\n| &&
              |    DATA laufd     TYPE d.\n| &&
              |    DATA mahns     TYPE i.\n| &&
              |    DATA t_items   TYPE ty_t_item.\n| &&
              |    DATA open      TYPE p LENGTH 8 DECIMALS 2.\n| &&
              |    DATA fees      TYPE p LENGTH 8 DECIMALS 2.\n| &&
              |    DATA total_due TYPE p LENGTH 8 DECIMALS 2.\n| &&
              |    DATA waers     TYPE string.\n| &&
              |    DATA pay_until TYPE d.\n| &&
              |    DATA iban      TYPE string.\n| ).

      WHEN cs_id-statement.
        result = class_of(
            name         = `zcl_account_statement`
            declarations =
              |    TYPES:\n| &&
              |      BEGIN OF ty_s_partner,\n| &&
              |        name     TYPE string,\n| &&
              |        street   TYPE string,\n| &&
              |        postcode TYPE string,\n| &&
              |        city     TYPE string,\n| &&
              |      END OF ty_s_partner.\n| &&
              |    TYPES:\n| &&
              |      BEGIN OF ty_s_item,\n| &&
              |        budat  TYPE d,\n| &&
              |        belnr  TYPE string,\n| &&
              |        sgtxt  TYPE string,\n| &&
              |        debit  TYPE p LENGTH 8 DECIMALS 2,\n| &&
              |        credit TYPE p LENGTH 8 DECIMALS 2,\n| &&
              |      END OF ty_s_item.\n| &&
              |    TYPES ty_t_item TYPE STANDARD TABLE OF ty_s_item WITH DEFAULT KEY.\n\n| &&
              |    " the postings of the account KUNNR from DATE_FROM to DATE_TO\n| &&
              |    DATA kunnr     TYPE string.\n| &&
              |    DATA customer  TYPE ty_s_partner.\n| &&
              |    DATA date_from TYPE d.\n| &&
              |    DATA date_to   TYPE d.\n| &&
              |    DATA opening   TYPE p LENGTH 8 DECIMALS 2.\n| &&
              |    DATA closing   TYPE p LENGTH 8 DECIMALS 2.\n| &&
              |    DATA waers     TYPE string.\n| &&
              |    DATA t_items   TYPE ty_t_item.\n| ).

      WHEN cs_id-payment_advice.
        result = class_of(
            name         = `zcl_payment_advice`
            declarations =
              |    TYPES:\n| &&
              |      BEGIN OF ty_s_partner,\n| &&
              |        name     TYPE string,\n| &&
              |        street   TYPE string,\n| &&
              |        postcode TYPE string,\n| &&
              |        city     TYPE string,\n| &&
              |      END OF ty_s_partner.\n| &&
              |    TYPES:\n| &&
              |      BEGIN OF ty_s_item,\n| &&
              |        xblnr TYPE string,\n| &&
              |        bldat TYPE d,\n| &&
              |        wrbtr TYPE p LENGTH 8 DECIMALS 2,\n| &&
              |        wskto TYPE p LENGTH 8 DECIMALS 2,\n| &&
              |        net   TYPE p LENGTH 8 DECIMALS 2,\n| &&
              |      END OF ty_s_item.\n| &&
              |    TYPES ty_t_item TYPE STANDARD TABLE OF ty_s_item WITH DEFAULT KEY.\n\n| &&
              |    " the payment VBLNR of the payment run of LAUFD, to a vendor\n| &&
              |    DATA vblnr   TYPE string.\n| &&
              |    DATA laufd   TYPE d.\n| &&
              |    DATA lifnr   TYPE string.\n| &&
              |    DATA vendor  TYPE ty_s_partner.\n| &&
              |    DATA iban    TYPE string.\n| &&
              |    DATA bic     TYPE string.\n| &&
              |    DATA t_items TYPE ty_t_item.\n| &&
              |    DATA total   TYPE p LENGTH 8 DECIMALS 2.\n| &&
              |    DATA waers   TYPE string.\n| ).

      WHEN cs_id-pick_list.
        result = class_of(
            name         = `zcl_pick_list`
            declarations =
              |    TYPES:\n| &&
              |      BEGIN OF ty_s_item,\n| &&
              |        pos      TYPE i,\n| &&
              |        bin      TYPE string,\n| &&
              |        matnr    TYPE string,\n| &&
              |        maktx    TYPE string,\n| &&
              |        batch    TYPE string,\n| &&
              |        quantity TYPE p LENGTH 8 DECIMALS 2,\n| &&
              |        unit     TYPE string,\n| &&
              |      END OF ty_s_item.\n| &&
              |    TYPES ty_t_item TYPE STANDARD TABLE OF ty_s_item WITH DEFAULT KEY.\n\n| &&
              |    " the rows in the order of the way through the warehouse\n| &&
              |    DATA pick_list TYPE string.\n| &&
              |    DATA warehouse TYPE string.\n| &&
              |    DATA delivery  TYPE string.\n| &&
              |    DATA ship_to   TYPE string.\n| &&
              |    DATA route     TYPE string.\n| &&
              |    DATA gate      TYPE string.\n| &&
              |    DATA pick_date TYPE d.\n| &&
              |    DATA t_items   TYPE ty_t_item.\n| ).

      WHEN cs_id-goods_receipt.
        result = class_of(
            name         = `zcl_goods_receipt`
            declarations =
              |    TYPES:\n| &&
              |      BEGIN OF ty_s_item,\n| &&
              |        pos      TYPE i,\n| &&
              |        matnr    TYPE string,\n| &&
              |        maktx    TYPE string,\n| &&
              |        quantity TYPE p LENGTH 8 DECIMALS 2,\n| &&
              |        unit     TYPE string,\n| &&
              |        batch    TYPE string,\n| &&
              |        hu       TYPE string,\n| &&
              |        to_bin   TYPE string,\n| &&
              |      END OF ty_s_item.\n| &&
              |    TYPES ty_t_item TYPE STANDARD TABLE OF ty_s_item WITH DEFAULT KEY.\n\n| &&
              |    DATA receipt         TYPE string.\n| &&
              |    DATA purchase_order  TYPE string.\n| &&
              |    DATA vendor          TYPE string.\n| &&
              |    DATA vendor_delivery TYPE string.\n| &&
              |    DATA received_on     TYPE d.\n| &&
              |    DATA plant           TYPE string.\n| &&
              |    DATA t_items         TYPE ty_t_item.\n| ).

      WHEN cs_id-pallet_label.
        result = class_of(
            name         = `zcl_pallet_label`
            declarations =
              |    TYPES:\n| &&
              |      BEGIN OF ty_s_party,\n| &&
              |        name   TYPE string,\n| &&
              |        street TYPE string,\n| &&
              |        city   TYPE string,\n| &&
              |      END OF ty_s_party.\n\n| &&
              |    " the serial shipping container code: 18 digits of GS1\n| &&
              |    DATA sscc           TYPE n LENGTH 18.\n| &&
              |    DATA gtin           TYPE n LENGTH 14.\n| &&
              |    DATA count          TYPE i.\n| &&
              |    DATA batch          TYPE string.\n| &&
              |    " YYMMDD, as GS1 writes a date\n| &&
              |    DATA best_before    TYPE n LENGTH 6.\n| &&
              |    DATA content        TYPE string.\n| &&
              |    DATA gross_weight   TYPE p LENGTH 8 DECIMALS 2.\n| &&
              |    DATA delivery       TYPE string.\n| &&
              |    DATA purchase_order TYPE string.\n| &&
              |    DATA sender         TYPE ty_s_party.\n| &&
              |    DATA ship_to        TYPE ty_s_party.\n| ).

      WHEN cs_id-bin_label.
        result = class_of(
            name         = `zcl_bin_label`
            declarations =
              |    DATA warehouse    TYPE string.\n| &&
              |    DATA storage_type TYPE string.\n| &&
              |    DATA bin          TYPE string.\n| &&
              |    DATA aisle        TYPE string.\n| &&
              |    DATA level        TYPE string.\n| &&
              |    DATA section      TYPE string.\n| &&
              |    DATA bin_type     TYPE string.\n| &&
              |    DATA max_weight   TYPE i.\n| ).

      WHEN cs_id-invoice_totals.
        result = class_of(
            name         = `zcl_invoice_totals`
            declarations =
              |    TYPES:\n| &&
              |      BEGIN OF ty_s_partner,\n| &&
              |        name     TYPE string,\n| &&
              |        street   TYPE string,\n| &&
              |        postcode TYPE string,\n| &&
              |        city     TYPE string,\n| &&
              |      END OF ty_s_partner.\n| &&
              |    TYPES:\n| &&
              |      BEGIN OF ty_s_item,\n| &&
              |        aubel TYPE string,\n| &&
              |        posnr TYPE i,\n| &&
              |        arktx TYPE string,\n| &&
              |        fkimg TYPE p LENGTH 8 DECIMALS 2,\n| &&
              |        vrkme TYPE string,\n| &&
              |        netwr TYPE p LENGTH 8 DECIMALS 2,\n| &&
              |      END OF ty_s_item.\n| &&
              |    TYPES ty_t_item TYPE STANDARD TABLE OF ty_s_item WITH DEFAULT KEY.\n\n| &&
              |    " billing document VBELN of FKDAT; the items grouped by order\n| &&
              |    DATA vbeln    TYPE string.\n| &&
              |    DATA fkdat    TYPE d.\n| &&
              |    DATA zfbdt    TYPE d.\n| &&
              |    DATA kunrg    TYPE string.\n| &&
              |    DATA payer    TYPE ty_s_partner.\n| &&
              |    DATA t_items  TYPE ty_t_item.\n| &&
              |    DATA netwr    TYPE p LENGTH 8 DECIMALS 2.\n| &&
              |    DATA mwsbk    TYPE p LENGTH 8 DECIMALS 2.\n| &&
              |    DATA gross    TYPE p LENGTH 8 DECIMALS 2.\n| &&
              |    DATA waerk    TYPE string.\n| &&
              |    " printed only when the customer has a discount\n| &&
              |    DATA discount TYPE string.\n| ).

      WHEN cs_id-shipping_label.
        result = class_of(
            name         = `zcl_parcel_label`
            declarations =
              |    TYPES:\n| &&
              |      BEGIN OF ty_s_party,\n| &&
              |        name     TYPE string,\n| &&
              |        street   TYPE string,\n| &&
              |        postcode TYPE string,\n| &&
              |        city     TYPE string,\n| &&
              |        country  TYPE string,\n| &&
              |      END OF ty_s_party.\n\n| &&
              |    DATA tracking_no  TYPE string.\n| &&
              |    DATA tracking_url TYPE string.\n| &&
              |    " the sort code of the parcel centre, as its Data Matrix\n| &&
              |    DATA routing      TYPE string.\n| &&
              |    DATA sender       TYPE ty_s_party.\n| &&
              |    DATA ship_to      TYPE ty_s_party.\n| &&
              |    DATA weight       TYPE p LENGTH 8 DECIMALS 2.\n| &&
              |    DATA parcel_no    TYPE i.\n| &&
              |    DATA parcels      TYPE i.\n| &&
              |    DATA delivery     TYPE string.\n| &&
              |    " the EAN of the article, without its check digit\n| &&
              |    DATA ean          TYPE n LENGTH 12.\n| &&
              |    " filled when the content breaks\n| &&
              |    DATA fragile      TYPE string.\n| ).

      WHEN cs_id-packing_list.
        result = class_of(
            name         = `zcl_packing_list`
            declarations =
              |    TYPES:\n| &&
              |      BEGIN OF ty_s_package,\n| &&
              |        exidv   TYPE string,\n| &&
              |        vhilm   TYPE string,\n| &&
              |        content TYPE string,\n| &&
              |        brgew   TYPE p LENGTH 8 DECIMALS 2,\n| &&
              |        dimensions TYPE string,\n| &&
              |      END OF ty_s_package.\n| &&
              |    TYPES ty_t_package TYPE STANDARD TABLE OF ty_s_package WITH DEFAULT KEY.\n\n| &&
              |    " the packages of delivery VBELN, each a handling unit EXIDV\n| &&
              |    DATA vbeln      TYPE string.\n| &&
              |    DATA lfdat      TYPE d.\n| &&
              |    DATA ship_to    TYPE string.\n| &&
              |    DATA t_packages TYPE ty_t_package.\n| ).

      WHEN cs_id-letterhead.
        result = class_of(
            name         = `zcl_letter_on_paper`
            declarations =
              |    TYPES:\n| &&
              |      BEGIN OF ty_s_recipient,\n| &&
              |        name     TYPE string,\n| &&
              |        street   TYPE string,\n| &&
              |        postcode TYPE string,\n| &&
              |        city     TYPE string,\n| &&
              |      END OF ty_s_recipient.\n\n| &&
              |    DATA recipient   TYPE ty_s_recipient.\n| &&
              |    DATA letter_date TYPE d.\n| &&
              |    DATA subject     TYPE string.\n| &&
              |    DATA salutation  TYPE string.\n| &&
              |    DATA contract    TYPE string.\n| &&
              |    DATA signature   TYPE string.\n| &&
              |    " filled for the copy that stays in the file\n| &&
              |    DATA copy        TYPE string.\n| ).

      WHEN OTHERS.
        result = class_of( name         = `zcl_delivery_note`
                           declarations = lv_delivery ).

    ENDCASE.

  ENDMETHOD.

  METHOD form.

    DATA temp1 TYPE string.
    temp1 = to_upper( id ).
    CASE temp1.
      WHEN cs_id-delivery_canvas.
        result = form_delivery_canvas( ).
      WHEN cs_id-invoice.
        result = form_invoice( ).
      WHEN cs_id-letter.
        result = form_letter( ).
      WHEN cs_id-certificate.
        result = form_certificate( ).
      WHEN cs_id-quotation.
        result = form_quotation( ).
      WHEN cs_id-order_confirm.
        result = form_order_confirmation( ).
      WHEN cs_id-dunning.
        result = form_dunning( ).
      WHEN cs_id-statement.
        result = form_statement( ).
      WHEN cs_id-payment_advice.
        result = form_payment_advice( ).
      WHEN cs_id-pick_list.
        result = form_pick_list( ).
      WHEN cs_id-goods_receipt.
        result = form_goods_receipt( ).
      WHEN cs_id-pallet_label.
        result = form_pallet_label( ).
      WHEN cs_id-bin_label.
        result = form_bin_label( ).
      WHEN cs_id-invoice_totals.
        result = form_invoice_totals( ).
      WHEN cs_id-shipping_label.
        result = form_shipping_label( ).
      WHEN cs_id-packing_list.
        result = form_packing_list( ).
      WHEN cs_id-letterhead.
        result = form_letterhead( ).
      WHEN OTHERS.
        result = form_delivery( ).
    ENDCASE.

  ENDMETHOD.

  METHOD form_delivery.
    DATA temp18 TYPE z2ui5_cl_utk_pdf_form=>ty_t_element.
    DATA temp19 LIKE LINE OF temp18.
    DATA temp20 TYPE z2ui5_cl_utk_pdf_form=>ty_t_column.
    DATA temp21 LIKE LINE OF temp20.

    result = z2ui5_cl_utk_pdf_form=>new_form( ).
    result-title = `Delivery note`.
    result-header = `Delivery note {VBELN}`.
    result-footer = `Page {page} of {pages}`.

    CLEAR temp18.
    CLEAR temp19.
    temp19-type = z2ui5_cl_utk_pdf_form=>cs_type-rect.
    temp19-name = `Address window`.
    temp19-fixed = abap_true.
    temp19-x = 20.
    temp19-y = 45.
    temp19-w = 85.
    temp19-h = 40.
    temp19-color = `BBBBBB`.
    INSERT temp19 INTO TABLE temp18.
    CLEAR temp19.
    temp19-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp19-name = `Address`.
    temp19-fixed = abap_true.
    temp19-x = 24.
    temp19-y = 50.
    temp19-w = 77.
    temp19-font = `Helvetica`.
    temp19-size = 10.
    temp19-align = `L`.
    temp19-text = |\{NAME\}\n\{ADDRESS-STREET\}\n\{ADDRESS-POSTCODE\} \{ADDRESS-CITY\}|.
    INSERT temp19 INTO TABLE temp18.
    CLEAR temp19.
    temp19-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp19-name = `Sender`.
    temp19-fixed = abap_true.
    temp19-every_page = abap_true.
    temp19-x = 120.
    temp19-y = 20.
    temp19-w = 70.
    temp19-font = `Helvetica-Bold`.
    temp19-size = 12.
    temp19-align = `R`.
    temp19-color = `003366`.
    temp19-text = `ACME Corporation`.
    INSERT temp19 INTO TABLE temp18.
    CLEAR temp19.
    temp19-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp19-name = `Below the address`.
    temp19-h = 75.
    INSERT temp19 INTO TABLE temp18.
    CLEAR temp19.
    temp19-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp19-name = `Headline`.
    temp19-font = `Helvetica-Bold`.
    temp19-size = 16.
    temp19-align = `L`.
    temp19-text = `Delivery note {VBELN}`.
    INSERT temp19 INTO TABLE temp18.
    CLEAR temp19.
    temp19-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp19-h = 3.
    INSERT temp19 INTO TABLE temp18.
    CLEAR temp19.
    temp19-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp19-name = `Introduction`.
    temp19-font = `Helvetica`.
    temp19-size = 10.
    temp19-align = `L`.
    temp19-text = `Dear {NAME}, we deliver the following items of your order {BSTNK} from {BSTDK}.`.
    INSERT temp19 INTO TABLE temp18.
    CLEAR temp19.
    temp19-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp19-h = 4.
    INSERT temp19 INTO TABLE temp18.
    CLEAR temp19.
    temp19-type = z2ui5_cl_utk_pdf_form=>cs_type-table.
    temp19-name = `Items`.
    temp19-source = `T_ITEMS`.
    temp19-font = `Helvetica`.
    temp19-size = 9.
    CLEAR temp20.
    temp21-name = `POSNR`.
    temp21-title = `Item`.
    temp21-width = 15.
    temp21-align = `R`.
    INSERT temp21 INTO TABLE temp20.
    temp21-name = `MATNR`.
    temp21-title = `Material`.
    temp21-width = 35.
    temp21-align = `L`.
    INSERT temp21 INTO TABLE temp20.
    temp21-name = `ARKTX`.
    temp21-title = `Description`.
    temp21-width = 0.
    temp21-align = `L`.
    INSERT temp21 INTO TABLE temp20.
    temp21-name = `LFIMG`.
    temp21-title = `Quantity`.
    temp21-width = 25.
    temp21-align = `R`.
    INSERT temp21 INTO TABLE temp20.
    temp21-name = `MEINS`.
    temp21-title = `Unit`.
    temp21-width = 15.
    temp21-align = `L`.
    INSERT temp21 INTO TABLE temp20.
    temp19-t_column = temp20.
    INSERT temp19 INTO TABLE temp18.
    CLEAR temp19.
    temp19-type = z2ui5_cl_utk_pdf_form=>cs_type-line.
    INSERT temp19 INTO TABLE temp18.
    CLEAR temp19.
    temp19-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp19-name = `Closing`.
    temp19-font = `Helvetica`.
    temp19-size = 10.
    temp19-align = `L`.
    temp19-text = `Thank you for your order.`.
    INSERT temp19 INTO TABLE temp18.
    result-t_element = temp18.

  ENDMETHOD.

  METHOD form_delivery_canvas.
    DATA temp20 TYPE z2ui5_cl_utk_pdf_form=>ty_t_element.
    DATA temp21 LIKE LINE OF temp20.
    DATA temp22 TYPE z2ui5_cl_utk_pdf_form=>ty_t_column.
    DATA temp23 LIKE LINE OF temp22.

    result = z2ui5_cl_utk_pdf_form=>new_form( ).
    result-title = `Delivery note`.
    result-footer = `Page {page} of {pages}`.
    result-absolute = abap_true.

    " the rule and the closing line stand below the table: they follow it
    " to wherever its rows end
    CLEAR temp20.
    CLEAR temp21.
    temp21-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp21-name = `Sender`.
    temp21-every_page = abap_true.
    temp21-x = 120.
    temp21-y = 12.
    temp21-w = 70.
    temp21-h = 6.
    temp21-font = `Helvetica-Bold`.
    temp21-size = 12.
    temp21-align = `R`.
    temp21-color = `003366`.
    temp21-text = `ACME Corporation`.
    INSERT temp21 INTO TABLE temp20.
    CLEAR temp21.
    temp21-type = z2ui5_cl_utk_pdf_form=>cs_type-rect.
    temp21-name = `Address window`.
    temp21-x = 20.
    temp21-y = 45.
    temp21-w = 85.
    temp21-h = 40.
    temp21-color = `BBBBBB`.
    INSERT temp21 INTO TABLE temp20.
    CLEAR temp21.
    temp21-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp21-name = `Address`.
    temp21-x = 24.
    temp21-y = 50.
    temp21-w = 77.
    temp21-h = 16.
    temp21-font = `Helvetica`.
    temp21-size = 10.
    temp21-align = `L`.
    temp21-text = |\{NAME\}\n\{ADDRESS-STREET\}\n\{ADDRESS-POSTCODE\} \{ADDRESS-CITY\}|.
    INSERT temp21 INTO TABLE temp20.
    CLEAR temp21.
    temp21-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp21-name = `Headline`.
    temp21-x = 20.
    temp21-y = 95.
    temp21-w = 170.
    temp21-h = 8.
    temp21-font = `Helvetica-Bold`.
    temp21-size = 16.
    temp21-align = `L`.
    temp21-text = `Delivery note {VBELN}`.
    INSERT temp21 INTO TABLE temp20.
    CLEAR temp21.
    temp21-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp21-name = `Introduction`.
    temp21-x = 20.
    temp21-y = 106.
    temp21-w = 170.
    temp21-h = 6.
    temp21-font = `Helvetica`.
    temp21-size = 10.
    temp21-align = `L`.
    temp21-text = `Dear {NAME}, we deliver the following items of your order {BSTNK} from {BSTDK}.`.
    INSERT temp21 INTO TABLE temp20.
    CLEAR temp21.
    temp21-type = z2ui5_cl_utk_pdf_form=>cs_type-table.
    temp21-name = `Items`.
    temp21-source = `T_ITEMS`.
    temp21-x = 20.
    temp21-y = 116.
    temp21-w = 170.
    temp21-h = 30.
    temp21-font = `Helvetica`.
    temp21-size = 9.
    CLEAR temp22.
    temp23-name = `POSNR`.
    temp23-title = `Item`.
    temp23-width = 15.
    temp23-align = `R`.
    INSERT temp23 INTO TABLE temp22.
    temp23-name = `MATNR`.
    temp23-title = `Material`.
    temp23-width = 35.
    temp23-align = `L`.
    INSERT temp23 INTO TABLE temp22.
    temp23-name = `ARKTX`.
    temp23-title = `Description`.
    temp23-width = 0.
    temp23-align = `L`.
    INSERT temp23 INTO TABLE temp22.
    temp23-name = `LFIMG`.
    temp23-title = `Quantity`.
    temp23-width = 25.
    temp23-align = `R`.
    INSERT temp23 INTO TABLE temp22.
    temp23-name = `MEINS`.
    temp23-title = `Unit`.
    temp23-width = 15.
    temp23-align = `L`.
    INSERT temp23 INTO TABLE temp22.
    temp21-t_column = temp22.
    INSERT temp21 INTO TABLE temp20.
    CLEAR temp21.
    temp21-type = z2ui5_cl_utk_pdf_form=>cs_type-line.
    temp21-name = `Rule`.
    temp21-x = 20.
    temp21-y = 152.
    temp21-w = 170.
    INSERT temp21 INTO TABLE temp20.
    CLEAR temp21.
    temp21-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp21-name = `Closing`.
    temp21-x = 20.
    temp21-y = 156.
    temp21-w = 170.
    temp21-h = 6.
    temp21-font = `Helvetica`.
    temp21-size = 10.
    temp21-align = `L`.
    temp21-text = `Thank you for your order.`.
    INSERT temp21 INTO TABLE temp20.
    result-t_element = temp20.

  ENDMETHOD.

  METHOD form_invoice.
    DATA temp22 TYPE z2ui5_cl_utk_pdf_form=>ty_t_element.
    DATA temp23 LIKE LINE OF temp22.
    DATA temp24 TYPE z2ui5_cl_utk_pdf_form=>ty_t_column.
    DATA temp25 LIKE LINE OF temp24.

    result = z2ui5_cl_utk_pdf_form=>new_form( ).
    result-title = `Invoice`.
    result-footer = `Invoice {INVOICE_NO} - page {page} of {pages}`.
    result-absolute = abap_true.

    " the totals and the payment line stand below the table and follow it
    CLEAR temp22.
    CLEAR temp23.
    temp23-type = z2ui5_cl_utk_pdf_form=>cs_type-image.
    temp23-name = `Logo`.
    temp23-every_page = abap_true.
    temp23-x = 20.
    temp23-y = 10.
    temp23-w = 20.
    temp23-h = 20.
    temp23-image = logo( ).
    INSERT temp23 INTO TABLE temp22.
    CLEAR temp23.
    temp23-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp23-name = `Sender`.
    temp23-every_page = abap_true.
    temp23-x = 120.
    temp23-y = 12.
    temp23-w = 70.
    temp23-h = 6.
    temp23-font = `Helvetica-Bold`.
    temp23-size = 12.
    temp23-align = `R`.
    temp23-color = `003366`.
    temp23-text = `ACME Corporation`.
    INSERT temp23 INTO TABLE temp22.
    CLEAR temp23.
    temp23-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp23-name = `Address`.
    temp23-x = 24.
    temp23-y = 50.
    temp23-w = 77.
    temp23-h = 16.
    temp23-font = `Helvetica`.
    temp23-size = 10.
    temp23-align = `L`.
    temp23-text = |\{CUSTOMER-NAME\}\n\{CUSTOMER-STREET\}\n\{CUSTOMER-POSTCODE\} \{CUSTOMER-CITY\}|.
    INSERT temp23 INTO TABLE temp22.
    CLEAR temp23.
    temp23-type = z2ui5_cl_utk_pdf_form=>cs_type-rect.
    temp23-name = `Dates box`.
    temp23-x = 125.
    temp23-y = 45.
    temp23-w = 65.
    temp23-h = 22.
    temp23-color = `BBBBBB`.
    temp23-fill = `F2F2F2`.
    INSERT temp23 INTO TABLE temp22.
    CLEAR temp23.
    temp23-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp23-name = `Dates`.
    temp23-x = 128.
    temp23-y = 48.
    temp23-w = 59.
    temp23-h = 16.
    temp23-font = `Helvetica`.
    temp23-size = 9.
    temp23-align = `L`.
    temp23-text = |Invoice no. \{INVOICE_NO\}\nDate \{INVOICE_DATE\}\nDue \{DUE_DATE\}|.
    INSERT temp23 INTO TABLE temp22.
    CLEAR temp23.
    temp23-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp23-name = `Headline`.
    temp23-x = 20.
    temp23-y = 95.
    temp23-w = 170.
    temp23-h = 8.
    temp23-font = `Helvetica-Bold`.
    temp23-size = 16.
    temp23-align = `L`.
    temp23-text = `Invoice {INVOICE_NO}`.
    INSERT temp23 INTO TABLE temp22.
    CLEAR temp23.
    temp23-type = z2ui5_cl_utk_pdf_form=>cs_type-table.
    temp23-name = `Items`.
    temp23-source = `T_ITEMS`.
    temp23-x = 20.
    temp23-y = 108.
    temp23-w = 170.
    temp23-h = 30.
    temp23-font = `Helvetica`.
    temp23-size = 9.
    CLEAR temp24.
    temp25-name = `POS`.
    temp25-title = `Pos`.
    temp25-width = 12.
    temp25-align = `R`.
    INSERT temp25 INTO TABLE temp24.
    temp25-name = `TEXT`.
    temp25-title = `Description`.
    temp25-width = 0.
    temp25-align = `L`.
    INSERT temp25 INTO TABLE temp24.
    temp25-name = `QUANTITY`.
    temp25-title = `Quantity`.
    temp25-width = 24.
    temp25-align = `R`.
    INSERT temp25 INTO TABLE temp24.
    temp25-name = `PRICE`.
    temp25-title = `Price`.
    temp25-width = 26.
    temp25-align = `R`.
    INSERT temp25 INTO TABLE temp24.
    temp25-name = `AMOUNT`.
    temp25-title = `Amount`.
    temp25-width = 28.
    temp25-align = `R`.
    INSERT temp25 INTO TABLE temp24.
    temp23-t_column = temp24.
    INSERT temp23 INTO TABLE temp22.
    CLEAR temp23.
    temp23-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp23-name = `Net`.
    temp23-x = 110.
    temp23-y = 142.
    temp23-w = 80.
    temp23-h = 5.
    temp23-font = `Helvetica`.
    temp23-size = 10.
    temp23-align = `R`.
    temp23-text = `Net {NET} {CURRENCY}`.
    INSERT temp23 INTO TABLE temp22.
    CLEAR temp23.
    temp23-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp23-name = `Tax`.
    temp23-x = 110.
    temp23-y = 148.
    temp23-w = 80.
    temp23-h = 5.
    temp23-font = `Helvetica`.
    temp23-size = 10.
    temp23-align = `R`.
    temp23-text = `VAT {TAX} {CURRENCY}`.
    INSERT temp23 INTO TABLE temp22.
    CLEAR temp23.
    temp23-type = z2ui5_cl_utk_pdf_form=>cs_type-line.
    temp23-name = `Total rule`.
    temp23-x = 130.
    temp23-y = 154.
    temp23-w = 60.
    INSERT temp23 INTO TABLE temp22.
    CLEAR temp23.
    temp23-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp23-name = `Total`.
    temp23-x = 110.
    temp23-y = 156.
    temp23-w = 80.
    temp23-h = 6.
    temp23-font = `Helvetica-Bold`.
    temp23-size = 12.
    temp23-align = `R`.
    temp23-text = `Total {GROSS} {CURRENCY}`.
    INSERT temp23 INTO TABLE temp22.
    CLEAR temp23.
    temp23-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp23-name = `Payment`.
    temp23-x = 20.
    temp23-y = 170.
    temp23-w = 170.
    temp23-h = 10.
    temp23-font = `Helvetica`.
    temp23-size = 10.
    temp23-align = `L`.
    temp23-text = `Please transfer the total by {DUE_DATE} to our account {IBAN}.`.
    INSERT temp23 INTO TABLE temp22.
    result-t_element = temp22.

  ENDMETHOD.

  METHOD form_letter.
    DATA temp24 TYPE z2ui5_cl_utk_pdf_form=>ty_t_element.
    DATA temp25 LIKE LINE OF temp24.

    result = z2ui5_cl_utk_pdf_form=>new_form( ).
    result-title = `Letter`.
    result-margin_left = 25.
    result-footer = `Page {page} of {pages}`.

    CLEAR temp24.
    CLEAR temp25.
    temp25-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp25-name = `Sender line`.
    temp25-fixed = abap_true.
    temp25-x = 25.
    temp25-y = 45.
    temp25-w = 80.
    temp25-font = `Helvetica`.
    temp25-size = 7.
    temp25-align = `L`.
    temp25-color = `666666`.
    temp25-text = `{SENDER_LINE}`.
    INSERT temp25 INTO TABLE temp24.
    CLEAR temp25.
    temp25-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp25-name = `Address`.
    temp25-fixed = abap_true.
    temp25-x = 25.
    temp25-y = 50.
    temp25-w = 80.
    temp25-font = `Helvetica`.
    temp25-size = 11.
    temp25-align = `L`.
    temp25-text = |\{RECIPIENT-NAME\}\n\{RECIPIENT-STREET\}\n\{RECIPIENT-POSTCODE\} \{RECIPIENT-CITY\}|.
    INSERT temp25 INTO TABLE temp24.
    CLEAR temp25.
    temp25-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp25-name = `Below the address`.
    temp25-h = 75.
    INSERT temp25 INTO TABLE temp24.
    CLEAR temp25.
    temp25-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp25-name = `Place and date`.
    temp25-font = `Helvetica`.
    temp25-size = 11.
    temp25-align = `R`.
    temp25-text = `{PLACE}, {LETTER_DATE}`.
    INSERT temp25 INTO TABLE temp24.
    CLEAR temp25.
    temp25-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp25-h = 8.
    INSERT temp25 INTO TABLE temp24.
    CLEAR temp25.
    temp25-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp25-name = `Subject`.
    temp25-font = `Helvetica-Bold`.
    temp25-size = 12.
    temp25-align = `L`.
    temp25-text = `{SUBJECT}`.
    INSERT temp25 INTO TABLE temp24.
    CLEAR temp25.
    temp25-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp25-h = 6.
    INSERT temp25 INTO TABLE temp24.
    CLEAR temp25.
    temp25-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp25-name = `Salutation`.
    temp25-font = `Helvetica`.
    temp25-size = 11.
    temp25-align = `L`.
    temp25-text = `{SALUTATION}`.
    INSERT temp25 INTO TABLE temp24.
    CLEAR temp25.
    temp25-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp25-h = 3.
    INSERT temp25 INTO TABLE temp24.
    CLEAR temp25.
    temp25-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp25-name = `Text`.
    temp25-font = `Helvetica`.
    temp25-size = 11.
    temp25-align = `L`.
    temp25-text = `{TEXT}`.
    INSERT temp25 INTO TABLE temp24.
    CLEAR temp25.
    temp25-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp25-h = 8.
    INSERT temp25 INTO TABLE temp24.
    CLEAR temp25.
    temp25-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp25-name = `Closing`.
    temp25-font = `Helvetica`.
    temp25-size = 11.
    temp25-align = `L`.
    temp25-text = `Kind regards`.
    INSERT temp25 INTO TABLE temp24.
    CLEAR temp25.
    temp25-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp25-h = 14.
    INSERT temp25 INTO TABLE temp24.
    CLEAR temp25.
    temp25-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp25-name = `Signature`.
    temp25-font = `Helvetica`.
    temp25-size = 11.
    temp25-align = `L`.
    temp25-text = `{SIGNATURE}`.
    INSERT temp25 INTO TABLE temp24.
    result-t_element = temp24.

  ENDMETHOD.

  METHOD form_certificate.
    DATA temp26 TYPE z2ui5_cl_utk_pdf_form=>ty_t_element.
    DATA temp27 LIKE LINE OF temp26.

    result = z2ui5_cl_utk_pdf_form=>new_form( ).
    result-title = `Certificate`.
    result-orientation = `L`.
    result-margin_left = 15.
    result-margin_top = 15.
    result-margin_right = 15.
    result-margin_bottom = 15.
    result-absolute = abap_true.

    " A4 landscape is 297 x 210 mm
    CLEAR temp26.
    CLEAR temp27.
    temp27-type = z2ui5_cl_utk_pdf_form=>cs_type-rect.
    temp27-name = `Frame`.
    temp27-x = 12.
    temp27-y = 12.
    temp27-w = 273.
    temp27-h = 186.
    temp27-color = `003366`.
    temp27-size = 2.
    INSERT temp27 INTO TABLE temp26.
    CLEAR temp27.
    temp27-type = z2ui5_cl_utk_pdf_form=>cs_type-rect.
    temp27-name = `Inner frame`.
    temp27-x = 15.
    temp27-y = 15.
    temp27-w = 267.
    temp27-h = 180.
    temp27-color = `003366`.
    INSERT temp27 INTO TABLE temp26.
    CLEAR temp27.
    temp27-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp27-name = `Title`.
    temp27-x = 20.
    temp27-y = 38.
    temp27-w = 257.
    temp27-h = 14.
    temp27-font = `Helvetica-Bold`.
    temp27-size = 32.
    temp27-align = `C`.
    temp27-color = `003366`.
    temp27-text = `CERTIFICATE`.
    INSERT temp27 INTO TABLE temp26.
    CLEAR temp27.
    temp27-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp27-name = `Certifies`.
    temp27-x = 20.
    temp27-y = 66.
    temp27-w = 257.
    temp27-h = 6.
    temp27-font = `Helvetica`.
    temp27-size = 12.
    temp27-align = `C`.
    temp27-text = `This certifies that`.
    INSERT temp27 INTO TABLE temp26.
    CLEAR temp27.
    temp27-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp27-name = `Participant`.
    temp27-x = 20.
    temp27-y = 78.
    temp27-w = 257.
    temp27-h = 12.
    temp27-font = `Times-Bold`.
    temp27-size = 26.
    temp27-align = `C`.
    temp27-text = `{PARTICIPANT}`.
    INSERT temp27 INTO TABLE temp26.
    CLEAR temp27.
    temp27-type = z2ui5_cl_utk_pdf_form=>cs_type-line.
    temp27-name = `Name rule`.
    temp27-x = 88.
    temp27-y = 94.
    temp27-w = 121.
    temp27-color = `003366`.
    INSERT temp27 INTO TABLE temp26.
    CLEAR temp27.
    temp27-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp27-name = `Completed`.
    temp27-x = 20.
    temp27-y = 102.
    temp27-w = 257.
    temp27-h = 6.
    temp27-font = `Helvetica`.
    temp27-size = 12.
    temp27-align = `C`.
    temp27-text = `has successfully completed the course`.
    INSERT temp27 INTO TABLE temp26.
    CLEAR temp27.
    temp27-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp27-name = `Course`.
    temp27-x = 20.
    temp27-y = 113.
    temp27-w = 257.
    temp27-h = 9.
    temp27-font = `Helvetica-Bold`.
    temp27-size = 18.
    temp27-align = `C`.
    temp27-text = `{COURSE}`.
    INSERT temp27 INTO TABLE temp26.
    CLEAR temp27.
    temp27-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp27-name = `Hours and date`.
    temp27-x = 20.
    temp27-y = 128.
    temp27-w = 257.
    temp27-h = 6.
    temp27-font = `Helvetica`.
    temp27-size = 11.
    temp27-align = `C`.
    temp27-text = `{HOURS} hours, {COURSE_DATE}`.
    INSERT temp27 INTO TABLE temp26.
    CLEAR temp27.
    temp27-type = z2ui5_cl_utk_pdf_form=>cs_type-line.
    temp27-name = `Signature rule`.
    temp27-x = 40.
    temp27-y = 170.
    temp27-w = 80.
    INSERT temp27 INTO TABLE temp26.
    CLEAR temp27.
    temp27-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp27-name = `Issuer`.
    temp27-x = 40.
    temp27-y = 172.
    temp27-w = 80.
    temp27-h = 5.
    temp27-font = `Helvetica`.
    temp27-size = 10.
    temp27-align = `C`.
    temp27-text = `{ISSUER}`.
    INSERT temp27 INTO TABLE temp26.
    CLEAR temp27.
    temp27-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp27-name = `Number`.
    temp27-x = 197.
    temp27-y = 172.
    temp27-w = 60.
    temp27-h = 5.
    temp27-font = `Helvetica`.
    temp27-size = 9.
    temp27-align = `R`.
    temp27-color = `666666`.
    temp27-text = `No. {CERTIFICATE_NO}`.
    INSERT temp27 INTO TABLE temp26.
    result-t_element = temp26.

  ENDMETHOD.

  METHOD form_quotation.
    DATA temp28 TYPE z2ui5_cl_utk_pdf_form=>ty_t_element.
    DATA temp29 LIKE LINE OF temp28.
    DATA temp26 TYPE z2ui5_cl_utk_pdf_form=>ty_t_column.
    DATA temp27 LIKE LINE OF temp26.

    result = z2ui5_cl_utk_pdf_form=>new_form( ).
    result-title = `Quotation`.
    result-footer = `Quotation {VBELN} - page {page} of {pages}`.

    " a flow: the items take as many pages as they need, the total and the
    " terms follow where they end
    CLEAR temp28.
    CLEAR temp29.
    temp29-type = z2ui5_cl_utk_pdf_form=>cs_type-image.
    temp29-name = `Logo`.
    temp29-fixed = abap_true.
    temp29-every_page = abap_true.
    temp29-x = 172.
    temp29-y = 10.
    temp29-w = 18.
    temp29-h = 18.
    temp29-image = logo( ).
    INSERT temp29 INTO TABLE temp28.
    CLEAR temp29.
    temp29-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp29-name = `Sender line`.
    temp29-fixed = abap_true.
    temp29-x = 20.
    temp29-y = 45.
    temp29-w = 85.
    temp29-font = `Helvetica`.
    temp29-size = 7.
    temp29-align = `L`.
    temp29-color = `666666`.
    temp29-text = `ACME Corporation - Main Street 1 - 12345 Springfield`.
    INSERT temp29 INTO TABLE temp28.
    CLEAR temp29.
    temp29-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp29-name = `Address`.
    temp29-fixed = abap_true.
    temp29-x = 20.
    temp29-y = 50.
    temp29-w = 85.
    temp29-font = `Helvetica`.
    temp29-size = 10.
    temp29-align = `L`.
    temp29-text = |\{CUSTOMER-NAME\}\n\{CUSTOMER-STREET\}\n\{CUSTOMER-POSTCODE\} \{CUSTOMER-CITY\}|.
    INSERT temp29 INTO TABLE temp28.
    CLEAR temp29.
    temp29-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp29-name = `Data`.
    temp29-fixed = abap_true.
    temp29-x = 125.
    temp29-y = 50.
    temp29-w = 65.
    temp29-font = `Helvetica`.
    temp29-size = 9.
    temp29-align = `L`.
    temp29-text = |Quotation \{VBELN\}\nCustomer \{KUNNR\}\nDate \{ANGDT\}\nValid until \{BNDDT\}\nContact \{CONTACT\}|.
    INSERT temp29 INTO TABLE temp28.
    CLEAR temp29.
    temp29-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp29-name = `Below the address`.
    temp29-h = 75.
    INSERT temp29 INTO TABLE temp28.
    CLEAR temp29.
    temp29-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp29-name = `Headline`.
    temp29-font = `Helvetica-Bold`.
    temp29-size = 16.
    temp29-align = `L`.
    temp29-text = `Quotation {VBELN}`.
    INSERT temp29 INTO TABLE temp28.
    CLEAR temp29.
    temp29-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp29-h = 3.
    INSERT temp29 INTO TABLE temp28.
    CLEAR temp29.
    temp29-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp29-name = `Introduction`.
    temp29-font = `Helvetica`.
    temp29-size = 10.
    temp29-align = `L`.
    temp29-text = `Thank you for your inquiry. We are pleased to offer you the following items.`.
    INSERT temp29 INTO TABLE temp28.
    CLEAR temp29.
    temp29-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp29-h = 4.
    INSERT temp29 INTO TABLE temp28.
    CLEAR temp29.
    temp29-type = z2ui5_cl_utk_pdf_form=>cs_type-table.
    temp29-name = `Items`.
    temp29-source = `T_ITEMS`.
    temp29-font = `Helvetica`.
    temp29-size = 9.
    CLEAR temp26.
    temp27-name = `POSNR`.
    temp27-title = `Item`.
    temp27-width = 12.
    temp27-align = `R`.
    INSERT temp27 INTO TABLE temp26.
    temp27-name = `MATNR`.
    temp27-title = `Material`.
    temp27-width = 28.
    temp27-align = `L`.
    INSERT temp27 INTO TABLE temp26.
    temp27-name = `ARKTX`.
    temp27-title = `Description`.
    temp27-width = 0.
    temp27-align = `L`.
    INSERT temp27 INTO TABLE temp26.
    temp27-name = `KWMENG`.
    temp27-title = `Quantity`.
    temp27-width = 20.
    temp27-align = `R`.
    INSERT temp27 INTO TABLE temp26.
    temp27-name = `VRKME`.
    temp27-title = `Unit`.
    temp27-width = 12.
    temp27-align = `L`.
    INSERT temp27 INTO TABLE temp26.
    temp27-name = `NETPR`.
    temp27-title = `Price`.
    temp27-width = 22.
    temp27-align = `R`.
    INSERT temp27 INTO TABLE temp26.
    temp27-name = `NETWR`.
    temp27-title = `Value`.
    temp27-width = 24.
    temp27-align = `R`.
    INSERT temp27 INTO TABLE temp26.
    temp29-t_column = temp26.
    INSERT temp29 INTO TABLE temp28.
    CLEAR temp29.
    temp29-type = z2ui5_cl_utk_pdf_form=>cs_type-line.
    INSERT temp29 INTO TABLE temp28.
    CLEAR temp29.
    temp29-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp29-name = `Total`.
    temp29-font = `Helvetica-Bold`.
    temp29-size = 11.
    temp29-align = `R`.
    temp29-text = `Total net value {NETWR} {WAERK}`.
    INSERT temp29 INTO TABLE temp28.
    CLEAR temp29.
    temp29-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp29-h = 6.
    INSERT temp29 INTO TABLE temp28.
    CLEAR temp29.
    temp29-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp29-name = `Terms`.
    temp29-font = `Helvetica`.
    temp29-size = 9.
    temp29-align = `L`.
    temp29-text = |Prices plus VAT. Terms of payment: \{TERMS\}. Incoterms: \{INCOTERM\}.\n| &&
|This quotation is valid until \{BNDDT\}.|.
    INSERT temp29 INTO TABLE temp28.
    CLEAR temp29.
    temp29-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp29-h = 8.
    INSERT temp29 INTO TABLE temp28.
    CLEAR temp29.
    temp29-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp29-name = `Closing`.
    temp29-font = `Helvetica`.
    temp29-size = 10.
    temp29-align = `L`.
    temp29-text = |We look forward to your order.\n\nKind regards\n\{CONTACT\}|.
    INSERT temp29 INTO TABLE temp28.
    result-t_element = temp28.

  ENDMETHOD.

  METHOD form_order_confirmation.
    DATA temp30 TYPE z2ui5_cl_utk_pdf_form=>ty_t_element.
    DATA temp31 LIKE LINE OF temp30.
    DATA temp28 TYPE z2ui5_cl_utk_pdf_form=>ty_t_column.
    DATA temp29 LIKE LINE OF temp28.

    result = z2ui5_cl_utk_pdf_form=>new_form( ).
    result-title = `Order confirmation`.
    result-footer = `Order {VBELN} - page {page} of {pages}`.
    result-absolute = abap_true.

    " sold-to and ship-to side by side, the barcode of the order for the
    " goods receipt of the customer; the totals follow the table
    CLEAR temp30.
    CLEAR temp31.
    temp31-type = z2ui5_cl_utk_pdf_form=>cs_type-image.
    temp31-name = `Logo`.
    temp31-every_page = abap_true.
    temp31-x = 20.
    temp31-y = 10.
    temp31-w = 18.
    temp31-h = 18.
    temp31-image = logo( ).
    INSERT temp31 INTO TABLE temp30.
    CLEAR temp31.
    temp31-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp31-name = `Sender`.
    temp31-every_page = abap_true.
    temp31-x = 120.
    temp31-y = 12.
    temp31-w = 70.
    temp31-h = 6.
    temp31-font = `Helvetica-Bold`.
    temp31-size = 12.
    temp31-align = `R`.
    temp31-color = `003366`.
    temp31-text = `ACME Corporation`.
    INSERT temp31 INTO TABLE temp30.
    CLEAR temp31.
    temp31-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp31-name = `Sold-to`.
    temp31-x = 20.
    temp31-y = 40.
    temp31-w = 80.
    temp31-h = 22.
    temp31-font = `Helvetica`.
    temp31-size = 10.
    temp31-align = `L`.
    temp31-text = |Sold-to\n\{SOLD_TO-NAME\}\n\{SOLD_TO-STREET\}\n\{SOLD_TO-POSTCODE\} \{SOLD_TO-CITY\}|.
    INSERT temp31 INTO TABLE temp30.
    CLEAR temp31.
    temp31-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp31-name = `Ship-to`.
    temp31-x = 110.
    temp31-y = 40.
    temp31-w = 80.
    temp31-h = 22.
    temp31-font = `Helvetica`.
    temp31-size = 10.
    temp31-align = `L`.
    temp31-text = |Ship-to\n\{SHIP_TO-NAME\}\n\{SHIP_TO-STREET\}\n\{SHIP_TO-POSTCODE\} \{SHIP_TO-CITY\}|.
    INSERT temp31 INTO TABLE temp30.
    CLEAR temp31.
    temp31-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp31-name = `Headline`.
    temp31-x = 20.
    temp31-y = 72.
    temp31-w = 110.
    temp31-h = 8.
    temp31-font = `Helvetica-Bold`.
    temp31-size = 16.
    temp31-align = `L`.
    temp31-text = `Order confirmation {VBELN}`.
    INSERT temp31 INTO TABLE temp30.
    CLEAR temp31.
    temp31-type = z2ui5_cl_utk_pdf_form=>cs_type-barcode.
    temp31-name = `Order barcode`.
    temp31-x = 140.
    temp31-y = 68.
    temp31-w = 50.
    temp31-h = 14.
    temp31-font = `Helvetica`.
    temp31-size = 7.
    temp31-text = `{VBELN}`.
    INSERT temp31 INTO TABLE temp30.
    CLEAR temp31.
    temp31-type = z2ui5_cl_utk_pdf_form=>cs_type-rect.
    temp31-name = `Data box`.
    temp31-x = 20.
    temp31-y = 86.
    temp31-w = 170.
    temp31-h = 12.
    temp31-color = `BBBBBB`.
    temp31-fill = `F2F2F2`.
    INSERT temp31 INTO TABLE temp30.
    CLEAR temp31.
    temp31-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp31-name = `Data`.
    temp31-x = 24.
    temp31-y = 88.
    temp31-w = 162.
    temp31-h = 8.
    temp31-font = `Helvetica`.
    temp31-size = 9.
    temp31-align = `L`.
    temp31-text = |Order date \{AUDAT\}    Customer \{KUNNR\}    Your order \{BSTNK\} of \{BSTDK\}|.
    INSERT temp31 INTO TABLE temp30.
    CLEAR temp31.
    temp31-type = z2ui5_cl_utk_pdf_form=>cs_type-table.
    temp31-name = `Items`.
    temp31-source = `T_ITEMS`.
    temp31-x = 20.
    temp31-y = 104.
    temp31-w = 170.
    temp31-h = '32.5'.
    temp31-font = `Helvetica`.
    temp31-size = 9.
    CLEAR temp28.
    temp29-name = `POSNR`.
    temp29-title = `Item`.
    temp29-width = 12.
    temp29-align = `R`.
    INSERT temp29 INTO TABLE temp28.
    temp29-name = `MATNR`.
    temp29-title = `Material`.
    temp29-width = 26.
    temp29-align = `L`.
    INSERT temp29 INTO TABLE temp28.
    temp29-name = `ARKTX`.
    temp29-title = `Description`.
    temp29-width = 0.
    temp29-align = `L`.
    INSERT temp29 INTO TABLE temp28.
    temp29-name = `KWMENG`.
    temp29-title = `Quantity`.
    temp29-width = 20.
    temp29-align = `R`.
    INSERT temp29 INTO TABLE temp28.
    temp29-name = `VRKME`.
    temp29-title = `Unit`.
    temp29-width = 12.
    temp29-align = `L`.
    INSERT temp29 INTO TABLE temp28.
    temp29-name = `EDATU`.
    temp29-title = `Delivery`.
    temp29-width = 22.
    temp29-align = `L`.
    INSERT temp29 INTO TABLE temp28.
    temp29-name = `NETWR`.
    temp29-title = `Value`.
    temp29-width = 24.
    temp29-align = `R`.
    INSERT temp29 INTO TABLE temp28.
    temp31-t_column = temp28.
    INSERT temp31 INTO TABLE temp30.
    CLEAR temp31.
    temp31-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp31-name = `Net`.
    temp31-x = 110.
    temp31-y = 141.
    temp31-w = 80.
    temp31-h = 5.
    temp31-font = `Helvetica`.
    temp31-size = 10.
    temp31-align = `R`.
    temp31-text = `Net value {NETWR} {WAERK}`.
    INSERT temp31 INTO TABLE temp30.
    CLEAR temp31.
    temp31-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp31-name = `Tax`.
    temp31-x = 110.
    temp31-y = 147.
    temp31-w = 80.
    temp31-h = 5.
    temp31-font = `Helvetica`.
    temp31-size = 10.
    temp31-align = `R`.
    temp31-text = `VAT {MWSBP} {WAERK}`.
    INSERT temp31 INTO TABLE temp30.
    CLEAR temp31.
    temp31-type = z2ui5_cl_utk_pdf_form=>cs_type-line.
    temp31-name = `Total rule`.
    temp31-x = 130.
    temp31-y = 153.
    temp31-w = 60.
    INSERT temp31 INTO TABLE temp30.
    CLEAR temp31.
    temp31-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp31-name = `Total`.
    temp31-x = 110.
    temp31-y = 155.
    temp31-w = 80.
    temp31-h = 6.
    temp31-font = `Helvetica-Bold`.
    temp31-size = 12.
    temp31-align = `R`.
    temp31-text = `Total {TOTAL} {WAERK}`.
    INSERT temp31 INTO TABLE temp30.
    CLEAR temp31.
    temp31-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp31-name = `Thanks`.
    temp31-x = 20.
    temp31-y = 168.
    temp31-w = 170.
    temp31-h = 10.
    temp31-font = `Helvetica`.
    temp31-size = 10.
    temp31-align = `L`.
    temp31-text = `Thank you for your order. We deliver on the dates above.`.
    INSERT temp31 INTO TABLE temp30.
    result-t_element = temp30.

  ENDMETHOD.

  METHOD form_dunning.
    DATA temp32 TYPE z2ui5_cl_utk_pdf_form=>ty_t_element.
    DATA temp33 LIKE LINE OF temp32.
    DATA temp30 TYPE z2ui5_cl_utk_pdf_form=>ty_t_column.
    DATA temp31 LIKE LINE OF temp30.

    result = z2ui5_cl_utk_pdf_form=>new_form( ).
    result-title = `Payment reminder`.
    result-footer = `Customer {KUNNR} - page {page} of {pages}`.

    CLEAR temp32.
    CLEAR temp33.
    temp33-type = z2ui5_cl_utk_pdf_form=>cs_type-image.
    temp33-name = `Logo`.
    temp33-fixed = abap_true.
    temp33-every_page = abap_true.
    temp33-x = 172.
    temp33-y = 10.
    temp33-w = 18.
    temp33-h = 18.
    temp33-image = logo( ).
    INSERT temp33 INTO TABLE temp32.
    CLEAR temp33.
    temp33-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp33-name = `Sender line`.
    temp33-fixed = abap_true.
    temp33-x = 20.
    temp33-y = 45.
    temp33-w = 85.
    temp33-font = `Helvetica`.
    temp33-size = 7.
    temp33-align = `L`.
    temp33-color = `666666`.
    temp33-text = `ACME Corporation - Accounts receivable - 12345 Springfield`.
    INSERT temp33 INTO TABLE temp32.
    CLEAR temp33.
    temp33-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp33-name = `Address`.
    temp33-fixed = abap_true.
    temp33-x = 20.
    temp33-y = 50.
    temp33-w = 85.
    temp33-font = `Helvetica`.
    temp33-size = 10.
    temp33-align = `L`.
    temp33-text = |\{CUSTOMER-NAME\}\n\{CUSTOMER-STREET\}\n\{CUSTOMER-POSTCODE\} \{CUSTOMER-CITY\}|.
    INSERT temp33 INTO TABLE temp32.
    CLEAR temp33.
    temp33-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp33-name = `Data`.
    temp33-fixed = abap_true.
    temp33-x = 125.
    temp33-y = 50.
    temp33-w = 65.
    temp33-font = `Helvetica`.
    temp33-size = 9.
    temp33-align = `L`.
    temp33-text = |Customer \{KUNNR\}\nDate \{LAUFD\}\nDunning level \{MAHNS\}|.
    INSERT temp33 INTO TABLE temp32.
    CLEAR temp33.
    temp33-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp33-name = `Below the address`.
    temp33-h = 75.
    INSERT temp33 INTO TABLE temp32.
    CLEAR temp33.
    temp33-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp33-name = `Headline`.
    temp33-font = `Helvetica-Bold`.
    temp33-size = 16.
    temp33-align = `L`.
    temp33-text = `Payment reminder`.
    INSERT temp33 INTO TABLE temp32.
    CLEAR temp33.
    temp33-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp33-h = 3.
    INSERT temp33 INTO TABLE temp32.
    CLEAR temp33.
    temp33-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp33-name = `Introduction`.
    temp33-font = `Helvetica`.
    temp33-size = 10.
    temp33-align = `L`.
    temp33-text = |Dear \{CUSTOMER-NAME\}, according to our records the following items are overdue. | &&
|Perhaps your payment has crossed this letter - then please disregard it.|.
    INSERT temp33 INTO TABLE temp32.
    CLEAR temp33.
    temp33-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp33-h = 4.
    INSERT temp33 INTO TABLE temp32.
    CLEAR temp33.
    temp33-type = z2ui5_cl_utk_pdf_form=>cs_type-table.
    temp33-name = `Overdue items`.
    temp33-source = `T_ITEMS`.
    temp33-font = `Helvetica`.
    temp33-size = 9.
    CLEAR temp30.
    temp31-name = `BELNR`.
    temp31-title = `Document`.
    temp31-width = 30.
    temp31-align = `L`.
    INSERT temp31 INTO TABLE temp30.
    temp31-name = `BLDAT`.
    temp31-title = `Document date`.
    temp31-width = 30.
    temp31-align = `L`.
    INSERT temp31 INTO TABLE temp30.
    temp31-name = `FAEDT`.
    temp31-title = `Due on`.
    temp31-width = 30.
    temp31-align = `L`.
    INSERT temp31 INTO TABLE temp30.
    temp31-name = `VERZN`.
    temp31-title = `Days overdue`.
    temp31-width = 0.
    temp31-align = `R`.
    INSERT temp31 INTO TABLE temp30.
    temp31-name = `WRBTR`.
    temp31-title = `Amount`.
    temp31-width = 30.
    temp31-align = `R`.
    INSERT temp31 INTO TABLE temp30.
    temp33-t_column = temp30.
    INSERT temp33 INTO TABLE temp32.
    CLEAR temp33.
    temp33-type = z2ui5_cl_utk_pdf_form=>cs_type-line.
    INSERT temp33 INTO TABLE temp32.
    CLEAR temp33.
    temp33-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp33-name = `Open`.
    temp33-font = `Helvetica`.
    temp33-size = 10.
    temp33-align = `R`.
    temp33-text = `Overdue {OPEN} {WAERS}`.
    INSERT temp33 INTO TABLE temp32.
    CLEAR temp33.
    temp33-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp33-name = `Fees`.
    temp33-font = `Helvetica`.
    temp33-size = 10.
    temp33-align = `R`.
    temp33-text = `Dunning charges {FEES} {WAERS}`.
    INSERT temp33 INTO TABLE temp32.
    CLEAR temp33.
    temp33-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp33-name = `Total due`.
    temp33-font = `Helvetica-Bold`.
    temp33-size = 12.
    temp33-align = `R`.
    temp33-text = `Amount due {TOTAL_DUE} {WAERS}`.
    INSERT temp33 INTO TABLE temp32.
    CLEAR temp33.
    temp33-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp33-h = 6.
    INSERT temp33 INTO TABLE temp32.
    CLEAR temp33.
    temp33-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp33-name = `Payment`.
    temp33-font = `Helvetica`.
    temp33-size = 10.
    temp33-align = `L`.
    temp33-text = `Please transfer the amount due by {PAY_UNTIL} to our account {IBAN}, stating your customer number.`.
    INSERT temp33 INTO TABLE temp32.
    result-t_element = temp32.

  ENDMETHOD.

  METHOD form_statement.
    DATA temp34 TYPE z2ui5_cl_utk_pdf_form=>ty_t_element.
    DATA temp35 LIKE LINE OF temp34.
    DATA temp32 TYPE z2ui5_cl_utk_pdf_form=>ty_t_column.
    DATA temp33 LIKE LINE OF temp32.

    result = z2ui5_cl_utk_pdf_form=>new_form( ).
    result-title = `Statement of account`.
    result-footer = `Account {KUNNR} - page {page} of {pages}`.
    result-absolute = abap_true.

    " the opening balance above the postings, the closing one follows them
    CLEAR temp34.
    CLEAR temp35.
    temp35-type = z2ui5_cl_utk_pdf_form=>cs_type-image.
    temp35-name = `Logo`.
    temp35-every_page = abap_true.
    temp35-x = 20.
    temp35-y = 10.
    temp35-w = 18.
    temp35-h = 18.
    temp35-image = logo( ).
    INSERT temp35 INTO TABLE temp34.
    CLEAR temp35.
    temp35-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp35-name = `Sender`.
    temp35-every_page = abap_true.
    temp35-x = 120.
    temp35-y = 12.
    temp35-w = 70.
    temp35-h = 6.
    temp35-font = `Helvetica-Bold`.
    temp35-size = 12.
    temp35-align = `R`.
    temp35-color = `003366`.
    temp35-text = `ACME Corporation`.
    INSERT temp35 INTO TABLE temp34.
    CLEAR temp35.
    temp35-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp35-name = `Address`.
    temp35-x = 20.
    temp35-y = 45.
    temp35-w = 85.
    temp35-h = 16.
    temp35-font = `Helvetica`.
    temp35-size = 10.
    temp35-align = `L`.
    temp35-text = |\{CUSTOMER-NAME\}\n\{CUSTOMER-STREET\}\n\{CUSTOMER-POSTCODE\} \{CUSTOMER-CITY\}|.
    INSERT temp35 INTO TABLE temp34.
    CLEAR temp35.
    temp35-type = z2ui5_cl_utk_pdf_form=>cs_type-rect.
    temp35-name = `Account box`.
    temp35-x = 125.
    temp35-y = 42.
    temp35-w = 65.
    temp35-h = 22.
    temp35-color = `BBBBBB`.
    temp35-fill = `F2F2F2`.
    INSERT temp35 INTO TABLE temp34.
    CLEAR temp35.
    temp35-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp35-name = `Account`.
    temp35-x = 128.
    temp35-y = 45.
    temp35-w = 59.
    temp35-h = 16.
    temp35-font = `Helvetica`.
    temp35-size = 9.
    temp35-align = `L`.
    temp35-text = |Account \{KUNNR\}\nFrom \{DATE_FROM\}\nTo \{DATE_TO\}|.
    INSERT temp35 INTO TABLE temp34.
    CLEAR temp35.
    temp35-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp35-name = `Headline`.
    temp35-x = 20.
    temp35-y = 80.
    temp35-w = 170.
    temp35-h = 8.
    temp35-font = `Helvetica-Bold`.
    temp35-size = 16.
    temp35-align = `L`.
    temp35-text = `Statement of account`.
    INSERT temp35 INTO TABLE temp34.
    CLEAR temp35.
    temp35-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp35-name = `Opening balance`.
    temp35-x = 20.
    temp35-y = 92.
    temp35-w = 170.
    temp35-h = 5.
    temp35-font = `Helvetica`.
    temp35-size = 10.
    temp35-align = `R`.
    temp35-text = `Opening balance {DATE_FROM}: {OPENING} {WAERS}`.
    INSERT temp35 INTO TABLE temp34.
    CLEAR temp35.
    temp35-type = z2ui5_cl_utk_pdf_form=>cs_type-table.
    temp35-name = `Postings`.
    temp35-source = `T_ITEMS`.
    temp35-x = 20.
    temp35-y = 100.
    temp35-w = 170.
    temp35-h = '32.5'.
    temp35-font = `Helvetica`.
    temp35-size = 9.
    CLEAR temp32.
    temp33-name = `BUDAT`.
    temp33-title = `Posted`.
    temp33-width = 24.
    temp33-align = `L`.
    INSERT temp33 INTO TABLE temp32.
    temp33-name = `BELNR`.
    temp33-title = `Document`.
    temp33-width = 28.
    temp33-align = `L`.
    INSERT temp33 INTO TABLE temp32.
    temp33-name = `SGTXT`.
    temp33-title = `Text`.
    temp33-width = 0.
    temp33-align = `L`.
    INSERT temp33 INTO TABLE temp32.
    temp33-name = `DEBIT`.
    temp33-title = `Debit`.
    temp33-width = 28.
    temp33-align = `R`.
    INSERT temp33 INTO TABLE temp32.
    temp33-name = `CREDIT`.
    temp33-title = `Credit`.
    temp33-width = 28.
    temp33-align = `R`.
    INSERT temp33 INTO TABLE temp32.
    temp35-t_column = temp32.
    INSERT temp35 INTO TABLE temp34.
    CLEAR temp35.
    temp35-type = z2ui5_cl_utk_pdf_form=>cs_type-line.
    temp35-name = `Balance rule`.
    temp35-x = 130.
    temp35-y = 137.
    temp35-w = 60.
    INSERT temp35 INTO TABLE temp34.
    CLEAR temp35.
    temp35-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp35-name = `Closing balance`.
    temp35-x = 20.
    temp35-y = 139.
    temp35-w = 170.
    temp35-h = 6.
    temp35-font = `Helvetica-Bold`.
    temp35-size = 11.
    temp35-align = `R`.
    temp35-text = `Closing balance {DATE_TO}: {CLOSING} {WAERS}`.
    INSERT temp35 INTO TABLE temp34.
    CLEAR temp35.
    temp35-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp35-name = `Note`.
    temp35-x = 20.
    temp35-y = 152.
    temp35-w = 170.
    temp35-h = 10.
    temp35-font = `Helvetica`.
    temp35-size = 9.
    temp35-align = `L`.
    temp35-color = `666666`.
    temp35-text = `Please check this statement. If we do not hear from you within 30 days, we take it as confirmed.`.
    INSERT temp35 INTO TABLE temp34.
    result-t_element = temp34.

  ENDMETHOD.

  METHOD form_payment_advice.
    DATA temp36 TYPE z2ui5_cl_utk_pdf_form=>ty_t_element.
    DATA temp37 LIKE LINE OF temp36.
    DATA temp34 TYPE z2ui5_cl_utk_pdf_form=>ty_t_column.
    DATA temp35 LIKE LINE OF temp34.

    result = z2ui5_cl_utk_pdf_form=>new_form( ).
    result-title = `Payment advice`.
    result-footer = `Payment {VBLNR} - page {page} of {pages}`.

    CLEAR temp36.
    CLEAR temp37.
    temp37-type = z2ui5_cl_utk_pdf_form=>cs_type-image.
    temp37-name = `Logo`.
    temp37-fixed = abap_true.
    temp37-every_page = abap_true.
    temp37-x = 172.
    temp37-y = 10.
    temp37-w = 18.
    temp37-h = 18.
    temp37-image = logo( ).
    INSERT temp37 INTO TABLE temp36.
    CLEAR temp37.
    temp37-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp37-name = `Sender line`.
    temp37-fixed = abap_true.
    temp37-x = 20.
    temp37-y = 45.
    temp37-w = 85.
    temp37-font = `Helvetica`.
    temp37-size = 7.
    temp37-align = `L`.
    temp37-color = `666666`.
    temp37-text = `ACME Corporation - Accounts payable - 12345 Springfield`.
    INSERT temp37 INTO TABLE temp36.
    CLEAR temp37.
    temp37-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp37-name = `Address`.
    temp37-fixed = abap_true.
    temp37-x = 20.
    temp37-y = 50.
    temp37-w = 85.
    temp37-font = `Helvetica`.
    temp37-size = 10.
    temp37-align = `L`.
    temp37-text = |\{VENDOR-NAME\}\n\{VENDOR-STREET\}\n\{VENDOR-POSTCODE\} \{VENDOR-CITY\}|.
    INSERT temp37 INTO TABLE temp36.
    CLEAR temp37.
    temp37-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp37-name = `Data`.
    temp37-fixed = abap_true.
    temp37-x = 125.
    temp37-y = 50.
    temp37-w = 65.
    temp37-font = `Helvetica`.
    temp37-size = 9.
    temp37-align = `L`.
    temp37-text = |Payment \{VBLNR\}\nPayment date \{LAUFD\}\nYour vendor number \{LIFNR\}|.
    INSERT temp37 INTO TABLE temp36.
    CLEAR temp37.
    temp37-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp37-name = `Below the address`.
    temp37-h = 75.
    INSERT temp37 INTO TABLE temp36.
    CLEAR temp37.
    temp37-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp37-name = `Headline`.
    temp37-font = `Helvetica-Bold`.
    temp37-size = 16.
    temp37-align = `L`.
    temp37-text = `Payment advice`.
    INSERT temp37 INTO TABLE temp36.
    CLEAR temp37.
    temp37-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp37-h = 2.
    INSERT temp37 INTO TABLE temp36.
    CLEAR temp37.
    temp37-type = z2ui5_cl_utk_pdf_form=>cs_type-barcode.
    temp37-name = `Payment barcode`.
    temp37-h = 12.
    temp37-font = `Helvetica`.
    temp37-size = 7.
    temp37-text = `{VBLNR}`.
    INSERT temp37 INTO TABLE temp36.
    CLEAR temp37.
    temp37-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp37-h = 4.
    INSERT temp37 INTO TABLE temp36.
    CLEAR temp37.
    temp37-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp37-name = `Introduction`.
    temp37-font = `Helvetica`.
    temp37-size = 10.
    temp37-align = `L`.
    temp37-text = `We have transferred {TOTAL} {WAERS} to your account {IBAN} ({BIC}). It settles the following invoices.`.
    INSERT temp37 INTO TABLE temp36.
    CLEAR temp37.
    temp37-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp37-h = 4.
    INSERT temp37 INTO TABLE temp36.
    CLEAR temp37.
    temp37-type = z2ui5_cl_utk_pdf_form=>cs_type-table.
    temp37-name = `Invoices`.
    temp37-source = `T_ITEMS`.
    temp37-font = `Helvetica`.
    temp37-size = 9.
    CLEAR temp34.
    temp35-name = `XBLNR`.
    temp35-title = `Your invoice`.
    temp35-width = 0.
    temp35-align = `L`.
    INSERT temp35 INTO TABLE temp34.
    temp35-name = `BLDAT`.
    temp35-title = `Invoice date`.
    temp35-width = 30.
    temp35-align = `L`.
    INSERT temp35 INTO TABLE temp34.
    temp35-name = `WRBTR`.
    temp35-title = `Gross amount`.
    temp35-width = 32.
    temp35-align = `R`.
    INSERT temp35 INTO TABLE temp34.
    temp35-name = `WSKTO`.
    temp35-title = `Cash discount`.
    temp35-width = 32.
    temp35-align = `R`.
    INSERT temp35 INTO TABLE temp34.
    temp35-name = `NET`.
    temp35-title = `Paid`.
    temp35-width = 32.
    temp35-align = `R`.
    INSERT temp35 INTO TABLE temp34.
    temp37-t_column = temp34.
    INSERT temp37 INTO TABLE temp36.
    CLEAR temp37.
    temp37-type = z2ui5_cl_utk_pdf_form=>cs_type-line.
    INSERT temp37 INTO TABLE temp36.
    CLEAR temp37.
    temp37-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp37-name = `Total`.
    temp37-font = `Helvetica-Bold`.
    temp37-size = 11.
    temp37-align = `R`.
    temp37-text = `Total paid {TOTAL} {WAERS}`.
    INSERT temp37 INTO TABLE temp36.
    result-t_element = temp36.

  ENDMETHOD.

  METHOD form_pick_list.
    DATA temp38 TYPE z2ui5_cl_utk_pdf_form=>ty_t_element.
    DATA temp39 LIKE LINE OF temp38.
    DATA temp36 TYPE z2ui5_cl_utk_pdf_form=>ty_t_column.
    DATA temp37 LIKE LINE OF temp36.

    result = z2ui5_cl_utk_pdf_form=>new_form( ).
    result-title = `Pick list`.
    result-footer = `Pick list {PICK_LIST} - page {page} of {pages}`.
    result-absolute = abap_true.

    " the barcode of the list starts the picking on the scanner, the one of
    " the delivery closes it at the gate; the bins come first in the table,
    " in the order of the way. The table is as high as the canvas draws it,
    " and what stands below it follows where its rows end
    CLEAR temp38.
    CLEAR temp39.
    temp39-type = z2ui5_cl_utk_pdf_form=>cs_type-image.
    temp39-name = `Logo`.
    temp39-every_page = abap_true.
    temp39-x = 20.
    temp39-y = 12.
    temp39-w = 16.
    temp39-h = 16.
    temp39-image = logo( ).
    INSERT temp39 INTO TABLE temp38.
    CLEAR temp39.
    temp39-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp39-name = `Headline`.
    temp39-x = 40.
    temp39-y = 13.
    temp39-w = 80.
    temp39-h = 8.
    temp39-font = `Helvetica-Bold`.
    temp39-size = 18.
    temp39-align = `L`.
    temp39-text = `Pick list`.
    INSERT temp39 INTO TABLE temp38.
    CLEAR temp39.
    temp39-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp39-name = `Warehouse`.
    temp39-x = 40.
    temp39-y = 22.
    temp39-w = 80.
    temp39-h = 5.
    temp39-font = `Helvetica`.
    temp39-size = 10.
    temp39-align = `L`.
    temp39-color = `666666`.
    temp39-text = `Warehouse {WAREHOUSE}`.
    INSERT temp39 INTO TABLE temp38.
    CLEAR temp39.
    temp39-type = z2ui5_cl_utk_pdf_form=>cs_type-barcode.
    temp39-name = `Pick list barcode`.
    temp39-x = 130.
    temp39-y = 12.
    temp39-w = 60.
    temp39-h = 16.
    temp39-font = `Helvetica`.
    temp39-size = 8.
    temp39-text = `{PICK_LIST}`.
    INSERT temp39 INTO TABLE temp38.
    CLEAR temp39.
    temp39-type = z2ui5_cl_utk_pdf_form=>cs_type-rect.
    temp39-name = `Info box`.
    temp39-x = 20.
    temp39-y = 34.
    temp39-w = 170.
    temp39-h = 24.
    temp39-color = `BBBBBB`.
    temp39-fill = `F2F2F2`.
    INSERT temp39 INTO TABLE temp38.
    CLEAR temp39.
    temp39-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp39-name = `Delivery`.
    temp39-x = 24.
    temp39-y = 37.
    temp39-w = 70.
    temp39-h = 18.
    temp39-font = `Helvetica`.
    temp39-size = 10.
    temp39-align = `L`.
    temp39-text = |Delivery \{DELIVERY\}\nShip-to \{SHIP_TO\}\nPick date \{PICK_DATE\}|.
    INSERT temp39 INTO TABLE temp38.
    CLEAR temp39.
    temp39-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp39-name = `Route and gate`.
    temp39-x = 96.
    temp39-y = 37.
    temp39-w = 44.
    temp39-h = 12.
    temp39-font = `Helvetica-Bold`.
    temp39-size = 10.
    temp39-align = `L`.
    temp39-text = |Route \{ROUTE\}\nGate \{GATE\}|.
    INSERT temp39 INTO TABLE temp38.
    CLEAR temp39.
    temp39-type = z2ui5_cl_utk_pdf_form=>cs_type-barcode.
    temp39-name = `Delivery barcode`.
    temp39-x = 142.
    temp39-y = 37.
    temp39-w = 44.
    temp39-h = 17.
    temp39-font = `Helvetica`.
    temp39-size = 7.
    temp39-text = `{DELIVERY}`.
    INSERT temp39 INTO TABLE temp38.
    CLEAR temp39.
    temp39-type = z2ui5_cl_utk_pdf_form=>cs_type-table.
    temp39-name = `Items`.
    temp39-source = `T_ITEMS`.
    temp39-x = 20.
    temp39-y = 64.
    temp39-w = 170.
    temp39-h = '32.5'.
    temp39-font = `Helvetica`.
    temp39-size = 9.
    CLEAR temp36.
    temp37-name = `POS`.
    temp37-title = `Pos`.
    temp37-width = 10.
    temp37-align = `R`.
    INSERT temp37 INTO TABLE temp36.
    temp37-name = `BIN`.
    temp37-title = `Bin`.
    temp37-width = 28.
    temp37-align = `L`.
    INSERT temp37 INTO TABLE temp36.
    temp37-name = `MATNR`.
    temp37-title = `Material`.
    temp37-width = 28.
    temp37-align = `L`.
    INSERT temp37 INTO TABLE temp36.
    temp37-name = `MAKTX`.
    temp37-title = `Description`.
    temp37-width = 0.
    temp37-align = `L`.
    INSERT temp37 INTO TABLE temp36.
    temp37-name = `BATCH`.
    temp37-title = `Batch`.
    temp37-width = 22.
    temp37-align = `L`.
    INSERT temp37 INTO TABLE temp36.
    temp37-name = `QUANTITY`.
    temp37-title = `Quantity`.
    temp37-width = 20.
    temp37-align = `R`.
    INSERT temp37 INTO TABLE temp36.
    temp37-name = `UNIT`.
    temp37-title = `Unit`.
    temp37-width = 12.
    temp37-align = `L`.
    INSERT temp37 INTO TABLE temp36.
    temp39-t_column = temp36.
    INSERT temp39 INTO TABLE temp38.
    CLEAR temp39.
    temp39-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp39-name = `How to pick`.
    temp39-x = 20.
    temp39-y = 101.
    temp39-w = 170.
    temp39-h = 10.
    temp39-font = `Helvetica`.
    temp39-size = 9.
    temp39-align = `L`.
    temp39-color = `666666`.
    temp39-text = |Scan the bin, then the material: the rows follow the way through the warehouse. | &&
|Scan the delivery at the gate when the last one is picked.|.
    INSERT temp39 INTO TABLE temp38.
    CLEAR temp39.
    temp39-type = z2ui5_cl_utk_pdf_form=>cs_type-line.
    temp39-name = `Picked by line`.
    temp39-x = 20.
    temp39-y = 128.
    temp39-w = 70.
    INSERT temp39 INTO TABLE temp38.
    CLEAR temp39.
    temp39-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp39-name = `Picked by`.
    temp39-x = 20.
    temp39-y = 130.
    temp39-w = 70.
    temp39-h = 5.
    temp39-font = `Helvetica`.
    temp39-size = 8.
    temp39-align = `L`.
    temp39-text = `Picked by, date`.
    INSERT temp39 INTO TABLE temp38.
    CLEAR temp39.
    temp39-type = z2ui5_cl_utk_pdf_form=>cs_type-line.
    temp39-name = `Checked line`.
    temp39-x = 120.
    temp39-y = 128.
    temp39-w = 70.
    INSERT temp39 INTO TABLE temp38.
    CLEAR temp39.
    temp39-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp39-name = `Checked`.
    temp39-x = 120.
    temp39-y = 130.
    temp39-w = 70.
    temp39-h = 5.
    temp39-font = `Helvetica`.
    temp39-size = 8.
    temp39-align = `L`.
    temp39-text = `Checked at gate {GATE}`.
    INSERT temp39 INTO TABLE temp38.
    result-t_element = temp38.

  ENDMETHOD.

  METHOD form_goods_receipt.
    DATA temp40 TYPE z2ui5_cl_utk_pdf_form=>ty_t_element.
    DATA temp41 LIKE LINE OF temp40.
    DATA temp38 TYPE z2ui5_cl_utk_pdf_form=>ty_t_column.
    DATA temp39 LIKE LINE OF temp38.

    result = z2ui5_cl_utk_pdf_form=>new_form( ).
    result-title = `Goods receipt`.
    result-margin_top = 35.
    result-footer = `Goods receipt {RECEIPT} - page {page} of {pages}`.

    " in the flow: the barcode is where the headline ends, the table where
    " the text ends - and the logo and the sender on every page
    CLEAR temp40.
    CLEAR temp41.
    temp41-type = z2ui5_cl_utk_pdf_form=>cs_type-image.
    temp41-name = `Logo`.
    temp41-fixed = abap_true.
    temp41-every_page = abap_true.
    temp41-x = 172.
    temp41-y = 10.
    temp41-w = 18.
    temp41-h = 18.
    temp41-image = logo( ).
    INSERT temp41 INTO TABLE temp40.
    CLEAR temp41.
    temp41-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp41-name = `Sender`.
    temp41-fixed = abap_true.
    temp41-every_page = abap_true.
    temp41-x = 20.
    temp41-y = 14.
    temp41-w = 140.
    temp41-font = `Helvetica-Bold`.
    temp41-size = 11.
    temp41-align = `L`.
    temp41-color = `003366`.
    temp41-text = `ACME Corporation - central warehouse, plant {PLANT}`.
    INSERT temp41 INTO TABLE temp40.
    CLEAR temp41.
    temp41-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp41-name = `Headline`.
    temp41-font = `Helvetica-Bold`.
    temp41-size = 16.
    temp41-align = `L`.
    temp41-text = `Goods receipt {RECEIPT}`.
    INSERT temp41 INTO TABLE temp40.
    CLEAR temp41.
    temp41-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp41-h = 2.
    INSERT temp41 INTO TABLE temp40.
    CLEAR temp41.
    temp41-type = z2ui5_cl_utk_pdf_form=>cs_type-barcode.
    temp41-name = `Receipt barcode`.
    temp41-h = 14.
    temp41-font = `Helvetica`.
    temp41-size = 8.
    temp41-text = `{RECEIPT}`.
    INSERT temp41 INTO TABLE temp40.
    CLEAR temp41.
    temp41-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp41-h = 4.
    INSERT temp41 INTO TABLE temp40.
    CLEAR temp41.
    temp41-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp41-name = `Delivered`.
    temp41-font = `Helvetica`.
    temp41-size = 10.
    temp41-align = `L`.
    temp41-text = |Purchase order \{PURCHASE_ORDER\}, delivered by \{VENDOR\} with their delivery note | &&
|\{VENDOR_DELIVERY\} on \{RECEIVED_ON\}.|.
    INSERT temp41 INTO TABLE temp40.
    CLEAR temp41.
    temp41-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp41-h = 5.
    INSERT temp41 INTO TABLE temp40.
    CLEAR temp41.
    temp41-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp41-name = `Put away`.
    temp41-font = `Helvetica-Bold`.
    temp41-size = 11.
    temp41-align = `L`.
    temp41-text = `Put away`.
    INSERT temp41 INTO TABLE temp40.
    CLEAR temp41.
    temp41-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp41-h = 2.
    INSERT temp41 INTO TABLE temp40.
    CLEAR temp41.
    temp41-type = z2ui5_cl_utk_pdf_form=>cs_type-table.
    temp41-name = `Items`.
    temp41-source = `T_ITEMS`.
    temp41-font = `Helvetica`.
    temp41-size = 9.
    CLEAR temp38.
    temp39-name = `POS`.
    temp39-title = `Pos`.
    temp39-width = 10.
    temp39-align = `R`.
    INSERT temp39 INTO TABLE temp38.
    temp39-name = `MATNR`.
    temp39-title = `Material`.
    temp39-width = 22.
    temp39-align = `L`.
    INSERT temp39 INTO TABLE temp38.
    temp39-name = `MAKTX`.
    temp39-title = `Description`.
    temp39-width = 0.
    temp39-align = `L`.
    INSERT temp39 INTO TABLE temp38.
    temp39-name = `QUANTITY`.
    temp39-title = `Quantity`.
    temp39-width = 16.
    temp39-align = `R`.
    INSERT temp39 INTO TABLE temp38.
    temp39-name = `UNIT`.
    temp39-title = `Unit`.
    temp39-width = 10.
    temp39-align = `L`.
    INSERT temp39 INTO TABLE temp38.
    temp39-name = `BATCH`.
    temp39-title = `Batch`.
    temp39-width = 18.
    temp39-align = `L`.
    INSERT temp39 INTO TABLE temp38.
    " the handling unit and its bin as the scanner reads them, row by row
    temp39-name = `HU`.
    temp39-title = `Handling unit`.
    temp39-width = 34.
    temp39-align = `L`.
    temp39-symbology = z2ui5_cl_utk_pdf_barcode=>cs_type-code128.
    temp39-height = 8.
    INSERT temp39 INTO TABLE temp38.
    temp39-name = `TO_BIN`.
    temp39-title = `To bin`.
    temp39-width = 26.
    temp39-align = `L`.
    temp39-symbology = z2ui5_cl_utk_pdf_barcode=>cs_type-code128.
    temp39-height = 8.
    INSERT temp39 INTO TABLE temp38.
    temp41-t_column = temp38.
    INSERT temp41 INTO TABLE temp40.
    CLEAR temp41.
    temp41-type = z2ui5_cl_utk_pdf_form=>cs_type-line.
    INSERT temp41 INTO TABLE temp40.
    CLEAR temp41.
    temp41-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp41-name = `How to put away`.
    temp41-font = `Helvetica`.
    temp41-size = 9.
    temp41-align = `L`.
    temp41-color = `666666`.
    temp41-text = `Scan each handling unit and then the barcode of its destination bin: the bin confirms the put-away.`.
    INSERT temp41 INTO TABLE temp40.
    result-t_element = temp40.

  ENDMETHOD.

  METHOD form_pallet_label.
    DATA temp42 TYPE z2ui5_cl_utk_pdf_form=>ty_t_element.
    DATA temp43 LIKE LINE OF temp42.

    result = z2ui5_cl_utk_pdf_form=>new_form( ).
    result-title = `Pallet label`.
    result-format = `A5`.
    result-margin_left = 8.
    result-margin_top = 8.
    result-margin_right = 8.
    result-margin_bottom = 8.
    result-absolute = abap_true.

    " the label of a logistic unit as GS1 lays it out: the parties at the
    " top, what is on the pallet in words, the same as barcodes - the SSCC
    " lowest. A5 is 148 x 210 mm. Left and right of every barcode ten of its
    " modules stay free, or a scanner does not find where it begins
    CLEAR temp42.
    CLEAR temp43.
    temp43-type = z2ui5_cl_utk_pdf_form=>cs_type-rect.
    temp43-name = `Frame`.
    temp43-x = 6.
    temp43-y = 6.
    temp43-w = 136.
    temp43-h = 198.
    temp43-size = 1.
    INSERT temp43 INTO TABLE temp42.
    CLEAR temp43.
    temp43-type = z2ui5_cl_utk_pdf_form=>cs_type-image.
    temp43-name = `Logo`.
    temp43-x = 10.
    temp43-y = 10.
    temp43-w = 16.
    temp43-h = 16.
    temp43-image = logo( ).
    INSERT temp43 INTO TABLE temp42.
    CLEAR temp43.
    temp43-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp43-name = `From`.
    temp43-x = 30.
    temp43-y = 10.
    temp43-w = 44.
    temp43-h = 22.
    temp43-font = `Helvetica`.
    temp43-size = 8.
    temp43-align = `L`.
    temp43-text = |FROM\n\{SENDER-NAME\}\n\{SENDER-STREET\}\n\{SENDER-CITY\}|.
    INSERT temp43 INTO TABLE temp42.
    CLEAR temp43.
    temp43-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp43-name = `To`.
    temp43-x = 78.
    temp43-y = 10.
    temp43-w = 60.
    temp43-h = 26.
    temp43-font = `Helvetica-Bold`.
    temp43-size = 11.
    temp43-align = `L`.
    temp43-text = |TO\n\{SHIP_TO-NAME\}\n\{SHIP_TO-STREET\}\n\{SHIP_TO-CITY\}|.
    INSERT temp43 INTO TABLE temp42.
    CLEAR temp43.
    temp43-type = z2ui5_cl_utk_pdf_form=>cs_type-line.
    temp43-name = `Below the parties`.
    temp43-x = 6.
    temp43-y = 40.
    temp43-w = 136.
    INSERT temp43 INTO TABLE temp42.
    CLEAR temp43.
    temp43-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp43-name = `SSCC`.
    temp43-x = 10.
    temp43-y = 44.
    temp43-w = 128.
    temp43-h = 14.
    temp43-font = `Helvetica`.
    temp43-size = 8.
    temp43-align = `L`.
    temp43-text = |SSCC\n\{SSCC\}|.
    INSERT temp43 INTO TABLE temp42.
    CLEAR temp43.
    temp43-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp43-name = `Content`.
    temp43-x = 10.
    temp43-y = 58.
    temp43-w = 128.
    temp43-h = 6.
    temp43-font = `Helvetica-Bold`.
    temp43-size = 12.
    temp43-align = `L`.
    temp43-text = `{CONTENT}`.
    INSERT temp43 INTO TABLE temp42.
    CLEAR temp43.
    temp43-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp43-name = `Data`.
    temp43-x = 10.
    temp43-y = 66.
    temp43-w = 62.
    temp43-h = 22.
    temp43-font = `Helvetica`.
    temp43-size = 9.
    temp43-align = `L`.
    temp43-text = |GTIN \{GTIN\}\nCount \{COUNT\}\nBatch \{BATCH\}\nBest before \{BEST_BEFORE\}|.
    INSERT temp43 INTO TABLE temp42.
    CLEAR temp43.
    temp43-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp43-name = `References`.
    temp43-x = 76.
    temp43-y = 66.
    temp43-w = 62.
    temp43-h = 22.
    temp43-font = `Helvetica`.
    temp43-size = 9.
    temp43-align = `L`.
    temp43-text = |Gross weight \{GROSS_WEIGHT\} kg\nDelivery \{DELIVERY\}\nOrder \{PURCHASE_ORDER\}|.
    INSERT temp43 INTO TABLE temp42.
    CLEAR temp43.
    temp43-type = z2ui5_cl_utk_pdf_form=>cs_type-line.
    temp43-name = `Above the barcodes`.
    temp43-x = 6.
    temp43-y = 92.
    temp43-w = 136.
    INSERT temp43 INTO TABLE temp42.
    CLEAR temp43.
    temp43-type = z2ui5_cl_utk_pdf_form=>cs_type-barcode.
    temp43-name = `Content barcode`.
    temp43-x = 14.
    temp43-y = 98.
    temp43-w = 120.
    temp43-h = 26.
    temp43-font = `Helvetica`.
    temp43-size = 8.
    temp43-text = `(02){GTIN}(37){COUNT}(10){BATCH}`.
    INSERT temp43 INTO TABLE temp42.
    CLEAR temp43.
    temp43-type = z2ui5_cl_utk_pdf_form=>cs_type-barcode.
    temp43-name = `Order barcode`.
    temp43-x = 14.
    temp43-y = 130.
    temp43-w = 90.
    temp43-h = 20.
    temp43-font = `Helvetica`.
    temp43-size = 8.
    temp43-text = `(15){BEST_BEFORE}(400){PURCHASE_ORDER}`.
    INSERT temp43 INTO TABLE temp42.
    CLEAR temp43.
    temp43-type = z2ui5_cl_utk_pdf_form=>cs_type-barcode.
    temp43-name = `SSCC barcode`.
    temp43-x = 22.
    temp43-y = 158.
    temp43-w = 104.
    temp43-h = 36.
    temp43-font = `Helvetica-Bold`.
    temp43-size = 10.
    temp43-text = `(00){SSCC}`.
    INSERT temp43 INTO TABLE temp42.
    result-t_element = temp42.

  ENDMETHOD.

  METHOD form_bin_label.
    DATA temp44 TYPE z2ui5_cl_utk_pdf_form=>ty_t_element.
    DATA temp45 LIKE LINE OF temp44.

    result = z2ui5_cl_utk_pdf_form=>new_form( ).
    result-title = `Storage bin label`.
    result-format = `A5`.
    result-orientation = `L`.
    result-margin_left = 8.
    result-margin_top = 8.
    result-margin_right = 8.
    result-margin_bottom = 8.
    result-absolute = abap_true.

    " A5 landscape is 210 x 148 mm: the bin as large as it is read from the
    " aisle, and as the barcode the scanner reads from arm's length
    CLEAR temp44.
    CLEAR temp45.
    temp45-type = z2ui5_cl_utk_pdf_form=>cs_type-rect.
    temp45-name = `Frame`.
    temp45-x = 8.
    temp45-y = 8.
    temp45-w = 194.
    temp45-h = 132.
    temp45-size = 2.
    INSERT temp45 INTO TABLE temp44.
    CLEAR temp45.
    temp45-type = z2ui5_cl_utk_pdf_form=>cs_type-image.
    temp45-name = `Logo`.
    temp45-x = 14.
    temp45-y = 14.
    temp45-w = 14.
    temp45-h = 14.
    temp45-image = logo( ).
    INSERT temp45 INTO TABLE temp44.
    CLEAR temp45.
    temp45-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp45-name = `Warehouse`.
    temp45-x = 32.
    temp45-y = 17.
    temp45-w = 164.
    temp45-h = 6.
    temp45-font = `Helvetica`.
    temp45-size = 12.
    temp45-align = `L`.
    temp45-text = `Warehouse {WAREHOUSE} - storage type {STORAGE_TYPE}`.
    INSERT temp45 INTO TABLE temp44.
    CLEAR temp45.
    temp45-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp45-name = `Bin`.
    temp45-x = 14.
    temp45-y = 34.
    temp45-w = 182.
    temp45-h = 20.
    temp45-font = `Helvetica-Bold`.
    temp45-size = 48.
    temp45-align = `C`.
    temp45-text = `{BIN}`.
    INSERT temp45 INTO TABLE temp44.
    CLEAR temp45.
    temp45-type = z2ui5_cl_utk_pdf_form=>cs_type-barcode.
    temp45-name = `Bin barcode`.
    temp45-x = 35.
    temp45-y = 62.
    temp45-w = 140.
    temp45-h = 38.
    temp45-font = `Helvetica`.
    temp45-size = 10.
    temp45-text = `{BIN}`.
    INSERT temp45 INTO TABLE temp44.
    CLEAR temp45.
    temp45-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp45-name = `Place`.
    temp45-x = 14.
    temp45-y = 108.
    temp45-w = 182.
    temp45-h = 6.
    temp45-font = `Helvetica-Bold`.
    temp45-size = 13.
    temp45-align = `C`.
    temp45-text = `Aisle {AISLE}    Level {LEVEL}    Section {SECTION}`.
    INSERT temp45 INTO TABLE temp44.
    CLEAR temp45.
    temp45-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp45-name = `Bin type`.
    temp45-x = 14.
    temp45-y = 118.
    temp45-w = 182.
    temp45-h = 5.
    temp45-font = `Helvetica`.
    temp45-size = 10.
    temp45-align = `C`.
    temp45-color = `666666`.
    temp45-text = `Bin type {BIN_TYPE} - at most {MAX_WEIGHT} kg`.
    INSERT temp45 INTO TABLE temp44.
    CLEAR temp45.
    temp45-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp45-name = `How to scan`.
    temp45-x = 14.
    temp45-y = 128.
    temp45-w = 182.
    temp45-h = 5.
    temp45-font = `Helvetica`.
    temp45-size = 9.
    temp45-align = `C`.
    temp45-text = `Scan the bin before you put away or pick.`.
    INSERT temp45 INTO TABLE temp44.
    result-t_element = temp44.

  ENDMETHOD.

  METHOD logo.

    " the logo of abap2UI5, 160 x 160 pixels: a PNG with transparency, as
    " a form carries an image - its bytes, in the text of the form
    DATA lv_base64 TYPE string.

    lv_base64 = `iVBORw0KGgoAAAANSUhEUgAAAKAAAACgCAYAAACLz2ctAAAQAElEQVR4AexdB3wUxRr/ZpOQOzqCgBTpUkOSp88nBBUbkGDv/dmf` &&
                `KOhTUMAOiopdUeyKiM+C7akkoD5FSbBLAoggvUlRSJCECyk3b/6bbLLZm9m73N1e7sLt7+Z26jffzH47M1+ZWY3iV50e2DxkiHvp` &&
                `kBH9lmZkZi4ZNuq6JRmZ05YMy5yZPyzzzfxhWTn5GZnfCLcyPyNruwhz3cGfkSniRBryiLwoU1V21HWABZh1KooH9B44YAlw/fDh` &&
                `rvyhmSMEMU1dMizrP+IuCCtr+66ENvu8CYm/ehnLZqQ9wxi7jREbQ8TOJ6JRxNhRwvUlRh1EuOoHP2MiTqQhj8iLMlVltWcACzBB` &&
                `rIIwfxf15Yn65gg3BTgAlypAB97/AUOAnM5JyB8y8siCjKzJYjT7fE+Fu5A0toAYu5MRXSDugrBMROUQLTBihzCioaK+i4S7CzgA` &&
                `F+AE3JYMHfV34OpQ9VEHtlET4LKjRvcXI8y4JRlZH+ZnFO+ihITvOKP7idgJwrkoai4mcGEnADemad8DV0GQH+RnZI5FG6IGTQcQ` &&
                `aXQE+MuQkQcVZIy6Ujy8BRWJ3qWksacYo9MYY60c6D9HQFbhyk4XI+QMtAFtEQR5xdrDT4yZNgTaMY2CAPFgDKIrS9B2cKa9JB7e` &&
                `CEYsMdCOiNZ8ehsYG0HEXt7rarIzf1jWJ8JdgjZTI7himgBXDM3qJkaHZ/e6k7bXm+hi8eExaiLQHi3cbLRZMDPPFBw5oocIx+xP` &&
                `i0XMfz46c4Do/P/s12itGOmuJcIaig6wi7kY0XXeJomrxUs4Z+mQrJRY7ICYIsCCjMyjhGxtnsbZL6LzLxAuIRY7PZw4633A2EXe` &&
                `BFoqpuZP8jNGDQsnfKdhxQQBLjtmRNf8jKy3OWPfiAV6FsUvVQ+MJqYtQl+hz1SZoik+qglwde/MZDHi3VZRmbiSGJ0bTR0X1biI` &&
                `vkKfidFwEh8+PKoZsaglwPyM0ccVd6BfGGPTGKOmUf3AoxA5vc+Y9kB+hbsAfRmFKOooRR0BYurIF9MtMf4FY6yXjmX8L+geYMQG` &&
                `oC/Rp+hbIgoalhMFo4YA49OtE4/XBJPRudE4LUcFARYMHdG+pAN9JEa8+HRroplwexmWMmJaLih3z1uSNrx1uOEHA6/BCXDJ0ZkZ` &&
                `nCUuJV3aH0wT4mXq3QOir1lz91L0fb3LhrlAgxEgLD7yMzLvIs6+Iua8FUqY+60RgGNd0ffiGdyJZ9FQDWoQAsSUW5BRvJAYm8KI` &&
                `DnhhckM9fEai7xmbimeBZ9IQeEScAKFG41rCT4L4Ykpi3xAPJ2J1MjZMPJMfC4aOHhSxOqsriigBLh2adQzz0mIi1oXiV5T1AOvK` &&
                `Nb4IBrGRRCxiBFgwLGuUV+Ofshiyy4vkg4iSulozjX25ZOjI0ZHCJyIEmD8063Iv0SdELJniV5T3AGtGmvZhQUbWVZFA1HECFCPf` &&
                `jaTRK4zEgjcSLYrXEXIPMGKJnNGL+cMyx4cMzA8ARwmwICPzcU70BMWvGO0B9siSjMyHnUTeMQLMzxg1iTP2byeRj8N2vgfEmn0C` &&
                `nqVTNTlCgAVDR51PQuXjFNKxBzfGMRbPUoyEFznRirATIDgor8ZedwLZOMwG7AFGswqGZZ4SbgzCSoBLj848lmnau0wsYsONaBxe` &&
                `w/YAnqlYz78Tbjlh2AgQGg6vl31MB+QGITpALuYSGqyc/IyRA8PV4LAQIPaoMi/LJkYtwoVYHE509gBjrC2R9gmeeTgwDAsB7nUl` &&
                `vc4YdQsHQnEYMdADjHX/y9XktXBgGjIB6iw6Y2FfnIajcXEYzvWAGHBOE5yxXzGbPwxCIkAwHWI4nuavknh6o+2Bh5YMGzU8lNYF` &&
                `TYCwHxNMx9ti3Rc0jFAQj5dt+B5gjCUxrr0FWggWm6CIR7Djot4EEF/tIY3BYhAvF9s9wKgDZ4lvgSaCaUhQBCgEkg8QsZCGXopf` &&
                `jacHGB2XPyzr7mAaVG8CFBUdJioKefEpYMR/jagHGPFJBRmj+ta3SfUmQCL+FFHcro/il6UHWDJn7ElLpN9gvQhwyZDM04nYSIqF` &&
                `K45jA/QAG1lFI4FXHTABLh8+vDlLIDH6BQ48nvPA6wHQyPIB5+AgzYAaHzABVlS47yBiXSl+xXvAtgdY1/KDSm6zzWJKDIgA44yH` &&
                `qcfiXr89UB+GJCACJM6nUpzxoFi5WHIyNRs8kJoO6EtaU3cDoC0YEmJTAqlY85dpyT9O6sMZneUvXzy94Xug/YVnUb85z9Hgz9+n` &&
                `3s88RH2ef4xSFrxLfWfPpEP+9U9KbNsmYkiCZn7OOKmTvwr9EiBLTBrP4gam/voxYumunt2ozcjjKan9wTV1Nj8infq/9RIdMuYK` &&
                `Su7WtSbe8Lh6dKP2F59LAz+cQx3+eb4R7egdNMN44q3+KrElwBVHjzxEqFgu9Qcknu5MDyS0aE5tT82kLjdfR31eeJxSF82jvq/N` &&
                `pEPvGC+m2AF6pU0H9adej99HTTofoof9/XW86hLqOulGf9nCk87YNf6OgbMlwDKu3cgYNcQiIuAOSDyoDTVLGyQe1Cg65NrLqefD` &&
                `U6jff16gTtdHZF91wHgGkzGhZQvqcstYanvGaGra/7A6IDCqsSZJdOhtN9WJDyRw0OgRBEIMJG8oeXTaad7033YwlAS4fvhwFxG7` &&
                `hqL8GvjfOdR7xnTxoMZR+4vOphZHHUHJXTuTu0/PKMfcP3plW7cRLyuTZnSLafXgs0/V2yrN4CcSU7G7Xx8/uUJPZkQ3VNGSHJaS` &&
                `AIvK3deKIpFbtYrKgvmVrtsoLebu1UMaH4lIED8Ygh4P3aOvuzB1Gi4l5x3q9dQD1O6Mk0lzJftFx7N2gzQP6sBIZk7c8/Vi2vHq` &&
                `f3RXmPO5OUnq7zw2IrNEm2pakuIgJcDqAwtvkZaIssjSdfIHlNC6JSW2juy3/Tpceh4N+vhNOuyVGQSGoOWQv/twnlrzZtQ8fTB1` &&
                `vnmMYBxephb/ONy2R0vXrpemJ3VsT8mHVh0yVvnXXlo9ZgJtuH0abX/lDd1tuv9xWnnxtaQqD6DNUgdR04H94HXUMWITqmnKpx4p` &&
                `AS4dVnISY8wvC+0DrQEiStfLR0Cg4uodmWm4SaeOOtF1vPpSShCEj7oDcRCL9HxkKrU+7mhldtUIaC6w9sbbaN/yX81Run//xs20` &&
                `5obJVLGrUA/L/tqeMlIWHd44Rp3zh+2VNlJKgF7Og+LVw4t1YNA8a+QjBEq7hcgCdycdRpC+s54Jac3ZVTASKi5WNcIbbdr98QLy` &&
                `rFlnBH3uGB23Pv2iT7wR0ebEYw2vs3fOLpNV4EOAPx5+SlPG6GxZ5miMs3tArp7dpShj6mp7WqbOQfae8SB1u/tW6nD5hfWejpoc` &&
                `0kHnujW34NekNQUWibVgl5vGSDN7bF4wFCj87EvcbF3R51/R/s1bpXkMrYk0MYyRjNiZMGixgvQhwITkynOJWDOKkats+07yekql` &&
                `2EJoa06AyKbzTWOo3xvPU5cJY6lN5olChJNCrcUo0PGKi6jPc49S/7df1kU65nIq/6F3TiDI6mTpe77+htbdcjcVHD1ad79deQPt` &&
                `+ihHllWPw1pQNgpiBKvYtVvPI/sr3SQnLGvePQvzrFE14RZHpNX4HfMwalFZ5jrZCt+HAJkWO9Ov0RjVQtvdq3YEhBwNaqp2Z/r0` &&
                `gQFGv2M91+WWcdRtyiQ9rPprnp5CzVKqhMHWPFsff5Y23H4f7f32x5okz29racvDT9Of735UE2f1gGmxxiHsUXD6SPN6PLj5dXt/` &&
                `LlDmSe7WVZkWzgQv03yWdnUIcNXhp7TjnI4PZ6WRgOVZJ+eEWZMm1KRLJ8IU2f2+25SjlQzH1scfTT0evEuWpMe1PkG+dtq3YhX9` &&
                `+f4neh7Z366P58ui9TgYD+gey5/qBUM2zRXY9O9ZvQ7ZpS4pYjpinmXdQVeHAPe5Ki5mjCVJsYziyFKFrAwou3t2p0Ou+Wcd3Sni` &&
                `A3EtM/5B4GxleXlFBZXkL/Nxf8z9ryx7bRxjtX6LD7haovSg3TrQ1T2w0atyz186LNlfUtuDZNFhj2OCtjhLPNMMuA4BEqPTKcKX` &&
                `1qypLguDFgPrMDgwBG2Ewh3TYSDoqEZAlG0qpP3thMYA/mAcZHtgNqxltz7xHK0ZN6na1d6x4LfmNcKtjhlKPe6/0wj63F2mJYM5` &&
                `0U7U5O7bx5zV1s/375emc69XGu9EJCcaZYZbQ4D4WKB4N/9hTnTK7+rVQx+VDnvpSUqZP5cgC4MeF4QHByKEwh0MQe+Zj1BToXC3` &&
                `w8VuBGx7eladon/lfksb7riflp5whs4crJ98L6k4RKMg8DH89bmDQWl76ijqNnUSDXhvFnWfdjv5e6mg47XWgfWjNc4IYy1q+O3u` &&
                `mttN4Hhlebz7AltHysrWP44P4ySGOqq6agiwuCMfQg4fraYJcQU0AH1nPU3tLzmX3H17k7+rWUp/6vPsI3TwOacps1buLRbCVjmn` &&
                `CCIwCm574TUCwe35Kq9GxwqCXHXZWCpestTI5nNvM+qEgNePaCNG3N5PT6dB2W9TF8HQQNBsNp/yqcAU4VKMgvs3bDblqvWCcUkM` &&
                `YA2HmaC2VF1fuQ2XXTdn6CExDbfNH5qVakCqIUAibbgR6cQ9WaxVDnv5KYIONBj4nW64htqcpEbRbp2E+qAb3fn6O/D6OCj8N97z` &&
                `EIGQfRKrI9qcqK4bWRKEig0WJrC563zjvwhqLsTX1ynXgevkjBbgd7r2ctxsXZsRavxLlv5iWzbsiYzXIKPVAq+NrI0Ljy+pQ3vq` &&
                `/eQDBCuVUCBiNFG97aU2Dwh1bnv5DdyUrmJ3Ie2Y/bYyvcVRap0tlgiQLcLCxJ8J/N7vfqK1N05W1qMaAe04YYzQrY7NUMKEef5B` &&
                `J49Upu/9SS2iURYKKYHVJUCn13/d751MEAKrcMbIAyHtH299QHbiAkxveMgyOHY601IhRyvfsVNWrE7c7uzP6oTNgeZpKeZgjd99` &&
                `WC/xct1v276ybTto+4uzacWZl9K6CXdR8c9LSTWlKkdAG04fyEDMhL6B6Alhw7U+4Rjq+ei9RtDnXrphE3lWrfGJdzaidh2oj4BO` &&
                `rv8w5UIILGsQFtdr/30bLc86TxfS/v7MS/TbFeNo84NPyLLrca2Pkb/pdpxi2bbtell/f9A6lCxbIc2Gkc0tMW7ofu9tZH3oBgAQ` &&
                `/oa7HqBfz71CH13L/9hlJJFn/YYav9kDKxdIBsxx8Jf6GeGRB0uAAXNfIagX4Qa89xp1u2ciQdWHdJnb9cE8WXTAccFkNK8DdQIk` &&
                `B9d/bc+oy4UaCOPNg3qqWDL87573WR0tglEGd0zBru6HwlvHAV6dCFOAl1eYQvbekmW+ViVGiaQOBxte/Q57PBVX+8c7H9Kqf15H` &&
                `e77M1fNa/7wl+6xRNWEZJ1wmRlGVyrGmoPBgpmkmRmu4pPbtRIz6h+WAndBcXTIMKdXrwCoC5LxWZxUG2AYIcKCyzkT61idfwE3p` &&
                `ShQjEQq4evsam/KyK2Ir6AAAEABJREFUctq/aQuSfVxCqxY+caoIO5FMUruD6hRrprClg+729xkv1slrDcAgwhpnhFXTsN06cMes` &&
                `N43iAd2xDMDoHFBmZzLpCugqAmTkCAFCW7D2hkkkc8U/LiHVldCqJbU+/hhVMqkekEdhvKnKL6ugsqREFq3HJbaqa+CK0VhPsPyV` &&
                `bpS/CEY2MC1gDIyw9e7qLX8cdgL3ooV5hDW0FZYsvHPOOwRGKLLyPwsm1TSnEyDjrJ8lOSxBTBnFS5aRzFkrwDoKD6XjlRfTgHdn` &&
                `kYobRDlVWqlgNpBudSBomTbDmg9hTeiPcZc5r2V/hkq91WxgX4JYRgYDU3YPoZeWpRlxqhemdI183YhysH3EGnrtDZNJ9nLjWez+` &&
                `ZAFhPbrt+bCcL45qg3YGzWlL0oa3FnLpDkFDCqEgCKPNiON0pf/g/32gb6bucNkFtotmVGe2ckHYcKU2C3WYOxn57O7Jh3ZWJltH`.
    lv_base64 = lv_base64 &&
                `jP1bfpfmhcahx/S7qUnH9jXpEEFhczi0O4nVulduIWgjs8qO0W4ENEzPioVAfe1Nd+ianpWXXEtrxQy0ZtxEWn7KhbR5+lOEtaRR` &&
                `T4PeGXVYImhP05q5HRn97BrnFtwk1FODPnmTYFMHpb9dfmtakpAryjhFO1FMu9MyrWCk4ZZHquV9+7fWJbjiArUAF6N5/7mvErQ+` &&
                `2JCEraLYHG6udOvTL5mDNX6snZMOblsTNjx2L5iVaEHc+4X2pFjMQCX5y4kr9MAG7Aa5N23aXfM6NP3KGoQ1U48H7qTDXp1BUE/J` &&
                `8pjjPCtXm4N1/K4e3eqEEdC3MSo6GvtD2p5qT4TN0gaR3VbFkuUrUU2NKylYTnZMCzK6hN4bd6sr/PRL2vPVYmt0TdhKUEiAvLR8` &&
                `55/w+jjVtO2TMYoiNPL200ij7hSBC9xw31efppbDjrKtDeKUbc+9Sr+IKWPHnLnKvKpp2KNYBwJQp3FXk8rmDoQCmR7yyRy4Rtko` &&
                `suXRZ2TZbeMg/9zyyNME7QuICpnLd/5BEIv88fYHukxUNdqp4nX5odsNUDHjvJrWT2OcOjqNMaZLrIkS27RWVgUzptX/uplWXTKG` &&
                `dr7xLlUU7SFVZwOIS6G0tyujuZIJB/Yccu1lOpOAcIu/pxOsXTBVJtps41QZkkKOufHuB4FSQO6vxd/T2pvvqNlGgO2Uy046k1ac` &&
                `dZmuJfldTMvQCpmF1mbAnrVqRsQVgU1YZlxC9YP2BBfM1VQRag3V5TsKxkLFheKt//W8K2njlIcI1sTVRfSb3fSmmnLsTLN0oOKv` &&
                `/UXn0KCcdyjls/ep52P3EUzARLTyBzXenq/V02XRF4to5YXX0F+LvpXCKN++UxdIg1DXT5xCZu4ZWye9pXI7PRkwO1mgalaQwYmO` &&
                `ON5aExyw4wSosmIBwa0TutGy3wNTlZk7za1YW3ls9glX2OyPNcM2+zHtrps4lbgQdJvjrX68LOtvu5eWjTqH1lx3i859ggNdfsoF` &&
                `tOKcywlCXxCqtVx9wx4bTh/LnPrCa9D8jAQBEnOUADH9GmIHa2N3CbmUNc4cbqrQNCAPThiQqZrsRsCiLxfRHiGwRflAXEVhkb6x` &&
                `227UscKBig1aHHCfcJVFalN4a9lAwnbtkzEugcBsuDxMECDnjhIghWDu3em6K8juknU4iEb10KFD3nDn/RSIAr7ws4W06vKxPssC` &&
                `O3wilCbWxvLTIFTLkkjhVd96OCeXxh22goYEHk6G3EGZJ8mi9WNlsVm82eCB0nQjEtJ/w2++exQnBRiL9C2PzSQYQhTO/x8ZazCY` &&
                `gWE9uv2l12nVZdfTpqkPUzBTthkPp/wqRiuhdUuyY/ScwidYuIy4S2NEge3rC7YWUc6zSi7Pg7k9bNXAiWJvA0767AhV3NuvEDaL` &&
                `i6IE7UOZYo0oGwFRRrVOqizZV6NlgShk07TH9AN8wIXCDAzr0R2vvUV20xzgN7Qzc8JoByxuYIyw6b5HqT4MTUO3g8TyTzAh3Nkp` &&
                `mIj25H0n/uW/Fkf+TedEez31oH7SZwfBMSeIN9nIjW2Oe7//2QjWubslVjHIAJnd7uzPadtzs2i94DpxShROKACnGlsPCK3xdbpO` &&
                `VzA2aBNGcjA421+eQ4ULvqBAN6r7Qm2AGAYuOAL17vp4AanWZXbVg7OEYNazeq08m1hEyBL+EgS/+YHHhTxxLkHuhmlWli9W4yqE` &&
                `jBRHktQXf1iUY9bBTkHsW8FB5v3feaW+YMKaXyPOisIKUQIMnCHe0vqMPlA5rRMCW2gK9v36G0F1te2F12jD7dP0aRNv/6rLx0lq` &&
                `i0ehB1xCTIVlTMerLyEoAQa8+yqlfPoeYZtrl/HXE3buYY0N+SyMWFEm4k7QnmBCSH6yT5ixKV6ylFZfO55U6zlzdZhiYMlhvOVg` &&
                `EDbd+wjtfP0dgkC4sY1o5rbX1w+jBVj64ERWGHZg5yGMH/rOerrq1K9Lz6eWQ48kGHCoYKvW0qr84YrnRKWCCeEBE2CoFUOeBq0H` &&
                `pkeMaCWmoy3AgUIN9atY28BsCMxHqPU11vLY+9F7xnTCvuMB78+mno9M1U9khWmb+7Be9W62W2EAW29A9SwguOBSwYQ4PwVb8QKD` &&
                `gBHNfLQFOFCs94xRz1rmQAnDbtBfW1sdO5RguQOzLX95A0l39YiIPYovKowVaUTc8TUgxS9pD8AyBwdlgiHA2YTQTcNuMLlbV2l+` &&
                `I7Ky6C/DG9Id1jiwnvb8tiYkOMEX5kUa5yxiU3DwiDa+kjrRPf8YdZkwlsAQQO2ouZL1hvrTaFQILljPGOAfFAHQu+M4361PPi/0` &&
                `1JP1rbC/nHYxwXr6z/c+DhBSmLNxKoroGjDM6EcdOOwDaX5EGh18/hmEw5X6znpGebybWZhsbYirl/2UCHWjtYwervTqmh3ovKHR` &&
                `2XDbvYQ197IRZxFM3TY/9JR+QCYYQkgX9DIN+MfBhBAjtYEZxa9AegDrtgEfzCaYePV6fJr+laY2I4/XN1a5FcJylToN9bl6HIqb` &&
                `0qlGwMLPF+oiqo13PUjQ6OxZ9G1AUgdlRQ4nMEbbNe5lde3MHa40NsHbY13+x5+U1K6tNFMwBIg9M1Jg1ZEqAgwXU1JdjeM30J6m` &&
                `MR4nwOquxkgGbUF1MOAbBOwq+WZS+4MJJmlWYHqZrdus0XoYWzfxHTg9IPkrL5TzjQktAt+ALwEb8SjQnuYt8RxwBIjT6MF9dhp7` &&
                `la4l6P/miwThLTjQYI9Vs5tSlVY7a9WrH5XBLaikUsGEJLZsjuSYcaA9LT1/YRHnfE/MYB0GRPGprC6C+zz4vDN0LQEOMjfAqojF` &&
                `SFfdbZmKnnKmwu5AJcN0TFZfRaH8ceHrmtb8GNFbDvm7Lqju9cT9utAaqjjsEFQtG6wwHAlz2gHaE3JAIsYOrHWg3Wjl6t2Tgrls` &&
                `YSq4WtVRIqjfbgQsLypCFh9ntgXE5njogaH/7fHQPdT+wrOo+eGp+nncMEbocstYAuMELYrq9DKfCsIYwauXfjoBihEw6qdh/euQ` &&
                `J48kyM96CU6z94wHCWfiwWq67Rmj9Q8ABto/diOPPxmcqg6VDSLyq2Da2R26JPueAQuuskgtiMaIh6OP+82eSR2EHhj57Rz0yPgY` &&
                `tuprAHZlQ0ljvGrQ0wlQ6OSikgCxeMdpAgM/eoPwBcquE28gCG0ha2uWlkKtjs2ggy84S/+iOD6BimMv2p5a5xB2aR9BMKtiGvzJ` &&
                `4KQAReT+DfIznEUSufv0ws3HqU7zQkZ/Ol0VEUK70vvph/weho46zA5fA4Ds0hwHv1OOUxXzqxMg59p8pyoKFi42sPd/6yXCeSrm` &&
                `qcUOHrjHLreMI3wRCVYidnltR58g99eWKrYC4HBLFT6w9JHhifVcos0+ZdU0fOjt42usvmVw7eIgu8RUbZcnbGmcLQQsnQDTFmcX` &&
                `EOe7EREN7pAxVxCO8LB7AHZ4QpeKUSChVUtlNrv1V7DmSUExInbbLHvJmRc0SsUJWwmdl5VRScFyKln2K5WbTmgFDJlD38NGUJYW` &&
                `xrii9MXZ+YCnEyAjQX7EFiGioR3WIuF4CzEa2h2DVmpzhIdbob3w1zelNsTkVhCTHdGq1o7Ao8JmHYh0z29rCXtElp98Aa0ZO5HW` &&
                `XDeBcEY1HPaQII/KtRfLGlVaOOI5p68MODoBVgW4PiRW+RvmHxuTsBaxqx1rLdgR4mBtvN12ebFObH5EujSLHdMQCyNgeWGhtF2I` &&
                `xAkN2CtStUekrq0JRkFYp+/6r/rLnW0yTwQYB10trdUSIGcNToBdbr5e2eiS/OX02+XjCJbSsCP87aob9TPwoGDH4eKqggcrvo5p` &&
                `Z1Xt7tVDBc42vtTmVAa3agS0+R6w2wYPvIB4Ea0O+2E2Tn3IFk8kbn3qecJpYvBbneZKJljnWOPDFjbRmmYAbeh1ILi35O5dDXTq` &&
                `3P/65gfCIYuy/b4wMcJ3eesUMAVaHn0UJbSQawgwTZmy1niT2reTqs9qMig82MeisuR2KeSLFbt2k8oyxWVjlICD3PEiWt36SVMD` &&
                `2prJy8rJzgyrWUp/RStDjq5Z/wFSDQGyBl4HQqQChGqcybP5/sdNIV8vbN3+fPcj34TqGNXbbDtiKQimGqTyptzBJ0q4JKf7i2jl` &&
                `PmQIk6E2RB4nXOHnNUsxH/BJbeXGFT4Z6xlhXv+haA0BIiCIsMHEMa6unYGCjysRHFyFQvdpzoyjNMxhsz9RwQ3bMQB2qjAzbKvf` &&
                `dm2pEC7blXErpm5rvcGEKwqLCE5WNrEeXxaQlVfFWWmsLgHyiveFVqRcVdjJeOs3OIy6KnbL1U5GunHHqQeG33pXbda251qDXAfa` &&
                `cNcqITc2a1lxNsIum3WgkceJu7c8/GQA2vJq/D0zvnUIMHXxpzuJWDY1wKVaO1UG+ClRLbmJEutSxfdDPLYMgFoGp6xIJNgRk0qs` &&
                `4rEjWpt1oKgupJ8u7G4jPxij7PcdIcGWF2bZf1uU84c5rQ4BIkHj3rdwj7Tbv3UbYQP6nx98QlsenkHgcrH53O6zXWYcWw490hys` &&
                `8WOKgeimJsLksWUAgpz6bIlJAdOWaAMYAbFORPth3QNNENSTpmYqvQfZiFs8Cq2OElggCV4+y5rNhwATmpR+Qpz2WjM6HQahrb7m` &&
                `Jtr62LO066P5BDFDfepse4pcB4wTsOzgqFRymttNwWgEvCX7COc9y+qEcBxwrWnQTeMUVWs8wnZfVMJxw7BjhMoSpx/AvhG68I6X` &&
                `X6Dk/AETDkSrkrmCK8c+beQLn+PFacmeT6zwfAhw0MKFxZz4+9aM0RzGGw/RiQzHnW9/KIuuifPYaC+cEEgnd+1UU7fZY8LDHK37` &&
                `3YrN5hD76BksfyByqCKtajkjG0QsfZ59hDAFG3HmuxPfjxPc73ts4cIKcz3w+xAgIon5DpV6fBT+4fRVvPEy1DCdY5qVpRlx9tNf` &&
                `cOvAsm3q9VOiwsBANRIDT5eCe/7TRpsBLh6nJnS+eQzByADHJMOwo/fMh/XzYVQGHhW7CmnnnHdQbXidgqakBJieO3+hmNZNAjAA` &&
                `AAuvSURBVIbVvRhe1EKC1nX89YQ33goE08j2l9+wRvuEPXYMQK/gOGHvPvWXMFWjjsdmJFaJYrCp3N9U2e6Mk/UtoofedQvBtK1Z` &&
                `ygCfPjBHbHrg8YAE2eYyAfjX6TQlySglQOQT0/CDuEeza3XMEIKmQ4bjthdnk/k0elkexNmJYpoqpj6Us3NJ1Z/ikuXBiyGLtx0B` &&
                `e6pH4o33TCc7u0JZXbI4bJJaN/5O/VslsvRQ4oT4ZYaqvJIAWyd5nhOFCoWLyh/WN4dOvkmKGzZeB3IONAp7hZgHn2GA3+qwV8Tu` &&
                `VClrfiOsMoBAepnitFd7rYx6JK4sLiFYu9jptlGvnUP7V197M+1VHARqVzaAtKJqWpJmVRJgj4ULSznRU9JSURDZbcokwkn5VlQg` &&
                `dIYZkjXeLmz9BJc5b/uLzjIH/fpbn3AM4eWQZfQKYtm/eassSY9TjYJY5yYo9NkoCFHTqitvpN9nvqLUbCCf1cGIY8fst2nVZWOV` &&
                `6kBrmfqGBQ09CVpSlVMSoF6geN8Tgnvx6P4o+sNmG9VaBh/CVnGHqiZgxFSlYQ3VLG2QKrlOfLJQJ3adMLZOnDlQ+MXX5qCP324U` &&
                `dClkiAYQfM/kjzffo19OvYg2P/gk7f32R58PFIJQ9/6wRGcyNtx+H/1yxqW0HUsV8WIYcMJ8L2rpKbNV5NchQGvl2DZHnL9gjW/I` &&
                `MKY31WYbTCG7531ab/RgbWNXqOfDUwlbG+3ytD7uaOoz8xHpqGyUg3zT8MvuHjvNjM060AoLfQALoaUnnkkQ5hsOxIlTZ7c9/xrt` &&
                `+fob4mVl1qJhDvPne/30uXwPaXVNtgSIPMkJ3umCIfGR3yAt0g5HyXa/+1ZptVjLbX7gCWmav0iMmHZfMYJ9HLY29n1tZtX2xvQU` &&
                `gvFs878NJozGA+a+St2mTqIE0+Hq1jrx/Td/wnU7hsjfCGitr6HDmDkT97Mn/OHhlwAHLFqwTYhk3vAHKBLp3adMVD7kzQ/PoPI/`.
    lv_base64 = lv_base64 &&
                `dwWNxvaX5/hMWVZgkK1hz4R+oj9O9X/yAX3rI75Uac1rDsPw8/dnXjZHSf0eiUgIXDNO/VdtXpICioJIRjR70A/Z2/2h4pcAASAx` &&
                `ofJOQYQRV8+hbsPhg4LN0lKMYJ07vrQJVyeynoH9m7bQxmmP1bOU/+wQSsOYFiO0v9zgRtEOvAyYQvEFzeVZ59HaGyfTrg+z/RWP` &&
                `nnShymUV/L5AENICyZTy9aebibz3B5LXiTyY7vBJVRlsPDSMfrK0+sZhs04w3/9V1VOybAWtue4Wwj4MVR5rPL4aumPWmzoTodIp` &&
                `W8tEX9h7f+p3OVsCwSsgAgSgxMIWj4m14Ar4I+mwrup290RllRunPEyq0QUnTMHU/6BTRlLnm8YQTlPA5wqUwETCLjHS4Hy9il27` &&
                `RSi4H4wL8EkJnfhCWBYEV3sDl+K0ErQSKBYBE+CgFXPLNGLjAwUcrnzd7rqVEtu2kYLbMfstwiiDRFiuwCQJX1rCl89x0tXg/32o` &&
                `f6C66603ULszTyZM4RAs+x7KAwi1DieMrjjvKsJUqCLu2ty1vpJlvwoRyBO0/JQL9U9K1KYcOD7G6CbQSqAt1gLNiHypudnzifgC` &&
                `+CPh2l90DuE7cqq6IJzF135wAA+++AOTJHxrrtXwDIJMTlUuEI4ScjVMhSvOvoywJwXbGEtMn5WAH19h2vnGXMJGoGUjzhbT7QTa` &&
                `Pe8zv8yMCq9Yjxec73+raCTwltSLAAE2oUIT+i++H34nHQTNHa+51LYKXUg8eCBpbpdtPmuiSrlvzYcwuNDdOZ/TlkeeJp8daBOn` &&
                `EL5Hh62Q0MAg/4Hr+H6tgqul8IqOqTcBpnw771cBy698R+QJ+seaNKFu90wkptUbvYDqDNbOLyDgB2gmTuzBQBkPcxcF9YRTc3Mm` &&
                `CyDfC+fIDxJ6lYFpKBVW7CokmDDtW7k6FDDxstYe4PRlWm72FGt0IOGgCFAIGXkTL50rKigSzpFf6YZNQcPFtFkiRCDgaGHiDznc` &&
                `8sxz6ZfTq7+LYbOHOOhKD9SCnHYwXnE+aCKYLgiKAFHRgMXZG3klvxx+J1ypjV7UqA8jJdRb2PcBSxB87guH70B4CxEIZHqwisax` &&
                `HjBbMsrF77U9EKqPM+/5Vbspg4MUNAGiuvRvcj7kXv4k/OF2nnUbakFWf4AFgmKIRjbcPo1WXngNQdmO3XObhAYDliCwDq6P0Le2` &&
                `grgvmB7As1dZOgcKLyQCRCWV+3feIu5hXw/ihCfY9f12xTgqGH4Krbz4WsKpThCN7Pl6Me2HXZ3g+0Xd8V8D9ADn/Ie0Jp4JoVYd` &&
                `MgEe8dNP5U6sB7EGLFzwBcWaEj7UBxIj5YuSOTuHSXa51Rf/kAkQFWI9qDF+uhBS1z2MDolx18h6gJfiWeOZh6NhYSFAIDJ4Uc5X` &&
                `3Os9W+iLo8J2EDjFXXh7AM8WzxjPOlyQw0aAQCh98YJ5mpdfQpy8CMddI+oB8UzxbPGMw9mqsBIgEEtdPP8tTty/0QIyx10s9cB1` &&
                `eLbhRjjsBAgE0/NyhKqOT4c/7hpBD3Dv5LS87OedaIkjBAhE03JzJhHnz8Efd7HcA3x6Wt58xw4pcIwA0eVpeTljBGccsqwIsOIu` &&
                `wj0gBH1CvfZvfSBxsGpHCRB4iwY8yjhdLdaFce4YHRIDjhNVimd2bmputiNaLnMXOE6AqCw1L/sl8nohJyxBOO6itweEcmmfIIqT` &&
                `UxfnvBsJLEVdkaiGCOw79/LjRG2OWdAI2LHwi1ocxSz1RwJjx4iRb36kkIwYAaJB6Yvn/8C87GixLtyMcNxFUw/wLQmkHTU4d95P` &&
                `kcRKi2RlqCt18bzlCeVlfxdvm/ojFcgYd5HrAc4/Zd7KwwXxrYtcpVU1RZwAUW3Kd//bkZbb/ARBhHdgwYu4uIt8D+h9z/ndqXk5` &&
                `o0Kx6QsF8wYhQCDMaG5lem7OtAQvHS/Cfo9wEHniv7D2AN9MjB8rRGVThbhF0GJYgQcMrMEI0MBw8OLsrxPK96cJsVOOERe/O9wD` &&
                `YsrlxZ7B6Yty8hyuyS/4BidAYKhPyXk5o+NTMnrDOSde8nLy0nhMuen5CyMvjZA0LSoIEHhhGsCUnKhV9CBO7yAu7sLXA2KOnatV` &&
                `UM+0xdmPoa/DBzk0SFFDgEYzcBBSWl72ecTZ8WJEjPhZNAYejebOaaXmpWPTc7PPDWbfrtP9EHUEaDQ4LW/el2mJnlTi3smQzhvx` &&
                `8XtgPSCm279E392cmrQvBevswEpFPlfUEiC6AnsOYImRmFDRj3h8WkafBOL06ZZX9hF99zj6MJAyDZUnqgnQ6BRjWk7gBAH2u4IY` &&
                `vUZa/F7dA1ywF5zeQx/p0+1ifPm0Oi2KbzFBgEb/peRl/5iem3MOI+8A4vwN8aZXGmkH6l1MteVCtfkK+kSsnc9GH8VSX8QUARod` &&
                `m5o3f1VaXs7FWllFH0GEM8UD8LMbzyjZmO4c33GZqXO2uTlXok9isXUxSYBGR6d+/+n69Nzs6zXSOnEvv0YwK1+LkVHQpJGjkd3F` &&
                `cIc2itn2X2gz2h6NnG19ej2mCdBoqFCiF6YvznkxPS/72ISEym6CGCeKUXGZkR77dy7awiehbWhjeu78F9Dm2G8XUaMgQPODAMMi` &&
                `iPGhtNycwczLcKw+zrbeZs4TC34x0m0SL9F0tAFtEW462hYLuNcHx0ZHgObGpy6etzwtN3t8Wm5O54QKNoBx71Xiob4iuOiVUTVV` &&
                `i6lV4LNK4PYq43S1l/GBaXnZ3QXek9AGc5sam79RE6DxsJh4sjjZVSzUXxYP9UrxcPsneb3tGPFThfDiPpH8gU6URgGn70I7odfp` &&
                `pfvES3EacEnLy+kncLsiNS/7pb8tylnBRAan0YgG+AcEAco6euA3C3an5uZ8LHSjd4oHf2ZaXnb/tNxsMePxgcxLZ4syd3KiN8VU` &&
                `+LUYoH4gTsvFfY2giy0i/k9xLxZ5qn+8uDpui56nKu8PKCvKzRFxtxN5z9QqK/Q6qurKORN1i5fiI+BSDSjst2gH+H8AAAD//1BL` &&
                `V+4AAAAGSURBVAMAXMr4Mr8z8tcAAAAASUVORK5CYII=`.
    result = z2ui5_cl_utk_util_context=>conv_decode_x_base64( lv_base64 ).

  ENDMETHOD.

  METHOD form_invoice_totals.
    DATA temp46 TYPE z2ui5_cl_utk_pdf_form=>ty_t_element.
    DATA temp47 LIKE LINE OF temp46.
    DATA temp40 TYPE z2ui5_cl_utk_pdf_form=>ty_t_column.
    DATA temp41 LIKE LINE OF temp40.
    DATA temp2 TYPE string_table.

    result = z2ui5_cl_utk_pdf_form=>new_form( ).
    result-title = `Invoice`.
    result-margin_top = 30.
    result-margin_bottom = 25.

    " the header and footer areas of every page, the first one with the
    " logo and without the number it already shows in large
    CLEAR result-header_area.
    result-header_area-left = `ACME Trading GmbH`.
    result-header_area-center = `Invoice {VBELN}`.
    result-header_area-right = `{FKDAT:date}`.
    CLEAR result-footer_area.
    result-footer_area-left = |ACME Trading GmbH\nWalldorf|.
    result-footer_area-center = |IBAN DE02 1203 0000 0000 2020 51\nBIC MARKDEF1120|.
    result-footer_area-right = `Page {page} of {pages}`.
    result-first_page = abap_true.
    CLEAR result-header_first.
    result-header_first-image = logo( ).
    result-header_first-image_align = `R`.
    result-header_first-image_h = 14.
    result-footer_first = result-footer_area.

    CLEAR temp46.
    CLEAR temp47.
    temp47-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp47-name = `Payer`.
    temp47-font = `Helvetica`.
    temp47-size = 10.
    temp47-align = `L`.
    temp47-text = |\{PAYER-NAME\}\n\{PAYER-STREET\}\n\{PAYER-POSTCODE\} \{PAYER-CITY\}|.
    INSERT temp47 INTO TABLE temp46.
    CLEAR temp47.
    temp47-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp47-h = 10.
    INSERT temp47 INTO TABLE temp46.
    CLEAR temp47.
    temp47-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp47-name = `Headline`.
    temp47-bookmark = 1.
    temp47-font = `Helvetica-Bold`.
    temp47-size = 16.
    temp47-align = `L`.
    temp47-text = `Invoice {VBELN}`.
    INSERT temp47 INTO TABLE temp46.
    CLEAR temp47.
    temp47-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp47-name = `Dates`.
    temp47-font = `Helvetica`.
    temp47-size = 9.
    temp47-align = `L`.
    temp47-text = `Billing date {FKDAT:date} - payer {KUNRG} - due {ZFBDT:date}`.
    INSERT temp47 INTO TABLE temp46.
    CLEAR temp47.
    temp47-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp47-h = 4.
    INSERT temp47 INTO TABLE temp46.
    CLEAR temp47.
    temp47-type = z2ui5_cl_utk_pdf_form=>cs_type-table.
    temp47-name = `Items`.
    temp47-source = `T_ITEMS`.
    temp47-font = `Helvetica`.
    temp47-size = 9.
    CLEAR temp40.
    temp41-name = `AUBEL`.
    temp41-title = `Order`.
    temp41-width = 25.
    temp41-align = `L`.
    INSERT temp41 INTO TABLE temp40.
    temp41-name = `POSNR`.
    temp41-title = `Item`.
    temp41-width = 12.
    temp41-align = `R`.
    INSERT temp41 INTO TABLE temp40.
    temp41-name = `ARKTX`.
    temp41-title = `Description`.
    temp41-width = 0.
    temp41-align = `L`.
    INSERT temp41 INTO TABLE temp40.
    temp41-name = `FKIMG`.
    temp41-title = `Quantity`.
    temp41-width = 20.
    temp41-align = `R`.
    INSERT temp41 INTO TABLE temp40.
    temp41-name = `VRKME`.
    temp41-title = `Unit`.
    temp41-width = 18.
    temp41-align = `L`.
    INSERT temp41 INTO TABLE temp40.
    temp41-name = `NETWR`.
    temp41-title = `Net value`.
    temp41-width = 28.
    temp41-align = `R`.
    INSERT temp41 INTO TABLE temp40.
    temp47-t_column = temp40.
    CLEAR temp47-options.
    CLEAR temp2.
    INSERT `NETWR` INTO TABLE temp2.
    temp47-options-t_sum = temp2.
    temp47-options-group = `AUBEL`.
    temp47-options-subtotal_text = `Order total`.
    temp47-options-total_text = `Net total`.
    temp47-options-carry = abap_true.
    temp47-options-zebra = `F4F7FB`.
    temp47-options-border = `ROWS`.
    INSERT temp47 INTO TABLE temp46.
    CLEAR temp47.
    temp47-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp47-h = 4.
    INSERT temp47 INTO TABLE temp46.
    CLEAR temp47.
    temp47-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp47-name = `Totals`.
    temp47-font = `Helvetica`.
    temp47-size = 10.
    temp47-align = `R`.
    temp47-text = |Net \{NETWR:amount:WAERK\}\nVAT \{MWSBK:amount:WAERK\}\n| &&
|<b>Total \{GROSS:amount:WAERK\}</b>|.
    temp47-markup = abap_true.
    INSERT temp47 INTO TABLE temp46.
    CLEAR temp47.
    temp47-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp47-name = `Discount`.
    temp47-condition = `DISCOUNT`.
    temp47-font = `Helvetica-Oblique`.
    temp47-size = 9.
    temp47-align = `R`.
    temp47-text = `{DISCOUNT}`.
    INSERT temp47 INTO TABLE temp46.
    CLEAR temp47.
    temp47-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp47-h = 6.
    INSERT temp47 INTO TABLE temp46.
    CLEAR temp47.
    temp47-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp47-name = `Terms`.
    temp47-font = `Helvetica`.
    temp47-size = 9.
    temp47-align = `J`.
    temp47-text = |Payable without deduction by \{ZFBDT:date\}. For an electronic invoice (ZUGFeRD / | &&
|Factur-X) switch the form to PDF/A, give it a font - and attach the XML of the | &&
|invoice as the export of the editor shows.|.
    INSERT temp47 INTO TABLE temp46.
    result-t_element = temp46.

  ENDMETHOD.

  METHOD form_shipping_label.
    DATA temp48 TYPE z2ui5_cl_utk_pdf_form=>ty_t_element.
    DATA temp49 LIKE LINE OF temp48.

    result = z2ui5_cl_utk_pdf_form=>new_form( ).
    result-title = `Parcel label`.
    result-format = `A5`.
    result-margin_left = 8.
    result-margin_top = 8.
    result-margin_right = 8.
    result-margin_bottom = 8.
    result-absolute = abap_true.

    " A5 is 148 x 210 mm: the parties, the routing large and as Data Matrix,
    " the tracking number as Code 128 and as a QR code to open in a phone
    CLEAR temp48.
    CLEAR temp49.
    temp49-type = z2ui5_cl_utk_pdf_form=>cs_type-rect.
    temp49-name = `Frame`.
    temp49-x = 6.
    temp49-y = 6.
    temp49-w = 136.
    temp49-h = 198.
    temp49-size = 1.
    temp49-radius = 4.
    INSERT temp49 INTO TABLE temp48.
    CLEAR temp49.
    temp49-type = z2ui5_cl_utk_pdf_form=>cs_type-image.
    temp49-name = `Logo`.
    temp49-x = 10.
    temp49-y = 10.
    temp49-w = 14.
    temp49-h = 14.
    temp49-image = logo( ).
    INSERT temp49 INTO TABLE temp48.
    CLEAR temp49.
    temp49-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp49-name = `Sender`.
    temp49-x = 28.
    temp49-y = 10.
    temp49-w = 70.
    temp49-h = 16.
    temp49-font = `Helvetica`.
    temp49-size = 7.
    temp49-align = `L`.
    temp49-text = |\{SENDER-NAME\}\n\{SENDER-STREET\}\n\{SENDER-POSTCODE\} \{SENDER-CITY\}|.
    INSERT temp49 INTO TABLE temp48.
    CLEAR temp49.
    temp49-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp49-name = `Parcel`.
    temp49-x = 100.
    temp49-y = 10.
    temp49-w = 38.
    temp49-h = 14.
    temp49-font = `Helvetica-Bold`.
    temp49-size = 12.
    temp49-align = `R`.
    temp49-text = |\{PARCEL_NO\} / \{PARCELS\}\n\{WEIGHT:number:1\} kg|.
    INSERT temp49 INTO TABLE temp48.
    CLEAR temp49.
    temp49-type = z2ui5_cl_utk_pdf_form=>cs_type-line.
    temp49-name = `Below the sender`.
    temp49-x = 6.
    temp49-y = 30.
    temp49-w = 136.
    INSERT temp49 INTO TABLE temp48.
    CLEAR temp49.
    temp49-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp49-name = `Ship-to`.
    temp49-x = 12.
    temp49-y = 36.
    temp49-w = 86.
    temp49-h = 34.
    temp49-font = `Helvetica-Bold`.
    temp49-size = 13.
    temp49-align = `L`.
    temp49-text = |\{SHIP_TO-NAME\}\n\{SHIP_TO-STREET\}\n\{SHIP_TO-POSTCODE\} \{SHIP_TO-CITY\}\n\{SHIP_TO-COUNTRY\}|.
    INSERT temp49 INTO TABLE temp48.
    CLEAR temp49.
    temp49-type = z2ui5_cl_utk_pdf_form=>cs_type-barcode.
    temp49-name = `Routing`.
    temp49-symbology = `DATAMATRIX`.
    temp49-x = 104.
    temp49-y = 36.
    temp49-w = 32.
    temp49-h = 32.
    temp49-text = `{ROUTING}`.
    INSERT temp49 INTO TABLE temp48.
    CLEAR temp49.
    temp49-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp49-name = `Routing code`.
    temp49-x = 12.
    temp49-y = 74.
    temp49-w = 124.
    temp49-h = 12.
    temp49-font = `Helvetica-Bold`.
    temp49-size = 22.
    temp49-align = `L`.
    temp49-text = `{ROUTING}`.
    INSERT temp49 INTO TABLE temp48.
    CLEAR temp49.
    temp49-type = z2ui5_cl_utk_pdf_form=>cs_type-line.
    temp49-name = `Above the tracking`.
    temp49-x = 6.
    temp49-y = 90.
    temp49-w = 136.
    INSERT temp49 INTO TABLE temp48.
    CLEAR temp49.
    temp49-type = z2ui5_cl_utk_pdf_form=>cs_type-barcode.
    temp49-name = `Tracking barcode`.
    temp49-x = 14.
    temp49-y = 96.
    temp49-w = 120.
    temp49-h = 30.
    temp49-font = `Helvetica`.
    temp49-size = 9.
    temp49-text = `{TRACKING_NO}`.
    INSERT temp49 INTO TABLE temp48.
    CLEAR temp49.
    temp49-type = z2ui5_cl_utk_pdf_form=>cs_type-barcode.
    temp49-name = `Tracking QR code`.
    temp49-symbology = `QR`.
    temp49-x = 14.
    temp49-y = 136.
    temp49-w = 34.
    temp49-h = 34.
    temp49-text = `{TRACKING_URL}`.
    INSERT temp49 INTO TABLE temp48.
    CLEAR temp49.
    temp49-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp49-name = `Tracking`.
    temp49-x = 54.
    temp49-y = 138.
    temp49-w = 84.
    temp49-h = 22.
    temp49-font = `Helvetica`.
    temp49-size = 8.
    temp49-align = `L`.
    temp49-text = |Track the parcel:\n\{TRACKING_URL\}\nDelivery \{DELIVERY\}|.
    INSERT temp49 INTO TABLE temp48.
    CLEAR temp49.
    temp49-type = z2ui5_cl_utk_pdf_form=>cs_type-barcode.
    temp49-name = `Article`.
    temp49-symbology = `EAN13`.
    temp49-x = 54.
    temp49-y = 162.
    temp49-w = 50.
    temp49-h = 20.
    temp49-font = `Helvetica`.
    temp49-size = 8.
    temp49-text = `{EAN}`.
    INSERT temp49 INTO TABLE temp48.
    CLEAR temp49.
    temp49-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp49-name = `Fragile`.
    temp49-condition = `FRAGILE`.
    temp49-x = 112.
    temp49-y = 196.
    temp49-w = 60.
    temp49-h = 10.
    temp49-font = `Helvetica-Bold`.
    temp49-size = 16.
    temp49-align = `L`.
    temp49-color = `C00000`.
    temp49-angle = 90.
    temp49-opacity = `0.8`.
    temp49-text = `FRAGILE`.
    INSERT temp49 INTO TABLE temp48.
    result-t_element = temp48.

  ENDMETHOD.

  METHOD form_packing_list.
    DATA temp50 TYPE z2ui5_cl_utk_pdf_form=>ty_t_element.
    DATA temp51 LIKE LINE OF temp50.
    DATA temp42 TYPE z2ui5_cl_utk_pdf_form=>ty_t_column.
    DATA temp43 LIKE LINE OF temp42.
    DATA temp4 TYPE string_table.

    result = z2ui5_cl_utk_pdf_form=>new_form( ).
    result-title = `Packing list`.
    CLEAR result-footer_area.
    result-footer_area-left = `Packing list {VBELN}`.
    result-footer_area-right = `Page {page} of {pages}`.
    result-space_after = 1.

    " a block per package: its number, what is in it and its barcode -
    " then all packages in a table with the total weight
    CLEAR temp50.
    CLEAR temp51.
    temp51-type = z2ui5_cl_utk_pdf_form=>cs_type-image.
    temp51-name = `Logo`.
    temp51-fixed = abap_true.
    temp51-x = 170.
    temp51-y = 12.
    temp51-w = 20.
    temp51-h = 20.
    temp51-image = logo( ).
    INSERT temp51 INTO TABLE temp50.
    CLEAR temp51.
    temp51-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp51-name = `Headline`.
    temp51-bookmark = 1.
    temp51-font = `Helvetica-Bold`.
    temp51-size = 16.
    temp51-align = `L`.
    temp51-text = `Packing list {VBELN}`.
    INSERT temp51 INTO TABLE temp50.
    CLEAR temp51.
    temp51-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp51-name = `Delivery`.
    temp51-font = `Helvetica`.
    temp51-size = 9.
    temp51-align = `L`.
    temp51-text = `Delivery date {LFDAT:date} - ship to {SHIP_TO}`.
    INSERT temp51 INTO TABLE temp50.
    CLEAR temp51.
    temp51-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp51-h = 4.
    INSERT temp51 INTO TABLE temp50.
    CLEAR temp51.
    temp51-type = z2ui5_cl_utk_pdf_form=>cs_type-repeat.
    temp51-name = `Package`.
    temp51-source = `T_PACKAGES`.
    INSERT temp51 INTO TABLE temp50.
    CLEAR temp51.
    temp51-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp51-name = `Package number`.
    temp51-block = `Package`.
    temp51-font = `Helvetica-Bold`.
    temp51-size = 11.
    temp51-align = `L`.
    temp51-text = `Package {EXIDV} - {VHILM}`.
    INSERT temp51 INTO TABLE temp50.
    CLEAR temp51.
    temp51-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp51-name = `Package content`.
    temp51-block = `Package`.
    temp51-font = `Helvetica`.
    temp51-size = 9.
    temp51-align = `L`.
    temp51-text = `{CONTENT}, {BRGEW:number:1} kg, {DIMENSIONS}`.
    INSERT temp51 INTO TABLE temp50.
    CLEAR temp51.
    temp51-type = z2ui5_cl_utk_pdf_form=>cs_type-barcode.
    temp51-name = `Package barcode`.
    temp51-block = `Package`.
    temp51-w = 60.
    temp51-h = 10.
    temp51-font = `Helvetica`.
    temp51-size = 7.
    temp51-text = `{EXIDV}`.
    INSERT temp51 INTO TABLE temp50.
    CLEAR temp51.
    temp51-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp51-name = `Between packages`.
    temp51-block = `Package`.
    temp51-h = 3.
    INSERT temp51 INTO TABLE temp50.
    CLEAR temp51.
    temp51-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp51-name = `Overview`.
    temp51-font = `Helvetica-Bold`.
    temp51-size = 11.
    temp51-align = `L`.
    temp51-text = `All packages`.
    INSERT temp51 INTO TABLE temp50.
    CLEAR temp51.
    temp51-type = z2ui5_cl_utk_pdf_form=>cs_type-table.
    temp51-name = `Packages`.
    temp51-source = `T_PACKAGES`.
    temp51-font = `Helvetica`.
    temp51-size = 9.
    CLEAR temp42.
    temp43-name = `EXIDV`.
    temp43-title = `Package`.
    temp43-width = 40.
    temp43-align = `L`.
    INSERT temp43 INTO TABLE temp42.
    temp43-name = `VHILM`.
    temp43-title = `Packaging`.
    temp43-width = 30.
    temp43-align = `L`.
    INSERT temp43 INTO TABLE temp42.
    temp43-name = `CONTENT`.
    temp43-title = `Content`.
    temp43-width = 0.
    temp43-align = `L`.
    INSERT temp43 INTO TABLE temp42.
    temp43-name = `BRGEW`.
    temp43-title = `Weight kg`.
    temp43-width = 25.
    temp43-align = `R`.
    INSERT temp43 INTO TABLE temp42.
    temp51-t_column = temp42.
    CLEAR temp51-options.
    CLEAR temp4.
    INSERT `BRGEW` INTO TABLE temp4.
    temp51-options-t_sum = temp4.
    temp51-options-total_text = `Total weight`.
    temp51-options-border = `ROWS`.
    temp51-options-zebra = `F2F2F2`.
    INSERT temp51 INTO TABLE temp50.
    result-t_element = temp50.

  ENDMETHOD.

  METHOD form_letterhead.
    DATA temp52 TYPE z2ui5_cl_utk_pdf_form=>ty_t_element.
    DATA temp53 LIKE LINE OF temp52.

    result = z2ui5_cl_utk_pdf_form=>new_form( ).
    result-title = `Letter`.
    result-margin_top = 45.
    result-margin_bottom = 30.
    result-margin_left = 25.
    " the paper: a PDF under every page - here one made of a form, on a
    " system the letterhead the company prints on
    result-background = letterhead_paper( ).
    result-space_after = 2.
    result-keep_lines = 2.

    CLEAR temp52.
    CLEAR temp53.
    temp53-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp53-name = `Recipient`.
    temp53-font = `Helvetica`.
    temp53-size = 10.
    temp53-align = `L`.
    temp53-text = |\{RECIPIENT-NAME\}\n\{RECIPIENT-STREET\}\n\{RECIPIENT-POSTCODE\} \{RECIPIENT-CITY\}|.
    INSERT temp53 INTO TABLE temp52.
    CLEAR temp53.
    temp53-type = z2ui5_cl_utk_pdf_form=>cs_type-spacer.
    temp53-h = 12.
    INSERT temp53 INTO TABLE temp52.
    CLEAR temp53.
    temp53-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp53-name = `Date`.
    temp53-font = `Helvetica`.
    temp53-size = 10.
    temp53-align = `R`.
    temp53-text = `Walldorf, {LETTER_DATE:date}`.
    INSERT temp53 INTO TABLE temp52.
    CLEAR temp53.
    temp53-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp53-name = `Subject`.
    temp53-bookmark = 1.
    temp53-font = `Helvetica-Bold`.
    temp53-size = 11.
    temp53-align = `L`.
    temp53-text = `{SUBJECT}`.
    INSERT temp53 INTO TABLE temp52.
    CLEAR temp53.
    temp53-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp53-name = `Salutation`.
    temp53-font = `Helvetica`.
    temp53-size = 10.
    temp53-align = `L`.
    temp53-text = `{SALUTATION},`.
    INSERT temp53 INTO TABLE temp52.
    CLEAR temp53.
    temp53-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp53-name = `Body`.
    temp53-markup = abap_true.
    temp53-font = `Helvetica`.
    temp53-size = 10.
    temp53-align = `J`.
    temp53-text = |thank you for renewing contract <b>\{CONTRACT\}</b>. The new terms apply from the | &&
|first day of the coming month; everything else stays as agreed. Please find the | &&
|conditions attached and send us a signed copy within <i>fourteen days</i>.|.
    INSERT temp53 INTO TABLE temp52.
    CLEAR temp53.
    temp53-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp53-name = `Note`.
    temp53-markup = abap_true.
    temp53-font = `Helvetica`.
    temp53-size = 10.
    temp53-align = `J`.
    temp53-text = |Should anything be unclear, <color=0A6ED1>our service team</color> is there for | &&
|you on weekdays from eight to six. We look forward to working with you.|.
    INSERT temp53 INTO TABLE temp52.
    CLEAR temp53.
    temp53-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp53-name = `Closing`.
    temp53-font = `Helvetica`.
    temp53-size = 10.
    temp53-align = `L`.
    temp53-text = |Kind regards\n\n\{SIGNATURE\}|.
    INSERT temp53 INTO TABLE temp52.
    CLEAR temp53.
    temp53-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp53-name = `Copy stamp`.
    temp53-condition = `COPY`.
    temp53-fixed = abap_true.
    temp53-x = 60.
    temp53-y = 200.
    temp53-w = 120.
    temp53-h = 30.
    temp53-font = `Helvetica-Bold`.
    temp53-size = 60.
    temp53-color = `C8C8C8`.
    temp53-angle = 35.
    temp53-opacity = `0.5`.
    temp53-align = `L`.
    temp53-text = `COPY`.
    INSERT temp53 INTO TABLE temp52.
    result-t_element = temp52.

  ENDMETHOD.

  METHOD letterhead_paper.

    DATA ls_paper TYPE z2ui5_cl_utk_pdf_form=>ty_s_form.
    DATA temp54 TYPE z2ui5_cl_utk_pdf_form=>ty_t_element.
    DATA temp55 LIKE LINE OF temp54.

    ls_paper = z2ui5_cl_utk_pdf_form=>new_form( ).
    ls_paper-absolute = abap_true.
    CLEAR temp54.
    CLEAR temp55.
    temp55-type = z2ui5_cl_utk_pdf_form=>cs_type-image.
    temp55-name = `Logo`.
    temp55-x = 170.
    temp55-y = 12.
    temp55-w = 22.
    temp55-h = 22.
    temp55-image = logo( ).
    INSERT temp55 INTO TABLE temp54.
    CLEAR temp55.
    temp55-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp55-name = `Company`.
    temp55-x = 25.
    temp55-y = 14.
    temp55-w = 120.
    temp55-h = 8.
    temp55-font = `Helvetica-Bold`.
    temp55-size = 14.
    temp55-color = `0A6ED1`.
    temp55-text = `ACME Trading GmbH`.
    INSERT temp55 INTO TABLE temp54.
    CLEAR temp55.
    temp55-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp55-name = `Address`.
    temp55-x = 25.
    temp55-y = 23.
    temp55-w = 140.
    temp55-h = 5.
    temp55-font = `Helvetica`.
    temp55-size = 8.
    temp55-color = `666666`.
    temp55-text = `Hauptstrasse 1 - 69190 Walldorf - +49 6227 000000 - www.example.com`.
    INSERT temp55 INTO TABLE temp54.
    CLEAR temp55.
    temp55-type = z2ui5_cl_utk_pdf_form=>cs_type-line.
    temp55-name = `Rule`.
    temp55-x = 25.
    temp55-y = 32.
    temp55-w = 140.
    temp55-size = 1.
    temp55-color = `0A6ED1`.
    INSERT temp55 INTO TABLE temp54.
    CLEAR temp55.
    temp55-type = z2ui5_cl_utk_pdf_form=>cs_type-text.
    temp55-name = `Bank`.
    temp55-x = 25.
    temp55-y = 280.
    temp55-w = 160.
    temp55-h = 5.
    temp55-font = `Helvetica`.
    temp55-size = 7.
    temp55-color = `666666`.
    temp55-text = `Managing director: A. Example - Register court Mannheim HRB 000000 - IBAN DE02 1203 0000 0000 2020 51`.
    INSERT temp55 INTO TABLE temp54.
    ls_paper-t_element = temp54.
    result = z2ui5_cl_utk_pdf_form=>render( ls_paper ).

  ENDMETHOD.

ENDCLASS.
