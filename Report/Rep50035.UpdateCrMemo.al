report 50035 "Update Cr Memo"
{
    ProcessingOnly = true;
    ApplicationArea = All;
    Caption = 'Update CR Memo Date';
    UsageCategory = Lists;
    Permissions = TableData "G/L Entry" = rimd,
   TableData "VAT Entry" = rimd,
   TableData "Value Entry" = rimd,
   TableData "Sales Cr.Memo Line" = rimd,
   TableData "Cust. Ledger Entry" = rimd,
   TableData "Detailed Cust. Ledg. Entry" = rimd,
   TableData "Sales Cr.Memo Header" = rimd,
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
                lSalescrMemo: Record 114;
                lSalescrMemoLine: Record 115;
                lGLEntries: Record 17;
                lcustomerLedger: Record 21;
                lDetCustomerLeg: Record 379;
                lVatEntry: Record 254;
                lValueEntrie: Record 5802;
                lItemLedgerEntr: Record 32;

            begin
                if NewPostingDate = 0D then
                    Error('Vous devez saisir la date de l''avoir');
                if CRMemoNo = '' then
                    Error('Vous devez saisir le N° de l''avoir');
                lGLEntries.Reset();
                lGLEntries.SetRange("Document No.", CRMemoNo);
                if lGLEntries.FindSet() then
                    repeat
                        lGLEntries."Posting Date" := NewPostingDate;
                        lGLEntries.Modify();
                    until lGLEntries.Next() = 0;

                lVatEntry.Reset();
                lVatEntry.SetRange("Document No.", CRMemoNo);
                if lVatEntry.FindSet() then
                    repeat
                        lVatEntry."Posting Date" := NewPostingDate;
                        lVatEntry.Modify();
                    until lVatEntry.Next() = 0;

                lValueEntrie.Reset();
                lValueEntrie.SetRange("Document No.", CRMemoNo);
                if lValueEntrie.FindSet() then
                    repeat
                        lValueEntrie."Posting Date" := NewPostingDate;
                        lValueEntrie.Modify();
                    until lValueEntrie.Next() = 0;

                lDetCustomerLeg.Reset();
                lDetCustomerLeg.SetRange("Document No.", CRMemoNo);
                if lDetCustomerLeg.FindSet() then
                    repeat
                        lDetCustomerLeg."Posting Date" := NewPostingDate;
                        lDetCustomerLeg.Modify();
                    until lDetCustomerLeg.Next() = 0;

                lcustomerLedger.Reset();
                lcustomerLedger.SetRange("Document No.", CRMemoNo);
                if lcustomerLedger.FindSet() then
                    repeat
                        lcustomerLedger."Posting Date" := NewPostingDate;
                        lcustomerLedger.Modify();
                    until lcustomerLedger.Next() = 0;

                lItemLedgerEntr.Reset();
                lItemLedgerEntr.SetRange("Document No.", CRMemoNo);
                if lItemLedgerEntr.FindSet() then
                    repeat
                        lItemLedgerEntr."Posting Date" := NewPostingDate;
                        lItemLedgerEntr.Modify();
                    Until lItemLedgerEntr.Next() = 0;

                lSalescrMemoLine.Reset();
                lSalescrMemoLine.SetRange("Document No.", CRMemoNo);
                if lSalescrMemoLine.FindFirst() then
                    repeat
                        lSalescrMemoLine."Posting Date" := NewPostingDate;
                        lSalescrMemoLine.Modify();
                    until lSalescrMemoLine.Next() = 0;

                lSalescrMemo.Reset();
                lSalescrMemo.SetRange("No.", CRMemoNo);
                if lSalescrMemo.FindFirst() then begin
                    lSalescrMemo."Posting Date" := NewPostingDate;
                    lSalescrMemo.Modify();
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
                    field(CRMemoNo; CRMemoNo)
                    {
                        CaptionML = FRA = 'No. avoir';
                        ApplicationArea = all;
                    }
                    field(NewPostingDate; NewPostingDate)
                    {
                        CaptionML = FRA = 'Nouvelle Date';
                        ApplicationArea = all;
                    }
                }
            }
        }

    }
    var
        CRMemoNo: Code[20];
        NewPostingDate: Date;
}
