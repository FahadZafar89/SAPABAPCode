*Build Email Body
wa_contents-line = '<HTML> <BODY>'.
APPEND wa_contents TO gt_contents.
CLEAR : wa_contents.

* --- 1. Modern Data Types and Declarations ---
TYPES:
  " This structure will hold the final result for each document.
  BEGIN OF ty_document_status,
    iblnr          TYPE mblnr,
    gjahr          TYPE mjahr,
    overall_status TYPE char20,
  END OF ty_document_status,
  " This table will store the final results.
  tt_document_status TYPE STANDARD TABLE OF ty_document_status WITH KEY iblnr gjahr.

DATA:
  lt_doc_status TYPE tt_document_status.

* --- 2. Pre-calculate Overall Document Status using ABAP 7.4 Syntax ---
LOOP AT YISEG INTO DATA(ls_yiseg_line)
  GROUP BY ( iblnr = ls_yiseg_line-iblnr, gjahr = ls_yiseg_line-gjahr )
  ASCENDING
  ASSIGNING FIELD-SYMBOL(<fs_group>).

  DATA(lv_total_lines)    = 0.
  DATA(lv_approved_lines) = 0.
  DATA(lv_rejected_lines) = 0.

  LOOP AT GROUP <fs_group> ASSIGNING FIELD-SYMBOL(<fs_line>).
    lv_total_lines += 1.
    CASE <fs_line>-zzstatus.
      WHEN 'Approved'.
        lv_approved_lines += 1.
      WHEN 'Rejected'.
        lv_rejected_lines += 1.
    ENDCASE.
  ENDLOOP.

  DATA(lv_overall_status) =
    COND string(
      WHEN lv_approved_lines = lv_total_lines THEN 'Fully Approved'
      WHEN lv_rejected_lines = lv_total_lines THEN 'Fully Rejected'
      WHEN lv_approved_lines > 0              THEN 'Partially Approved'
      WHEN lv_rejected_lines > 0              THEN 'Partially Rejected'
      ELSE                                         'Pending'
    ).

  APPEND VALUE #(
    iblnr          = <fs_group>-iblnr
    gjahr          = <fs_group>-gjahr
    overall_status = lv_overall_status
  ) TO lt_doc_status.
ENDLOOP.

wa_contents-line = '<p style="font-family:Calibri;font-size:15;">Please find below the list of items:</p>'.
APPEND wa_contents TO gt_contents.
CLEAR : wa_contents.

wa_contents-line = '<table style="font-family:calibri;font-size:15;margin:10px;" cellspacing="0" cellpadding="1" width="60%" border="1">'.
APPEND wa_contents TO gt_contents.
CLEAR : wa_contents.

* --- 3. Build HTML Table using Modern ABAP 7.4 Syntax ---
DATA lv_current_werks TYPE werks_d. " Variable to track the current plant

LOOP AT YISEG INTO DATA(line)
  WHERE CHECKBOX = 'X'
  GROUP BY ( WERKS = line-WERKS, IBLNR = line-IBLNR, GJAHR = line-GJAHR )
  ASCENDING
  ASSIGNING FIELD-SYMBOL(<group>).

  " Check if the plant has changed. If so, print the plant header.
  IF <group>-WERKS <> lv_current_werks.
    CONCATENATE '<tr><td colspan="5" style="background-color:#C0C0C0; font-weight:bold; padding:4px;">Plant: ' <group>-WERKS '</td></tr>'
                INTO wa_contents-line.
    APPEND wa_contents TO gt_contents.
    CLEAR : wa_contents.
    lv_current_werks = <group>-WERKS. " Update the current plant tracker
  ENDIF.


  " Physical Inventory Document Header Row
  CONCATENATE '<tr><td colspan="5" style="background-color:#D3D3D3; font-weight:bold; padding-left:20px; text-align:left;">Physical Inv. Doc: ' <group>-IBLNR '</td></tr>'
              INTO wa_contents-line.
  APPEND wa_contents TO gt_contents.
  CLEAR : wa_contents.

  " Fiscal Year Header Row
  CONCATENATE '<tr><td colspan="5" style="background-color:#E0E0E0; padding-left:40px; text-align:left;">Fiscal Year: ' <group>-GJAHR '</td></tr>'
              INTO wa_contents-line.
  APPEND wa_contents TO gt_contents.
  CLEAR : wa_contents.

  " Line Item Sub-Header Row
  CONCATENATE '<tr>'
              '<th style="padding-left:60px; text-align:left;">Line Number</th>'
              '<th style="text-align:left;">Material</th>'
              '<th style="text-align:left;">Storage Location</th>'
              '<th style="text-align:left;">Batch</th>'
              '<th style="text-align:left;">Status</th>'
              '</tr>'
              INTO wa_contents-line.
  APPEND wa_contents TO gt_contents.
  CLEAR : wa_contents.

  " Loop over the members of the current group to display line items
  LOOP AT GROUP <group> ASSIGNING FIELD-SYMBOL(<line_item>).
    CONCATENATE '<tr>'
                '<td style="padding-left:60px; text-align:left;">' <line_item>-ZEILI '</td>'
                '<td style="text-align:left;">' <line_item>-MATNR '</td>'
                '<td style="text-align:left;">' <line_item>-LGORT '</td>'
                '<td style="text-align:left;">' <line_item>-CHARG '</td>'
                '<td style="text-align:left;">' <line_item>-ZZSTATUS '</td>'
                '</tr>'
                INTO wa_contents-line.
    APPEND wa_contents TO gt_contents.
    CLEAR : wa_contents.
  ENDLOOP.

  " Read the pre-calculated overall status for the current document group
  READ TABLE lt_doc_status INTO DATA(ls_doc_status)
    WITH KEY iblnr = <group>-IBLNR
             gjahr = <group>-GJAHR.

  " Add a final row for the overall status of the document
  IF sy-subrc = 0.
    CONCATENATE '<tr><td colspan="5" style="background-color:#D3D3D3; font-weight:bold; padding-left:20px; text-align:right;">Overall Status: ' ls_doc_status-overall_status '</td></tr>'
                INTO wa_contents-line.
    APPEND wa_contents TO gt_contents.
    CLEAR : wa_contents.
  ENDIF.
ENDLOOP.

wa_contents-line = '</table><br>'.
APPEND wa_contents TO gt_contents.
CLEAR : wa_contents.

CLEAR text3.
CONCATENATE 'Dear Sir/Madam,' '<br>' INTO text3 SEPARATED BY space.
CONCATENATE '<p style="font-family:Calibri;font-size:15;">' text3 INTO wa_contents-line.
APPEND wa_contents TO gt_contents.CLEAR : wa_contents.
wa_contents-line = '<br>'.
APPEND wa_contents TO gt_contents.
CLEAR : wa_contents.
CONCATENATE 'We are pleased to place our order on you for the supply of ' lv_eknam 'as per the specifications, prices, terms and conditions as mentioned in the copy of the Purchase Order bearing Number' ls_header-ebeln 'dated' lv_bedat 'enclosed herewith.<br>' INTO wa_contents-line SEPARATED BY space.
APPEND wa_contents TO gt_contents.
CLEAR : wa_contents.
wa_contents-line = '<br>'.
APPEND wa_contents TO gt_contents.
CLEAR : wa_contents.
wa_contents-line = 'We are quite hopeful that you will keep high quality standards in supplying goods to us. We look forward to a long-term business relationship with you.<br>'.
APPEND wa_contents TO gt_contents.CLEAR : wa_contents.
wa_contents-line = '<br>'.
APPEND wa_contents TO gt_contents.
CLEAR : wa_contents.
wa_contents-line = 'Pleae feel free to contact us on below mentioned details for any clarification that you might have in this regard.<br>'.
APPEND wa_contents TO gt_contents.CLEAR : wa_contents.
wa_contents-line = '<br>'.
APPEND wa_contents TO gt_contents.
CLEAR : wa_contents.
CONCATENATE lv_ini_name '<br>' INTO wa_contents-line.
APPEND wa_contents TO gt_contents.CLEAR : wa_contents.
wa_contents-line = 'Thanking You<br>Commercial Department<br>Imtiaz Stores<br>'.
APPEND wa_contents TO gt_contents.CLEAR : wa_contents.
wa_contents-line = '<br>'.
APPEND wa_contents TO gt_contents.
CLEAR : wa_contents.
*Subject --> Start
CLEAR : gv_sub.
CONCATENATE 'Imtiaz Purchase Order @' ls_header-ebeln INTO gv_sub SEPARATED BY space.
*Subject --> End
TRY.
" -------- create persistent send request ------------------------
go_send_request = cl_bcs=>create_persistent( ).
" -------- create and set document -------------------------------
" create document from internal table with text
lv_email_sub = gv_sub.
go_document = cl_document_bcs=>create_document(
i_type = 'HTM'
i_text = gt_contents
" i_length = '12'
i_subject = lv_email_sub ).
"set subject
CALL METHOD go_send_request->set_message_subject
EXPORTING
ip_subject = gv_sub.
CONCATENATE 'Imtiaz-Purchase-Order-' ls_header-ebeln '-' lv_bedat INTO gv_att_name.
CONDENSE gv_att_name.
IF NOT gi_content_hex IS INITIAL.
go_document->add_attachment(
i_attachment_type = 'PDF'
i_attachment_subject = gv_att_name "gv_title "attachment subj
i_attachment_size = gv_len
i_att_content_hex = gi_content_hex ).
ENDIF.
CALL METHOD go_send_request->set_document( go_document ).
sender1 = cl_cam_address_bcs=>create_internet_address( 'noreply@imtiaz.com.pk' ).
CALL METHOD go_send_request->set_sender
EXPORTING
i_sender = sender1.
"Set Receipent
LOOP AT lt_email.
go_recipient = cl_cam_address_bcs=>create_internet_address( lt_email-smtp_addr ).
" add recipient with its respective attributes to send request
CALL METHOD go_send_request->add_recipient
EXPORTING
i_recipient = go_recipient
i_express = 'X'.
ENDLOOP.
CALL METHOD go_send_request->send_request->set_link_to_outbox( 'X' ).
CALL METHOD go_send_request->set_send_immediately
EXPORTING
i_send_immediately = 'X'.
CALL METHOD go_send_request->send(
EXPORTING
i_with_error_screen = 'X'
RECEIVING
result = gv_sent_to_all ).
IF gv_sent_to_all = 'X'.
MESSAGE s000(8i) WITH 'Email send successfully'.
ELSEIF gv_sent_to_all IS INITIAL.
MESSAGE s000(8i) WITH 'Email not send'.
ENDIF.
COMMIT WORK.
CATCH cx_bcs INTO go_bcs_exception.
ENDTRY.
