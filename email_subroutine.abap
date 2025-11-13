*Build Email Body
wa_contents-line = '<HTML> <BODY>'.
APPEND wa_contents TO gt_contents.
CLEAR : wa_contents.

* Add the HTML table for checked items
DATA: lv_item_details TYPE string.

SORT YISEG BY WERKS IBLNR GJAHR.

wa_contents-line = '<p style="font-family:Calibri;font-size:15;">Please find below the list of items:</p>'.
APPEND wa_contents TO gt_contents.
CLEAR : wa_contents.

wa_contents-line = '<table style="font-family:calibri;font-size:15;margin:10px;" cellspacing="0" cellpadding="1" width="75%" border="1">'.
APPEND wa_contents TO gt_contents.
CLEAR : wa_contents.

* Loop at the internal table and add rows for checked items
LOOP AT YISEG WHERE CHECKBOX = 'X'.
  AT NEW WERKS.
    " Plant Header Row, spans 5 columns
    CONCATENATE '<tr><td colspan="5" style="background-color:#C0C0C0; font-weight:bold; padding:4px;">Plant: ' YISEG-WERKS '</td></tr>'
                INTO wa_contents-line.
    APPEND wa_contents TO gt_contents.
    CLEAR : wa_contents.
  ENDAT.

  AT NEW IBLNR.
    " Physical Inventory Document Header Row, spans 5 columns
    CONCATENATE '<tr><td colspan="5" style="background-color:#D3D3D3; font-weight:bold; padding-left:20px; text-align:left;">Physical Inv. Doc: ' YISEG-IBLNR '</td></tr>'
                INTO wa_contents-line.
    APPEND wa_contents TO gt_contents.
    CLEAR : wa_contents.
  ENDAT.

  AT NEW GJAHR.
    " Fiscal Year Header Row, spans 5 columns
    CONCATENATE '<tr><td colspan="5" style="background-color:#E0E0E0; padding-left:40px; text-align:left;">Fiscal Year: ' YISEG-GJAHR '</td></tr>'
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
  ENDAT.

  " Line Item Data Row
  CONCATENATE '<tr>'
              '<td style="padding-left:60px; text-align:left;">' YISEG-ZEILI '</td>'
              '<td style="text-align:left;">' YISEG-MATNR '</td>'
              '<td style="text-align:left;">' YISEG-LGORT '</td>'
              '<td style="text-align:left;">' YISEG-CHARG '</td>'
              '<td style="text-align:left;">' YISEG-ZZSTATUS '</td>'
              '</tr>'
              INTO wa_contents-line.
  APPEND wa_contents to gt_contents.
  CLEAR : wa_contents.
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
