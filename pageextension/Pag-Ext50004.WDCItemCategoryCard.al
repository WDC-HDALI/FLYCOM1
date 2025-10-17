
pageextension 50004 "WDC Item Category Card" extends "Item Category Card"
{
    //WDC01  CHG  05/09/2024 Add new Fields
    layout
    {
        addafter("Parent Category")
        {
            field("Discount Ceiling %"; Rec."Discount Ceiling %")
            {
                ApplicationArea = All;
            }
            //<<WDC01
            field(SalesPrice; Rec.SalesPrice)
            {
                ApplicationArea = all;
            }
            field(MarginCoefficient; Rec.MarginCoefficient)
            {
                ApplicationArea = all;
            }
            field(MarginAmount; Rec.MarginAmount)
            {
                ApplicationArea = all;
            }
            //>>WDC01
        }
    }
}