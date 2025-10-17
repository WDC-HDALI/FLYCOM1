table 50005 "WDC Cash Journal"
{
    //***************Documentation*************************
    //WDC01  HD   09/10/2024   Create this current object 
    //WDC02  CHG  10/10/2024   add trigger OnInsert 
    //WDC03  CHG  11/10/2024   add new field 
    //WDC04  CHG  28/10/2024   add new field

    CaptionML = ENG = 'Cash journal', FRA = 'Journal de caisse';
    DataClassification = ToBeClassified;
    DrillDownPageID = "WDC Trunk List";
    LookupPageID = "WDC Trunk List";

    fields
    {
        field(1; "Posting Date"; Date)
        {
            CaptionML = ENG = 'Posting Date', FRA = 'Date comptabilisation';
        }

        field(2; Cashier; Code[50])
        {
            CaptionML = ENG = 'Cashier', FRA = 'Caissier';
            TableRelation = "Salesperson/Purchaser" where(Cashier = const(true));
        }
        field(3; "Cash Fund Time"; Time)
        {
            CaptionML = ENG = 'Cash Fund Time', FRA = 'Heure fond caisse';
            Editable = false;


        }
        field(4; "Cash Fund amount"; Decimal)
        {
            CaptionML = ENG = 'Cash Fund Amount', FRA = 'Montant fond caisse';

            trigger OnValidate()
            var
                lCashJournal: Record "WDC Cash journal";
            begin
                rec."Cash Fund Time" := Time;
            end;
        }

        field(5; "Cash Closing Amount"; Decimal)
        {
            CaptionML = ENG = 'Cash Closing Amount', FRA = 'Montant clôture caisse';
            trigger OnValidate()
            var
                lCashJournal: Record "WDC Cash journal";
            begin
                rec."Cash Closing Time" := Time;
            end;
        }
        field(6; "Cash Closing Time"; Time)
        {
            CaptionML = ENG = 'Cash Closing Time', FRA = 'Heure clôture caisse';
            Editable = false;


        }
        //<<WDC03
        field(7; Status; Enum "Sales Document Status")
        {
            Caption = 'Status';
            Editable = false;
        }
        //>>WDC03
        //<<WDC04
        field(8; Comment; text[100])
        {
            CaptionML = ENG = 'Comment', FRA = 'Commentaire';
        }
        //>>WDC04
        field(9; Name; text[100])
        {
            CaptionML = ENG = 'Cashier Name', FRA = 'Nom caissier';
        }

    }


    keys
    {
        key(PK; "Posting Date", Cashier)
        {
            Clustered = true;
        }
    }
    //<<WDC02
    trigger OnInsert()
    var
        lSalespersonPurch: record "Salesperson/Purchaser";
    Begin

        lSalespersonPurch.RESET;
        lSalespersonPurch.SetRange("Current Connected User", UserId);
        If lSalespersonPurch.FindSet() Then begin
            Rec.Cashier := lSalespersonPurch.Code;
            rec.Name := lSalespersonPurch.Name;
            rec."Posting Date" := WorkDate();
        end;
    end;

    trigger OnDelete()
    begin
        rec.TestField(Status, Status::Open);
    end;

    //>>WDC02
}
