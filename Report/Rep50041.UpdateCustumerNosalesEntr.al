report 50041 "Update CustumerNo sales Entr."
{
    ProcessingOnly = true;
    ApplicationArea = All;
    Caption = 'Update CustumerNo sales Entries';
    UsageCategory = Administration;
    Permissions = TableData "G/L Entry" = rimd,
   TableData "VAT Entry" = rimd,
   TableData "Value Entry" = rimd,
   TableData "Cust. Ledger Entry" = rimd,
   TableData "Detailed Cust. Ledg. Entry" = rimd,
   TableData "Sales Invoice Header" = rimd,
   TableData "Sales Invoice Line" = rimd,
   TableData "Sales Cr.Memo Header" = rimd,
   TableData "Sales Cr.Memo Line" = rimd;

    dataset
    {
        dataitem("Sales Invoice Header"; "Sales Invoice Header")
        {

            trigger OnAfterGetRecord()
            var
                lsalesInvoice: Record 112;
                lsalesInvoiceLine: Record 113;
                lGLEntries: Record 17;
                lcustomerLedger: Record 21;
                lDetCustomerLeg: Record 379;
                lVatEntry: Record 254;
                lValueEntrie: Record 5802;
                lItemLedgerEntr: Record 32;
                lCustomer: Record Customer;

            begin

                if "Sales Invoice Header"."Sell-to Customer No." <> "Sales Invoice Header"."Bill-to Customer No." then begin

                    lGLEntries.Reset();
                    lGLEntries.SetRange("Document No.", "Sales Invoice Header"."No.");
                    if lGLEntries.FindSet() then
                        repeat
                            if lGLEntries."Source No." <> "Sales Invoice Header"."Sell-to Customer No." then begin
                                lGLEntries."Source No." := "Sales Invoice Header"."Sell-to Customer No.";
                                lGLEntries.Modify();
                            end;
                        until lGLEntries.Next() = 0;

                    lVatEntry.Reset();
                    lVatEntry.SetRange("Document No.", "Sales Invoice Header"."No.");
                    if lVatEntry.FindSet() then
                        repeat
                            if lVatEntry."Bill-to/Pay-to No." <> "Sales Invoice Header"."Sell-to Customer No." then begin
                                lVatEntry."Bill-to/Pay-to No." := "Sales Invoice Header"."Sell-to Customer No.";
                                lVatEntry.Modify();
                            end;
                        until lVatEntry.Next() = 0;

                    lValueEntrie.Reset();
                    lValueEntrie.SetRange("Document No.", "Sales Invoice Header"."No.");
                    if lValueEntrie.FindSet() then
                        repeat
                            if lValueEntrie."Source No." <> "Sales Invoice Header"."Sell-to Customer No." then begin
                                lValueEntrie."Source No." := "Sales Invoice Header"."Sell-to Customer No.";
                                lValueEntrie.Modify();
                            end;
                        until lValueEntrie.Next() = 0;

                    lDetCustomerLeg.Reset();
                    lDetCustomerLeg.SetRange("Document No.", "Sales Invoice Header"."No.");
                    if lDetCustomerLeg.FindSet() then
                        repeat
                            if lDetCustomerLeg."Customer No." <> "Sales Invoice Header"."Sell-to Customer No." then begin
                                lDetCustomerLeg."Customer No." := "Sales Invoice Header"."Sell-to Customer No.";
                                lDetCustomerLeg.Modify();
                            end;
                        until lDetCustomerLeg.Next() = 0;

                    lcustomerLedger.Reset();
                    lcustomerLedger.SetRange("Document No.", "Sales Invoice Header"."No.");
                    if lcustomerLedger.FindSet() then
                        repeat
                            if lcustomerLedger."Customer No." <> "Sales Invoice Header"."Sell-to Customer No." then begin
                                lcustomerLedger."Customer No." := "Sales Invoice Header"."Sell-to Customer No.";
                                lcustomerLedger.Modify();
                            end;
                        until lcustomerLedger.Next() = 0;

                    lsalesInvoiceLine.Reset();
                    lsalesInvoiceLine.SetRange("Document No.", "Sales Invoice Header"."No.");
                    if lsalesInvoiceLine.FindFirst() then
                        repeat
                            lsalesInvoiceLine."Bill-to Customer No." := "Sales Invoice Header"."Sell-to Customer No.";
                            lsalesInvoiceLine.Modify();
                        until lsalesInvoiceLine.Next() = 0;

                    lsalesInvoice.Reset();
                    lsalesInvoice.SetRange("No.", "Sales Invoice Header"."No.");
                    if lsalesInvoice.FindFirst() then begin
                        lsalesInvoice."Bill-to Customer No." := "Sales Invoice Header"."Sell-to Customer No.";
                        lsalesInvoice.Modify();
                    end;

                    if lCustomer.get("Sales Invoice Header"."Sell-to Customer No.") then begin
                        lCustomer."Bill-to Customer No. 3" := lCustomer."Bill-to Customer No.";
                        lCustomer.Modify();
                    end;

                end;
            end;
        }




        dataitem("Sales Cr.Memo Header"; "Sales Cr.Memo Header")
        {

            trigger OnAfterGetRecord()
            var
                lsalesCrMemo: Record 112;
                lsalesCrMemoLine: Record 113;
                lGLEntries: Record 17;
                lcustomerLedger: Record 21;
                lDetCustomerLeg: Record 379;
                lVatEntry: Record 254;
                lValueEntrie: Record 5802;
                lItemLedgerEntr: Record 32;
                lCustomer: Record Customer;

            begin

                if "Sales Cr.Memo Header"."Sell-to Customer No." <> "Sales Cr.Memo Header"."Bill-to Customer No." then begin

                    lGLEntries.Reset();
                    lGLEntries.SetRange("Document No.", "Sales Cr.Memo Header"."No.");
                    if lGLEntries.FindSet() then
                        repeat
                            if lGLEntries."Source No." <> "Sales Cr.Memo Header"."Sell-to Customer No." then begin
                                lGLEntries."Source No." := "Sales Cr.Memo Header"."Sell-to Customer No.";
                                lGLEntries.Modify();
                            end;
                        until lGLEntries.Next() = 0;

                    lVatEntry.Reset();
                    lVatEntry.SetRange("Document No.", "Sales Cr.Memo Header"."No.");
                    if lVatEntry.FindSet() then
                        repeat
                            if lVatEntry."Bill-to/Pay-to No." <> "Sales Cr.Memo Header"."Sell-to Customer No." then begin
                                lVatEntry."Bill-to/Pay-to No." := "Sales Cr.Memo Header"."Sell-to Customer No.";
                                lVatEntry.Modify();
                            end;
                        until lVatEntry.Next() = 0;

                    lValueEntrie.Reset();
                    lValueEntrie.SetRange("Document No.", "Sales Cr.Memo Header"."No.");
                    if lValueEntrie.FindSet() then
                        repeat
                            if lValueEntrie."Source No." <> "Sales Cr.Memo Header"."Sell-to Customer No." then begin
                                lValueEntrie."Source No." := "Sales Cr.Memo Header"."Sell-to Customer No.";
                                lValueEntrie.Modify();
                            end;
                        until lValueEntrie.Next() = 0;

                    lDetCustomerLeg.Reset();
                    lDetCustomerLeg.SetRange("Document No.", "Sales Cr.Memo Header"."No.");
                    if lDetCustomerLeg.FindSet() then
                        repeat
                            if lDetCustomerLeg."Customer No." <> "Sales Cr.Memo Header"."Sell-to Customer No." then begin
                                lDetCustomerLeg."Customer No." := "Sales Cr.Memo Header"."Sell-to Customer No.";
                                lDetCustomerLeg.Modify();
                            end;
                        until lDetCustomerLeg.Next() = 0;

                    lcustomerLedger.Reset();
                    lcustomerLedger.SetRange("Document No.", "Sales Cr.Memo Header"."No.");
                    if lcustomerLedger.FindSet() then
                        repeat
                            if lcustomerLedger."Customer No." <> "Sales Cr.Memo Header"."Sell-to Customer No." then begin
                                lcustomerLedger."Customer No." := "Sales Cr.Memo Header"."Sell-to Customer No.";
                                lcustomerLedger.Modify();
                            end;
                        until lcustomerLedger.Next() = 0;


                    lsalesCrMemoLine.Reset();
                    lsalesCrMemoLine.SetRange("Document No.", "Sales Cr.Memo Header"."No.");
                    if lsalesCrMemoLine.FindFirst() then
                        repeat
                            lsalesCrMemoLine."Bill-to Customer No." := "Sales Cr.Memo Header"."Sell-to Customer No.";
                            lsalesCrMemoLine.Modify();
                        until lsalesCrMemoLine.Next() = 0;

                    lsalesCrMemo.Reset();
                    lsalesCrMemo.SetRange("No.", "Sales Cr.Memo Header"."No.");
                    if lsalesCrMemo.FindFirst() then begin
                        lsalesCrMemo."Bill-to Customer No." := "Sales Cr.Memo Header"."Sell-to Customer No.";
                        lsalesCrMemo.Modify();
                    end;

                    if lCustomer.get("Sales Cr.Memo Header"."Sell-to Customer No.") then begin
                        lCustomer."Bill-to Customer No. 3" := lCustomer."Bill-to Customer No.";
                        lCustomer.Modify();
                    end;

                end;
            end;
        }
    }


    var
}
