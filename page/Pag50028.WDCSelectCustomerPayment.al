page 50028 "WDC Select Customer Payment"
{

    //******************Documentation ***************************
    //WDC01 CHG  28/10/2024  Add function to calculate RS 


    CaptionML = ENU = 'Select Customer Payment', FRA = 'Sélectionner paiement';

    SourceTable = "WDC Open Payments";
    SourceTableView = where(Status = filter("WDC Open Payment Status"::Open | "WDC Open Payment Status"::Released),
                            "Remaining Amount" = filter(<> 0));
    ApplicationArea = All;
    PageType = List;
    CardPageId = "WDC Open Payment Card";
    DeleteAllowed = false;
    ModifyAllowed = false;
    InsertAllowed = false;

    RefreshOnActivate = true;
    Editable = false;
    ShowFilter = false;
    layout
    {

        area(content)
        {
            part("WDC Total to Link"; "WDC Total to Link")
            {
                ApplicationArea = all;
            }

            // group(Control)
            // {
            //     CaptionML = ENU = 'General', FRA = 'Général';

            //     field(TotalToPay; TotalToPay)
            //     {
            //         CaptionML = ENU = 'Total Amount to apply', FRA = 'Montant total à letter';
            //         ApplicationArea = all;

            //     }

            //     field(TotalSelectedPayment; TotalSelectedPayment)
            //     {
            //         CaptionML = ENU = 'Total Selected Payment', FRA = 'Total paiements sélectionnés';
            //         ApplicationArea = all;
            //     }

            // }
            repeater(General)
            {

                field("No."; Rec."No.")
                {
                    ApplicationArea = all;

                }
                field("Posting Date"; Rec."Posting Date")
                {
                    ApplicationArea = all;

                }
                field("Payment Type"; Rec."Payment Type")
                {
                    ApplicationArea = all;
                }

                field(Amount; Rec.Amount)
                {
                    ApplicationArea = all;

                }
                field("Linked Amount"; rec."Linked Amount")
                {
                    ApplicationArea = all;

                }
                field("Remaining Amount"; rec."Remaining Amount")
                {
                    ApplicationArea = all;

                }
                field("Piece No."; Rec."Piece No.")
                {
                    ApplicationArea = all;
                }
                field("Due Date"; Rec."Due Date")
                {
                    ApplicationArea = all;
                }
                field("sell-to customerNo."; Rec."Customer No.")
                {
                    ApplicationArea = all;
                }
                field("bank code"; Rec."Bank code")
                {
                    ApplicationArea = all;
                }
                field("bank Name"; Rec."Bank Name")
                {
                    Editable = false;
                    ApplicationArea = all;
                }
                field(Status; Rec.Status)
                {
                    Editable = false;
                    ApplicationArea = all;
                }

            }
        }
    }
    actions
    {
        area(Processing)
        {
            action("New Payment")
            {
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                CaptionML = ENG = 'New payment', FRA = 'Nouveau';
                Image = New;
                ApplicationArea = All;

                trigger OnAction()
                var
                    lOpenPayment: Record "WDC Open Payments";
                    lOpenPaiementNo: Code[20];
                    lOpenPaymentCard: page "WDC Open Payment Card";
                    Text001: TextConst ENU = 'Do you want to create new payment!!!',
                                       FRA = 'Voulez-Vous créer un nouveau paiement?';
                begin
                    if Confirm(StrSubstNo(Text001)) then begin
                        lOpenPayment.Init();
                        if lOpenPayment.Insert(true) then begin
                            lOpenPaiementNo := lOpenPayment."No.";
                            lOpenPayment.Validate("Customer No.", CustomerNo);
                            lOpenPayment."Payment Type" := lOpenPayment."Payment Type"::" ";
                            if lOpenPayment.Modify() then begin
                                lOpenPayment.Reset();
                                lOpenPayment.SetRange("No.", lOpenPaiementNo);
                                if lOpenPayment.FindFirst() then begin
                                    Clear(lOpenPaymentCard);
                                    lOpenPaymentCard.SetTableView(lOpenPayment);
                                    lOpenPaymentCard.Run();
                                end;
                            end;
                        end;
                    end;
                end;
            }
            action("Apply Payment")
            {
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                CaptionML = ENG = 'Apply payment', FRA = 'Lettrer paiement';
                Image = PaymentJournal;
                ApplicationArea = All;

                trigger OnAction()
                var
                    lPayment: Record "WDC Payments Ticket";
                    lSalespersonPurch: record "Salesperson/Purchaser";
                    lTicketPaymentPage: Page "WDC Tickets Payments";
                    Text001: TextConst FRA = 'Voulez-confirmer le lettrage du montatnt %1 avec les tickets séléctionnés ',
                                       ENU = 'Do you confirm This payment!!!';
                    Text002: TextConst FRA = 'Voulez-vous calculer RS!!',
                                       ENU = 'Do you confirm Calcul RS!!';
                    lTotalPayment: Decimal;

                begin
                    if Confirm(StrSubstNo(Text001, TotalSelectedPayment)) then begin
                        SalesHeader.reset();
                        SalesHeader.SetFilter(PayUser, UserId);
                        SalesHeader.SetFilter("Sell-to Customer No.", CustomerNo);
                        if SalesHeader.FindSet() then
                            repeat
                                CurrPage.SetSelectionFilter(SelectedOpenPayments);
                                SelectedOpenPayments.SetRange("Customer No.", CustomerNo);
                                if SelectedOpenPayments.FindSet() then
                                    repeat
                                        SalesHeader.CalcFields("Ticket Amount");
                                        SelectedOpenPayments.TestField(Status, SelectedOpenPayments.Status::Released);
                                        lPayment.Init();
                                        lPayment."Order No." := SalesHeader."No.";
                                        lPayment."Payment Type" := SelectedOpenPayments."Payment Type";
                                        if SelectedOpenPayments."Remaining Amount" > SalesHeader."Ticket Amount" then begin
                                            lPayment.validate(Amount, SalesHeader."Ticket Amount");
                                            SelectedOpenPayments."Remaining Amount" := SelectedOpenPayments."Remaining Amount" - SalesHeader."Ticket Amount";
                                        end else begin
                                            lPayment.validate(Amount, SelectedOpenPayments."Remaining Amount");
                                            SelectedOpenPayments."Remaining Amount" := 0;
                                            SelectedOpenPayments.Status := SelectedOpenPayments.Status::Closed;
                                        end;
                                        lPayment."Piece No." := SelectedOpenPayments."Piece No.";
                                        lPayment."Due Date" := SelectedOpenPayments."Due Date";
                                        lPayment.Validate("Bank code", SelectedOpenPayments."Bank code");
                                        lPayment."Customer No." := SelectedOpenPayments."Customer No.";
                                        lPayment."line type" := lPayment."line type"::Payment;
                                        lPayment."Line No." := GetLineNo(lPayment."Order No.");
                                        lPayment."Link Open Payment No." := SelectedOpenPayments."No.";
                                        lPayment.Prepayment := true;
                                        lPayment."Location Code" := SelectedOpenPayments."Location Code";
                                        lPayment."Posting Date" := SelectedOpenPayments."Posting Date";
                                        lPayment.Cashier := SelectedOpenPayments.Cashier;
                                        If lPayment.Insert() then begin
                                            SelectedOpenPayments.Modify();
                                        end;
                                    //     //<<WDC01  //Demande de Marouen de commneter la partie RS lors le lettrage
                                    //     lPayment.Reset();
                                    //     lPayment.SetRange("Order No.", SalesHeader."No.");
                                    //     lPayment.SetRange("Line Type", lPayment."Line Type"::Payment);
                                    //     lPayment.SetRange("Payment Type", lPayment."Payment Type"::RS);
                                    //     if lPayment.FindSet() then
                                    //         lPayment.delete;
                                    //     if (CalculTotalPayment >= 1000) and (lPayment."Payment Type" <> lPayment."Payment Type"::"Return Amount") and
                                    //                                       (lPayment."Payment Type" <> lPayment."Payment Type"::"Return Cash") then
                                    //         if Confirm(Text002) then begin
                                    //             CalculRS;
                                    //             InsertRSLine();
                                    //             lTicketPaymentPage.Calcul_RSAfterModify(SalesHeader."No.");
                                    //         end;
                                    // // >>WDC01
                                    until (SelectedOpenPayments.Next() = 0);
                                SalesHeader.CalcFields("Ticket Amount");
                                if (SalesHeader."Ticket Amount" = 0) and (SalesHeader.Recovery) then begin
                                    SalesHeader.Recovery := false;
                                    SalesHeader.Modify();
                                end;
                            until (SalesHeader.Next() = 0);
                        CurrPage.close;
                    end;
                end;
            }
        }

    }
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        rec."Customer No." := CustomerNo;
    end;

    trigger OnAfterGetCurrRecord()
    var
    begin
        TotalSelectedPayment := 0;
        SelectedOpenPayments.SetCurrentKey("Customer No.", Status, "No.", "Remaining Amount");
        CurrPage.SetSelectionFilter(SelectedOpenPayments);
        if SelectedOpenPayments.FindSet() then
            repeat
                TotalSelectedPayment += SelectedOpenPayments."Remaining Amount";
            until SelectedOpenPayments.Next() = 0;
        CurrPage."WDC Total to Link".Page.SetSelectedPayment(TotalSelectedPayment);
        CurrPage."WDC Total to Link".Page.SetData(TotalToPay, CustomerNo);
        CurrPage."WDC Total to Link".Page.Update(false);
    end;

    trigger OnOpenPage()
    var
        lSalesHeader: Record "Sales Header";
        lSalespersonPurch: record "Salesperson/Purchaser";
    begin

        rec.SetFilter("Payment Type", '<>%1', rec."Payment Type"::" ");

        lSalespersonPurch.RESET;
        lSalespersonPurch.SetRange("Current Connected User", UserId);
        If lSalespersonPurch.FindFirst() Then begin
            Rec.SetRange("Location Code", lSalespersonPurch."Default Location Code");
        end;
        CurrPage."WDC Total to Link".Page.SetSelectedPayment(TotalSelectedPayment);
        CurrPage."WDC Total to Link".Page.SetData(TotalToPay, CustomerNo);
        CurrPage."WDC Total to Link".Page.Update(false);
        CurrPage.Update(false);
        //TotalToPay := 0;
        // SalesHeader.Reset();
        // SalesHeader.SetFilter(PayUser, UserId);
        // if SalesHeader.FindFirst() then
        //     repeat
        //         SalesHeader.CalcFields("Ticket Amount");
        //         TotalToPay += SalesHeader."Ticket Amount";
        //     until SalesHeader.Next() = 0;
    end;
    // <<WDC01
    procedure CalculTotalPayment(): Decimal
    var
        lPayment: Record "WDC Payments Ticket";
        Totalpayment: Decimal;
    begin
        lPayment.reset();
        lPayment.setrange("Order No.", SalesHeader."No.");
        lPayment.SetRange("Line Type", lPayment."Line Type"::Payment);
        lPayment.setFilter("Payment Type", '<>%1', lPayment."Payment Type"::RS);
        if lPayment.FindSet() then
            repeat
                Totalpayment := Totalpayment + lPayment.Amount + lPayment."RS Amount";
            until lPayment.Next() = 0;
        exit(Totalpayment);
    end;

    procedure CalculRS(): Decimal
    var
        lPayment: Record "WDC Payments Ticket";
        lSalesSetup: Record "Sales & Receivables Setup";
        TotalRSAmount: Decimal;
    begin
        lSalesSetup.get;
        lPayment.reset();
        lPayment.setrange("Order No.", SalesHeader."No.");
        lPayment.SetRange("Line Type", lPayment."Line Type"::Payment);
        lPayment.setFilter("Payment Type", '<>%1', lPayment."Payment Type"::RS);
        lPayment.SetRange("RS Calculated", false);
        lPayment.SetFilter(lPayment.amount, '>=%1', 1000);
        if lPayment.FindSet() then
            repeat
                lPayment."RS Amount" := (lPayment.amount * lSalesSetup."Taux RS") / 100;
                lPayment.Validate(amount, lPayment.amount - lPayment."RS Amount");
                lPayment."RS Calculated" := true;
                lPayment.Modify();
            until lPayment.Next() = 0;
    end;

    procedure InsertRSLine()
    var
        lPayment: Record "WDC Payments Ticket";
        lWDCPaymentsRS: Record "WDC Payments Ticket";
        lPayment2: Record "WDC Payments Ticket";
        TotalRSAmount: Decimal;
    begin
        lPayment.Reset();
        lPayment.SetRange("Order No.", SalesHeader."No.");
        lPayment.SetRange("Line Type", lPayment."Line Type"::Payment);
        lPayment.setFilter("Payment Type", '<>%1', lPayment."Payment Type"::RS);
        lPayment.SetRange("RS Calculated", true);
        if lPayment.FindSet() then
            repeat
                TotalRSAmount := TotalRSAmount + lPayment."RS Amount";
            until lPayment.Next() = 0;
        lWDCPaymentsRS.Init();
        lWDCPaymentsRS."Order No." := SalesHeader."No.";
        lWDCPaymentsRS."Line Type" := lWDCPaymentsRS."Line Type"::Payment;
        lWDCPaymentsRS."Payment Type" := lWDCPaymentsRS."Payment Type"::RS;
        lWDCPaymentsRS."Line No." := GetLineNo(lPayment."Order No.");
        lWDCPaymentsRS."Posting Date" := WorkDate();
        lWDCPaymentsRS."Customer No." := Rec."Customer No.";
        lWDCPaymentsRS."location code" := Rec."Location code";
        lWDCPaymentsRS.Cashier := rec.Cashier;
        lWDCPaymentsRS.validate(Amount, TotalRSAmount);
        lWDCPaymentsRS.Insert();
    end;
    // >>WDC01

    Local procedure GetLineNo(docNo: code[20]): Integer
    var
        lPaiementLine: record "WDC Payments Ticket";
    begin
        lPaiementLine.Reset();
        lPaiementLine.SetCurrentKey("Order No.", "Line No.");
        lPaiementLine.SetRange("line Type", lPaiementLine."line Type"::Payment);
        lPaiementLine.SetRange("Order No.", docNo);
        if lPaiementLine.FindLast() then
            exit(lPaiementLine."Line No." + 10000)
        else
            exit(10000);
    end;

    procedure SetData(pTotalToPay: Decimal; pCustomerNo: Code[20])
    begin
        TotalToPay := pTotalToPay;
        CustomerNo := pCustomerNo;
        CurrPage."WDC Total to Link".Page.SetData(TotalToPay, CustomerNo);
    end;

    Var
        TotalToPay: decimal;
        CustomerNo: Code[20];
        TotalSelectedPayment: decimal;
        SalesHeader: Record "Sales Header";
        SelectedOpenPayments: Record "WDC Open Payments";
}

