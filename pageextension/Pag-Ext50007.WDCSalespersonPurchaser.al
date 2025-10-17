pageextension 50007 "WDC Salesperson/Purchaser" extends "Salesperson/Purchaser Card"

{

    layout
    {

        addafter("Code")
        {

            field("Staff Type"; Rec."Staff Type")
            {
                ApplicationArea = all;
            }

        }

    }
}