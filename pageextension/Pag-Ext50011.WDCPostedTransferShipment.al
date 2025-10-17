pageextension 50011 "WDC Posted Transfer Shipment" extends "Posted Transfer Shipment"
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
            field("Registration Code"; Rec."Truck Code")
            {
                ApplicationArea = all;
                Editable = false;
            }

        }
    }

    var
        TransferHeader: record "Transfer Header";

        Cu: Codeunit "Whse.-Post Shipment";




}
