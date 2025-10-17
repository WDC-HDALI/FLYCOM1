
pageextension 50019 "WDC Posted Sales Invoice Sub" extends "Posted Sales Invoice Subform"
{
    layout
    {
        addafter(Type)
        {
            field(BarCode; Rec.BarCode)
            {
                ApplicationArea = all;
            }
        }

        addafter(Description)
        {
            field("Document No. Invoiced"; Rec."Document No. Invoiced")
            {
                ApplicationArea = all;
            }
        }
        addafter(Quantity)
        {
            field("Credit Memo Qty"; Rec."Credit Memo Qty")
            {
                ApplicationArea = all;
            }
            field("Qty to Credit"; Rec."Qty to Credit")
            {
                ApplicationArea = all;
            }

        }

    }
}