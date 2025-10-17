page 50049 "WDC Sales Ticket List Rec"
{

    //*****************DOcumentation ***************
    //WDC01 CHG 16/10/2024  Create this current object

    ApplicationArea = All;
    CaptionML = ENG = 'Sales Ticket', FRA = 'Ticket de vente';
    PageType = List;
    RefreshOnActivate = true;
    SourceTable = "Sales Header";
    SourceTableView = order(descending) where("Document Type" = filter(Order),  //WDC.SH 11/07/2024 order(descending)
                             "Ticket Type" = filter("WDC Ticket Type"::"Cash Ticket")
                             );
    CardPageId = 50050;
    Editable = false;
    layout
    {
        area(content)
        {
            repeater(General)
            {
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
                field("Total Amount TTC"; Rec."Total Amount TTC")
                {
                    ApplicationArea = All;
                    DrillDownPageID = "WDC Ticket Payment Filter";
                }
                field("Ticket Amount"; Rec."Ticket Amount")
                {
                    ApplicationArea = All;
                    StyleExpr = StyleTxt;//WDC01
                    DrillDownPageID = "WDC Ticket Payment Filter";
                }
                field("Customer Casch Amount"; rec."Customer Casch Amount")
                {
                    ApplicationArea = All;
                    DrillDownPageID = "WDC Ticket Payment Filter";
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


            }
        }
    }

    trigger OnAfterGetRecord()
    Var
        lSalespersonPurch: record "Salesperson/Purchaser";
        lUserSetup: Record "User Setup";
    Begin
        lUserSetup.Get(UserId);
        lSalespersonPurch.RESET;
        lSalespersonPurch.SetRange("Current Connected User", UserId);
        If lSalespersonPurch.FindSet() Then begin
            if (lSalespersonPurch."Store Manager" = false) and (lSalespersonPurch."Super Admin" = false) then begin//WDC04
                Rec.SetFilter("Location Code", lSalespersonPurch."Default Location Code"); //WDC03
            end else if (lSalespersonPurch."Store Manager") and (lSalespersonPurch."Super Admin" = false) then
                    Rec.SetFilter("Location Code", lSalespersonPurch."Default Location Code");//WDC04
        end else if (lUserSetup."Is Accounter" = false) then begin
            if lSalespersonPurch."Current Connected User" = '' then
                Page.RunModal(50007);//WDC02
            StyleTxt := Color(); //WDC01
            StyleTxt2 := releasecolor()


        end;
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
            if (lSalespersonPurch."Store Manager" = false) and (lSalespersonPurch."Super Admin" = false) then begin//WDC04
                Rec.SetFilter("Location Code", lSalespersonPurch."Default Location Code"); //WDC03
            end else if (lSalespersonPurch."Store Manager") and (lSalespersonPurch."Super Admin" = false) then
                    Rec.SetFilter("Location Code", lSalespersonPurch."Default Location Code");//WDC04
        end else if (lUserSetup."Is Accounter" = false) then begin
            if lSalespersonPurch."Current Connected User" = '' then
                Page.RunModal(50007);//WDC02
        end;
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
    var
        StyleTxt: Text;
        StyleTxt2: Text;

}
