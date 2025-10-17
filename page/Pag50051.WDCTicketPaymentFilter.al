page 50051 "WDC Ticket Payment Filter"
{
    //********************Documentation ***************************
    //WDC01 CHG 16/10/2024  Create this current object

    ApplicationArea = All;
    CaptionML = ENU = 'Tickets Payments', FRA = 'Paiments ticket ';
    PageType = List;
    SourceTable = "WDC Payments Ticket";
    RefreshOnActivate = true;
    Editable = false;


    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Payment Type"; Rec."Payment Type")
                {
                    ApplicationArea = all;
                }
                field("Line Type"; Rec."Line Type")
                {
                    ApplicationArea = all;
                }
                field("Sign Amount"; Rec."Sign Amount")
                {
                    ApplicationArea = all;
                }
                field("Paiement Amount"; Rec.Amount)
                {
                    ApplicationArea = all;
                }
                field("Piece No."; Rec."Piece No.")
                {
                    ShowMandatory = true;
                    ApplicationArea = all;
                    Editable = (Rec."Payment Type" = Rec."Payment Type"::CHEQUE) or (Rec."Payment Type" = Rec."Payment Type"::Draft) or (Rec."Payment Type" = Rec."Payment Type"::TPE);
                }
                field("Due Date"; Rec."Due Date")
                {
                    ShowMandatory = true;
                    ApplicationArea = all;
                    Editable = (Rec."Payment Type" = Rec."Payment Type"::CHEQUE) or (Rec."Payment Type" = Rec."Payment Type"::Draft) or (Rec."Payment Type" = Rec."Payment Type"::TPE);
                }
                field("sell-to customerNo."; Rec."Sell-to Customer No.")
                {
                    ShowMandatory = true;
                    ApplicationArea = all;
                    Editable = (Rec."Payment Type" = Rec."Payment Type"::CHEQUE) or (Rec."Payment Type" = Rec."Payment Type"::Draft) or (Rec."Payment Type" = Rec."Payment Type"::TPE);
                }
                field("bank code"; Rec."Bank code")
                {
                    ShowMandatory = true;
                    ApplicationArea = all;
                    Editable = (Rec."Payment Type" = Rec."Payment Type"::CHEQUE) or (Rec."Payment Type" = Rec."Payment Type"::Draft) or (Rec."Payment Type" = Rec."Payment Type"::TPE);
                }
                field("bank Name"; Rec."Bank Name")
                {
                    Editable = false;
                    ApplicationArea = all;
                }
                field("Order No."; Rec."Order No.")
                {
                    ApplicationArea = all;
                    Editable = false;
                    CaptionML = FRA = 'N° Ticket', ENU = 'Ticket No.';
                }

            }

        }

    }

    var
        IsEditable: Boolean;

}
