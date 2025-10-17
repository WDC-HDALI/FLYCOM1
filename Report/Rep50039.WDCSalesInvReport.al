report 50039 "WDC Sales Inv Report"
{
    ApplicationArea = All;
    CaptionML = ENU = 'Sales Invoices Report', FRA = 'État factures ventes';
    DefaultLayout = RDLC;
    RDLCLayout = './.vscode/src/Report/RDLC/SalesInvoiceReport.rdl';
    UsageCategory = ReportsAndAnalysis;
    dataset
    {
        dataitem(SalesHeader; "Sales Header")
        {
            DataItemTableView = where("Document Type" = filter('Invoice'));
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
                SalesLine: Record "Sales Line";
            begin
                Base19 := 0;
                Base7 := 0;
                TVA19 := 0;
                TVA7 := 0;
                TotalTax := 0;
                TTC := 0;
                SalesLine.Reset();
                SalesLine.SetRange("Document Type", SalesLine."Document Type"::Invoice);
                SalesLine.SetRange("Document No.", SalesHeader."No.");
                if SalesLine.FindSet() then begin
                    repeat
                        if SalesLine."VAT %" = 19 then
                            TVA19 += SalesLine."Amount Including VAT" - SalesLine.Amount;
                        if SalesLine."VAT %" = 7 then
                            TVA7 += SalesLine."Amount Including VAT" - SalesLine.Amount;
                    until (SalesLine.Next() = 0);
                    Base19 := (TVA19 * 100) / 19;
                    Base7 := (TVA7 * 100) / 7;
                    TotalTax := TVA19 + TVA7;
                    TTC := SalesHeader.Amount + TotalTax + SalesHeader."Stamp Amount";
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
