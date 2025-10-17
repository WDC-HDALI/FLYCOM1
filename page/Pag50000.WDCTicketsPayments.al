page 50000 "WDC Tickets Payments"
{
    //********************Documentation ***************************
    //WDC01  CHG  13/05/2024  Add funtion "Status_Control"  If the status is Released, we won't be able to do anything.
    //WDC02  CHG  24/10/2024  Add new field 
    //WDC03  CHG 25/10/2024   Add procedure updatePaiement line after delete
    //WDC04  CHG 28/10/2024   Add procedure updatePaiement line after update paiement

    ApplicationArea = All;
    CaptionML = ENU = 'Tickets Payments', FRA = 'Paiments ticket ';
    SourceTableView = sorting("Line No.", "Order No.");
    PageType = ListPart;
    SourceTable = "WDC Payments Ticket";
    UsageCategory = Tasks;
    RefreshOnActivate = true;
    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Payment Type"; Rec."Payment Type")
                {
                    ApplicationArea = all;
                    trigger OnValidate()
                    var
                        lSalesHeader: Record "Sales Header";
                        lErr01: TextConst FRA = 'Vous ne pouvez pas modifier un ticket lancé',
                                          ENU = 'You cannot modify a released ticket';
                    begin
                        lSalesHeader.Reset();
                        lSalesHeader.SetRange(lSalesHeader."No.", rec."Order No.");
                        lSalesHeader.SetRange("Document Type", lSalesHeader."Document Type"::Order);
                        lSalesHeader.setRange("Ticket Type", lSalesHeader."Ticket Type"::"Cash Ticket");
                        If lSalesHeader.FindSet() then
                            If (lSalesHeader.Status = lSalesHeader.Status::Released) then
                                Error(lErr01);
                        CurrPage.Update();
                    end;

                }
                field("Paiement Amount"; Rec.Amount)
                {
                    ApplicationArea = all;
                    trigger OnValidate()
                    var
                        lSalesHeader: Record "Sales Header";
                        lSalesLine: record "Sales Line";
                        lPayment2: record "WDC Payments Ticket";
                        lTotalAmount: decimal;
                    //<<WDC04 
                    begin
                        lSalesHeader.Reset();
                        lSalesHeader.SetRange(lSalesHeader."No.", rec."Order No.");
                        lSalesHeader.SetRange("Document Type", lSalesHeader."Document Type"::Order);
                        If lSalesHeader.FindSet() then begin
                            lSalesHeader.CalcFields("Ticket Amount", "Customer Casch Amount");
                            CurrPage.Update();
                        end;
                        lPayment2.Reset();
                        lPayment2.SetCurrentKey("Order No.", "Line type", "Payment Type", "Line No.", "Customer No.");
                        lPayment2.SetRange("Order No.", rec."Order No.");
                        lPayment2.SetRange("Line Type", rec."Line Type"::Payment);
                        lPayment2.setFilter("Payment Type", '%1', rec."Payment Type"::RS);
                        if lPayment2.Findset() then
                            if (xRec.Amount <> 0) and (xRec.amount <> Rec.Amount) then begin
                                rec."RS Amount" := 0;
                                rec."RS Calculated" := false;
                                ReinitialiseRSAfterModify;
                                Calcul_RSAfterModify(rec."Order No.");
                            end;
                        //>>WDC04 
                        CurrPage.Update(false);
                    end;
                }
                field("Piece No."; Rec."Piece No.")
                {
                    ShowMandatory = true;
                    ApplicationArea = all;
                    Editable = (Rec."Payment Type" = Rec."Payment Type"::CHEQUE) or (Rec."Payment Type" = Rec."Payment Type"::Draft) or (Rec."Payment Type" = Rec."Payment Type"::TPE);
                }
                field("Due Date"; Rec."Due Date")
                {
                    ShowMandatory = true;
                    ApplicationArea = all;
                    Editable = (Rec."Payment Type" = Rec."Payment Type"::CHEQUE) or (Rec."Payment Type" = Rec."Payment Type"::Draft) or (Rec."Payment Type" = Rec."Payment Type"::TPE);
                }
                field("sell-to customerNo."; Rec."Sell-to Customer No.")
                {
                    CaptionMl = ENG = 'Customer Name', FRA = 'Nom Client';
                    ApplicationArea = all;
                    Editable = (Rec."Payment Type" = Rec."Payment Type"::CHEQUE) or (Rec."Payment Type" = Rec."Payment Type"::Draft) or (Rec."Payment Type" = Rec."Payment Type"::TPE);
                }
                field("bank code"; Rec."Bank code")
                {
                    ShowMandatory = true;
                    ApplicationArea = all;
                    Editable = (Rec."Payment Type" = Rec."Payment Type"::CHEQUE) or (Rec."Payment Type" = Rec."Payment Type"::Draft) or (Rec."Payment Type" = Rec."Payment Type"::TPE);
                }
                field("bank Name"; Rec."Bank Name")
                {
                    Editable = false;
                    ApplicationArea = all;
                }
                field("Order No."; Rec."Order No.")
                {
                    ApplicationArea = all;
                    Editable = false;
                    CaptionML = FRA = 'N° Ticket', ENU = 'Ticket No.';
                }
                //<<WDC02
                field("RS Amount"; Rec."RS Amount")
                {
                    ApplicationArea = all;
                }
                //>>WDC02
                field("Starting balance"; Rec."Starting balance")
                {
                    ApplicationArea = all;
                }
            }

        }
    }
    actions
    {
        area(Processing)
        {

            action(Cash)
            {
                ApplicationArea = basic, suite;
                CaptionML = ENU = 'Cash payment', FRA = 'Payer espèce';
                Image = Payment;
                trigger OnAction()
                begin
                    if Confirm(StrSubstNo(Text001, Rec."Payment Type"::CASH)) then
                        AddTicketPayment(rec."Payment Type"::CASH);
                end;
            }
            action(Check)
            {
                ApplicationArea = basic, suite;
                CaptionML = ENU = 'Cheque payment', FRA = 'Payer par chèque';
                Image = Check;
                Visible = false;
                trigger OnAction()
                begin
                    if Confirm(StrSubstNo(Text001, Rec."Payment Type"::CHEQUE)) then
                        AddTicketPayment(rec."Payment Type"::CHEQUE);
                end;
            }
            action(Draft)
            {
                ApplicationArea = basic, suite;
                CaptionML = ENU = 'Draft payment', FRA = 'Payer par traite';
                Image = Payment;
                Visible = false;
                trigger OnAction()
                begin
                    if Confirm(StrSubstNo(Text001, Rec."Payment Type"::Draft)) then
                        AddTicketPayment(rec."Payment Type"::Draft);
                end;
            }
            //     action(modifylocation)
            //     {
            //         ApplicationArea = basic, suite;
            //         CaptionML = ENU = 'modifylocation', FRA = 'modifylocation';
            //         Image = Payment;
            //         //Visible = false;
            //         trigger OnAction()
            //         var
            //             lpayment: record "WDC Payments Ticket";
            //             ldate: Date;
            //         begin
            //             ldate := DMY2Date(01, 5, 2025);
            //             lpayment.Reset();
            //             lpayment.SetRange("Posting Date", ldate);
            //             lpayment.SetRange(Cashier, 'Admin01');
            //             if lpayment.FindSet() then
            //                 repeat
            //                     if CopyStr(lpayment."Customer No.", 1, 2) = 'SF' then
            //                         lpayment."Location Code" := 'SFAX'
            //                     else if CopyStr(lpayment."Customer No.", 1, 2) = 'GA' then
            //                         lpayment."Location Code" := 'GABES'
            //                     else if CopyStr(lpayment."Customer No.", 1, 2) = 'Na' then
            //                         lpayment."Location Code" := 'Nabeul'
            //                     else if CopyStr(lpayment."Customer No.", 1, 2) = 'TN' then
            //                         lpayment."Location Code" := 'TUNIS';
            //                     lpayment.Modify();
            //                 until lpayment.next = 0;


            //         end;

            // action(modify)
            // {
            //     Promoted = true;
            //     PromotedCategory = Process;
            //     PromotedIsBig = true;
            //     ApplicationArea = Suite;
            //     CaptionML = ENG = 'modify data', FRA = 'modifier donnée';
            //     Image = UpdateDescription;
            //     // Visible = IsVisible;
            //     trigger OnAction()
            //     var
            //         Text10801: TextConst FRA = 'Confirmez-vous la modificationdu retour avec le numéro %2';
            //         lSalesHeader: record 36;
            //         lpayment: record 50000;
            //         StartDate: date;
            //     begin
            //         if Confirm(StrSubstNo(Text10801)) then begin
            //             lSalesHeader.Reset();
            //             lSalesHeader.setrange("No.", 'CV2529201');
            //             lSalesHeader.setrange("Document Type", lSalesHeader."Document Type"::Order);
            //             lSalesHeader.SetRange("Ticket Type", lSalesHeader."Ticket Type"::"Cash Ticket");
            //             if lSalesHeader.FindSet() then begin
            //                 lpayment.init();
            //                 lpayment."Order No." := 'CV2529201';
            //                 lpayment."Line Type" := lpayment."Line Type"::Payment;
            //                 lpayment."Payment Type" := lpayment."Payment Type"::"Return Amount";
            //                 lpayment."Piece No." := '';
            //                 lpayment.Amount := 270;
            //                 lpayment."Sign Amount" := -270;
            //                 lpayment."Customer No." := 'SF0536';
            //                 lpayment."Line No." := 10000;
            //                 lpayment."Posting Date" := DMY2Date(18, 07, 2025);
            //                 lpayment.Cashier := 'CAISSIERSFAX1';
            //                 lpayment."Location Code" := 'SFAX';
            //                 lpayment."Link Open Payment No." := 'P25-9656';
            //                 lpayment.Prepayment := true;
            //                 lpayment.Insert();

            //             end;
            //         end;

            //     end;

            // }
        }

    }

    // trigger OnAfterGetRecord()
    // var
    //     lUserSetup: Record "User Setup";
    // begin
    //     if lUserSetup.Get(UserId) then begin
    //         If lUserSetup."Qty to invoice Visible" then
    //             IsVisible := true
    //         Else
    //             IsVisible := False;
    //     end;
    // end;

    procedure AddTicketPayment(pPaymentType: Enum "WDC Payment Type")
    var
        lPayment: Record "WDC Payments Ticket";
        lSalesHeader: Record "Sales Header";
        lPaymentTotal: Decimal;
        lTicketCard: page "WDC Sales Ticket Card";
    begin
        lPaymentTotal := 0;
        lPayment.Reset();
        lPayment.SetRange("Order No.", rec."Order No.");
        if lPayment.FindSet() then
            if lSalesHeader.get(lSalesHeader."Document Type"::Order, lPayment."Order No.") then begin
                lSalesHeader.CalcFields("Ticket amount", "Return Total Amount TTC");
                if lSalesHeader."Ticket amount" > 0 then begin
                    lPayment.Init();
                    lPayment."Line Type" := lPayment."Line Type"::Payment;
                    lPayment."Payment Type" := pPaymentType;
                    lPayment."Order No." := lSalesHeader."No.";
                    lPayment.Validate(Amount, lSalesHeader."Ticket amount");
                    lPayment."Customer No." := lSalesHeader."Sell-to Customer No.";
                    lPayment."Posting Date" := WorkDate();
                    lPayment.Cashier := lSalesHeader.Cashier;
                    lPayment."Line No." := GetLineNo(Rec."Order No.");
                    lPayment."Location Code" := lSalesHeader."Location Code";
                    lPayment.Insert(true);
                    lSalesHeader.CalcFields("Ticket Amount", "Return Total Amount TTC", "Total Amount TTC");
                    if lSalesHeader.Recovery then begin
                        lSalesHeader.Recovery := false;
                        lSalesHeader.Modify();
                    end;
                    CurrPage.Update();
                end else
                    Error(Err01);
            end;
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        lPaiement: Record "WDC Payments Ticket";
        lPaiement2: Record "WDC Payments Ticket";
        lErr01: TextConst FRA = 'Vous ne pouvez pas saisir type de paiement espèce deux fois manuellement',
                         ENU = 'You cannot enter payment type cash twice';

    begin
        rec."Line Type" := rec."Line Type"::Payment;
        rec."Line No." := GetLineNo(rec."Order No.");
        Status_Control(Rec."Order No.");
        if Rec."Payment Type" = Rec."Payment Type"::CASH then begin
            lPaiement.Reset();
            lPaiement.SetRange("Order No.", Rec."Order No.");
            lPaiement.SetRange("Line Type", rec."Line Type"::Payment);
            lPaiement.SetRange("Payment Type", Rec."Payment Type"::CASH);
            lPaiement.SetFilter("Line No.", '<>%1', rec."Line No.");
            lPaiement.SetFilter("Link Open Payment No.", '');
            if lPaiement.FindFirst() then
                Error(lErr01);
        end;
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Status_Control(Rec."Order No.");
    end;


    trigger OnDeleteRecord(): Boolean

    begin
        Status_Control(Rec."Order No.");
        UpdateRSAfterDelete;  //WDC03
        if rec."Payment Type" = rec."Payment Type"::RS then
            DeleteAllTicketPayment(rec."Order No.");

    end;

    trigger OnOpenPage()
    var
    begin
        rec.SetFilter("Payment Type", '<>%1', rec."Payment Type"::" ");
        IsEditable := (Rec."Payment Type" = Rec."Payment Type"::CHEQUE) or (Rec."Payment Type" = Rec."Payment Type"::Draft) or (Rec."Payment Type" = Rec."Payment Type"::TPE);
    end;

    procedure GetLineNo(docNo: code[20]): Integer
    var
        lPaiementLine: record 50000;
    begin
        lPaiementLine.Reset();
        lPaiementLine.SetCurrentKey("Order No.", "Line type", "Payment Type", "Line No.", "Customer No.");
        lPaiementLine.SetRange("line Type", lPaiementLine."line Type"::Payment);
        lPaiementLine.SetRange("Order No.", docNo);
        if lPaiementLine.FindLast() then
            exit(lPaiementLine."Line No." + 10000)
        else
            exit(10000);
    end;
    //<<WDC01
    procedure Status_Control(pOrderNo: Code[20])
    var
        lText001: TextConst ENU = 'You cannot modify a released ticket',
                            FRA = 'Vous ne pouvez pas modifier un ticket lancé';
        lSalesHeader: Record "Sales Header";
    begin
        if lSalesHeader.get(lSalesHeader."Document Type"::Order, pOrderNo) Then begin
            If lSalesHeader.Status = lSalesHeader.Status::Released then
                Error(lText001);
        end;
    end;
    //>>WDC01


    //<<WDC03
    procedure UpdateRSAfterDelete()
    var
        lPayment: record "WDC Payments Ticket";
        lPayment2: record "WDC Payments Ticket";
        TotalRSAmount: Decimal;
        lTicketCard: page "WDC Sales Ticket Card";
        lTotalPayment: Decimal;
        lSalesSetup: Record "Sales & Receivables Setup";
        lText001: TextConst ENU = 'RS amount is updated',
                            FRA = 'Montant RS est mis à jour';
    begin
        lPayment.Reset();
        lPayment.SetRange("Order No.", rec."Order No.");
        lPayment.SetRange("Line Type", rec."Line Type"::Payment);
        lPayment.SetRange("Payment Type", rec."Payment Type"::RS);
        if lPayment.FindSet() then begin
            if (CalculTotalpaiement() < 1000) then begin
                lPayment.delete();
            end else begin
                lPayment.Amount := CalculTotalRS(); //WDC03
                lPayment.Modify();
                currPage.Update();
            end;
        end;

        ReinitialiseRSafterdelete; //WDC03

        lPayment2.Reset();
        lPayment2.SetCurrentKey("Order No.", "Line type", "Payment Type", "Line No.", "Customer No.");
        lPayment2.SetRange("Order No.", rec."Order No.");
        lPayment2.SetRange("Line Type", rec."Line Type"::Payment);
        lPayment2.SetRange("Payment Type", rec."Payment Type"::RS);
        if lPayment2.FindFirst() then begin
            if CalculTotalpaiement() > 1000 then begin
                lPayment2.validate(Amount, CalculTotalRS());
                lPayment2.Modify();
                currPage.Update();
                Message(lText001);
            end;
        end;
    end;

    procedure DeleteAllTicketPayment(pTicketNo: Code[20])
    var
        lPayment: Record "WDC Payments Ticket";
        lSalesHeader: Record "Sales Header";
        lDialog: Dialog;
    begin
        lDialog.Open('..Ecours');
        lPayment.reset;
        lPayment.SetRange("Order No.", pTicketNo);
        lPayment.SetRange("Line Type", rec."Line Type"::Payment);
        lPayment.DeleteAll();
        lDialog.Close();
    end;

    procedure CalculTotalpaiement(): Decimal
    var
        lPayment2: record "WDC Payments Ticket";
        lTotalPayment: decimal;
    begin
        lTotalPayment := 0;
        lPayment2.Reset();
        lPayment2.SetCurrentKey("Order No.", "Line type", "Payment Type", "Line No.", "Customer No.");
        lPayment2.SetRange("Order No.", rec."Order No.");
        lPayment2.SetRange("Line Type", rec."Line Type"::Payment);
        lPayment2.setFilter("Payment Type", '<>%1', rec."Payment Type"::RS);
        lPayment2.SetFilter("Line No.", '<>%1', Rec."Line No.");
        if lPayment2.FindSet() then begin
            repeat
                lTotalPayment := lTotalPayment + lPayment2.Amount + lPayment2."RS Amount";
            until lPayment2.Next() = 0;
            exit(lTotalPayment);
        end;
    end;

    procedure CalculTotalRS(): Decimal
    var
        lPayment: record "WDC Payments Ticket";
        TotalRSAmount: Decimal;
        lSalesSetup: Record "Sales & Receivables Setup";
    begin
        TotalRSAmount := 0;
        lSalesSetup.get;
        lPayment.Reset();
        lPayment.SetCurrentKey("Order No.", "Line type", "Payment Type", "Line No.", "Customer No.");
        lPayment.SetRange("Order No.", rec."Order No.");
        lPayment.SetRange("Line Type", lPayment."Line Type"::Payment);
        lPayment.setFilter("Payment Type", '<>%1', lPayment."Payment Type"::RS);
        lPayment.SetFilter("Line No.", '<>%1', Rec."Line No.");
        lPayment.SetRange("RS Calculated", true);
        if lPayment.FindSet() then
            repeat
                TotalRSAmount := TotalRSAmount + lPayment."RS Amount";
            until lPayment.Next() = 0;
        exit(TotalRSAmount);
    end;

    Procedure ReinitialiseRSafterdelete()
     lPayment2: record "WDC Payments Ticket";
    begin
        lPayment2.Reset();
        lPayment2.SetCurrentKey("Order No.", "Line type", "Payment Type", "Line No.", "Customer No.");
        lPayment2.SetRange("Order No.", rec."Order No.");
        lPayment2.SetRange("Line Type", rec."Line Type"::Payment);
        lPayment2.setFilter("Payment Type", '<>%1', rec."Payment Type"::RS);
        lPayment2.SetFilter("Line No.", '<>%1', Rec."Line No.");
        if lPayment2.FindFirst() then begin
            if (CalculTotalpaiement() < 1000) then
                repeat
                    lPayment2.Validate(Amount, lPayment2.Amount + lPayment2."RS Amount");
                    lPayment2."RS Amount" := 0;
                    lPayment2."RS Calculated" := false;
                    lPayment2.Modify();
                    CurrPage.Update();
                until lPayment2.Next() = 0
        end;
    end;
    //>>WDC03

    //<<WDC04
    Procedure ReinitialiseRSAfterModify()
    var
        lPayment2: record "WDC Payments Ticket";
    begin
        lPayment2.Reset();
        lPayment2.SetCurrentKey("Order No.", "Line type", "Payment Type", "Line No.", "Customer No.");
        lPayment2.SetRange("Order No.", rec."Order No.");
        lPayment2.SetRange("Line Type", rec."Line Type"::Payment);
        lPayment2.setFilter("Payment Type", '<>%1', rec."Payment Type"::RS);
        if lPayment2.FindFirst() then begin
            repeat
                lPayment2.Validate(Amount, lPayment2.Amount + lPayment2."RS Amount");
                lPayment2."RS Amount" := 0;
                lPayment2."RS Calculated" := false;
                lPayment2.Modify();
                CurrPage.Update();
            until lPayment2.Next() = 0
        end;
    end;

    procedure Calcul_RSAfterModify(pOrderNo: code[20])
    var
        lWDCPaymentsRS: Record "WDC Payments Ticket";
        lSalesSetup: Record "Sales & Receivables Setup";
        lPayment: record "WDC Payments Ticket";
        TotalRSAmount: Decimal;
        lPaymentPage: page "WDC Tickets Payments";
        lText001: TextConst ENU = 'RS amount is updated',
                            FRA = 'Montant RS est mis à jour';
    begin
        lTotalPayment := 0;
        lSalesSetup.GET;
        lPayment.Reset();
        lPayment.SetRange("Order No.", pOrderNo);
        lPayment.SetRange("Line Type", lPayment."Line Type"::Payment);
        lPayment.setFilter("Payment Type", '<>%1', lPayment."Payment Type"::RS);
        if lPayment.FindSet() then
            repeat
                lTotalPayment := lTotalPayment + lPayment.amount;
            until lPayment.Next() = 0;
        lPayment.SetRange("RS Calculated", false);
        if lPayment.FindSet() then begin
            repeat
                lPayment."RS Amount" := (lPayment.amount * lSalesSetup."Taux RS") / 100;
                lPayment.Validate(amount, lPayment.amount - lPayment."RS Amount");
                lPayment."RS Calculated" := true;
                lPayment.Modify();
            until lPayment.Next() = 0;
        end;

        lPayment.Reset();
        lPayment.SetRange("Order No.", pOrderNo);
        lPayment.SetRange("Line Type", lPayment."Line Type"::Payment);
        lPayment.setFilter("Payment Type", '<>%1', lPayment."Payment Type"::RS);
        lPayment.SetRange("RS Calculated", true);
        if lPayment.FindSet() then
            repeat
                TotalRSAmount := TotalRSAmount + lPayment."RS Amount";
            until lPayment.Next() = 0;
        lWDCPaymentsRS.Reset();
        lWDCPaymentsRS.SetRange("Order No.", pOrderNo);
        lWDCPaymentsRS.SetRange("Line Type", lWDCPaymentsRS."Line Type"::Payment);
        lWDCPaymentsRS.SetRange("Payment Type", lWDCPaymentsRS."Payment Type"::RS);
        if lWDCPaymentsRS.FindSet() then
            if lTotalPayment >= 1000 then begin
                lWDCPaymentsRS.validate(Amount, TotalRSAmount);
                lWDCPaymentsRS.Modify();
                Message(lText001);
            end
            else begin
                lWDCPaymentsRS.delete();
                ReinitialiseRSAfterModify;
            end;
    end;
    //<<WDC04
    var
        IsEditable: Boolean;
        lTotalPayment: Decimal;

        Text001: TextConst ENU = 'Would you like to pay this ticket by %1',
                           FRA = 'Vous confirmez de payer la totalité de montant par %1';
        Err01: TextConst FRA = 'Vous avez réglé l''intégralité du montant du ticket',
                         ENU = 'You have paid the full amount of the ticket';
    // isvisible: Boolean;


}
