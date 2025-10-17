table 50004 "WDC Open Payments"
{
    //**************Documentation**********
    //WDC01  CHG  17/10/2024  add new condition for validate amount 

    CaptionML = ENU = 'Open Payments', FRA = 'Paiements Ouverts';
    DataClassification = ToBeClassified;
    DrillDownPageId = "WDC Open Payment List";
    LookupPageId = "WDC Open Payment List";


    fields
    {
        field(1; "No."; Code[20])
        {
            CaptionML = ENG = 'No.', FRA = 'N°';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(2; "Customer No."; Code[20])
        {
            CaptionML = ENU = 'Customer No.', FRA = 'N° client';
            TableRelation = Customer;
            trigger OnValidate()
            var
                lCustomer: Record Customer;
            begin
                Rec."Customer Name" := '';
                if lCustomer.get(rec."Customer No.") then begin
                    Rec."Customer Name" := lCustomer.Name;
                end;

            end;
        }

        field(3; "Payment Type"; Enum "WDC Payment Type")
        {
            CaptionML = ENU = 'Payment Type', FRA = 'Type paiement';
            ValuesAllowed = " ", CASH, CHEQUE, Draft, TRANSFER, "Return Amount", "Discount", RS, "Credit Memo";// "Return Cash",
            trigger OnValidate()
            var
                myInt: Integer;
            begin
                if (xRec."Payment Type" in [Rec."Payment Type"::CHEQUE, Rec."Payment Type"::Draft, Rec."Payment Type"::"Credit Memo"])
                and not (Rec."Payment Type" in [Rec."Payment Type"::CHEQUE, Rec."Payment Type"::Draft, Rec."Payment Type"::"Credit Memo"]) then begin
                    Rec.Validate("Piece No.", '');
                    Rec.Validate("Due Date", 0D);
                    Rec.Validate("Bank code", '');
                end;
            end;
        }
        field(4; "Piece No."; Code[20])
        {
            CaptionML = ENU = 'Piece No.', FRA = 'N° pièce';
            trigger OnValidate()
            var
                lSalesCrMemo: record "Sales Cr.Memo Header";
                lopenPayment: Record "WDC Open Payments";
                lText001: TextConst ENU = 'This Credit memo is created in the open payment %1',
                                     FRA = 'Cet avoir est crée dans le paiement ouvert %1';
            begin
                if Rec."Payment Type" = Rec."Payment Type"::"Credit Memo" then begin
                    lSalesCrMemo.Get("Piece No.");
                    lopenPayment.Reset();
                    lopenPayment.SetRange("Piece No.", rec."Piece No.");
                    lopenPayment.SetFilter("No.", '<>%1', rec."No.");
                    if lopenPayment.FindFirst() then
                        Error(lText001, lopenPayment."No.");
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
            Editable = false;
        }
        field(7; Amount; Decimal)
        {
            CaptionML = ENU = 'Payment Amount', FRA = 'Montant paiement';
            trigger OnValidate()
            var
                lSalesSetup: record "Sales & Receivables Setup";
                Err001: TextConst ENG = 'You must enter a cash amount less than or equal to %1',
                                  FRA = 'Vous devez enter un montant espèce inférieur ou égale à %1';


            begin
                Rec."Remaining Amount" := Rec.Amount;
                lSalesSetup.Get();
                if Rec."Payment Type" = Rec."Payment Type"::CASH then
                    if lSalesSetup."Max cash amount" > 0 then
                        if (rec.Amount > lSalesSetup."Max cash amount") then
                            Error(Err001, lSalesSetup."Max cash amount");
            end;
        }
        field(8; "Due Date"; Date)
        {
            CaptionML = ENU = 'Due Date', FRA = 'Date d''échéance';
        }
        field(14; "Posting Date"; Date)
        {
            CaptionML = ENU = 'Posting Date', FRA = 'Date comptabilisation';
        }
        field(15; "Cashier"; Code[20])
        {
            CaptionML = ENU = 'Cashier Code', FRA = 'Code caissier';
            TableRelation = "Salesperson/Purchaser" where(Blocked = const(false), Cashier = const(true));
            Editable = false;
        }
        field(16; "Location Code"; Code[20])
        {
            CaptionML = ENU = 'Location Code', FRA = 'Code magasin';
            Editable = false;
        }

        field(17; "Status"; Enum "WDC Open Payment Status")
        {
            CaptionML = ENU = 'Status', FRA = 'Status';
            Editable = false;
        }

        field(18; "Linked Amount"; Decimal)
        {
            CaptionML = ENU = 'Linked Amount', FRA = 'Montant Lettré';
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = sum("WDC Payments Ticket".Amount where("Link Open Payment No." = field("No."),
                              "line type" = filter("WDC Payment Line Type"::Payment)));

        }
        field(19; "Customer Name"; Text[100])
        {
            CaptionML = ENU = 'Customer Name', FRA = 'Nom client';
            Editable = false;
        }
        field(20; "Remaining Amount"; Decimal)
        {
            CaptionML = ENU = 'Remaining Amount', FRA = 'Montant ouvert';
            Editable = false;
        }
        field(21; "Created By User ID"; code[50])
        {
            CaptionML = ENU = 'Created By User ID', FRA = 'Crée par';
            Editable = false;
        }
        field(22; "Starting balance"; Boolean)
        {
            CaptionML = ENU = 'Starting balance', FRA = 'Solde départ';
            Editable = false;
        }
        field(23; Comments; Text[250])
        {
            CaptionML = ENU = 'Comments', FRA = 'Commentaires';
        }
        field(24; "Cust. Payment entry No."; Integer)
        {
            CaptionML = ENU = 'Cust. Payment entry No.', FRA = 'N° écr. paiement client';
            Editable = false;
        }


    }
    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }
        key(PK2; "Customer No.", Status, "No.", "Remaining Amount")
        {
        }
        key(PK3; "Customer No.", "Posting Date")
        {
        }
        key(PK4; "Posting Date", "No.") //HD27082025
        {
        }
    }

    trigger OnInsert()
    var
        lSalesperson: Record "Salesperson/Purchaser";
        lSalesHeader: Record "Sales Header";
        itm: Record Item;
    begin
        GeneralLedgerSetup.Get();
        Rec."No." := NoSeriesManagement.GetNextNo(GeneralLedgerSetup."Open Payment Nos.", 0D, TRUE);
        "Posting Date" := WorkDate();
        lSalesperson.Reset();
        lSalesperson.SetRange("Current Connected User", UserId);
        if lSalesperson.FindFirst() then begin
            rec.Cashier := lSalesperson.Code;
            rec."Location Code" := lSalesperson."Default Location Code";
            rec."Created By User ID" := UserId;
        end;

    end;


    var
        CUCustPayEntries: Codeunit "WDC Cust. Pay. Entries Mgmt.";//HD07092025

    trigger OnDelete()
    var
        lText001: TextConst ENG = 'you can only delete open payments',
                            FRA = 'vous pouvez supprimer que des paiement ouverts';
    begin
        if rec.Status <> rec.Status::Open then
            Error(lText001);
    end;

    var
        CustomerBankAccount: record "Customer Bank Account";
        GeneralLedgerSetup: Record "General Ledger Setup";
        NoSeriesManagement: Codeunit NoSeriesManagement;


}
