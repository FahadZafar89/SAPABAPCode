REPORT z_document_status_logic_74.

*&---------------------------------------------------------------------*
*& This program demonstrates the modern ABAP 7.4 syntax for determining
*& the overall approval status of a document.
*& The logic uses `LOOP AT ... GROUP BY` which is the modern, recommended
*& replacement for traditional `SORT` and `AT END OF` control-break logic.
*&---------------------------------------------------------------------*

* --- 1. Data Type and Table Definitions ---

TYPES:
  " This structure represents a single line item in your YISEG table.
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
* With modern syntax, many declarations can be done inline.
* We declare the main tables here for clarity.
DATA lt_yiseg      TYPE tt_yiseg_lines.
DATA lt_doc_status TYPE tt_document_status.

* --- 3. Populate Sample Data ---
* Using a constructor expression (`VALUE #`) for modern data population.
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

* --- 4. Core Logic: Process Line Items with GROUP BY ---
* The `LOOP AT ... GROUP BY` statement replaces the need for `SORT` and `AT END OF`.
* The system handles the grouping internally and is often more performant.
LOOP AT lt_yiseg INTO DATA(ls_yiseg_line)
  GROUP BY ( iblnr = ls_yiseg_line-iblnr, gjahr = ls_yiseg_line-gjahr )
  ASCENDING
  ASSIGNING FIELD-SYMBOL(<fs_group>).

  " Initialize counters for each group using inline declarations.
  DATA(lv_total_lines)    = 0.
  DATA(lv_approved_lines) = 0.
  DATA(lv_rejected_lines) = 0.

  " Loop over the members of the current group to count statuses.
  LOOP AT GROUP <fs_group> ASSIGNING FIELD-SYMBOL(<fs_line>).
    lv_total_lines += 1. " Increment total lines for the group
    CASE <fs_line>-zzstatus.
      WHEN 'Approved'.
        lv_approved_lines += 1.
      WHEN 'Rejected'.
        lv_rejected_lines += 1.
    ENDCASE.
  ENDLOOP.

  " Determine the overall status for the group using a COND constructor.
  DATA(lv_overall_status) =
    COND string(
      WHEN lv_approved_lines = lv_total_lines THEN 'Fully Approved'
      WHEN lv_rejected_lines = lv_total_lines THEN 'Fully Rejected'
      WHEN lv_approved_lines > 0              THEN 'Partially Approved'
      WHEN lv_rejected_lines > 0              THEN 'Partially Rejected'
      ELSE                                         'Pending'
    ).

  " Append the result for the group to the final table.
  " We use the key from the group (<fs_group>) to identify the document.
  APPEND VALUE #(
    iblnr          = <fs_group>-iblnr
    gjahr          = <fs_group>-gjahr
    overall_status = lv_overall_status
  ) TO lt_doc_status.

ENDLOOP.

* --- 5. Display the Results ---
* `cl_demo_output` is a standard class for displaying formatted output,
* which is more convenient than the traditional `WRITE` statement.
cl_demo_output=>display( lt_doc_status ).
