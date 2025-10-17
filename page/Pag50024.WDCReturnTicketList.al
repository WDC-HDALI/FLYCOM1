page 50024 "WDC Return Ticket List"
{

    //*****************DOcumentation ***************
    //WDC01  CHG  23/07/2024 Create this current object 

    ApplicationArea = All;
    CaptionML = ENG = 'Cash Register Return', FRA = 'Retour caisse';
    PageType = List;
    UsageCategory = Lists;
    QueryCategory = 'Return List';
    RefreshOnActivate = true;
    SourceTable = "Sales Header";
    SourceTableView = order(descending) where("Document Type" = filter("Return Order"),
                                              "Ticket Type" = filter("WDC Ticket Type"::"Cash Return")
                             );
    CardPageId = 50025;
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
                field("Cutomer No."; rec."Sell-to Customer No.")
                {
                    CaptionML = ENU = 'Customer No.', FRA = 'N° Client';
                    ApplicationArea = All;

                }
                field("Cashier"; rec."Cashier")
                {
                    ApplicationArea = All;
                }
                field("Customer Casch Amount"; rec."Customer Casch Amount")
                {
                    ApplicationArea = All;
                }
                field("Ticket Amount"; Rec."Ticket Amount")
                {
                    ApplicationArea = All;
                    StyleExpr = StyleTxt;
                }
                field("Location Code"; Rec."Location Code")
                {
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
                field("Cutomer Name"; rec."Sell-to Customer Name")
                {
                    CaptionML = ENU = 'Customer Name', FRA = 'Nom client';
                    ApplicationArea = All;
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = All;
                }

            }
        }
    }


    trigger OnOpenPage()

    var
        lSalespersonPurch: record "Salesperson/Purchaser";
    Begin
        lSalespersonPurch.RESET;
        lSalespersonPurch.SetRange("Current Connected User", UserId);
        If lSalespersonPurch.FindSet() Then begin
            if (lSalespersonPurch."Store Manager" = false) and (lSalespersonPurch."Super Admin" = false) then begin//WDC04
                Rec.SetFilter("Location Code", lSalespersonPurch."Default Location Code"); //WDC03
                rec.SetFilter("Order date", '%1', WorkDate());//WDC03
            end else if (lSalespersonPurch."Store Manager" = false) and (lSalespersonPurch."Super Admin" = false) then
                    Rec.SetFilter("Location Code", lSalespersonPurch."Default Location Code");//WDC04
        end else begin
            if lSalespersonPurch."Current Connected User" = '' then
                Page.RunModal(50007);//WDC02
        end;
        StyleTxt := Color(); //WDC01
    end;


    trigger OnAfterGetRecord()
    var
        lSalespersonPurch: record "Salesperson/Purchaser";
    Begin
        lSalespersonPurch.RESET;
        lSalespersonPurch.SetRange("Current Connected User", UserId);
        If lSalespersonPurch.FindSet() Then begin
            if (lSalespersonPurch."Store Manager" = false) and (lSalespersonPurch."Super Admin" = false) then begin//WDC04
                Rec.SetFilter("Location Code", lSalespersonPurch."Default Location Code"); //WDC03
                rec.SetFilter("Order date", '%1', WorkDate());//WDC03
            end else if (lSalespersonPurch."Store Manager" = false) and (lSalespersonPurch."Super Admin" = false) then
                    Rec.SetFilter("Location Code", lSalespersonPurch."Default Location Code");//WDC04
        end else begin
            if lSalespersonPurch."Current Connected User" = '' then
                Page.RunModal(50007);//WDC02
        end;
        StyleTxt := Color(); //WDC01
    end;


    procedure Color(): text[30]
    begin
        if rec."Ticket Amount" > 0 then
            exit('unfavorable');
    end;

    var
        StyleTxt: Text;

}
