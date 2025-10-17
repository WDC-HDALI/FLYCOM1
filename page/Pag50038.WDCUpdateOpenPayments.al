page 50038 "WDC Update Open Payments"
{
    ApplicationArea = All;
    Caption = 'WDC Update Open Payments';
    PageType = List;
    SourceTable = "WDC Open Payments";
    UsageCategory = Administration;
    Editable = true;
    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = all;
                }
                field("Posting Date"; Rec."Posting Date")
                {
                    ApplicationArea = all;
                }
                field("Payment Type"; Rec."Payment Type")
                {
                    ApplicationArea = all;
                }
                field("Customer No."; Rec."Customer No.")
                {
                    ApplicationArea = all;
                }
                field("Customer Name"; Rec."Customer Name")
                {
                    ApplicationArea = all;
                }

                field("Piece No."; Rec."Piece No.")
                {
                    ApplicationArea = all;
                }
                field(Amount; Rec.Amount)
                {
                    ApplicationArea = all;
                }
                field("Linked Amount"; Rec."Linked Amount")
                {
                    ApplicationArea = all;
                }
                field("Remaining Amount"; Rec."Remaining Amount")
                {
                    ApplicationArea = all;
                    Editable = true;
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = all;
                    Editable = true;
                }
                field("Bank Name"; Rec."Bank Name")
                {
                    ApplicationArea = all;
                }
                field("Bank code"; Rec."Bank code")
                {
                }
                field(Cashier; Rec.Cashier)
                {
                    ApplicationArea = all;
                }
                field(Comments; Rec.Comments)
                {
                }
                field("Created By User ID"; Rec."Created By User ID")
                {
                    ApplicationArea = all;
                }
                field("Cust. Payment entry No."; Rec."Cust. Payment entry No.")
                {
                    ApplicationArea = all;
                }
                field("Due Date"; Rec."Due Date")
                {
                }
                field("Location Code"; Rec."Location Code")
                {
                    ApplicationArea = all;
                }


                field("Starting balance"; Rec."Starting balance")
                {
                    ApplicationArea = all;
                }
            }
        }
    }
}
