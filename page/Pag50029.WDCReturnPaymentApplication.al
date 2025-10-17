page 50029 "WDC Return Payment Application"
{
    //**************Documentation**************
    //WDC01 HD  27/04/2024  Create the current Object

    ApplicationArea = All;
    CaptionML = ENG = 'Return Payments Application', FRA = 'Lettrage retour client';
    PageType = List;
    RefreshOnActivate = true;
    SourceTable = "Sales Header";
    SourceTableView = where("Document Type" = filter(Order),
                             "Ticket Type" = filter("WDC Ticket Type"::"Cash Ticket")
                             );
    Editable = false;
    layout
    {
        area(content)
        {
            group(Control)
            {
                CaptionML = ENU = 'General', FRA = 'Général';
                field(TotalToPay; TotalToPay)
                {
                    CaptionML = ENU = 'Total Amount to Apply', FRA = 'Montant total à letter';
                    ApplicationArea = all;
                }

                field(TotalPayment; TotalPayment)
                {
                    CaptionML = ENU = 'Return Amount', FRA = 'Montant retour';
                    ApplicationArea = all;
                }

            }
            repeater(General)
            {
                field("Ticket No."; rec."No.")
                {
                    CaptionML = ENU = 'Ticket No.', FRA = 'N° Ticket';
                    ApplicationArea = All;
                }
                field("Cutomer No."; rec."Sell-to Customer No.")
                {
                    CaptionML = ENU = 'Customer No.', FRA = 'N° Client';
                    ApplicationArea = All;

                }
                field("Cashier"; rec."Cashier")
                {
                    ApplicationArea = All;
                }
                field("Customer Casch Amount"; rec."Customer Casch Amount")
                {
                    ApplicationArea = All;
                }
                field("Ticket Amount"; Rec."Ticket Amount")
                {
                    ApplicationArea = All;
                    StyleExpr = StyleTxt;
                }
                field("Location Code"; Rec."Location Code")
                {
                    ApplicationArea = All;
                }
                field("Ticket Date "; rec."Order Date")
                {
                    CaptionML = ENU = 'Ticket Date', FRA = 'Date ticket';
                    ApplicationArea = All;
                }
                field("Total Amount TTC"; rec."Total Amount TTC")
                {
                    CaptionML = ENU = 'Total Ticket amount', FRA = 'Montant total ticket';
                    ApplicationArea = All;
                }
                field("Cutomer Name"; rec."Sell-to Customer Name")
                {
                    CaptionML = ENU = 'Customer Name', FRA = 'Nom client';
                    ApplicationArea = All;
                }

            }
        }

    }
    actions
    {

        area(Processing)
        {
            // action("Select Payment")
            // {
            //     Promoted = true;
            //     PromotedCategory = Process;
            //     PromotedIsBig = true;
            //     CaptionML = ENG = 'Select Payment', FRA = 'Sélectionner paiment';
            //     Image = PaymentJournal;
            //     ApplicationArea = All;
            //     trigger OnAction()
            //     var
            //         lpaymentList: page "WDC Select Customer Payment";
            //         lOpenPayment: record "WDC Open Payments";
            //     begin
            //         SalesHeader.Reset();
            //         SalesHeader.SetRange(PayUser, UserId);
            //         SalesHeader.ModifyAll(PayUser, '');
            //         SalesHeader.Reset();
            //         CurrPage.SetSelectionFilter(SalesHeader);
            //         SalesHeader.ModifyAll(PayUser, UserId);
            //         Clear(lpaymentList);
            //         lOpenPayment.Reset();
            //         lOpenPayment.SetRange("Customer No.", Rec."Sell-to Customer No.");
            //         lOpenPayment.SetRange(Status, lOpenPayment.Status::Released);
            //         if lOpenPayment.FindFirst() Then;
            //         lpaymentList.SetTableView(lOpenPayment);
            //         lpaymentList.run;

            //     end;
            // }

            action("Apply Payment")
            {
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                CaptionML = ENG = 'Apply Return Amount', FRA = 'Lettrer montant retour';
                Image = PaymentJournal;
                ApplicationArea = All;

                trigger OnAction()
                var
                    lPayment: Record "WDC Payments Ticket";
                    lSalespersonPurch: record "Salesperson/Purchaser";
                    lTicketPaymentPage: Page "WDC Tickets Payments";
                    lText001: TextConst FRA = 'Voulez-confirmer le lettrage du montatnt %1 avec les tickets séléctionnés ',
                                       ENU = 'Do you confirm This payment!!!';
                    lText002: TextConst FRA = 'Voulez-vous calculer RS!!',
                                       ENU = 'Do you confirm Calcul RS!!';
                    lText003: TextConst FRA = 'Votre montant retour a été lettré',
                                       ENU = 'Your Return Amount has been linked';
                    lTotalPayment: Decimal;
                    lSalesHeader: Record "Sales Header";
                    lReturnOpenPayments: Record "WDC Open Payments";
                begin
                    if Confirm(StrSubstNo(lText001, TotalToPay)) then begin
                        lReturnOpenPayments.reset;
                        lReturnOpenPayments.SetRange("Payment Type", lReturnOpenPayments."Payment Type"::"Return Amount");
                        lReturnOpenPayments.SetRange("Piece No.", CurrentReturnNo);
                        if lReturnOpenPayments.FindFirst() then begin
                            CurrPage.SetSelectionFilter(lSalesHeader);
                            if lSalesHeader.FindSet() then
                                repeat
                                    if lReturnOpenPayments."Remaining Amount" > 0 then begin
                                        lSalesHeader.CalcFields("Ticket Amount");
                                        lPayment.Init();
                                        lPayment."Order No." := lSalesHeader."No.";
                                        lPayment."Payment Type" := lReturnOpenPayments."Payment Type";
                                        if lReturnOpenPayments."Remaining Amount" > lSalesHeader."Ticket Amount" then begin
                                            lPayment.validate(Amount, lSalesHeader."Ticket Amount");
                                            lReturnOpenPayments."Remaining Amount" := lReturnOpenPayments."Remaining Amount" - lSalesHeader."Ticket Amount";
                                        end else begin
                                            lPayment.validate(Amount, lReturnOpenPayments."Remaining Amount");
                                            lReturnOpenPayments."Remaining Amount" := 0;
                                            lReturnOpenPayments.Status := lReturnOpenPayments.Status::Closed;
                                        end;
                                        lPayment."Piece No." := lReturnOpenPayments."Piece No.";
                                        lPayment."Due Date" := lReturnOpenPayments."Due Date";
                                        lPayment.Validate("Bank code", lReturnOpenPayments."Bank code");
                                        lPayment."Customer No." := lReturnOpenPayments."Customer No.";
                                        lPayment."line type" := lPayment."line type"::Payment;
                                        lPayment."Line No." := GetLineNo(lPayment."Order No.");
                                        lPayment."Link Open Payment No." := lReturnOpenPayments."No.";
                                        lPayment.Prepayment := true;
                                        lPayment."Location Code" := lReturnOpenPayments."Location Code";
                                        lPayment."Posting Date" := lReturnOpenPayments."Posting Date";
                                        lPayment.Cashier := lReturnOpenPayments.Cashier;
                                        If lPayment.Insert() then begin
                                            lReturnOpenPayments.Modify();
                                        end;
                                        //<<WDC01
                                        lPayment.Reset();
                                        lPayment.SetRange("Order No.", lSalesHeader."No.");
                                        lPayment.SetRange("Line Type", lPayment."Line Type"::Payment);
                                        lPayment.SetRange("Payment Type", lPayment."Payment Type"::RS);
                                        if lPayment.FindSet() then
                                            lPayment.delete;
                                        if (TotalToPay >= 1000) and (lPayment."Payment Type" <> lPayment."Payment Type"::"Return Amount") and
                                                                          (lPayment."Payment Type" <> lPayment."Payment Type"::"Return Cash") then
                                            if Confirm(lText002) then begin
                                                CalculRS;
                                                InsertRSLine();
                                                lTicketPaymentPage.Calcul_RSAfterModify(lSalesHeader."No.");
                                            end;
                                        // >>WDC01
                                        lSalesHeader.CalcFields("Ticket Amount");
                                        if (lSalesHeader."Ticket Amount" = 0) and (lSalesHeader.Recovery) then begin
                                            lSalesHeader.Recovery := false;
                                            lSalesHeader.Modify();
                                        end;
                                    end;
                                until (lSalesHeader.Next() = 0) or (lReturnOpenPayments."Remaining Amount" = 0);
                            Message(lText003);
                            CurrPage.Close();
                        end;
                    end;
                end;
            }
        }

    }

    trigger OnOpenPage()
    var
        lCustomer: Record Customer;
    begin
        Rec.CalcFields(rec."Ticket Amount");
        Rec.SetFilter("Ticket Amount", '>%1', 0);
    end;

    trigger OnAfterGetCurrRecord()
    var
        lSalesHeader: Record "Sales Header";
    Begin
        TotalToPay := 0;
        Rec.CalcFields(rec."Ticket Amount");
        rec.SetFilter("Ticket Amount", '>%1', 0);

        CurrPage.SetSelectionFilter(lSalesHeader);
        if lSalesHeader.FindFirst() then
            repeat
                lSalesHeader.CalcFields("Ticket Amount");
                TotalToPay += lSalesHeader."Ticket Amount";
            until lSalesHeader.Next() = 0;
    end;

    trigger OnAfterGetRecord()
    var
        lSalesHeader: Record "Sales Header";
    Begin
        //TotalToPay := 0;
        StyleTxt := Color();
        Rec.CalcFields(rec."Ticket Amount");
        rec.SetFilter("Ticket Amount", '>%1', 0);

        // CurrPage.SetSelectionFilter(lSalesHeader);
        // if lSalesHeader.FindFirst() then
        //     repeat
        //         lSalesHeader.CalcFields("Ticket Amount");
        //         TotalToPay += lSalesHeader."Ticket Amount";
        //     until lSalesHeader.Next() = 0;
    end;

    procedure Color(): text[30]
    begin
        if rec."Ticket Amount" > 0 then
            exit('unfavorable');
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
        lWDCPaymentsRS."Customer No." := CustomerCode;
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

    procedure SetNeededVariable(pCustomerCode: Code[20]; pReturnNo: code[20]; pTotalPayment: Decimal)
    begin
        CustomerCode := pCustomerCode;
        CurrentReturnNo := pReturnNo;
        TotalPayment := pTotalPayment;
    end;

    var
        StyleTxt: Text;
        SalesHeader: record "Sales Header";
        TotalToPay: decimal;
        TotalPayment: decimal;
        CustomerCode: Code[20];
        CurrentReturnNo: Code[20];


}
