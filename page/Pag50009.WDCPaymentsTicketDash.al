page 50009 "WDC Payments Ticket Dash"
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
                    Editable = false;
                    CaptionML = FRA = 'N° Ticket', ENU = 'Ticket No.';
                    ApplicationArea = all;
                }
                field("Payment Type"; Rec."Payment Type")
                {
                    ApplicationArea = all;
                }
                field("Location Code"; Rec."Location Code")
                {
                    ApplicationArea = all;
                }
                field("Type Line"; Rec."Line Type")
                {
                    ApplicationArea = all;
                }


                field("Paiement Amount"; Rec."Amount")
                {
                    ApplicationArea = all;

                }
                field("Amount"; Rec."Sign Amount")
                {
                    ApplicationArea = all;

                }
                field("sell-to customerNo."; Rec."Sell-to Customer No.")
                {
                    ApplicationArea = all;
                }
                field("bank code"; Rec."Bank code")
                {
                    ApplicationArea = all;
                }
                field("bank Name"; Rec."Bank Name")
                {
                    ApplicationArea = all;
                    Editable = false;
                }
                field("Due Date"; Rec."Due Date")
                {
                    ApplicationArea = all;
                }


            }

        }


    }

}
