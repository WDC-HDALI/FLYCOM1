table 50000 "WDC Payments Ticket"
{
    //*************Documentation******************
    //WDC01  HD   27/06/2024  Update & Add fileds
    //WDC02  CHG  05/07/2024  Add a new Field
    //WDC03  CHG  18/07/2024  Add new field & add location code onInsert payment Line
    //WDC04  SH   07/08/2024  Add paiment type RS 
    //WDC05  CHG  15/08/2024  Add new field 
    //WDC06  CHG  17/10/2024  Add condition in validate amount  
    //WDC07  CHG  24/10/2024  Add new fields 
    //WDC08  CHG  24/10/2024  Add Condition when we modify amount 
    CaptionML = ENU = 'Tickets Payments', FRA = 'Paiements des tickets';
    DataClassification = ToBeClassified;
    DrillDownPageId = 50056;
    LookupPageId = 50056;
    fields
    {
        field(1; "Order No."; Code[20])
        {
            CaptionML = ENU = 'Order No.', FRA = 'N° Commande';
            TableRelation = "Sales Header"."No." where("Document Type" = filter(Order),
            "Ticket Type" = filter("WDC Ticket Type"::"Cash Ticket"));
        }
        field(2; "Line Type"; Enum "WDC Payment Line Type") //WDC01
        {
            CaptionML = ENU = 'Line Type', FRA = 'Type ligne';
        }

        field(3; "Payment Type"; Enum "WDC Payment Type") //WDC01
        {
            CaptionML = ENU = 'Payment Type', FRA = 'Type paiement';

            trigger OnValidate()
            var
                myInt: Integer;
                Err001: TextConst FRA = 'Vous ne pouvez pas saisir un paiement de type RS manuellement.',
                                 ENG = 'You cannot enter an RS payment type manually.';
                Err002: TextConst FRA = 'Vous ne pouvez pas saisir ce type de  paiement manuellement.',
                                 ENG = 'You cannot enter this payment type manually.';
                Err003: TextConst FRA = 'Vous ne pouvez pas saisir un paiement de type Retour manuellement.',
                                 ENG = 'You cannot enter a return payment type manually.';
            begin
                //<<WDC04
                if Rec."Payment Type" = Rec."Payment Type"::RS then
                    Error(Err001);
                if Rec."Payment Type" = Rec."Payment Type"::" " then
                    Error(Err002);
                if Rec."Payment Type" = Rec."Payment Type"::"Return Amount" then
                    Error(Err003);
                //>>WDC04
                if (xRec."Payment Type" in [Rec."Payment Type"::CHEQUE, Rec."Payment Type"::Draft])
                and not (Rec."Payment Type" in [Rec."Payment Type"::CHEQUE, Rec."Payment Type"::Draft]) then begin
                    Rec.Validate("Piece No.", '');
                    Rec.Validate("Due Date", 0D);
                    Rec.Validate("Bank code", '');
                    Rec.Validate("Sell-to Customer No.", '');
                end;

            end;
        }
        field(4; "Piece No."; Code[20])
        {
            CaptionML = ENU = 'Piece No.', FRA = 'N° pièce';
            trigger OnValidate()
            var
                lPaiement: Record "WDC Payments Ticket";
                Err001: TextConst FRA = 'Vous ne pouvez pas saisir le même numéro de chèque deux fois',
                                  ENG = 'You cannot enter the same check number twice';
                Err002: TextConst FRA = 'Vous ne pouvez pas saisir le même numéro de traite deux fois',
                                  ENG = 'You cannot enter the same draft number twice';
            begin
                if rec."Payment Type" = rec."Payment Type"::CHEQUE then begin
                    lPaiement.Reset();
                    lPaiement.SetRange("Line Type", rec."Line Type"::Payment);
                    lPaiement.SetRange("Payment Type", rec."Payment Type"::CHEQUE);
                    if lPaiement.FindSet() then
                        repeat
                            if lPaiement."Piece No." = rec."Piece No." then
                                Error(Err001);
                        until lPaiement.Next() = 0;
                end;
                if rec."Payment Type" = rec."Payment Type"::Draft then begin
                    lPaiement.Reset();
                    lPaiement.SetRange("Line Type", rec."Line Type"::Payment);
                    lPaiement.SetRange("Payment Type", rec."Payment Type"::Draft);
                    if lPaiement.FindSet() then
                        repeat
                            if lPaiement."Piece No." = rec."Piece No." then
                                Error(Err002);
                        until lPaiement.Next() = 0;
                end;
            end;
        }
        field(5; "Bank code"; Text[50])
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
        field(6; "Bank Name"; Text[50])
        {
            CaptionML = ENU = 'Bank Name', FRA = 'Nom banque';
        }
        field(7; "Amount received"; Decimal)
        {
            CaptionML = ENU = 'Amount received', FRA = 'Montant perçu';
        }
        field(8; Amount; Decimal)
        {
            CaptionML = ENU = 'Payment Amount', FRA = 'Montant paiement';
            trigger OnValidate()
            var
                lSalesSetup: record "Sales & Receivables Setup";
                Err001: TextConst FRA = 'Vous devez enter un montant espèce inférieur ou égale à %1',
                                  ENG = 'You must enter a cash amount less than or equal to %1';
            begin

                if "Line Type" = "Line Type"::Payment then
                    "Sign Amount" := Abs(Amount) * -1

                else
                    "Sign Amount" := abs(Amount);
                //<<WDC06
                // lSalesSetup.Get();
                // if Rec."Payment Type" = Rec."Payment Type"::CASH then
                //     if rec.Amount > lSalesSetup."Max cash amount" then
                //         Error(Err001, lSalesSetup."Max cash amount");
                //>>WDC06 cmnt by chg le 26/12/2024
            end;
        }
        field(9; "Sell-to Customer No."; Code[20])
        {
            CaptionML = ENU = 'Sell-to customerNo.', FRA = 'N° Donneur d''ordre';

        }
        field(10; "Due Date"; Date)
        {
            CaptionML = ENU = 'Due Date', FRA = 'Date d''échéance';
        }
        field(11; "Line No."; Integer)
        {
            CaptionML = ENU = 'Sales Line No.', FRA = 'N° Ligne';
        }
        field(12; "Sign Amount"; Decimal)
        {
            CaptionML = ENU = 'Sign amount', FRA = 'Montant signe';
            Editable = false;
        }
        field(13; "Customer No."; Code[20])
        {
            CaptionML = ENU = 'Customer No.', FRA = 'N° client';
            TableRelation = Customer;
        }
        field(14; "Posting Date"; Date)
        {
            CaptionML = ENU = 'Posting Date', FRA = 'Date comptabilisation';

        }
        //<<WDC02
        field(15; "Cashier"; Code[20])
        {
            CaptionML = ENU = 'Cashier Code', FRA = 'Code caissier';
            TableRelation = "Salesperson/Purchaser" where(Blocked = const(false), Cashier = const(true));
            Editable = false;
        }
        //>>WDC02
        //<<WDC03
        field(16; "Location Code"; Code[20])
        {
            CaptionML = ENU = 'Location Code', FRA = 'Code magasin';
            Editable = false;
        }
        //<<WDC05
        field(17; "Payment Slip No."; Code[20])
        {
            CaptionML = ENU = 'Payment Slip No.', FRA = 'N° Bordereau de paiement';
        }
        //<<WDC05
        field(18; "Link Open Payment No."; Code[20])
        {
            CaptionML = ENU = 'Link Open Payment No.', FRA = 'N° paiement lettré';
        }

        //<<WDC07
        field(19; "RS Calculated"; Boolean)
        {
            CaptionML = ENU = 'RS Calculated', FRA = 'RS Calculé';
        }
        field(20; "RS Amount"; Decimal)
        {
            CaptionML = ENU = 'RS Amount', FRA = 'Montant RS';
        }
        //>>WDC07
        field(21; "Prepayment"; Boolean)
        {
            CaptionML = ENU = 'Prepayment', FRA = 'prépaiement';
            Editable = false;
        }

        field(22; "Starting balance"; Boolean)
        {
            CaptionML = ENU = 'Starting balance', FRA = 'Solde départ';
            Editable = false;
        }
        field(23; "Cust. Payment entry No."; Integer) //09092025
        {
            CaptionML = ENU = 'Cust. Payment entry No.', FRA = 'N° écr. paiement client';
            Editable = false;
        }
    }
    keys
    {
        key(PK; "Order No.", "Line type", "Payment Type", "Line No.", "Customer No.")
        {
            Clustered = true;
        }
        //<<WDC05
        key(key01; "Due Date")
        {

        }
        key(key02; "Line No.", "Order No.") //chg22/10/2024
        {

        }
        //>>WDC05
        key(key03; "Customer No.", "Posting Date") //chg22/10/2024
        {

        }
        key(key04; "Order No.", "Line No.") //chg22/10/2024
        {

        }
        key(key05; Cashier, "Posting Date")
        {

        }
        key(key06; "Posting Date") //HD27082025
        {

        }
        key(key07; "Posting Date", "Customer No.", "Order No.", "Line Type", "Payment Type") //HD27082025
        {

        }
    }

    trigger OnInsert()
    var
        lSalesperson: Record "Salesperson/Purchaser";
        lSalesHeader: Record "Sales Header";
    begin
        //<<WDC01
        lSalesperson.Reset();
        lSalesperson.SetRange("Current Connected User", UserId);
        if lSalesperson.FindFirst() then begin
            rec.Cashier := lSalesperson.Code;
            rec."Location Code" := lSalesperson."Default Location Code";//WDC03
        end;
        lSalesHeader.Reset();
        lSalesHeader.SetRange("No.", rec."Order No.");
        if lSalesHeader.FindFirst() then begin
            rec."Customer No." := lSalesHeader."Sell-to Customer No.";//WDC03
        end;
        "Posting Date" := WorkDate();

        // //>>WDC01
    end;


    var
        CUCustPayEntries: Codeunit "WDC Cust. Pay. Entries Mgmt.";
        CustomerBankAccount: record "Customer Bank Account";

}
