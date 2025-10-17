page 50030 "WDC Payment List"
{
    ApplicationArea = All;
    CaptionML = ENG = 'Payments to be remitted to the Bank', FRA = 'Paiements à remis en banque';
    PageType = List;
    SourceTable = "WDC Payments Ticket";
    UsageCategory = Lists;
    SourceTableView = sorting("Due Date") order(Ascending) where("Payment Type" = filter(CHEQUE | Draft | Cash | TRANSFER | TPE),
                                                                 "Payment Slip No." = filter(= ''),
                                                                 "Amount" = filter(> 0));//"Piece No." = filter(<> '')
    Editable = false;
    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Payment Type"; Rec."Payment Type")
                {
                    ToolTip = 'Specifies the value of the Payment Type field.';
                }
                field("Customer No."; Rec."Customer No.")
                {
                    ToolTip = 'Specifies the value of the Customer No. field.', Comment = '%';
                }
                field("Sell-to Customer No."; Rec."Sell-to Customer No.")
                {
                    ToolTip = 'Specifies the value of the Paiement field.';
                    ApplicationArea = all;
                    CaptionML = ENG = 'Customer Name', FRA = 'Nom client';
                }

                field(Amount; Rec.Amount)
                {
                    ToolTip = 'Spescifies the value of the Paiement field.';
                }
                field("Piece No."; Rec."Piece No.")
                {
                    ToolTip = 'Specifies the value of the Piece No. field.', Comment = '%';
                }
                field("Bank Name"; Rec."Bank Name")
                {
                    ToolTip = 'Specifies the value of the Banque field.';
                }
                field("Bank code"; Rec."Bank code")
                {
                    ToolTip = 'Specifies the value of the Banque field.';
                }
                field("Due Date"; Rec."Due Date")
                {
                    ToolTip = 'Specifies the value of the Piece No. field.';
                }


                field("Posting Date"; Rec."Posting Date")
                {
                    ToolTip = 'Specifies the value of the Posting Date field.', Comment = '%';
                }
            }
        }
    }
    actions
    {

        area(Processing)
        {
            action(CreatePaymentSlip)
            {
                ApplicationArea = Suite;
                CaptionML = ENG = 'Create Payment Slip', FRA = 'Creer un bordereaux de paiement';
                Image = Add;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                trigger OnAction()
                var
                    lpaymentSlipCard: page 50031;
                    lPaymentSlip: record "WDC Payment Slip Header";
                    lPaymentSlip2: record "WDC Payment Slip Header";
                    lType: Enum "WDC Payment Type";
                    Err001: TextConst FRA = 'Vous devez séléctionner un seul type de paiement chéque ou traite',
                                     ENG = 'You must select only one type of payment: check or draft';
                begin
                    Clear(lpaymentSlipCard);
                    lPaymentSlip.Init();
                    GeneralLedgerSetup.GET;
                    if rec."Payment Type" = Rec."Payment Type"::CHEQUE then begin
                        lPaymentSlip."No." := NoSeriesManagement.GetNextNo(GeneralLedgerSetup."No. Payment Slip ", 0D, TRUE);
                        lPaymentSlip."Payment Slip Date" := WorkDate();
                    end
                    else begin
                        if rec."Payment Type" = Rec."Payment Type"::Draft then begin
                            lPaymentSlip."No." := NoSeriesManagement.GetNextNo(GeneralLedgerSetup."No. Payment Slip draft ", 0D, TRUE);
                            lPaymentSlip."Payment Slip Date" := WorkDate();
                        end;
                        //<<WDC01
                        if rec."Payment Type" = Rec."Payment Type"::CASH then begin
                            lPaymentSlip."No." := NoSeriesManagement.GetNextNo(GeneralLedgerSetup."No. Payment Slip Cash", 0D, TRUE);
                            lPaymentSlip."Payment Slip Date" := WorkDate();
                        end;
                        if rec."Payment Type" = Rec."Payment Type"::TPE then begin
                            lPaymentSlip."No." := NoSeriesManagement.GetNextNo(GeneralLedgerSetup."No. Payment Slip TPE", 0D, TRUE);
                            lPaymentSlip."Payment Slip Date" := WorkDate();
                        end;
                        if rec."Payment Type" = Rec."Payment Type"::TRANSFER then begin
                            lPaymentSlip."No." := NoSeriesManagement.GetNextNo(GeneralLedgerSetup."No. Payment Slip Virement", 0D, TRUE);
                            lPaymentSlip."Payment Slip Date" := WorkDate();
                        end;
                        //>>WDC01
                    end;
                    if lPaymentSlip."No." <> '' then begin
                        lPaymentSlip.Insert();
                        lPaymentSlip2.Reset();
                        lPaymentSlip2.SetRange("No.", lPaymentSlip."No.");
                        if lPaymentSlip2.FindSet() then begin
                            PaymentTicket.Reset();
                            CurrPage.SetSelectionFilter(PaymentTicket);
                            if PaymentTicket.FindSet() then begin
                                lType := PaymentTicket."Payment Type";
                                repeat
                                    if PaymentTicket."Payment Type" <> lType then
                                        Error(Err001);
                                    PaymentTicket."Payment Slip No." := lPaymentSlip2."No.";
                                    PaymentTicket.Modify();
                                until PaymentTicket.Next() = 0;

                            end;
                        end;
                        lpaymentSlipCard.SetTableView(lPaymentSlip2);
                        lpaymentSlipCard.Update();
                        lpaymentSlipCard.run;
                    end else
                        Error('Paiements à remis en banque est vide!!!');
                end;
            }

        }
    }
    procedure IsManyTypePayment(pPayment: Record "WDC Payments Ticket"): Boolean
    var
        lType: Enum "WDC Payment Type";
    begin
        pPayment.Reset();
        if pPayment.FindSet() then begin
            lType := pPayment."Payment Type";
            repeat
                if pPayment."Payment Type" <> lType then
                    exit(true);
            until PaymentTicket.Next() = 0;
            exit(false);
        end;
    end;

    // trigger OnAfterGetRecord()
    // begin
    //     rec.SetFilter("Due Date", '>=%1', WorkDate());
    // end;

    // trigger OnOpenPage()
    // begin
    //     rec.SetFilter("Due Date", '>=%1', WorkDate());
    // end;

    var
        PaymentTicket: Record "WDC Payments Ticket";
        GeneralLedgerSetup: Record "General Ledger Setup";
        NoSeriesManagement: Codeunit 396;

}

