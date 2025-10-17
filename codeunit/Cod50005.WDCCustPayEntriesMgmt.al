codeunit 50005 "WDC Cust. Pay. Entries Mgmt."
{
    trigger OnRun()
    begin
        CreateTicketPaymentEntries
    end;

    procedure CreateTicketPaymentEntries()
    var
        Postingdate: Date;
        lDate: Record Date;
        window: Dialog;
    begin
        Customer.Reset();
        Customer.SetCurrentKey("No.");
        Customer.SetFilter("No.", '<>CL*');
        if Customer.FindFirst() then
            repeat
                Customer.CalcFields("Last Cumul Amount");
                Customer.CalcFields("Customer Amount");
                Customer.CalcFields("Open Payments");
                if Customer."Last Cumul Amount" <> Customer."Customer Amount" - Customer."Open Payments" then begin
                    window.Open('deleting..');
                    CustPayEntries.reset;
                    CustPayEntries.SetFilter("Customer No.", Customer."No.");
                    CustPayEntries.DeleteAll();
                    window.close;

                    window.Open('Creating..');
                    Cumul := 0;
                    lDate.Reset();
                    lDate.SetRange("Period Type", lDate."Period Type"::Date);
                    lDate.SetFilter("Period Start", '%1..%2', 20250501D, WorkDate());
                    if lDate.FindFirst() then
                        repeat
                            CreateTicketPaymentEntries(lDate."Period Start", Customer."No.");
                            CreateOpenPaymentEntries(lDate."Period Start", Customer."No.");
                        until lDate.Next() = 0;
                    window.close;
                end;
            until Customer.Next() = 0;


    end;

    procedure CreateCustomerPaymentEntries(pCustomerNo: code[20])
    var
        Postingdate: Date;
        lDate: Record Date;
        window: Dialog;
    begin
        window.Open('deleting..');
        CustPayEntries.reset;
        CustPayEntries.SetFilter("Customer No.", pCustomerNo);
        CustPayEntries.DeleteAll();
        window.close;

        window.Open('Creating..');

        Customer.Reset();
        Customer.SetCurrentKey("No.");
        Customer.SetFilter("No.", pCustomerNo);
        if Customer.FindFirst() then
            repeat
                Cumul := 0;
                lDate.Reset();
                lDate.SetRange("Period Type", lDate."Period Type"::Date);
                lDate.SetFilter("Period Start", '%1..%2', 20250501D, WorkDate());
                if lDate.FindFirst() then
                    repeat
                        CreateTicketPaymentEntries(lDate."Period Start", Customer."No.");
                        CreateOpenPaymentEntries(lDate."Period Start", Customer."No.");
                    until lDate.Next() = 0;
            until Customer.Next() = 0;

        window.close;
    end;

    procedure CreateTicketPaymentEntries(pPostingDate: Date; pCustomerNo: code[20])
    var
        lSalesHeader: Record "Sales Header";
        lCustomer: Record Customer;
        lCustPaymentEntries: Record "WDC Customer Payment Entries";
    begin
        PaymentTicket.Reset();
        PaymentTicket.SetCurrentKey("Posting Date", "Customer No.", "Order No.", "Line Type", "Payment Type");
        PaymentTicket.SetRange("Posting Date", pPostingDate);
        PaymentTicket.SetRange("Customer No.", pCustomerNo);
        PaymentTicket.SetFilter("Line Type", '<>%1 & <>%2', PaymentTicket."Line Type"::"Return Line", PaymentTicket."Line Type"::"Sales Discount");
        PaymentTicket.SetFilter("Payment Type", '<>%1 & <>%2', PaymentTicket."Payment Type"::"Return Cash", PaymentTicket."Payment Type"::"Return Amount");
        PaymentTicket.SetRange(Prepayment, false);
        if PaymentTicket.findset then
            repeat
                If lCustomer.get(PaymentTicket."Customer No.") then
                    if (PaymentTicket."Line Type" = PaymentTicket."Line Type"::Sales) or
                     (PaymentTicket."Line Type" = PaymentTicket."Line Type"::Payment) then begin
                        lSalesHeader.get(lSalesHeader."Document Type"::Order, PaymentTicket."Order No.");
                        lSalesHeader.CalcFields("Total Amount TTC");
                    end;
                if (PaymentTicket."Line Type" <> PaymentTicket."Line Type"::Sales) then begin
                    CustPayEntries.Init();
                    CustPayEntries."Entry No." := GetEntryNo;
                    CustPayEntries."Customer No." := PaymentTicket."Customer No.";
                    CustPayEntries."Customer Name" := lCustomer.Name;
                    CustPayEntries."Document No." := PaymentTicket."Order No.";
                    CustPayEntries."Posting Date" := PaymentTicket."Posting Date";
                    CustPayEntries."Due Date" := PaymentTicket."Due Date";
                    CustPayEntries."Payment Type" := PaymentTicket."Payment Type";
                    CustPayEntries."Line Type" := PaymentTicket."Line Type";
                    CustPayEntries."Ticket Payment Line No." := PaymentTicket."Line No.";
                    CustPayEntries."Piece No." := PaymentTicket."Piece No.";
                    CustPayEntries.Validate("Bank code", PaymentTicket."Bank code");
                    CustPayEntries."Location Code" := PaymentTicket."Location Code";
                    CustPayEntries.Cashier := PaymentTicket.Cashier;
                    CustPayEntries."SalesPerson Code" := lSalesHeader.Salesperson;
                    CustPayEntries.Amount := PaymentTicket."Sign Amount";
                    Cumul += PaymentTicket."Sign Amount";
                    CustPayEntries.Cumul := Cumul;
                    CustPayEntries.Status := lSalesHeader.Status;
                    CustPayEntries."Source Table" := CustPayEntries."Source Table"::"Payment Ticket";
                    If CustPayEntries.Insert() then begin
                        PaymentTicket."Cust. Payment entry No." := CustPayEntries."Entry No.";
                        PaymentTicket.Modify();
                    end;

                end else if (PaymentTicket."Line Type" = PaymentTicket."Line Type"::Sales) then begin
                    lCustPaymentEntries.Reset;
                    lCustPaymentEntries.SetRange("Document No.", PaymentTicket."Order No.");
                    lCustPaymentEntries.SetRange("Line Type", lCustPaymentEntries."Line Type"::Sales);
                    lCustPaymentEntries.SetRange("Payment Type", lCustPaymentEntries."Payment Type"::" ");
                    if Not lCustPaymentEntries.FindFirst() then begin
                        CustPayEntries.Init();
                        CustPayEntries."Entry No." := GetEntryNo;
                        CustPayEntries."Customer No." := PaymentTicket."Customer No.";
                        CustPayEntries."Customer Name" := lCustomer.Name;
                        CustPayEntries."Document No." := PaymentTicket."Order No.";
                        CustPayEntries."Posting Date" := PaymentTicket."Posting Date";
                        // CustPayEntries."Due Date" := PaymentTicket."Due Date";
                        CustPayEntries."Payment Type" := PaymentTicket."Payment Type";
                        CustPayEntries."Line Type" := PaymentTicket."Line Type";
                        CustPayEntries."Ticket Payment Line No." := PaymentTicket."Line No.";
                        CustPayEntries."Piece No." := PaymentTicket."Piece No.";
                        CustPayEntries.Validate("Bank code", PaymentTicket."Bank code");
                        CustPayEntries."Location Code" := PaymentTicket."Location Code";
                        CustPayEntries.Cashier := PaymentTicket.Cashier;
                        CustPayEntries."SalesPerson Code" := lSalesHeader.Salesperson;
                        CustPayEntries.Amount := lSalesHeader."Total Amount TTC";
                        CustPayEntries.Cumul := CalcCustomerCumul(pCustomerNo, CustPayEntries."Entry No.") + lSalesHeader."Total Amount TTC";
                        CustPayEntries.Status := lSalesHeader.Status;
                        CustPayEntries."Source Table" := CustPayEntries."Source Table"::"Payment Ticket";
                        If CustPayEntries.Insert() then;
                    end
                    else begin
                        lCustPaymentEntries."Posting Date" := PaymentTicket."Posting Date";
                        lCustPaymentEntries."Due Date" := PaymentTicket."Due Date";
                        lCustPaymentEntries."Payment Type" := PaymentTicket."Payment Type";
                        lCustPaymentEntries."Line Type" := PaymentTicket."Line Type";
                        lCustPaymentEntries."Ticket Payment Line No." := PaymentTicket."Line No.";
                        lCustPaymentEntries."Customer No." := PaymentTicket."Customer No.";
                        lCustPaymentEntries."Customer Name" := lCustomer.Name;
                        lCustPaymentEntries.Amount := lSalesHeader."Total Amount TTC";
                        lCustPaymentEntries.Status := lSalesHeader.Status;
                        lCustPaymentEntries.Cumul := CalcCustomerCumul(PaymentTicket."Customer No.",
                         lCustPaymentEntries."Entry No.") + PaymentTicket."Sign Amount";///ICI
                        lCustPaymentEntries.modify;
                        // CUCustPayEntries.UpdateCumulEntries(pEntryNo, PaymentTicket."Customer No.");
                    end;

                    PaymentTicket."Cust. Payment entry No." := lCustPaymentEntries."Entry No.";
                    PaymentTicket.Modify();
                end;
            until PaymentTicket.Next() = 0;
    end;

    procedure InsertTicketPaymentEntry(pOrderNo: code[20];
        pLineType: Enum "WDC Payment Line Type";
        pPaymentType: Enum "WDC Payment Type";
        pLineNo: Integer;
        pCustomerNo: Code[20];
        pAmount: Decimal;
        PPostingDate: Date)
    var
        lSalesHeader: Record "Sales Header";
        lCustomer: Record Customer;
    begin
        if pLineType = pLineType::Sales then
            lSalesHeader.get(lSalesHeader."Document Type"::Order, pOrderNo)
        else if pLineType = pLineType::"Return Line" then
            lSalesHeader.get(lSalesHeader."Document Type"::"Return Order", pOrderNo);
        if PaymentTicket.Get(pOrderNo, pLineType, pPaymentType, pLineNo, pCustomerNo) then begin
            CustPayEntries.Init();
            CustPayEntries."Entry No." := GetEntryNo;
            CustPayEntries."Customer No." := pCustomerNo;
            If lCustomer.get(pCustomerNo) then
                CustPayEntries."Customer Name" := lCustomer.Name;
            CustPayEntries."Document No." := pOrderNo;
            CustPayEntries."Posting Date" := PPostingDate;
            // CustPayEntries."Due Date" := PaymentTicket."Due Date";
            CustPayEntries."Payment Type" := pPaymentType;
            CustPayEntries."Line Type" := pLineType;
            CustPayEntries."Ticket Payment Line No." := pLineNo;
            CustPayEntries."Piece No." := PaymentTicket."Piece No.";
            CustPayEntries.Validate("Bank code", PaymentTicket."Bank code");
            CustPayEntries."Location Code" := PaymentTicket."Location Code";
            CustPayEntries.Cashier := PaymentTicket.Cashier;
            CustPayEntries."SalesPerson Code" := lSalesHeader.Salesperson;
            CustPayEntries.Amount := pAmount;
            CustPayEntries.Cumul := CalcCustomerCumul(pCustomerNo, CustPayEntries."Entry No.") + pAmount;
            CustPayEntries.Status := lSalesHeader.Status;
            CustPayEntries."Source Table" := CustPayEntries."Source Table"::"Payment Ticket";
            If CustPayEntries.Insert() then begin

                PaymentTicket."Cust. Payment entry No." := CustPayEntries."Entry No.";
                PaymentTicket.Modify();
            end;
        end;
    end;


    procedure UpdateTicketPaymentEntries(pOrderNo: code[20]; pEntryNo: Integer)
    var
        lSalesHeader: Record "Sales Header";
        lCustomer: Record Customer;
    begin
        PaymentTicket.Reset();
        PaymentTicket.SetCurrentKey("Posting Date", "Customer No.", "Order No.", "Line Type", "Payment Type");
        PaymentTicket.SetRange("Cust. Payment entry No.", pEntryNo);
        PaymentTicket.SetRange("Order No.", pOrderNo);
        PaymentTicket.SetFilter("Line Type", '<>%1', PaymentTicket."Line Type"::"Return Line");
        PaymentTicket.SetFilter("Payment Type", '<>%1', PaymentTicket."Payment Type"::"Return Cash");
        PaymentTicket.SetRange(Prepayment, false);
        if PaymentTicket.findset then Begin
            if PaymentTicket."Line Type" = PaymentTicket."Line Type"::Sales then
                lSalesHeader.get(lSalesHeader."Document Type"::Order, PaymentTicket."Order No.");

            if CustPayEntries.Get(pEntryNo) then begin
                CustPayEntries."Posting Date" := PaymentTicket."Posting Date";
                CustPayEntries."Due Date" := PaymentTicket."Due Date";
                CustPayEntries."Payment Type" := PaymentTicket."Payment Type";
                CustPayEntries."Line Type" := PaymentTicket."Line Type";
                CustPayEntries."Ticket Payment Line No." := PaymentTicket."Line No.";

                CustPayEntries."Customer No." := PaymentTicket."Customer No.";
                If lCustomer.get(PaymentTicket."Customer No.") then
                    CustPayEntries."Customer Name" := lCustomer.Name;

                if PaymentTicket."Line Type" <> PaymentTicket."Line Type"::Sales then begin
                    CustPayEntries.Amount := PaymentTicket."Sign Amount";
                    CustPayEntries.Cumul := CalcCustomerCumul(PaymentTicket."Customer No.", pEntryNo) + PaymentTicket."Sign Amount"
                End else begin
                    lSalesHeader.CalcFields("Total Amount TTC");
                    CustPayEntries.Amount := lSalesHeader."Total Amount TTC";
                    CustPayEntries.Cumul := CalcCustomerCumul(PaymentTicket."Customer No.", pEntryNo) + lSalesHeader."Total Amount TTC"
                    // CUCustPayEntries.UpdateCumulEntries(pEntryNo, PaymentTicket."Customer No.");
                end;

                CustPayEntries.Status := lSalesHeader.Status;
                CustPayEntries."Piece No." := PaymentTicket."Piece No.";
                CustPayEntries.Validate("Bank code", PaymentTicket."Bank code");
                CustPayEntries."Location Code" := PaymentTicket."Location Code";
                CustPayEntries.Cashier := PaymentTicket.Cashier;
                CustPayEntries."SalesPerson Code" := lSalesHeader.Salesperson;
                CustPayEntries.Modify();
            End else begin
                if (PaymentTicket."Line Type" <> PaymentTicket."Line Type"::"Return Line") and
                (PaymentTicket."Payment Type" <> PaymentTicket."Payment Type"::"Return Amount") and
                   (PaymentTicket."Payment Type" <> PaymentTicket."Payment Type"::"Return Cash") and (Not PaymentTicket.Prepayment) then
                    CUCustPayEntries.InsertTicketPaymentEntry(PaymentTicket."Order No.", PaymentTicket."Line Type",
                                     PaymentTicket."Payment Type", PaymentTicket."Line No.", PaymentTicket."Customer No.", PaymentTicket."Sign Amount", PaymentTicket."Posting Date");//06092025

            end;
        end;
    end;

    procedure CreateOpenPaymentEntries(pPostingDate: Date; pCustomerNo: code[20])
    var
    begin
        OpenPayment.Reset();
        OpenPayment.SetCurrentKey("Posting Date", "No.");
        OpenPayment.SetRange("Posting Date", pPostingDate);
        OpenPayment.SetRange("Customer No.", pCustomerNo);
        if OpenPayment.FindSet() then
            repeat
                CustPayEntries.Init();
                CustPayEntries."Entry No." := GetEntryNo;
                CustPayEntries."Customer No." := OpenPayment."Customer No.";
                CustPayEntries."Customer Name" := OpenPayment."Customer Name";
                CustPayEntries."Document No." := OpenPayment."No.";
                CustPayEntries."Piece No." := OpenPayment."Piece No.";
                CustPayEntries.Validate("Bank code", OpenPayment."Bank code");
                CustPayEntries."Location Code" := OpenPayment."Location Code";
                CustPayEntries.Cashier := OpenPayment.Cashier;
                CustPayEntries."Posting Date" := OpenPayment."Posting Date";
                CustPayEntries."Due Date" := OpenPayment."Due Date";
                CustPayEntries."Payment Type" := OpenPayment."Payment Type";
                CustPayEntries."Line Type" := CustPayEntries."Line Type"::"Open Payment";
                CustPayEntries.Amount := OpenPayment."Amount" * -1;
                if CustPayEntries."Payment Type" = CustPayEntries."Payment Type"::"Return Amount" then
                    CustPayEntries.Status := CustPayEntries.Status::Released
                else
                    CustPayEntries.Status := OpenPayment.Status;

                if OpenPayment.Status <> OpenPayment.Status::Canceled then
                    Cumul += OpenPayment.Amount * -1
                else
                    Cumul := CalcCustomerCumul(OpenPayment."Customer No.", CustPayEntries."Entry No."); //- OpenPayment.Amount * -1;

                CustPayEntries.Cumul := Cumul;
                CustPayEntries."Source Table" := CustPayEntries."Source Table"::"Open Payments";
                if CustPayEntries.Insert() then begin
                    OpenPayment."Cust. Payment entry No." := CustPayEntries."Entry No.";
                    OpenPayment.Modify();
                end;

            until OpenPayment.Next() = 0;
    end;



    procedure InsertOpenPaymentEntry(pPaymentNo: code[20])
    var
        lCustomer: Record Customer;
    begin
        OpenPayment.Reset();
        OpenPayment.SetCurrentKey("Posting Date", "No.");
        OpenPayment.SetRange("No.", pPaymentNo);
        if OpenPayment.FindSet() then begin
            CustPayEntries.Init();
            CustPayEntries."Entry No." := GetEntryNo;
            CustPayEntries."Customer No." := OpenPayment."Customer No.";
            If lCustomer.get(OpenPayment."Customer No.") then
                CustPayEntries."Customer Name" := lCustomer.name;
            CustPayEntries."Document No." := OpenPayment."No.";
            CustPayEntries."Piece No." := OpenPayment."Piece No.";
            CustPayEntries.Validate("Bank code", OpenPayment."Bank code");
            CustPayEntries."Location Code" := OpenPayment."Location Code";
            CustPayEntries.Cashier := OpenPayment.Cashier;
            CustPayEntries."Posting Date" := OpenPayment."Posting Date";
            CustPayEntries."Due Date" := OpenPayment."Due Date";
            CustPayEntries."Payment Type" := OpenPayment."Payment Type";
            CustPayEntries."Line Type" := CustPayEntries."Line Type"::"Open Payment";
            CustPayEntries.Amount := OpenPayment."Amount" * -1;
            if CustPayEntries."Payment Type" = CustPayEntries."Payment Type"::"Return Amount" then
                CustPayEntries.Status := CustPayEntries.Status::Released
            else
                CustPayEntries.Status := OpenPayment.Status;
            CustPayEntries."Source Table" := CustPayEntries."Source Table"::"Open Payments";
            CustPayEntries.Cumul := CalcCustomerCumul(OpenPayment."Customer No.", CustPayEntries."Entry No.") + OpenPayment.Amount * -1;
            if CustPayEntries.Insert() then begin
                OpenPayment."Cust. Payment entry No." := CustPayEntries."Entry No.";
                OpenPayment.Modify();
            end;
        end;
    end;

    procedure UpdateOpenPaymentEntries(pPaymentNo: code[20]; pEntryNo: Integer)
    var
        lCustomer: Record Customer;
    begin
        CustPayEntries.Reset();
        CustPayEntries.SetCurrentKey("Customer No.", "Entry No.");
        CustPayEntries.SetRange("Entry No.", pEntryNo);
        if CustPayEntries.FindFirst() then begin
            OpenPayment.Reset();
            OpenPayment.SetCurrentKey("Posting Date", "No.");
            OpenPayment.SetRange("No.", pPaymentNo);
            if OpenPayment.FindSet() then begin
                CustPayEntries."Customer No." := OpenPayment."Customer No.";
                CustPayEntries."Customer Name" := OpenPayment."Customer Name";
                CustPayEntries."Posting Date" := OpenPayment."Posting Date";
                CustPayEntries."Due Date" := OpenPayment."Due Date";
                CustPayEntries."Piece No." := OpenPayment."Piece No.";
                CustPayEntries.Validate("Bank code", OpenPayment."Bank code");
                CustPayEntries."Location Code" := OpenPayment."Location Code";
                CustPayEntries.Cashier := OpenPayment.Cashier;
                CustPayEntries."Payment Type" := OpenPayment."Payment Type";
                CustPayEntries."Line Type" := CustPayEntries."Line Type"::"Open Payment";
                CustPayEntries.Amount := OpenPayment."Amount" * -1;
                if CustPayEntries."Payment Type" = CustPayEntries."Payment Type"::"Return Amount" then
                    CustPayEntries.Status := CustPayEntries.Status::Released
                else
                    CustPayEntries.Status := OpenPayment.Status;
                if CustPayEntries.Status <> CustPayEntries.Status::Canceled then
                    CustPayEntries.Cumul := CalcCustomerCumul(OpenPayment."Customer No.", pEntryNo) + OpenPayment.Amount * -1;

                CustPayEntries."Source Table" := CustPayEntries."Source Table"::"Open Payments";
                CustPayEntries.modify();
            end;
        end else
            InsertOpenPaymentEntry(pPaymentNo);
    end;

    procedure GetEntryNo(): Integer
    var
        lCustPayEntries: record "WDC Customer Payment Entries";
    begin
        lCustPayEntries.Reset();
        lCustPayEntries.SetCurrentKey("Entry No.");
        if lCustPayEntries.FindLast() then
            exit(lCustPayEntries."Entry No." + 1)
        else
            exit(1);
    end;

    procedure CalcCustomerCumul(pCustomerNo: Code[20]; pLastEntry: integer): Decimal
    var
        lCustPayEntries: record "WDC Customer Payment Entries";
    begin
        lCustPayEntries.Reset();
        lCustPayEntries.SetCurrentKey("Customer No.", "Entry No.");
        lCustPayEntries.SetRange("Customer No.", pCustomerNo);
        lCustPayEntries.SetFilter(Status, '<>%1', lCustPayEntries.Status::Canceled);
        lCustPayEntries.SetFilter("Entry No.", '..%1', pLastEntry - 1);
        if lCustPayEntries.FindLast() then
            exit(lCustPayEntries.Cumul)
        else
            exit(0);
    end;

    procedure UpdateCumulEntries(pEntryNo: Integer; pCustomerNo: Code[20]) //HD08102025
    var
        lCustPayEntries: Record "WDC Customer Payment Entries";
        lCustPayEntriesMgmt: Codeunit "WDC Cust. Pay. Entries Mgmt.";
        lLastEntryCumul: Decimal;
        lOldCumul: Decimal;
    begin
        lLastEntryCumul := GetLastCumulEntry(pEntryNo, pCustomerNo);

        lCustPayEntries.Reset();
        lCustPayEntries.SetCurrentKey("Customer No.", "Entry No.");
        lCustPayEntries.SetRange("Customer No.", pCustomerNo);
        lCustPayEntries.SetFilter("Entry No.", '%1..', lLastEntryCumul);
        if lCustPayEntries.FindFirst() then begin
            repeat
                if lCustPayEntries."Entry No." = lLastEntryCumul then begin
                    lCustPayEntries.Cumul := CalcCustomerCumul(pCustomerNo, lLastEntryCumul) + lCustPayEntries.Amount;
                    lOldCumul := lCustPayEntries.Cumul;
                end Else begin
                    if lCustPayEntries.Status <> lCustPayEntries.Status::Canceled then begin
                        lCustPayEntries.Cumul := lOldCumul + lCustPayEntries.Amount; // lCustPayEntriesMgmt.CalcCustomerCumul(pCustomerNo, lCustPayEntries."Entry No.");
                    end else
                        lCustPayEntries.Cumul := lOldCumul;
                end;
                lOldCumul := lCustPayEntries.Cumul;

                lCustPayEntries.Modify();
            until lCustPayEntries.Next() = 0;
        end;
    end;

    procedure GetLastCumulEntry(pEntryNo: Integer; pCustomerNo: Code[20]): Integer
    var
        lCustPayEntries: record "WDC Customer Payment Entries";
    begin
        lCustPayEntries.Reset();
        lCustPayEntries.SetCurrentKey("Entry No.");
        lCustPayEntries.SetRange("Customer No.", pCustomerNo);
        lCustPayEntries.SetFilter("Entry No.", '..%1', pEntryNo - 1);
        if lCustPayEntries.FindLast() then
            exit(lCustPayEntries."Entry No.")
        else
            exit(1);
    end;
    //<<CHG15092025
    procedure DeleteCustPayEntries(pEntryNo: Integer; pCustomerNo: Code[20])
    var
        lCustPayEntries: Record "WDC Customer Payment Entries";
        lCustPayEntriesMgmt: Codeunit "WDC Cust. Pay. Entries Mgmt.";
        lEntryCumul: Decimal;
        lOldCumul: Decimal;
    begin

        lCustPayEntries.Reset();
        lCustPayEntries.SetCurrentKey("Customer No.", "Entry No.");
        lCustPayEntries.SetRange("Customer No.", pCustomerNo);
        lCustPayEntries.SetFilter("Entry No.", '%1..', pEntryNo);
        if lCustPayEntries.FindFirst() then begin
            repeat
                if lCustPayEntries."Entry No." = pEntryNo then begin
                    lCustPayEntries.Cumul := lCustPayEntries.Cumul - lCustPayEntries.Amount;
                    lOldCumul := lCustPayEntries.Cumul;
                    lCustPayEntries.Delete();
                end Else begin
                    if lCustPayEntries.Status <> lCustPayEntries.Status::Canceled then begin
                        lCustPayEntries.Cumul := lOldCumul + lCustPayEntries.Amount;
                    end else
                        lCustPayEntries.Cumul := lOldCumul;
                end;
                lOldCumul := lCustPayEntries.Cumul;
                if lCustPayEntries.Modify(true) then;
            until lCustPayEntries.Next() = 0;
        end;
    end;

    ///>>



    var
        CustPayEntries: record "WDC Customer Payment Entries";
        PaymentTicket: record "WDC Payments Ticket";
        OpenPayment: record "WDC Open Payments";
        Customer: Record Customer;
        Cumul: Decimal;
        CUCustPayEntries: Codeunit "WDC Cust. Pay. Entries Mgmt.";
}