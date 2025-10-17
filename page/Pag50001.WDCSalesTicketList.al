page 50001 "WDC Sales Ticket List"
{

    //*****************DOcumentation ***************
    //WDC01 CHG 13/05/2024 Check the ticket amount if the ticket amount >0 we colored with red color
    //WDC02 HD  02/07/2024 Add Pop-up Login in open page if connected Current user is empty.
    //WDC03 SH  11/07/2024 ADD FILTER "Posting Date"= WorkDate()
    //WDC04 CHG 17/07/2024 Filter List Ticket according to store manager  

    ApplicationArea = All;
    CaptionML = ENG = 'Sales Ticket', FRA = 'Tickets de vente';
    PageType = List;
    RefreshOnActivate = true;
    UsageCategory = Lists;
    SourceTable = "Sales Header";
    SourceTableView = order(descending) where("Document Type" = filter(Order),  //WDC.SH 11/07/2024 order(descending)
                             "Ticket Type" = filter("WDC Ticket Type"::"Cash Ticket")
                             );
    CardPageId = "WDC Sales Ticket Card";
    // Editable = false;
    layout
    {
        area(content)
        {

            group(searchgroup)
            {
                CaptionML = ENU = 'Filters', FRA = 'Filtres';

                field(CustomerNameFilter; CustomerNameFilter)
                {
                    CaptionML = ENU = 'Customer Name', FRA = 'Nom client';
                    Editable = true;
                    ApplicationArea = all;
                    trigger OnValidate()
                    begin
                        Window.Open('Filtre en cours..');
                        CurrentPageFilter();
                        Window.Close();
                    end;
                }

            }
            repeater(General)
            {
                Editable = false;
                field("Ticket No."; rec."No.")
                {
                    CaptionML = ENU = 'Ticket No.', FRA = 'N° Ticket';
                    ApplicationArea = All;
                }
                field("Ticket Date "; rec."Order Date")
                {
                    CaptionML = ENU = 'Ticket Date', FRA = 'Date ticket';
                    ApplicationArea = All;
                }
                field("Ticket Time "; rec."Ticket Time")
                {
                    CaptionML = ENU = 'Ticket Time', FRA = 'Heure ticket';
                    ApplicationArea = All;
                    Editable = false;
                }

                field("Cutomer No."; rec."Sell-to Customer No.")
                {
                    CaptionML = ENU = 'Customer No.', FRA = 'N° Client';
                    ApplicationArea = All;

                }
                field("Cutomer Name"; rec."Sell-to Customer Name")
                {
                    CaptionML = ENU = 'Customer Name', FRA = 'Nom client';
                    ApplicationArea = All;
                }
                field("Cashier"; rec."Cashier")
                {
                    ApplicationArea = All;
                }
                field(Salesperson; Rec.Salesperson)
                {
                    ApplicationArea = All;
                }
                // field("Customer Casch Amount"; rec."Customer Casch Amount")
                // {
                //     ApplicationArea = All;
                // }
                field("Total Amount TTC"; Rec."Total Amount TTC")
                {
                    ApplicationArea = All;
                }
                field("Ticket Amount"; Rec."Ticket Amount")
                {
                    ApplicationArea = All;
                    StyleExpr = StyleTxt;//WDC01
                }
                field(Status; rec.Status)
                {
                    ApplicationArea = All;
                    StyleExpr = StyleTxt2;
                }
                field("Location Code"; Rec."Location Code")
                {
                    ApplicationArea = All;
                }

                field(Recovery; Rec.Recovery)
                {
                    ApplicationArea = All;
                }
                //<<WDC.IM CMT BY HD18/092025 : Avoid slow ticket List
                // field(Invoiced; Rec.Invoiced)
                // {
                //     ApplicationArea = All;
                // }
                //>>WDC.IM
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        lSalespersonPurch: record "Salesperson/Purchaser";
        lUserSetup: Record "User Setup";
        lSalesLine: Record "Sales Line";
    Begin
        lUserSetup.get(UserId);
        lSalespersonPurch.RESET;
        lSalespersonPurch.SetRange("Current Connected User", UserId);
        If lSalespersonPurch.FindSet() Then begin
            if (lSalespersonPurch."Store Manager" = false) and (lSalespersonPurch."Super Admin" = false) then begin
                Rec.SetFilter("Location Code", lSalespersonPurch."Default Location Code");
                rec.SetFilter("Order date", '%1', WorkDate());
            end else if (lSalespersonPurch."Store Manager") and (lSalespersonPurch."Super Admin" = false) then
                    Rec.SetFilter("Location Code", lSalespersonPurch."Default Location Code");
        end else if (lUserSetup."Is Accounter" = false) then begin
            if lSalespersonPurch."Current Connected User" = '' then
                Page.RunModal(50007);
        end;
        StyleTxt := Color();
        StyleTxt2 := releasecolor();
        //<<WDC.IM CMT BY HD18/092025 : Avoid slow ticket List
        // lSalesLine.Reset();
        // lSalesLine.SetRange("Document Type", Rec."Document Type");
        // lSalesLine.SetRange("Document No.", Rec."No.");
        // lSalesLine.CalcFields("Posted Invoiced Qty");
        // lSalesLine.SetFilter("Posted Invoiced Qty", '<>%1', 0);
        // if lSalesLine.FindSet() then begin
        //     Rec.Invoiced := true;
        // end;
        //>>WDC.IM
    end;

    trigger OnOpenPage()
    var
        lSalespersonPurch: record "Salesperson/Purchaser";
        lUserSetup: Record "User Setup";
    Begin
        lUserSetup.Get(UserId);
        lSalespersonPurch.RESET;
        lSalespersonPurch.SetRange("Current Connected User", UserId);
        If lSalespersonPurch.FindSet() Then begin
            if (lSalespersonPurch."Store Manager" = false) and (lSalespersonPurch."Super Admin" = false) then begin
                Rec.SetFilter("Location Code", lSalespersonPurch."Default Location Code");
            end else if (lSalespersonPurch."Store Manager") and (lSalespersonPurch."Super Admin" = false) then
                    Rec.SetFilter("Location Code", lSalespersonPurch."Default Location Code");
        end else if (lUserSetup."Is Accounter" = false) then begin
            if lSalespersonPurch."Current Connected User" = '' then
                Page.RunModal(50007);
        end;
        StyleTxt := Color();
        StyleTxt2 := releasecolor()
    end;

    //<<WDC01
    procedure Color(): text[30]
    begin
        if rec."Ticket Amount" > 0 then
            exit('unfavorable');

    end;

    procedure releasecolor(): Text[30]
    begin
        if rec.Status = rec.Status::Released then
            exit('favorable');

    end;
    //>>WDC01
    local procedure CurrentPageFilter()
    begin
        Rec.SetFilter(Rec."Sell-to Customer Name", CustomerNameFilter);
        CurrPage.Update(false);
    end;

    var
        CustomerNameFilter: text[100];
        Window: Dialog;
        StyleTxt: Text;
        StyleTxt2: Text;

}
