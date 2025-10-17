table 50009 "WDC Customer Payment Entries"
{
    CaptionML = ENU = 'Customer Payment Entries', FRA = 'Écriture des paiements client';
    DataClassification = ToBeClassified;
    DrillDownPageId = "WDC Customer Payment Entries";
    LookupPageId = "WDC Customer Payment Entries";
    fields
    {
        field(1; "Entry No."; Integer)
        {
            AutoIncrement = true;
            CaptionML = ENU = 'Entry No.', FRA = 'N° séquence';
        }
        field(2; "Customer No."; Code[20])
        {
            TableRelation = Customer;
            CaptionML = ENU = 'Customer No.', FRA = 'N° Client';
        }
        field(3; "Customer Name"; text[150])
        {
            CaptionML = ENU = 'Customer Name', FRA = 'Nom Client';
        }
        field(4; "Document No."; Code[20])
        {
            CaptionML = ENU = 'Document No.', FRA = 'N° document';
        }
        field(5; "Posting Date"; Date)
        {
            CaptionML = ENU = 'Posting Date', FRA = 'Date comptabilisation';
        }
        field(6; "Due Date"; Date)
        {
            CaptionML = ENU = 'Due Date', FRA = 'Date d''échéance';
        }
        field(7; "Payment Type"; Enum "WDC Payment Type")
        {
            CaptionML = ENU = 'Payment Type', FRA = 'Type paiement';
        }
        field(8; "Line Type"; Enum "WDC Payment Line Type")
        {
            CaptionML = ENU = 'Line Type', FRA = 'Type lignes';
        }
        field(9; Amount; Decimal)
        {
            CaptionML = ENU = 'Amount', FRA = 'Montant';
        }
        field(10; Cumul; Decimal)
        {
            CaptionML = ENU = 'Cumul', FRA = 'Cumul';
        }
        field(11; Status; Enum "WDC Open Payment Status")
        {
            CaptionML = ENU = 'Status', FRA = 'Statut';
        }
        field(12; "Source Table"; Enum "WDC Origin Caisse entries")
        {
            CaptionML = ENU = 'Source Table', FRA = 'Table Source';
        }
        field(13; "Ticket Payment Line No."; Integer)
        {
            CaptionML = ENU = 'Ticket Payment Line No.', FRA = 'N° Ligne paiement ticket';
        }
        field(14; "Piece No."; Code[20])
        {
            CaptionML = ENU = 'Piece No.', FRA = 'N° Pièce';
        }
        field(15; "Bank code"; Text[50])
        {

            CaptionML = ENU = 'Bank Code', FRA = 'Code banque';
            TableRelation = "Customer Bank Account".Code;
            trigger OnValidate()
            begin
                "Bank Name" := '';
                CustomerBankAccount.Reset();
                CustomerBankAccount.SetRange("Code", rec."Bank code");
                IF CustomerBankAccount.FindSet() THEN begin
                    "Bank Name" := CustomerBankAccount.Name;
                end;
            end;
        }
        field(16; "Bank Name"; Text[50])
        {
            CaptionML = ENU = 'Bank Name', FRA = 'Nom banque';
            Editable = false;
        }

        field(17; Cashier; Code[20])
        {
            CaptionML = ENU = 'Cashier Code', FRA = 'Code caissier';
            TableRelation = "Salesperson/Purchaser" where(Cashier = const(true));
            Editable = false;
        }
        field(18; "Location Code"; Code[20])
        {
            CaptionML = ENU = 'Location Code', FRA = 'Code magasin';
            Editable = false;
        }
        field(19; "SalesPerson Code"; Code[20])
        {
            CaptionML = ENU = 'SalesPerson Code', FRA = 'Code vendeur';
            TableRelation = "Salesperson/Purchaser" where(Cashier = const(false));
            Editable = false;
        }
    }
    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        key(PK2; "Posting Date")
        {

        }
        key(PK3; "Customer No.", "Entry No.")
        {

        }
        key(PK4; "Location Code", Cashier)
        {

        }
        key(PK5; "Source Table", "Posting Date")
        {

        }
    }
    var
        CustomerBankAccount: record "Customer Bank Account";

}