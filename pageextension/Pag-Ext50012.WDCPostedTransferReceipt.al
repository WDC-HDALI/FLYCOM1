pageextension 50012 "WDC Posted Transfer Receipt" extends "Posted Transfer Receipt"
{
    layout
    {
        addlast(General)
        {
            field("Carrier Code"; Rec."Carrier Code")
            {
                ApplicationArea = all;
                Editable = false;
            }
            field("Registration Code"; Rec."Trunk Code")
            {
                ApplicationArea = all;
                Editable = false;
            }
        }
    }

    var
        TransferHeader: record "Transfer Header";
}
