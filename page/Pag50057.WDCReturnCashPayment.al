page 50057 "WDC Return Cash Payment"
{
    //************************Documentation************************************
    //WDC01  CHG01 24/01/2025  

    ApplicationArea = All;
    CaptionML = ENG = 'Open Payment Card', FRA = 'Fiche paiement ouvert';
    PageType = StandardDialog;
    RefreshOnActivate = true;
    SourceTable = "WDC Open Payments";

    layout
    {
        area(content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = all;
                    Editable = false;
                }
                field("Customer No."; Rec."Customer No.")
                {
                    ApplicationArea = all;
                    Editable = (Rec.Status <> Rec.Status::Released);
                }
                field("Customer Name"; Rec."Customer Name")
                {
                    ApplicationArea = all;
                }
                field("Payment Type"; Rec."Payment Type")
                {
                    ApplicationArea = all;
                    Editable = false;
                }
                field(Amount; Rec.Amount)
                {
                    ApplicationArea = all;
                    MaxValue = -1; //WDC01
                    //MinValue = CashReturnMinAmount;
                    trigger OnValidate()
                    var
                        Err001: TextConst ENG = 'You must enter a cash amount less than or equal to %1',
                                  FRA = 'Vous devez enter un montant espèce inférieur ou égale à %1';
                        lReturnTicket: Page "WDC Return Ticket Card";
                    begin
                        if rec.amount < CashReturnMinAmount then
                            error(Err001, CashReturnMinAmount);
                    end;
                }
                field("Posting Date"; Rec."Posting Date")
                {
                    ApplicationArea = all;
                }
            }
        }
    }


    trigger OnClosePage()
    var
        lOpenPayment: record "WDC Open Payments";
    begin
        lOpenPayment.reset();
        lOpenPayment.SetRange("Payment Type", Rec."Payment Type"::"Return Cash");
        lOpenPayment.SetRange(Status, rec.status::Open);
        lOpenPayment.SetRange("No.", rec."No.");
        lOpenPayment.SetRange("Posting Date", rec."Posting Date");
        if lOpenPayment.findset then
            lOpenPayment.Delete();

    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        lText001: TextConst FRA = 'Voulez-vous vraiment lancer le paiement',
                           ENG = 'Are you sure you want to initiate payment';
        lOpenPayment: record "WDC Open Payments";
        lPayment: record "WDC Payments Ticket";
        lSalesperson: record "Salesperson/Purchaser";
        lsalesHeader: Record "Sales Header";

    begin
        IF CloseAction = ACTION::OK THEN begin
            rec.TestField(amount);
            if Confirm(lText001) then begin
                TotalAmount := 0;
                lOpenPayment.reset();
                lOpenPayment.SetRange("Payment Type", Rec."Payment Type"::"Return Amount");
                lOpenPayment.SetRange("Piece No.", rec."Piece No.");
                lOpenPayment.SetRange("Posting Date", rec."Posting Date");
                if lOpenPayment.FindSet() then begin
                    lOpenPayment.Validate(Amount, lOpenPayment.Amount - (Rec.Amount * -1));
                    if lOpenPayment.Amount = 0 then
                        lOpenPayment.Status := lOpenPayment.status::Closed
                    else
                        lOpenPayment.Status := lOpenPayment.status::Released;
                    lOpenPayment.Modify();
                    if lsalesHeader.get(lsalesHeader."Document Type"::"Return Order", rec."Piece No.") then begin
                        lsalesHeader.CalcFields("Ticket Amount");
                        InsertPaymentReturnLineInTicket(lsalesHeader."Ticket Amount", lsalesHeader."No.")
                    end;
                end;
            end
        end else begin
            lOpenPayment.reset();
            lOpenPayment.SetRange("Payment Type", Rec."Payment Type"::"Return Cash");
            lOpenPayment.SetRange(Status, rec.status::Open);
            lOpenPayment.SetRange("No.", rec."No.");
            lOpenPayment.SetRange("Posting Date", rec."Posting Date");
            if lOpenPayment.findset then
                lOpenPayment.Delete();
        end;
    end;

    procedure InsertPaymentReturnLineInTicket(pTotalAmount: Decimal; pReturnNo: code[20])
    var
        lSalesReturnLine: Record "Sales Line";
        lTicketNo: Code[20];
        lTotalTicketLineAmtToReturn: Decimal;
        lPayment: record "WDC Payments Ticket";
    begin
        lSalesReturnLine.Reset();
        lSalesReturnLine.SetCurrentKey("Document Type", "Document No.", "Line No.");
        lSalesReturnLine.SetRange("Document Type", lSalesReturnLine."Document Type"::"Return Order");
        lSalesReturnLine.SetRange("Document No.", pReturnNo);
        if lSalesReturnLine.FindSet() then
            repeat
                if lTicketNo <> lSalesReturnLine."Return Document No." then begin
                    lTotalTicketLineAmtToReturn := GetTotalTicket(lSalesReturnLine."Return Document No.", lSalesReturnLine."Document No.");
                    lPayment.Init();
                    lPayment."Payment Type" := lPayment."Payment Type"::"Return Cash";
                    lPayment.Validate("Customer No.", lSalesReturnLine."Sell-to Customer No.");
                    lPayment."Order No." := lSalesReturnLine."Return Document No.";
                    lPayment."Line No." := GetPaymentsLineNo(lSalesReturnLine."Return Document No.");
                    lPayment."Piece No." := pReturnNo;
                    lPayment.Validate(Amount, (lTotalTicketLineAmtToReturn / pTotalAmount) * (-1) * rec.Amount); //Diviser le total espèce  sur plusieurs tickets 
                    lPayment.Insert(true);                                                                   // proportionnelement sur le montant
                end;
                lTicketNo := lSalesReturnLine."Return Document No.";
            until lSalesReturnLine.Next() = 0;
    end;

    procedure GetTotalTicket(pTicketNo: Code[20]; pReturnTicketNo: code[20]): Decimal
    var
        lSalesReturnLine: Record "Sales Line";
        lTotalTicketLineAmtToReturn: Decimal;
    begin
        lSalesReturnLine.Reset();
        lSalesReturnLine.SetCurrentKey("Document Type", "Document No.", "Line No.");
        lSalesReturnLine.SetRange("Document Type", lSalesReturnLine."Document Type"::"Return Order");
        lSalesReturnLine.SetRange("Document No.", pReturnTicketNo);
        lSalesReturnLine.SetRange("Return Document No.", pTicketNo);
        if lSalesReturnLine.FindSet() then
            repeat
                lTotalTicketLineAmtToReturn += lSalesReturnLine."Line Amount Inc. VAT";
            until lSalesReturnLine.Next() = 0;
        Exit(lTotalTicketLineAmtToReturn);
    end;

    procedure CalculateTotalPayment(): Decimal
    var
        lOpenPayment: record "WDC Open Payments";
    begin
        TotalPayment := 0;
        lOpenPayment.reset();
        lOpenPayment.SetRange("Piece No.", rec."Piece No.");
        lOpenPayment.SetRange("Posting Date", rec."Posting Date");
        if lOpenPayment.FindSet() then
            repeat
                TotalPayment += lOpenPayment.Amount;
            until lOpenPayment.next = 0;
        exit(TotalPayment);
    end;

    procedure SetMinAmountToReturn(pAmount: Decimal)
    begin
        CashReturnMinAmount := pAmount;
    end;

    procedure GetPaymentsLineNo(docNo: code[20]): Integer
    var
        lPaiementLine: record "WDC Payments Ticket";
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

    // // //  <<WDC01
    // // trigger OnModifyRecord(): Boolean
    // // var
    // //     lSalesLine: record "Sales Line";
    // //     lPayment: record "WDC Payments Ticket";
    // //     lTotalPayment: Decimal;
    // //     ERR001: TextConst FRA = 'Montant doit être Supérieur ou égal à %1',
    // //                       ENG = 'Amount must be Greater than or equal to %1';
    // // begin
    // //     lTotalPayment := 0;
    // //     lSalesLine.Reset();
    // //     lSalesLine.SetRange("Document Type", lSalesLine."Document Type"::"Return Order");
    // //     lSalesLine.setrange("Ticket Line Type", lSalesLine."Ticket Line Type"::"Cash Return");
    // //     lSalesLine.setrange("Document No.", Rec."Piece No.");
    // //     if lSalesLine.findset then begin
    // //         // lPayment.reset();
    // //         // lPayment.SetRange("Order No.", lSalesLine."Return Document No.");
    // //         // lPayment.SetRange("Line Type", lPayment."Line Type"::Payment);
    // //         // if lPayment.FindSet() then
    // //         repeat
    // //             lTotalPayment := lTotalPayment + lSalesLine."Line Amount Inc. VAT";
    // //         until lSalesLine.Next() = 0;
    // //         if (lTotalPayment * (-1)) > rec.Amount then
    // //             Error(ERR001, lTotalPayment);
    // //     end;
    // // end;
    // // //>>WDC01


    var
        TotalPayment: decimal;
        TotalAmount: Decimal;
        TotalCashAmount: Decimal;
        CashReturnMinAmount: Decimal;
}
