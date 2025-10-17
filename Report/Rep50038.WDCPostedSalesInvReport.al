report 50038 "WDC Posted Sales Inv Report"
{
    ApplicationArea = All;
    CaptionML = ENU = 'Posted Sales Invoices Report', FRA = 'État factures ventes enregistrées';
    DefaultLayout = RDLC;
    RDLCLayout = './.vscode/src/Report/RDLC/PostedSalesInvReport.rdl';
    UsageCategory = ReportsAndAnalysis;
    dataset
    {
        dataitem(SalesInvoiceHeader; "Sales Invoice Header")
        {
            CalcFields = Amount;
            column(Posting_Date; "Posting Date")
            { }
            column(No_; "No.")
            { }
            column(Sell_to_Customer_No_; "Sell-to Customer No.")
            { }
            column(Sell_to_Customer_Name; "Sell-to Customer Name")
            { }
            column(Amount; Amount)
            { }
            column(Base19; Base19)
            { }
            column(TVA19; TVA19)
            { }
            column(Base7; Base7)
            { }
            column(TVA7; TVA7)
            { }
            column(TotalTax; TotalTax)
            { }
            column(TTC; TTC)
            { }
            column(Stamp_Amount; "Stamp Amount")
            { }
            trigger OnAfterGetRecord()
            var
                SalesInvoiceLine: Record "Sales Invoice Line";
            begin
                Base19 := 0;
                Base7 := 0;
                TVA19 := 0;
                TVA7 := 0;
                TotalTax := 0;
                TTC := 0;
                SalesInvoiceLine.Reset();
                SalesInvoiceLine.SetRange("Document No.", SalesInvoiceHeader."No.");
                if SalesInvoiceLine.FindSet() then begin
                    repeat
                        if SalesInvoiceLine."VAT %" = 19 then
                            TVA19 += SalesInvoiceLine."Amount Including VAT" - SalesInvoiceLine.Amount;
                        if SalesInvoiceLine."VAT %" = 7 then
                            TVA7 += SalesInvoiceLine."Amount Including VAT" - SalesInvoiceLine.Amount;
                    until (SalesInvoiceLine.Next() = 0);
                    Base19 := (TVA19 * 100) / 19;
                    Base7 := (TVA7 * 100) / 7;
                    TotalTax := TVA19 + TVA7;
                    TTC := SalesInvoiceHeader.Amount + TotalTax + SalesInvoiceHeader."Stamp Amount";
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
                group(GroupName)
                {
                }
            }
        }

    }
    var
        Base19: Decimal;
        Base7: Decimal;
        TVA19: Decimal;
        TVA7: Decimal;
        TotalTax: Decimal;
        TTC: Decimal;
}
