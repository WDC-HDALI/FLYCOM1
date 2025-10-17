page 50058 "WDC Link Return payments"
{
    //********************Documentation ***************************
    //WDC01  HD  07/02/2025  Create the current object


    CaptionML = ENU = 'Link Return payments', FRA = 'Lettrage solde retour';
    SourceTableView = sorting("Line No.", "Order No.") where("Piece No." = filter(<> ''),
                                                             "Payment Type" = filter(7 | 8));
    PageType = ListPart;
    SourceTable = "WDC Payments Ticket";
    UsageCategory = Tasks;
    RefreshOnActivate = true;
    ApplicationArea = All;
    Editable = false;
    DeleteAllowed = false;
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
                    CaptionML = FRA = 'N° Ticket lettré', ENU = 'Linked Ticket No.';
                    DrillDown = false;
                }
                field("Payment Type"; Rec."Payment Type")
                {
                    ApplicationArea = all;
                }
                field("Paiement Amount"; Rec.Amount)
                {
                    ApplicationArea = all;
                }
                field("RS Amount"; Rec."RS Amount")
                {
                    ApplicationArea = all;
                }
            }

        }

    }

}
