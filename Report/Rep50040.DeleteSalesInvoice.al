report 50040 "Delete Sales Invoice"
{
    ProcessingOnly = true;
    ApplicationArea = All;
    Caption = 'Delete Sales Invoice';
    UsageCategory = Administration;
    Permissions = TableData "G/L Entry" = rimd,

   TableData "VAT Entry" = rimd,
   TableData "Value Entry" = rimd,
   TableData "Cust. Ledger Entry" = rimd,
   TableData "Detailed Cust. Ledg. Entry" = rimd,
   TableData "Sales Invoice Header" = rimd,
   TableData "Sales Invoice Line" = rimd,
   TableData "Item Ledger Entry" = rimd;

    dataset
    {
        dataitem("Company Information"; 79)
        {
            column(CompanyName; "Company Information".Name)
            {
            }

            trigger OnAfterGetRecord()
            var
                lSalesInvHeader: Record 114;
                lSalesInvoiceLines: Record 115;
                lGLEntries: Record 17;
                lcustomerLedger: Record 21;
                lDetCustomerLeg: Record 379;
                lVatEntry: Record 254;
                lValueEntrie: Record 5802;
                lItemLedgerEntr: Record 32;

            begin
                if confirm('Voulez-vous vriament supprimer l''avoir ' + InvoiceNo + '?') then begin
                    if (InvoiceNo = '') then
                        Error('Vous devez saisir le N° de l''avoir');
                    lGLEntries.Reset();
                    lGLEntries.SetRange("Document No.", InvoiceNo);
                    if lGLEntries.FindSet() then
                        repeat
                            lGLEntries.Delete();
                        until lGLEntries.Next() = 0;

                    lVatEntry.Reset();
                    lVatEntry.SetRange("Document No.", InvoiceNo);
                    if lVatEntry.FindSet() then
                        lVatEntry.DeleteAll();

                    lValueEntrie.Reset();
                    lValueEntrie.SetRange("Document No.", InvoiceNo);
                    if lValueEntrie.FindSet() then
                        lValueEntrie.DeleteAll();

                    lDetCustomerLeg.Reset();
                    lDetCustomerLeg.SetRange("Document No.", InvoiceNo);
                    if lDetCustomerLeg.FindSet() then
                        lDetCustomerLeg.DeleteAll();

                    lcustomerLedger.Reset();
                    lcustomerLedger.SetRange("Document No.", InvoiceNo);
                    if lcustomerLedger.FindSet() then
                        repeat
                            lcustomerLedger.Delete()
                        until lcustomerLedger.Next() = 0;

                    lItemLedgerEntr.Reset();
                    lItemLedgerEntr.SetRange("Document No.", InvoiceNo);
                    if lItemLedgerEntr.FindSet() then
                        lItemLedgerEntr.DeleteAll();

                    lSalesInvoiceLines.Reset();
                    lSalesInvoiceLines.SetRange("Document No.", InvoiceNo);
                    if lSalesInvoiceLines.FindFirst() then
                        repeat
                            lSalesInvoiceLines.Delete();
                        until lSalesInvoiceLines.Next() = 0;

                    lSalesInvHeader.Reset();
                    lSalesInvHeader.SetRange("No.", InvoiceNo);
                    if lSalesInvHeader.FindFirst() then begin
                        lSalesInvHeader.Delete();
                    end;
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
                    field(InvoiceNo; InvoiceNo)
                    {
                        CaptionML = FRA = 'N° facture';
                        TableRelation = "Sales Invoice Header";
                        ApplicationArea = all;
                    }
                }
            }
        }

    }
    var
        InvoiceNo: Code[20];
}
