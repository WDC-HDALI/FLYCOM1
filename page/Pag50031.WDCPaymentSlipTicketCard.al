page 50031 "WDC Payment Slip Ticket Card"
{
    ApplicationArea = All;
    CaptionML = ENG = 'Payment Slip Card Ticket', FRA = 'Bordereau de paiement Ticket';
    PageType = Card;
    SourceTable = "WDC Payment Slip Header";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = all;
                }
                field("Payment Slip Date"; Rec."Payment Slip Date")
                {
                    ApplicationArea = all;
                }
                field("Total Amount"; Rec."Total Amount")
                {
                    ApplicationArea = all;
                }
                field("Bank Account"; Rec."Bank Account")
                {
                    ApplicationArea = all;
                    TableRelation = "Bank Account";
                    editable = Rec.Status <> Rec.Status::Released;

                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = all;
                    StyleExpr = StyleTxt;

                }

            }
            part(Paiement; "WDC Tickets Payments")
            {
                ApplicationArea = All;
                SubPageLink = "Payment Slip No." = FIELD("No.");
                Editable = false;
            }
        }
    }
    actions
    {

        area(Processing)
        {
            action(Release)
            {
                ApplicationArea = Suite;
                CaptionML = ENG = 'Release', FRA = 'Lancer';
                Image = Post;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Enabled = (Rec.Status <> Rec.Status::Released) and (Rec.Status <> Rec.Status::Validated);//or (NoFilter <> BCash);

                trigger OnAction()
                var
                    lSubscribers: Codeunit "WDC Subscribers Sales";
                    txt001: TextConst FRA = 'Voulez vous vraiment lancer le bordereau %1?', ENG = 'Are you sure you want to release slip %1?';
                begin
                    if Confirm(StrSubstNo(txt001, Rec."No.")) then begin
                        Rec.TestField("Bank Account");
                        Clear(lSubscribers);
                        if Rec."Bank Account" = 'ALBARAKA' then
                            TransferPayment(Rec."No.", Rec."Payment Slip Date")
                        else
                            if Rec."Bank Account" = 'ZITOUNA' then
                                TransferPayment1(Rec."No.", Rec."Payment Slip Date");
                        rec.Status := rec.Status::Released;
                        rec.Modify();
                    end;
                end;
            }
            //wdc02 24/12/2024
            action(Validate)
            {
                ApplicationArea = Suite;
                CaptionML = ENG = 'validate', FRA = 'Valider';
                Image = Post;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Enabled = (Rec.Status <> Rec.Status::Validated) AND (Rec.Status <> Rec.Status::Open);//or (NoFilter <> BCash);

                trigger OnAction()
                var
                    lSubscribers: Codeunit "WDC Subscribers Sales";
                    txt001: TextConst FRA = 'Voulez vous vraiment valider le bordereau %1?', ENG = 'Are you sure you want to validate slip %1?';

                begin
                    if Confirm(StrSubstNo(txt001, Rec."No.")) then begin
                        Rec.TestField("Bank Account");
                        Clear(lSubscribers);
                        if Rec."Bank Account" = 'ALBARAKA' then
                            TransferPaymentBank(Rec."No.", Rec."Payment Slip Date")
                        else
                            if Rec."Bank Account" = 'ZITOUNA' then
                                TransferPaymentBank1(Rec."No.", Rec."Payment Slip Date");
                        rec.Status := rec.Status::validated;
                        rec.Modify();
                    end;
                end;
            }
            action(Print)
            {
                ApplicationArea = Suite;
                CaptionML = ENG = 'Print', FRA = 'Imprimer';
                Image = Print;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;

                trigger OnAction()
                var
                    lPaymentSlipHeader: record "WDC Payment Slip Header";
                    lPaymentSlipReport: report 50006;
                    Err001: TextConst FRA = 'Bordereau de paiement doit être valider ou lancer pour vous pouvez l''imprimer',
                                      ENG = 'Payment slip must be released or validated so you can print it';
                begin
                    if (rec.Status = rec.status::Released) OR (rec.Status = rec.status::Validated) then begin
                        lPaymentSlipHeader.RESET();
                        lPaymentSlipHeader.SetRange("No.", rec."No.");
                        clear(lPaymentSlipReport);
                        lPaymentSlipReport.SetTableView(lPaymentSlipHeader);
                        lPaymentSlipReport.Run();
                    end else
                        Error(Err001);
                end;
            }

        }
    }
    trigger OnOpenPage()
    var
        lSerieNo: record "No. Series";
        lSerieline: record "No. Series Line";

    begin
        StyleTxt := Color();
        GeneralLedgerSetup.get();
        BCash := CopyStr(GeneralLedgerSetup."No. Payment Slip Cash", 5, 8);
        NoFilter := CopyStr(Rec."No.", 2, 4);
    end;

    trigger OnDeleteRecord(): Boolean
    var
        lPaiementTicket: record "WDC Payments Ticket";
        Err001: TextConst FRA = 'Vous ne pouvez pas supprimer un bordereau de paiement lancé',
                          ENG = 'You cannot delete a released payment slip';
    begin
        if rec.Status = rec.status::Released then
            Error(Err001)
        else begin
            lPaiementTicket.Reset();
            lPaiementTicket.SetRange("Payment Slip No.", rec."No.");
            if lPaiementTicket.FindSet() then
                repeat
                    lPaiementTicket."Payment Slip No." := '';
                    lPaiementTicket.Modify();
                until lPaiementTicket.Next() = 0;
        end;
    end;



    procedure TransferPayment(pPaymentSlipNo: Code[20]; pdatePaymentDate: Date)
    var
        lPaymentSlip: Record "WDC Payment Slip Header";
        lPaymentJnlLine: Record 81;
        ModeleFeuille: text;
        NomFeuille: Text;
        NomFeuille1: Text;
        lPaymentTicket: record "WDC Payments Ticket";
        lBankAccount: record "Bank Account";
    begin
        ModeleFeuille := 'PAIEMENTS';
        NomFeuille := 'ELBARAKA';
        Init_PaymentJNLLine;
        lPaymentTicket.Reset();
        lPaymentTicket.SetRange("Payment Slip No.", pPaymentSlipNo);
        if lPaymentTicket.FindSet() then
            repeat
                InitIndex;
                lPaymentJnlLine.init();
                lPaymentJnlLine.VALIDATE("Journal Template Name", ModeleFeuille);
                lPaymentJnlLine.VALIDATE("Journal Batch Name", NomFeuille);
                lPaymentJnlLine."posting date" := pdatePaymentDate;
                lPaymentJnlLine."Document type" := lPaymentJnlLine."Document type"::Payment;
                lPaymentJnlLine."Document No." := pPaymentSlipNo;
                lPaymentJnlLine.VALIDATE("Account type", lPaymentJnlLine."Account Type"::"G/L Account");
                lPaymentJnlLine."Source Code" := 'PAIEMENT';
                lPaymentJnlLine."Account No." := '531200';
                lPaymentJnlLine.VALIDATE("Payment Method Code", Format(lPaymentTicket."Payment Type"));
                lPaymentJnlLine.VALIDATE("Payment Reference", lPaymentTicket."Piece No.");
                lPaymentJnlLine.VALIDATE(Amount, lPaymentTicket.Amount);
                lPaymentJnlLine.VALIDATE("Bal. Account Type", lPaymentJnlLine."Bal. Account Type"::Customer);
                lPaymentJnlLine.Validate("Bal. Account No.", lPaymentTicket."Customer No.");
                lPaymentJnlLine."Line No." := Index;
                lPaymentJnlLine.Insert(true);
            until lPaymentTicket.Next() = 0;
        PaymentGenJnlPost.run(lPaymentJnlLine);
    end;

    procedure Init_PaymentJNLLine()
    var
        lPaymentJnlLine: Record 81;
    begin
        lPaymentJnlLine.Reset();
        lPaymentJnlLine.SetFilter("Journal Batch Name", 'ELBARAKA');
        lPaymentJnlLine.SetRange("Journal Template Name", 'PAIEMENTS');
        lPaymentJnlLine.DeleteAll();

    end;

    procedure InitIndex()
    var
        ModeleFeuille: text;
        NomFeuille: Text;
        NomFeuille2: Text;
        lPaymentJournalLine: Record 81;

    begin
        ModeleFeuille := 'PAIEMENTS';
        NomFeuille := 'ELBARAKA';
        lPaymentJournalLine.Reset();
        lPaymentJournalLine.SetRange("Journal Template Name", ModeleFeuille);
        lPaymentJournalLine.SetRange("Journal Batch Name", NomFeuille);
        if lPaymentJournalLine.FindLast() then
            Index := lPaymentJournalLine."Line No." + 10000
        else
            Index := 10000;

    end;

    ////////////////////////Zitouna Bank

    procedure TransferPayment1(pPaymentSlipNo: Code[20]; pdatePaymentDate: Date)
    var
        lPaymentSlip: Record "WDC Payment Slip Header";
        lPaymentJnlLine: Record 81;
        ModeleFeuille1: text;
        NomFeuille1: Text;
        lPaymentTicket: record "WDC Payments Ticket";
        lBankAccount: record "Bank Account";
    begin
        ModeleFeuille1 := 'PAIEMENTS';
        NomFeuille1 := 'ZITOUNA';
        Init_PaymentJNLLine1;
        lPaymentTicket.Reset();
        lPaymentTicket.SetRange("Payment Slip No.", pPaymentSlipNo);
        if lPaymentTicket.FindSet() then
            repeat
                InitIndex1;
                lPaymentJnlLine.init();
                lPaymentJnlLine.VALIDATE("Journal Template Name", ModeleFeuille1);
                lPaymentJnlLine.VALIDATE("Journal Batch Name", NomFeuille1);
                lPaymentJnlLine."posting date" := pdatePaymentDate;
                lPaymentJnlLine."Document type" := lPaymentJnlLine."Document type"::Payment;
                lPaymentJnlLine."Document No." := pPaymentSlipNo;
                lPaymentJnlLine.VALIDATE("Account type", lPaymentJnlLine."Account Type"::"G/L Account");
                lPaymentJnlLine."Source Code" := 'PAIEMENT';
                lPaymentJnlLine."Account No." := '531200';
                lPaymentJnlLine.VALIDATE("Payment Method Code", Format(lPaymentTicket."Payment Type"));
                lPaymentJnlLine.VALIDATE("Payment Reference", lPaymentTicket."Piece No.");
                lPaymentJnlLine.VALIDATE(Amount, lPaymentTicket.Amount);
                lPaymentJnlLine.VALIDATE("Bal. Account Type", lPaymentJnlLine."Bal. Account Type"::Customer);
                lPaymentJnlLine.Validate("Bal. Account No.", lPaymentTicket."Customer No.");
                lPaymentJnlLine."Line No." := Index;
                lPaymentJnlLine.Insert(true);
            until lPaymentTicket.Next() = 0;
        PaymentGenJnlPost.run(lPaymentJnlLine);

    end;

    procedure Init_PaymentJNLLine1()
    var
        lPaymentJnlLine: Record 81;
    begin
        lPaymentJnlLine.Reset();
        lPaymentJnlLine.SetFilter("Journal Batch Name", 'ZITOUNA');
        lPaymentJnlLine.SetRange("Journal Template Name", 'PAIEMENTS');
        lPaymentJnlLine.DeleteAll();

    end;

    procedure InitIndex1()
    var
        ModeleFeuille: text;
        NomFeuille: Text;
        NomFeuille2: Text;
        lPaymentJournalLine: Record 81;

    begin
        ModeleFeuille := 'PAIEMENTS';
        NomFeuille := 'ZITOUNA';
        lPaymentJournalLine.Reset();
        lPaymentJournalLine.SetRange("Journal Template Name", ModeleFeuille);
        lPaymentJournalLine.SetRange("Journal Batch Name", NomFeuille);
        if lPaymentJournalLine.FindLast() then
            Index := lPaymentJournalLine."Line No." + 10000
        else
            Index := 10000;

    end;

    procedure Color(): text[30]
    begin
        if rec.Status = Rec.Status::Released then
            exit('favorable');
    end;

    procedure TransferPaymentBank(pPaymentSlipNo: Code[20]; pdatePaymentDate: Date)
    var
        lPaymentSlip: Record "WDC Payment Slip Header";
        lPaymentJnlLine: Record 81;
        ModeleFeuille: text;
        NomFeuille: Text;
        NomFeuille1: Text;
        lPaymentTicket: record "WDC Payments Ticket";
        lBankAccount: record "Bank Account";
    begin
        ModeleFeuille := 'PAIEMENTS';
        NomFeuille := 'ELBARAKA';
        Init_PaymentJNLLineBank;
        lPaymentTicket.Reset();
        lPaymentTicket.SetRange("Payment Slip No.", pPaymentSlipNo);
        if lPaymentTicket.FindSet() then
            repeat
                InitIndexBank;
                lPaymentJnlLine.init();
                lPaymentJnlLine.VALIDATE("Journal Template Name", ModeleFeuille);
                lPaymentJnlLine.VALIDATE("Journal Batch Name", NomFeuille);
                lPaymentJnlLine."posting date" := pdatePaymentDate;
                lPaymentJnlLine."Document type" := lPaymentJnlLine."Document type"::Payment;
                lPaymentJnlLine."Document No." := pPaymentSlipNo;
                lPaymentJnlLine.VALIDATE("Account type", lPaymentJnlLine."Account Type"::"G/L Account");
                lPaymentJnlLine."Source Code" := 'PAIEMENT';
                lPaymentJnlLine."Account No." := '532110';
                lPaymentJnlLine.VALIDATE("Payment Method Code", Format(lPaymentTicket."Payment Type"));
                lPaymentJnlLine.VALIDATE("Payment Reference", lPaymentTicket."Piece No.");
                lPaymentJnlLine.VALIDATE(Amount, lPaymentTicket.Amount);
                lPaymentJnlLine.VALIDATE("Bal. Account Type", lPaymentJnlLine."Bal. Account Type"::Customer);
                lPaymentJnlLine.Validate("Bal. Account No.", lPaymentTicket."Customer No.");
                lPaymentJnlLine."Line No." := Index;
                lPaymentJnlLine.Insert(true);
            until lPaymentTicket.Next() = 0;
        PaymentGenJnlPost.run(lPaymentJnlLine);
    end;

    procedure Init_PaymentJNLLineBank()
    var
        lPaymentJnlLine: Record 81;
    begin
        lPaymentJnlLine.Reset();
        lPaymentJnlLine.SetFilter("Journal Batch Name", 'ELBARAKA');
        lPaymentJnlLine.SetRange("Journal Template Name", 'PAIEMENTS');
        lPaymentJnlLine.DeleteAll();

    end;

    procedure InitIndexBank()
    var
        ModeleFeuille: text;
        NomFeuille: Text;
        NomFeuille2: Text;
        lPaymentJournalLine: Record 81;

    begin
        ModeleFeuille := 'PAIEMENTS';
        NomFeuille := 'ELBARAKA';
        lPaymentJournalLine.Reset();
        lPaymentJournalLine.SetRange("Journal Template Name", ModeleFeuille);
        lPaymentJournalLine.SetRange("Journal Batch Name", NomFeuille);
        if lPaymentJournalLine.FindLast() then
            Index := lPaymentJournalLine."Line No." + 10000
        else
            Index := 10000;

    end;

    ////////////////////////Zitouna Bank

    procedure TransferPaymentBank1(pPaymentSlipNo: Code[20]; pdatePaymentDate: Date)
    var
        lPaymentSlip: Record "WDC Payment Slip Header";
        lPaymentJnlLine: Record 81;
        ModeleFeuille1: text;
        NomFeuille1: Text;
        lPaymentTicket: record "WDC Payments Ticket";
        lBankAccount: record "Bank Account";
    begin
        ModeleFeuille1 := 'PAIEMENTS';
        NomFeuille1 := 'ZITOUNA';
        Init_PaymentJNLLineBank1;
        lPaymentTicket.Reset();
        lPaymentTicket.SetRange("Payment Slip No.", pPaymentSlipNo);
        if lPaymentTicket.FindSet() then
            repeat
                InitIndexBank1;
                lPaymentJnlLine.init();
                lPaymentJnlLine.VALIDATE("Journal Template Name", ModeleFeuille1);
                lPaymentJnlLine.VALIDATE("Journal Batch Name", NomFeuille1);
                lPaymentJnlLine."posting date" := pdatePaymentDate;
                lPaymentJnlLine."Document type" := lPaymentJnlLine."Document type"::Payment;
                lPaymentJnlLine."Document No." := pPaymentSlipNo;
                lPaymentJnlLine.VALIDATE("Account type", lPaymentJnlLine."Account Type"::"G/L Account");
                lPaymentJnlLine."Source Code" := 'PAIEMENT';
                lPaymentJnlLine."Account No." := '532120';
                lPaymentJnlLine.VALIDATE("Payment Method Code", Format(lPaymentTicket."Payment Type"));
                lPaymentJnlLine.VALIDATE("Payment Reference", lPaymentTicket."Piece No.");
                lPaymentJnlLine.VALIDATE(Amount, lPaymentTicket.Amount);
                lPaymentJnlLine.VALIDATE("Bal. Account Type", lPaymentJnlLine."Bal. Account Type"::Customer);
                lPaymentJnlLine.Validate("Bal. Account No.", lPaymentTicket."Customer No.");
                lPaymentJnlLine."Line No." := Index;
                lPaymentJnlLine.Insert(true);
            until lPaymentTicket.Next() = 0;
        PaymentGenJnlPost.run(lPaymentJnlLine);

    end;

    procedure Init_PaymentJNLLineBank1()
    var
        lPaymentJnlLine: Record 81;
    begin
        lPaymentJnlLine.Reset();
        lPaymentJnlLine.SetFilter("Journal Batch Name", 'ZITOUNA');
        lPaymentJnlLine.SetRange("Journal Template Name", 'PAIEMENTS');
        lPaymentJnlLine.DeleteAll();

    end;

    procedure InitIndexBank1()
    var
        ModeleFeuille: text;
        NomFeuille: Text;
        NomFeuille2: Text;
        lPaymentJournalLine: Record 81;
    begin
        ModeleFeuille := 'PAIEMENTS';
        NomFeuille := 'ZITOUNA';
        lPaymentJournalLine.Reset();
        lPaymentJournalLine.SetRange("Journal Template Name", ModeleFeuille);
        lPaymentJournalLine.SetRange("Journal Batch Name", NomFeuille);
        if lPaymentJournalLine.FindLast() then
            Index := lPaymentJournalLine."Line No." + 10000
        else
            Index := 10000;
    end;

    var
        PaymentGenJnlPost: Codeunit "Gen. Jnl.-Post";
        Index: Integer;
        StyleTxt: Text;
        GeneralLedgerSetup: record "General Ledger Setup";
        BCash: Code[20];
        NoFilter: Code[20];
}
