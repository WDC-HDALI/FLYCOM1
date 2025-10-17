report 50026 "Rename Purchase Invoice"
{
    RDLCLayout = './.vscode/src/Report/RDLC/Update_Purch.rdlc';
    ApplicationArea = All;
    Caption = 'Rename Invoice Purch';
    UsageCategory = Lists;
    Permissions = TableData "G/L Entry" = rimd,
   TableData "VAT Entry" = rimd,
   TableData "Value Entry" = rimd,
   TableData "Purch. Inv. Line" = rimd,
   TableData "Cust. Ledger Entry" = rimd,
   TableData "Detailed Cust. Ledg. Entry" = rimd,
   TableData "Purch. Inv. Header" = rimd,
   tableData "Item Ledger Entry" = rimd;

    dataset
    {
        dataitem("Company Information"; 79)
        {
            column(CompanyName; "Company Information".Name)
            {
            }

            trigger OnAfterGetRecord()
            var
                lPurchaseInvoice: Record 122;
                lPurchaseInvoiceLine: Record 123;
                lGLEntries: Record 17;
                lVendorLedger: Record 25;
                lDetVendorLeg: Record 380;
                lVatEntry: Record 254;
                lValueEntrie: Record 5802;
                lItemLedgerEntr: Record 32;

            begin

                if (OldInvoiceNo = '') or (NewInvoiceNo = '') then
                    Error('Vous devez saisir le N° de la facture');
                lGLEntries.Reset();
                lGLEntries.SetRange("Document No.", OldInvoiceNo);
                if lGLEntries.FindSet() then
                    repeat
                        lGLEntries."Document No." := NewInvoiceNo;
                        //lGLEntries.Description := 'Facture ' + NewInvoiceNo;
                        lGLEntries.Modify();
                    until lGLEntries.Next() = 0;

                lVatEntry.Reset();
                lVatEntry.SetRange("Document No.", OldInvoiceNo);
                if lVatEntry.FindSet() then
                    lVatEntry.ModifyAll("Document No.", NewInvoiceNo);

                lValueEntrie.Reset();
                lValueEntrie.SetRange("Document No.", OldInvoiceNo);
                if lValueEntrie.FindSet() then
                    lValueEntrie.ModifyAll("Document No.", NewInvoiceNo);

                lDetVendorLeg.Reset();
                lDetVendorLeg.SetRange("Document No.", OldInvoiceNo);
                if lDetVendorLeg.FindSet() then
                    lDetVendorLeg.ModifyAll("Document No.", NewInvoiceNo);

                lVendorLedger.Reset();
                lVendorLedger.SetRange("Document No.", OldInvoiceNo);
                if lVendorLedger.FindSet() then
                    repeat
                        lVendorLedger."Document No." := NewInvoiceNo;
                        //lVendorLedger.Description := 'Facture ' + NewInvoiceNo;
                        lVendorLedger.Modify();
                    until lVendorLedger.Next() = 0;

                lItemLedgerEntr.Reset();
                lItemLedgerEntr.SetRange("Document No.", OldInvoiceNo);
                if lItemLedgerEntr.FindSet() then
                    repeat
                        lItemLedgerEntr."Document No." := NewInvoiceNo;
                    until lItemLedgerEntr.Next() = 0;
                lPurchaseInvoiceLine.Reset();
                lPurchaseInvoiceLine.SetRange("Document No.", OldInvoiceNo);
                if lPurchaseInvoiceLine.FindFirst() then
                    repeat
                        lPurchaseInvoiceLine.Rename(NewInvoiceNo, lPurchaseInvoiceLine."Line No.");
                    until lPurchaseInvoiceLine.Next() = 0;

                lPurchaseInvoice.Reset();
                lPurchaseInvoice.SetRange("No.", OldInvoiceNo);
                if lPurchaseInvoice.FindFirst() then begin
                    lPurchaseInvoice.Rename(NewInvoiceNo);
                end;
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Filter)
                {
                    field(OldInvoiceNo; OldInvoiceNo)
                    {
                        CaptionML = FRA = 'Ancien Document No.';
                        ApplicationArea = all;
                    }
                    field(NewInvoiceNo; NewInvoiceNo)
                    {
                        CaptionML = FRA = 'Nouvelle Dcoument No.';
                        ApplicationArea = all;
                    }
                }
            }
        }

    }
    var
        OldInvoiceNo: Code[20];
        NewInvoiceNo: Code[20];
}
