page 50010 "WDC Sales Ticket List Dash"
{
    //**************Documentation *************
    //WDC01 HD 27/06/2024  Comment Code Current connected user
    //WDC02 CHG 06/11/2024 Add new Filter

    ApplicationArea = basic;
    CaptionML = ENG = 'Sales Ticket List', FRA = 'Liste Ticket Vente';
    PageType = ListPart;
    SourceTable = "Sales Header";
    ShowFilter = false;
    Editable = false;
    refreshonactivate = true;
    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Ticket No."; rec."No.")
                {
                    ApplicationArea = All;


                }
                field("Ticket Date "; rec."Order Date")
                {
                    CaptionML = FRA = 'Date ticket';
                    ApplicationArea = All;
                }
                field("Cutomer No."; rec."Sell-to Customer No.")
                {
                    CaptionML = ENG = 'Customer No.', FRA = 'N° client';
                    ApplicationArea = All;

                }
                field("Cutomer Name "; rec."Sell-to Customer Name")
                {
                    CaptionML = ENG = 'Customer Name', FRA = 'Nom client';
                    ApplicationArea = All;
                }
                field("Cashier"; Rec.Cashier)
                {
                    ApplicationArea = All;
                }
                field("Location Code"; Rec."Location Code")
                {
                    ApplicationArea = All;
                }
                field("Total Amount TTC"; Rec."Total Amount TTC")
                {
                    ApplicationArea = All;
                }

                field("Ticket Amount"; Rec."Ticket Amount")
                {
                    ApplicationArea = All;
                    StyleExpr = StyleTxt;
                }

                field("Customer Casch Amount"; rec."Customer Casch Amount")
                {
                    ApplicationArea = All;
                }


            }

        }

    }

    // trigger OnAfterGetRecord()
    // var
    //     lSalesSetup: record "Sales & Receivables Setup";
    //     lSalespersonPurch: record "Salesperson/Purchaser";
    // begin
    //     lSalespersonPurch.RESET;
    //     lSalespersonPurch.SetRange("Current Connected User", UserId);
    //     If lSalespersonPurch.FindFirst() Then
    //         if lSalespersonPurch.Admin = false then
    //             Rec.SetRange(Cashier, lSalespersonPurch.Code);
    //     // rec.setrange("Posting Date", WorkDate());//WDC02 
    //     StyleTxt := Color();


    // end;



    procedure Color(): text[30]
    begin
        if rec."Ticket Amount" > 0 then
            exit('unfavorable');
    end;


    var
        StyleTxt: Text;



}
