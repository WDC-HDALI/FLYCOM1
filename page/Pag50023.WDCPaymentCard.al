page 50023 "WDC Payment Card"
{
    //*************Documentation*************
    //WDC01  CHG  19/07/2024  Create this Current Object

    PageType = StandardDialog;
    SourceTable = "WDC Payments Ticket";
    RefreshOnActivate = true;
    ApplicationArea = All;
    CaptionML = ENU = 'Payment Card', FRA = 'Fiche de paiement';
    SaveValues = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(PaymentType; PaymentType)
                {
                    CaptionML = ENU = 'Payment Type', FRA = 'Type de paiement';

                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        myInt: Integer;
                    begin
                        if not (PaymentType in [Rec."Payment Type"::CHEQUE, Rec."Payment Type"::Draft]) then begin
                            PieceNo := '';
                            DueDate := 0D;
                            Bankcode := '';
                            CustomerName := '';
                        end;
                    end;
                }
                field(PaymentAmount; PaymentAmount)
                {
                    ApplicationArea = all;
                    CaptionML = ENU = 'PaymentAmount', FRA = 'Montant paiement';

                    trigger OnValidate()
                    var
                        Err001: TextConst FRA = 'Le montant de paiement  %1 doit être inférieur ou égale au  montant total à payé %2',
                                          ENG = 'Payment amount %1 must be less than or equal to the total amount paid %2';
                    begin
                        if PaymentAmount > TotalToPay then
                            Error(Err001, PaymentAmount, TotalToPay);
                    end;
                }
                field(PieceNo; PieceNo)
                {
                    ApplicationArea = all;
                    CaptionML = ENU = 'Piece No.', FRA = 'N° pièce';
                    Editable = (PaymentType = PaymentType::CHEQUE) or (PaymentType = PaymentType::Draft);
                }
                field(DueDate; DueDate)
                {
                    ApplicationArea = all;
                    CaptionML = ENU = 'Due Date', FRA = 'Date d''échence';
                    Editable = (PaymentType = PaymentType::CHEQUE) or (PaymentType = PaymentType::Draft);
                }
                field(Bankcode; Bankcode)
                {
                    ApplicationArea = all;
                    CaptionML = ENU = 'Bank code', FRA = 'Code banque';
                    TableRelation = "Customer Bank Account".Code;
                    Editable = (PaymentType = PaymentType::CHEQUE) or (PaymentType = PaymentType::Draft);
                }
                field(BankName; BankName)
                {
                    ApplicationArea = all;
                    Editable = false;
                    CaptionML = ENU = 'Bank Name', FRA = 'Nom banque';
                }
                field(CustomerName; CustomerName)
                {
                    CaptionML = ENU = 'Customer Name', FRA = 'Nom client';
                    Editable = (PaymentType = PaymentType::CHEQUE) or (PaymentType = PaymentType::Draft);
                    ApplicationArea = all;
                }
                field(TotalToPay; TotalToPay)
                {
                    ApplicationArea = all;
                    Editable = false;
                    CaptionML = ENG = 'Total to Pay', FRA = 'Total ticket à payer';
                }

            }
        }

    }


    trigger OnOpenPage()

    begin
        TotalToPay := 0;
        SalesHeader.Reset();
        SalesHeader.SetFilter(PayUser, UserId);
        if SalesHeader.FindFirst() then
            repeat
                SalesHeader.CalcFields("Ticket Amount");
                TotalToPay += SalesHeader."Ticket Amount";
            until SalesHeader.Next() = 0;

    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        lPayment: Record "WDC Payments Ticket";
        lSalesHeader: Record "Sales Header";
        lSalespersonPurch: record "Salesperson/Purchaser";
        Text001: TextConst FRA = 'Voulez confirmer ce paiement',
                           ENG = 'You confirm This payment!!!';

    begin
        if CloseAction in [Action::OK] then begin
            if Confirm(Text001) then begin
                RemainingAmount := PaymentAmount;
                SalesHeader.reset();
                SalesHeader.SetFilter(PayUser, UserId);
                if SalesHeader.FindFirst() then
                    repeat
                        SalesHeader.CalcFields("Ticket Amount");
                        lPayment.Init();
                        lPayment."Order No." := SalesHeader."No.";
                        lPayment."Payment Type" := PaymentType;
                        if RemainingAmount > SalesHeader."Ticket Amount" then begin
                            lPayment.validate(Amount, SalesHeader."Ticket Amount");
                            RemainingAmount := RemainingAmount - SalesHeader."Ticket Amount";
                        end else begin
                            lPayment.validate(Amount, RemainingAmount);
                            RemainingAmount := 0;
                        end;
                        lPayment."Piece No." := PieceNo;
                        lPayment."Due Date" := DueDate;
                        lPayment.Validate("Bank code", Bankcode);
                        lPayment."Customer No." := CustomerName;
                        lPayment."line type" := lPayment."line type"::Payment;
                        lPayment."Line No." := GetLineNo(lPayment."Order No.");
                        lPayment.Insert(true);

                    until (SalesHeader.Next() = 0) OR (RemainingAmount = 0);
                TotalToPay := 0;
                PaymentAmount := 0;
                PieceNo := '';
                DueDate := 0D;
                Bankcode := '';
                BankName := '';
                CustomerName := '';
            end;
        end;
    end;

    procedure setIsCustomerPayment(pIsCustomerPayment: Boolean)
    var
    begin
        IsCustomerPayment := pIsCustomerPayment;
    end;

    procedure GetLineNo(docNo: code[20]): Integer
    var
        lPaiementLine: record 50000;
    begin
        lPaiementLine.Reset();
        lPaiementLine.SetRange("line Type", lPaiementLine."line Type"::Payment);
        lPaiementLine.SetRange("Order No.", docNo);
        if lPaiementLine.FindLast() then
            exit(lPaiementLine."Line No." + 10000)
        else
            exit(10000);
    end;

    trigger OnClosePage()

    begin
        SalesHeader.Reset();
        SalesHeader.SetFilter(PayUser, UserId);
        SalesHeader.ModifyAll(PayUser, '');
    end;



    var
        SalesHeader: Record "Sales Header";
        TotalToPay: Decimal;
        RemainingAmount: Decimal;
        PaymentType: Enum "WDC Payment Type";
        PaymentAmount: Decimal;
        PieceNo: Code[20];
        DueDate: Date;
        Bankcode: Code[20];
        BankName: Text[50];
        CustomerName: Code[20];
        IsCustomerPayment: Boolean;
}