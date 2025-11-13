REPORT z_document_status_logic.

*&---------------------------------------------------------------------*
*& This program demonstrates how to determine the overall approval status
*& of a document based on the status of its individual line items.
*& The logic uses control-break processing (`AT END OF`) on an internal table.
*&---------------------------------------------------------------------*

* --- 1. Data Type and Table Definitions ---

TYPES:
  " This structure represents a single line item in your YISEG table.
  " We only include the key fields and the status for this example.
  BEGIN OF ty_yiseg_line,
    iblnr    TYPE mblnr, " Physical Inventory Document
    gjahr    TYPE mjahr, " Fiscal Year
    zeili    TYPE zeile, " Line Item Number
    zzstatus TYPE char20, " Status of the line item
  END OF ty_yiseg_line,

  " This is the internal table for your line items.
  tt_yiseg_lines TYPE STANDARD TABLE OF ty_yiseg_line WITH KEY iblnr gjahr.

  " This structure will hold the final result for each document.
  BEGIN OF ty_document_status,
    iblnr          TYPE mblnr,
    gjahr          TYPE mjahr,
    overall_status TYPE char20,
  END OF ty_document_status,

  " This table will store the final results.
  tt_document_status TYPE STANDARD TABLE OF ty_document_status.

* --- 2. Data Declarations ---

DATA:
  " The main internal table holding all line item data.
  lt_yiseg TYPE tt_yiseg_lines,
  " The table to store the calculated overall status for each document.
  lt_doc_status TYPE tt_document_status,
  " Work areas for looping through the tables.
  ls_yiseg      TYPE ty_yiseg_line,
  ls_doc_status TYPE ty_document_status,
  " Counters for the control-break logic.
  lv_total_lines    TYPE i,
  lv_approved_lines TYPE i,
  lv_rejected_lines TYPE i.

* --- 3. Populate Sample Data ---
* In your program, this table would be filled from a database select.
* Here, we create sample data to demonstrate all scenarios.

lt_yiseg = VALUE #(
  " Scenario 1: Document 4700000001 - Fully Approved
  ( iblnr = '4700000001' gjahr = '2025' zeili = '001' zzstatus = 'Approved' )
  ( iblnr = '4700000001' gjahr = '2025' zeili = '002' zzstatus = 'Approved' )
  ( iblnr = '4700000001' gjahr = '2025' zeili = '003' zzstatus = 'Approved' )

  " Scenario 2: Document 4700000002 - Partially Approved
  ( iblnr = '4700000002' gjahr = '2025' zeili = '001' zzstatus = 'Approved' )
  ( iblnr = '4700000002' gjahr = '2025' zeili = '002' zzstatus = 'Rejected' )
  ( iblnr = '4700000002' gjahr = '2025' zeili = '003' zzstatus = 'Approved' )

  " Scenario 3: Document 4700000003 - Fully Rejected
  ( iblnr = '4700000003' gjahr = '2025' zeili = '001' zzstatus = 'Rejected' )
  ( iblnr = '4700000003' gjahr = '2025' zeili = '002' zzstatus = 'Rejected' )

  " Scenario 4: Document 4700000004 - Partially Rejected (no approvals)
  ( iblnr = '4700000004' gjahr = '2025' zeili = '001' zzstatus = 'Pending' )
  ( iblnr = '4700000004' gjahr = '2025' zeili = '002' zzstatus = 'Rejected' )
  ( iblnr = '4700000004' gjahr = '2025' zeili = '003' zzstatus = 'Pending' )
).

* --- 4. Sort the Data ---
* Sorting is ESSENTIAL for control-break processing to work correctly.
* The fields you sort by (`iblnr`, `gjahr`) define the group level.
SORT lt_yiseg BY iblnr gjahr.

* --- 5. Core Logic: Process Line Items ---
* We loop through each line item and perform calculations at the end of each document group.
LOOP AT lt_yiseg INTO ls_yiseg.

  " For each line, increment the appropriate counters.
  lv_total_lines = lv_total_lines + 1.
  IF ls_yiseg-zzstatus = 'Approved'.
    lv_approved_lines = lv_approved_lines + 1.
  ELSEIF ls_yiseg-zzstatus = 'Rejected'.
    lv_rejected_lines = lv_rejected_lines + 1.
  ENDIF.

  " AT END OF... executes when the last line of a group is processed.
  " 'gjahr' is the last field in our sort key, so we use that.
  AT END OF gjahr.
    " At this point, we have counted all lines for the document ls_yiseg-iblnr.
    " Now we can determine the overall status.

    " Set the key fields for our result table.
    ls_doc_status-iblnr = ls_yiseg-iblnr.
    ls_doc_status-gjahr = ls_yiseg-gjahr.

    " Determine the overall status based on the counts.
    IF lv_approved_lines = lv_total_lines.
      ls_doc_status-overall_status = 'Fully Approved'.
    ELSEIF lv_rejected_lines = lv_total_lines.
      ls_doc_status-overall_status = 'Fully Rejected'.
    ELSEIF lv_approved_lines > 0.
      ls_doc_status-overall_status = 'Partially Approved'.
    ELSEIF lv_rejected_lines > 0.
      ls_doc_status-overall_status = 'Partially Rejected'.
    ELSE.
      ls_doc_status-overall_status = 'Pending'. " Or any other default status
    ENDIF.

    " Add the result for this document to our final table.
    APPEND ls_doc_status TO lt_doc_status.

    " IMPORTANT: Clear the counters to be ready for the next document group.
    CLEAR: lv_total_lines, lv_approved_lines, lv_rejected_lines, ls_doc_status.
  ENDAT.
ENDLOOP.

* --- 6. Display the Results ---
* This section is for demonstration purposes to show you the output.
WRITE: / '--- Document Overall Status ---'.
ULINE.
LOOP AT lt_doc_status INTO ls_doc_status.
  WRITE: / ls_doc_status-iblnr, ls_doc_status-gjahr, ls_doc_status-overall_status.
ENDLOOP.

" In your program, you would now have the `lt_doc_status` table.
" You could loop through this table to find the overall status for a
" specific document when you are building your email.
