CLASS zcl_sales_order_reader DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_sales_order,
             vbeln TYPE vbak-vbeln,
             erdat TYPE vbak-erdat,
             lfdat TYPE vbak-lfdat,
             kunnr TYPE vbak-kunnr,
             netwr TYPE vbak-netwr,
             waerk TYPE vbak-waerk,
             posnr TYPE vbap-posnr,
             matnr TYPE vbap-matnr,
             kwmeng TYPE vbap-kwmeng,
             meins TYPE vbap-meins,
             netpr TYPE vbap-netpr,
             maktx TYPE makt-maktx,
           END OF ty_sales_order,
           tt_sales_order TYPE TABLE OF ty_sales_order WITH EMPTY KEY.

    METHODS read_sales_orders
      IMPORTING
        iv_vbeln_from TYPE vbak-vbeln OPTIONAL
        iv_vbeln_to   TYPE vbak-vbeln OPTIONAL
        iv_erdat_from TYPE vbak-erdat OPTIONAL
        iv_erdat_to   TYPE vbak-erdat OPTIONAL
        iv_kunnr      TYPE vbak-kunnr OPTIONAL
      EXPORTING
        et_orders     TYPE tt_sales_order
      RAISING
        cx_sql_exception.

  PRIVATE SECTION.

ENDCLASS.


CLASS zcl_sales_order_reader IMPLEMENTATION.

  METHOD read_sales_orders.
    DATA lt_orders TYPE tt_sales_order.

    CLEAR et_orders.

    TRY.
        SELECT
          h~vbeln,
          h~erdat,
          h~lfdat,
          h~kunnr,
          h~netwr,
          h~waerk,
          i~posnr,
          i~matnr,
          i~kwmeng,
          i~meins,
          i~netpr,
          m~maktx
        FROM vbak AS h
        INNER JOIN vbap AS i ON h~vbeln = i~vbeln
        LEFT OUTER JOIN makt AS m ON i~matnr = m~matnr AND m~spras = sy-langu
        WHERE h~vbeln BETWEEN @iv_vbeln_from AND @iv_vbeln_to
          AND h~erdat BETWEEN @iv_erdat_from AND @iv_erdat_to
          AND ( @iv_kunnr IS INITIAL OR h~kunnr = @iv_kunnr )
        ORDER BY h~vbeln, i~posnr
        INTO TABLE @et_orders.

        IF sy-subrc = 0.
          " Data successfully retrieved
          MESSAGE i000(00) WITH 'Sales orders retrieved successfully'.
        ELSE.
          " No data found
          CLEAR et_orders.
          MESSAGE i000(00) WITH 'No sales orders found for the given criteria'.
        ENDIF.

      CATCH cx_sql_exception INTO DATA(lx_sql_exception).
        MESSAGE e000(00) WITH lx_sql_exception->get_text( ).
        RAISE.

    ENDTRY.

  ENDMETHOD.

ENDCLASS.
