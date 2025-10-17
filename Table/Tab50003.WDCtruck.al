table 50003 "WDC Truck"
{
    CaptionML = ENG = 'Trucks', FRA = 'Camions';
    DataClassification = ToBeClassified;
    DrillDownPageID = "WDC Trunk List";
    LookupPageID = "WDC Trunk List";

    fields
    {
        field(1; "Trunk No."; Code[10])
        {
            CaptionML = ENG = 'Trunk No.', FRA = 'N° camion';
        }
        field(2; Registration; Code[50])
        {
            CaptionML = ENG = 'Registration', FRA = 'Immatriculation';
        }
        field(3; "Registration No."; Code[50])
        {
            CaptionML = ENG = 'Registration No.', FRA = 'N° carte grise';
        }
        field(4; "Serial No."; Code[50])
        {
            CaptionML = ENG = 'Serial No.', FRA = 'N° série';
        }
        field(5; "Real Weight"; Decimal)
        {
            CaptionML = ENG = 'Real Weight', FRA = 'Poids réel';
        }
        field(6; Availability; Boolean)
        {
            CaptionML = ENG = 'Availability', FRA = 'Disponibilité';
        }
        field(7; "Truck Payload"; Decimal)
        {
            CaptionML = ENG = 'Truck Payload', FRA = 'Charge utile camion';
        }
        field(8; "Assigned Driver "; Text[30])
        {
            CaptionML = ENG = 'Assigned Driver', FRA = 'Chauffeur affecté';
        }
        field(9; "Assigned Conveyor"; Text[30])
        {
            CaptionML = ENG = 'Assigned Conveyor', FRA = 'Convoyeur affecté';
        }
        field(10; "Trunk Type"; Code[20])
        {
            CaptionML = ENG = 'Trunk Type', FRA = 'Type camions';
        }
    }
    keys
    {
        key(PK; "Trunk No.")
        {
            Clustered = true;
        }
    }
    fieldgroups
    {
        fieldgroup(DropDown; "Trunk No.", Registration, "Registration No.", "Serial No.")
        {

        }
    }
}
