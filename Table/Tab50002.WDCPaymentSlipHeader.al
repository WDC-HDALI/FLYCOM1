table 50002 "WDC Payment Slip Header"
{
    CaptionML = ENG = 'Payment Slip Header', FRA = 'Entête Bordereau de paiement ';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "No."; Code[20])
        {
            CaptionML = ENG = 'No.', FRA = 'N°';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(2; "Payment Slip Date"; Date)
        {
            CaptionML = ENG = 'Payment Slip Date', FRA = 'Date bordereau de paiement';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(3; "Total Amount"; Decimal)
        {
            CaptionML = ENG = 'Total Amount', FRA = 'Montant total';
            FieldClass = FlowField;
            CalcFormula = sum("WDC Payments Ticket"."Amount" where("Payment Type" = filter(CHEQUE | Draft | Cash | TRANSFER | TPE),
            "Payment Slip No." = field("No.")));
            Editable = false;
        }
        field(4; "Status"; Enum "WDC Payment Slip Status")
        {
            CaptionML = ENU = 'Status', FRA = 'Status';
            Editable = false;
        }
        field(5; "Bank Account"; Code[20])
        {
            CaptionML = ENU = 'Bank Account', FRA = 'Compte bancaire';
        }
    }
    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }
    }
    trigger OnInsert()
    var
        lPaymentTicket: Record "WDC Payments Ticket";
    begin

        GeneralLedgerSetup.GET;
        "No." := NoSeriesManagement.GetNextNo(GeneralLedgerSetup."No. Payment Slip ", 0D, TRUE);
        rec."Payment Slip Date" := WorkDate();

    end;


    var
        GeneralLedgerSetup: Record "General Ledger Setup";
        NoSeriesManagement: Codeunit 396;
}

