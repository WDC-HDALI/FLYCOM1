page 50017 "WDC Credit Amount Dash"
{
    ApplicationArea = basic;
    CaptionML = ENU = 'Credit Amount', FRA = 'Montant Crédit';
    PageType = ListPart;
    SourceTable = "WDC Payments Ticket";
    RefreshOnActivate = true;
    Editable = false;
    ShowFilter = false;
    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Order No."; Rec."Order No.")
                {
                    Editable = false;
                    CaptionML = FRA = 'N° Ticket', ENU = 'Ticket No.';
                    ApplicationArea = all;
                }
                field("Sell-to Customer No."; Rec."Sell-to Customer No.")
                {
                    ApplicationArea = all;
                }
                field("Line Type"; Rec."Line Type")
                {
                    ApplicationArea = all;
                }
                field("Payment Type"; Rec."Payment Type")
                {
                    ApplicationArea = all;
                }
                field("Sign Amount"; Rec."Sign Amount")
                {
                    ApplicationArea = all;
                    CaptionML = FRA = 'Montant', ENU = 'Amount';
                }

            }

        }


    }
}
