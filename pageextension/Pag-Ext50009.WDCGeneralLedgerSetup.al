pageextension 50009 "WDC General Ledger Setup" extends "General Ledger Setup"
{
    layout
    {
        addlast(Reporting)
        {
            field("No. Payment Slip "; Rec."No. Payment Slip ")
            {
                ApplicationArea = all;
                TableRelation = "No. Series";
            }
            field("No. Payment Slip Draft "; Rec."No. Payment Slip Draft ")
            {
                ApplicationArea = all;
                TableRelation = "No. Series";
            }
            //<<WDC01
            field("No. Payment Slip Cash"; Rec."No. Payment Slip Cash")
            {
                ApplicationArea = all;
                TableRelation = "No. Series";
            }

            field("No. Payment Slip TP"; Rec."No. Payment Slip TPE")
            {
                ApplicationArea = all;
                TableRelation = "No. Series";
            }
            field("No. Payment Slip VIREMENT"; Rec."No. Payment Slip virement")
            {
                ApplicationArea = all;
                TableRelation = "No. Series";
            }
            //>>WDC01
            field("Open Payment Nos."; rec."Open Payment Nos.")
            {
                ApplicationArea = all;
                TableRelation = "No. Series";
            }

        }
    }
}