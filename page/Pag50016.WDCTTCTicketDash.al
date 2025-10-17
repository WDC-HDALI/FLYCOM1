page 50016 "WDC TTC Ticket Dash"
{
    ApplicationArea = basic;
    CaptionML = ENU = ' Payment Ticket', FRA = 'Ticket de paiment';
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
                    ApplicationArea = all;
                    Editable = false;
                    CaptionML = FRA = 'N° Ticket', ENU = 'Ticket No.';
                }
                field("Customer No."; Rec."Customer No.")
                {
                }

                field("Line Type"; Rec."Line Type")
                {
                    ApplicationArea = all;
                    Editable = false;
                }
                field("Posting Date"; Rec."Posting Date")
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
