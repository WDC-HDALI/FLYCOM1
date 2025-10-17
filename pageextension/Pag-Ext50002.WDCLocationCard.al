pageextension 50002 "WDC Location Card" extends "Location Card"
{
    layout
    {
        addafter("Use As In-Transit")
        {
            field("Enable to Caisse"; Rec."Enable to Caisse")
            {
                ApplicationArea = all;
            }
            field("Enable to Warehouse Employee"; Rec."Enable to Warehouse Employee")
            {
                ApplicationArea = all;
            }
            field("Car Store"; rec."Car Store")
            {
                ApplicationArea = all;
            }
            field("Driver Name"; Rec."Driver Name")
            {
                ApplicationArea = All;
            }
            field(CIN; Rec.CIN)
            {
                ApplicationArea = All;
            }
            field(Immatriculation; Rec.Immatriculation)
            {
                ApplicationArea = All;
            }
            field("Vehicule Type"; Rec."Vehicule Type")
            {
                ApplicationArea = All;
            }
            field("Vehicule No."; Rec."Vehicule No.")
            {
                ApplicationArea = All;
            }
        }
    }
}
