codeunit 50000 "WDC Subscribers Sales"

{

    //*****************Documentation ***************
    //WDC01  CHG  18/07/2024  Add location code to payment lines 
    //WDC02  CHG  24/07/2024  Add Subscriber to keep Orders after completely invoiced 
    //WDC03  CHG  14/08/2024  Add Function TransferLocationVente,Init_ItemJNLLine1,InitIndex1 
    //WDC04  CHG  27/08/2024  Add Subscriber to insert 
    //WDC05  CHG  01/10/2024  Add filter pour return Order 
    //WDC06  CHG  07/10/2024  Add condition  "Spare Parts Store"  to return Orders 
    //WDC07  CHG  25/12/2024  Add document Type
    //WDC08  HD   27/12/2024  Add Update Code
    //WDC09  HD   12/09/2025  Add dev customer payment entries
    //*********************************************
    [EventSubscriber(ObjectType::Table, dataBase::"Sales Header", 'OnBeforeRecreateSalesLines', '', false, false)]
    local procedure OnBeforeRecreateSalesLines(var SalesHeader: Record "Sales Header")
    var
        lSalesLine: Record "Sales Line";
        lPayment: Record "WDC Payments Ticket";
    begin
        lSalesLine.Reset();
        lSalesLine.SetRange("Document No.", SalesHeader."No.");
        lSalesLine.SetRange("Document Type", SalesHeader."Document Type"::Order);
        lSalesLine.SetRange("Ticket Line Type", lSalesLine."Ticket Line Type"::"Cash Ticket");
        if lSalesLine.findset then
            repeat
                lSalesLine.Delete;
            until lSalesLine.Next() = 0;
        lPayment.Reset();
        lPayment.SetRange("Order No.", SalesHeader."No.");
        lPayment.SetRange("Line Type", lPayment."Line Type"::Sales);
        if lPayment.findset then
            repeat
                lPayment.Delete();
            until lPayment.Next() = 0;
        SalesHeader.CalcFields("Ticket Amount");

    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Sales Document", 'OnAfterUpdateSalesDocLines', '', false, false)]
    local procedure OnAfterUpdateSalesDocLines(var SalesHeader: Record "Sales Header"; var LinesWereModified: Boolean; PreviewMode: Boolean)
    Var
        lSalesLine: record "Sales Line";
        lSalesperson: record "Salesperson/Purchaser";
        lItem: Record item;
        lItemLegerEntry: Record "Item Ledger Entry";
    begin
        IF (SalesHeader."Document Type" = SalesHeader."Document Type"::order) and
         (SalesHeader."Ticket Type" = SalesHeader."Ticket Type"::"Cash Ticket") THEN begin
            TransferLocation(SalesHeader."No.", SalesHeader."Posting Date");
            if lSalesperson.Get(SalesHeader.Cashier) then begin
                lSalesLine.Reset();
                lSalesLine.SetRange("Document No.", SalesHeader."No.");
                lSalesLine.SetRange("Document type", SalesHeader."Document Type");
                IF lSalesLine.FindSet() then
                    repeat
                        lSalesLine."Location Code" := lSalesperson."Sales Store";
                        lSalesLine.Modify();
                    until lSalesLine.next = 0;
            end;
        end;

        //<<WDC03
        IF (SalesHeader."Document Type" = SalesHeader."Document Type"::"Return Order") and
         (SalesHeader."Ticket Type" = SalesHeader."Ticket Type"::"Cash Return") THEN begin
            TransferLocationVente(SalesHeader."No.", SalesHeader."Posting Date");
            if lSalesperson.Get(SalesHeader.Cashier) then begin
                lSalesLine.Reset();
                lSalesLine.SetRange("Document No.", SalesHeader."No.");
                lSalesLine.SetRange("Document type", SalesHeader."Document Type");
                lSalesLine.SetFilter("Return Document No.", '<>%1', '');//WDC05
                IF lSalesLine.FindSet() then
                    repeat
                        if lSalesLine."Broken Store" = lSalesLine."Broken Store"::" " then begin ///WDC06
                            lSalesLine."Location Code" := lSalesperson."Default Location Code";
                            lSalesLine.Modify();
                        end
                        else begin
                            lSalesLine."Location Code" := lSalesperson."Spare Parts Store";///WDC06
                            lSalesLine.Modify();///WDC06
                        end;
                    until lSalesLine.next = 0

            end;
        end;


        //>>WDC03
    end;
    //<<08092025
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Sales Document", 'OnAfterReleaseSalesDoc', '', false, false)]
    local procedure OnAfterReleaseSalesDoc(SalesHeader: Record "Sales Header"; PreviewMode: Boolean)
    var
        lSalesLine: record "Sales Line";
        lSalesperson: record "Salesperson/Purchaser";
        lItem: Record item;
        lItemLegerEntry: Record "Item Ledger Entry";
    begin
        IF (SalesHeader."Document Type" = SalesHeader."Document Type"::order) and
           (SalesHeader."Ticket Type" = SalesHeader."Ticket Type"::"Cash Ticket") THEN begin
            ReleaseCustomerPaymentEntries(SalesHeader."No.");
        end;


        IF (SalesHeader."Document Type" = SalesHeader."Document Type"::"Return Order") and
         (SalesHeader."Ticket Type" = SalesHeader."Ticket Type"::"Cash Return") THEN begin
            ReleaseOpenPaiement(SalesHeader."No.");
            ReleaseCustomerPaymentEntries(SalesHeader."No.");
        end;
    end;
    //>>08092025

    //<<Commented by Hd100725: Location will be directly in default location of cashier in ticket exemple: Sousse

    // [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnBeforeSalesLineDeleteAll', '', false, false)]
    // local procedure OnBeforeSalesLineDeleteAll(var SalesLine: Record "Sales Line"; CommitIsSuppressed: Boolean; var SalesHeader: Record "Sales Header")

    // var
    //     lSalesLine: record "Sales Line";
    //     lSalesperson: record "Salesperson/Purchaser";
    // begin
    //     IF (SalesHeader."Document Type" = SalesHeader."Document Type"::"Credit Memo") THEN begin
    //         TransferLocationAvoir(SalesHeader."No.", SalesHeader."Posting Date");
    //         lSalesLine.Reset();
    //         lSalesLine.SetRange("Document No.", SalesHeader."No.");
    //         lSalesLine.SetRange("Document type", SalesHeader."Document Type");
    //         IF lSalesLine.FindSet() then
    //             if SalesHeader.get(lSalesLine."Document Type"::Order, lSalesLine."Document No. Invoiced") then
    //                 lSalesperson.get(SalesHeader.Cashier);
    //         repeat
    //             if lSalesLine."Broken Store" = lSalesLine."Broken Store"::" " then begin ///WDC06
    //                 lSalesLine."Location Code" := lSalesperson."Default Location Code";
    //                 lSalesLine.Modify();
    //             end
    //             else begin
    //                 lSalesLine."Location Code" := lSalesperson."Spare Parts Store";///WDC06
    //                 lSalesLine.Modify();///WDC06
    //             end;
    //         until lSalesLine.next = 0
    //     end
    // end;

    //>>HD Hd100725
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Sales Document", 'OnBeforeReleaseSalesDoc', '', false, false)]
    local procedure OnBeforeReleaseSalesDoc(SalesHeader: Record "Sales Header"; PreviewMode: Boolean)
    var
    begin
        IF (SalesHeader."Document Type" = SalesHeader."Document Type"::"Return Order") and
           (SalesHeader."Ticket Type" = SalesHeader."Ticket Type"::"Cash Return") THEN
            ReleaseOpenPaiement(SalesHeader."No.");
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Sales Document", 'OnBeforeManualReOpenSalesDoc', '', false, false)]
    local procedure OnBeforeManualReOpenSalesDoc(SalesHeader: Record "Sales Header"; PreviewMode: Boolean)
    var
        lText001: Label 'Vous ne pouvez pas réouvrir un ticket lancé';
        lText002: Label 'Vous ne pouvez pas réouvrir un ticket retour lancé';
    begin
        IF (SalesHeader."Document Type" = SalesHeader."Document Type"::order) and
        (SalesHeader."Ticket Type" = SalesHeader."Ticket Type"::"Cash Ticket") THEN
            If (SalesHeader.Status = SalesHeader.Status::Released) then
                Error(lText001);

        IF (SalesHeader."Document Type" = SalesHeader."Document Type"::"Return Order") and
           (SalesHeader."Ticket Type" = SalesHeader."Ticket Type"::"Cash Return") THEN
            If (SalesHeader.Status = SalesHeader.Status::Released) then
                Error(lText001)

    end;

    [EventSubscriber(ObjectType::Table, dataBase::"Sales Line", 'OnAfterCalcVATAmountLines', '', false, false)]
    local procedure OnAfterCalcLineAmount(var SalesHeader: Record "Sales Header"; var SalesLine: Record "Sales Line"; var VATAmountLine: Record "VAT Amount Line"; QtyType: Option General,Invoicing,Shipping)
    var
        lPaymentTicket: Record "WDC Payments Ticket";
        lPymtTckt2: Record "WDC Payments Ticket";
        CUCustPayEntries: Codeunit "WDC Cust. Pay. Entries Mgmt.";

    begin
        if (SalesLine."Ticket Line Type" = SalesLine."Ticket Line Type"::"Cash Ticket") AND
        (SalesLine."Document Type" <> SalesLine."Document Type"::Invoice) then begin
            lPaymentTicket.Reset();
            lPaymentTicket.SetRange("Order No.", SalesLine."Document No.");
            lPaymentTicket.SetRange("Line Type", lPaymentTicket."Line Type"::"Sales");
            lPaymentTicket.SetRange("Payment Type", lPaymentTicket."Payment Type"::" ");
            lPaymentTicket.SetRange("Line No.", SalesLine."Line No.");
            if lPaymentTicket.FindFirst() then begin
                lPaymentTicket."Sign Amount" := SalesLine."Line Amount Inc. VAT";
                lPaymentTicket."Posting Date" := WorkDate();
                if lPaymentTicket.Modify() then //<<WDC09
                    if (lPaymentTicket."Line Type" <> lPaymentTicket."Line Type"::"Return Line") and
                     (lPaymentTicket."Payment Type" <> lPaymentTicket."Payment Type"::"Return Amount") and
                       (lPaymentTicket."Payment Type" <> lPaymentTicket."Payment Type"::"Return Cash") and (Not lPaymentTicket.Prepayment) then
                        CUCustPayEntries.UpdateTicketPaymentEntries(lPaymentTicket."Order No.", lPaymentTicket."Cust. Payment entry No.");//>>WDC09

            end else Begin
                lPymtTckt2.Init();
                lPymtTckt2."Order No." := SalesLine."Document No.";
                lPymtTckt2."Line No." := SalesLine."Line No.";
                lPymtTckt2."Line Type" := lPymtTckt2."Line Type"::"Sales";
                lPymtTckt2."Piece No." := SalesLine."Document No.";
                lPymtTckt2."Payment Type" := lPymtTckt2."Payment Type"::" ";
                lPymtTckt2."Customer No." := SalesLine."Sell-to Customer No.";
                lPymtTckt2."Location Code" := SalesLine."Location Code";//WDC01 
                lPymtTckt2."Sign Amount" := SalesLine."Unit Price Including VAT" * SalesLine.Quantity;
                lPymtTckt2."Posting Date" := WorkDate();
                lPymtTckt2.Insert();

            End;
        end;
    end;
    //<<WDC04
    ///<<***********************************************
    [EventSubscriber(ObjectType::Table, dataBase::"WDC Open Payments", 'OnAfterInsertEvent', '', false, false)]
    local procedure OnAfterInsertOpenPayment(var Rec: Record "WDC Open Payments")
    var
        CUCustPayEntries: Codeunit "WDC Cust. Pay. Entries Mgmt.";
    begin
        CUCustPayEntries.InsertOpenPaymentEntry(Rec."No.");//HD07092025
    end;

    [EventSubscriber(ObjectType::Table, dataBase::"WDC Open Payments", 'OnAfterModifyEvent', '', false, false)]
    local procedure OnAfterModifyOpenPayment(var Rec: Record "WDC Open Payments")
    var
        CUCustPayEntries: Codeunit "WDC Cust. Pay. Entries Mgmt.";
    begin
        CUCustPayEntries.UpdateOpenPaymentEntries(Rec."No.", Rec."Cust. Payment entry No.");//HD06092025
    end;

    [EventSubscriber(ObjectType::Table, dataBase::"WDC Open Payments", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDeleteOpenPayment(var Rec: Record "WDC Open Payments")
    var
        CUCustPayEntries: Codeunit "WDC Cust. Pay. Entries Mgmt.";
    begin
        CUCustPayEntries.DeleteCustPayEntries(Rec."Cust. Payment entry No.", rec."Customer No.");//HD07092025
    end;


    [EventSubscriber(ObjectType::Table, dataBase::"WDC Payments Ticket", 'OnAfterInsertEvent', '', false, false)]
    local procedure OnAfterInsertPaymentTicket(var Rec: Record "WDC Payments Ticket")
    var
        CUCustPayEntries: Codeunit "WDC Cust. Pay. Entries Mgmt.";
        lCustPayNetries: Record "WDC Customer Payment Entries";
        lSalesHeader: Record "Sales Header";
    begin
        if (Rec."Line Type" <> Rec."Line Type"::"Return Line") and (Rec."Line Type" <> Rec."Line Type"::"Sales Discount") and
           (Rec."Payment Type" <> Rec."Payment Type"::"Return Cash") and (Not Rec.Prepayment) and
           (Rec."Payment Type" <> Rec."Payment Type"::"Return Amount") and
           (Rec."Line Type" <> Rec."Line Type"::Sales) then
            CUCustPayEntries.InsertTicketPaymentEntry(Rec."Order No.", rec."Line Type", rec."Payment Type", rec."Line No.", rec."Customer No.", rec."Sign Amount", Rec."Posting Date")//HD07092025

        else if (Rec."Line Type" = Rec."Line Type"::Sales) then begin
            lCustPayNetries.Reset;
            lCustPayNetries.SetRange("Document No.", Rec."Order No.");
            lCustPayNetries.SetRange("Line Type", lCustPayNetries."Line Type"::Sales);
            if Not lCustPayNetries.FindFirst() then
                CUCustPayEntries.InsertTicketPaymentEntry(Rec."Order No.", rec."Line Type", rec."Payment Type", rec."Line No.", rec."Customer No.", rec."Sign Amount", Rec."Posting Date")//HD07092025
            else begin
                lSalesHeader.get(lSalesHeader."Document Type"::Order, Rec."Order No.");
                lSalesHeader.CalcFields("Total Amount TTC");
                lCustPayNetries.Amount := lSalesHeader."Total Amount TTC";
                lCustPayNetries.Modify(true);
                Rec."Cust. Payment entry No." := lCustPayNetries."Entry No.";
            end;
        end;
    end;



    [EventSubscriber(ObjectType::Table, dataBase::"WDC Payments Ticket", 'OnAfterModifyEvent', '', false, false)]
    local procedure OnAfterModifyPaymentTicket(var Rec: Record "WDC Payments Ticket")
    var
        CUCustPayEntries: Codeunit "WDC Cust. Pay. Entries Mgmt.";
        lCustPayNetries: Record "WDC Customer Payment Entries";
        lSalesHeader: Record "Sales Header";
    begin
        if (Rec."Line Type" <> Rec."Line Type"::"Return Line") and (Rec."Line Type" <> Rec."Line Type"::"Sales Discount") and
       (Rec."Payment Type" <> Rec."Payment Type"::"Return Cash") and (Not Rec.Prepayment) and
         (Rec."Line Type" <> Rec."Line Type"::Sales) then
            CUCustPayEntries.UpdateTicketPaymentEntries(Rec."Order No.", Rec."Cust. Payment entry No.") //HD06092025

        else if (Rec."Line Type" = Rec."Line Type"::Sales) then begin
            lCustPayNetries.Reset;
            lCustPayNetries.SetRange("Document No.", Rec."Order No.");
            lCustPayNetries.SetRange("Line Type", lCustPayNetries."Line Type"::Sales);
            if Not lCustPayNetries.FindFirst() then
                CUCustPayEntries.InsertTicketPaymentEntry(Rec."Order No.", rec."Line Type", rec."Payment Type", rec."Line No.", rec."Customer No.", rec."Sign Amount", Rec."Posting Date")//HD07092025
            else begin
                lSalesHeader.get(lSalesHeader."Document Type"::Order, Rec."Order No.");
                lSalesHeader.CalcFields("Total Amount TTC");
                lCustPayNetries.Amount := lSalesHeader."Total Amount TTC";
                lCustPayNetries.Cumul := CUCustPayEntries.CalcCustomerCumul(Rec."Customer No.", lCustPayNetries."Entry No.") + lSalesHeader."Total Amount TTC";
                lCustPayNetries.Modify();

                CUCustPayEntries.UpdateCumulEntries(lCustPayNetries."Entry No.", lCustPayNetries."Customer No.");

                Rec."Cust. Payment entry No." := lCustPayNetries."Entry No.";
            end;
        end;
    end;

    [EventSubscriber(ObjectType::Table, dataBase::"WDC Payments Ticket", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDeletePaymentsTicket(var Rec: Record "WDC Payments Ticket")
    var
        CUCustPayEntries: Codeunit "WDC Cust. Pay. Entries Mgmt.";
        lCustPayNetries: Record "WDC Customer Payment Entries";
        lSalesHeader: Record "Sales Header";
    begin
        if (Rec."Line Type" <> Rec."Line Type"::Sales) then
            CUCustPayEntries.DeleteCustPayEntries(Rec."Cust. Payment entry No.", rec."Customer No.")//HD07092025
        else begin
            lCustPayNetries.Reset;
            lCustPayNetries.SetRange("Document No.", Rec."Order No.");
            lCustPayNetries.SetRange("Line Type", lCustPayNetries."Line Type"::Sales);
            if lCustPayNetries.FindFirst() then Begin
                begin
                    lSalesHeader.get(lSalesHeader."Document Type"::Order, Rec."Order No.");
                    lSalesHeader.CalcFields("Total Amount TTC");
                    lCustPayNetries.Amount := lSalesHeader."Total Amount TTC";

                    If lCustPayNetries.Amount > 0 then begin
                        lCustPayNetries.Cumul := CUCustPayEntries.CalcCustomerCumul(Rec."Customer No.", lCustPayNetries."Entry No.") + lSalesHeader."Total Amount TTC";
                        lCustPayNetries.Modify(true);
                    end else
                        lCustPayNetries.Delete();
                    CUCustPayEntries.UpdateCumulEntries(lCustPayNetries."Entry No.", Rec."Customer No.");
                end;
            end;
        end;
    end;

    /////////>>******************************************
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"TransferOrder-Post Shipment", 'OnBeforeInsertTransShptHeader', '', false, false)]
    local procedure OnBeforeInsertTransShptHeader(var TransShptHeader: Record "Transfer Shipment Header"; TransHeader: Record "Transfer Header"; CommitIsSuppressed: Boolean)
    begin
        TransShptHeader."Carrier Code" := TransHeader."Carrier Code";
        TransShptHeader."Truck Code" := TransHeader."Trunk Code";
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"TransferOrder-Post Shipment", 'OnBeforeInsertTransShptLine', '', false, false)]

    local procedure OnBeforeInsertTransShptLine(var TransShptLine: Record "Transfer Shipment Line"; TransLine: Record "Transfer Line"; CommitIsSuppressed: Boolean; var IsHandled: Boolean; TransShptHeader: Record "Transfer Shipment Header")
    begin
        TransShptLine.BarCode := TransLine.BarCode;
    end;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::"TransferOrder-Post Receipt", 'OnAfterInsertTransRcptHeader', '', false, false)]

    local procedure OnAfterInsertTransRcptHeader(var TransRcptHeader: Record "Transfer Receipt Header"; TransHeader: Record "Transfer Header")
    begin
        TransRcptHeader."Carrier Code" := TransHeader."Carrier Code";
        TransRcptHeader."Trunk Code" := TransHeader."Trunk Code";
        TransRcptHeader.Modify();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"TransferOrder-Post Receipt", 'OnAfterInsertTransRcptLine', '', false, false)]
    local procedure OnAfterInsertTransRcptLine(var TransRcptLine: Record "Transfer Receipt Line"; TransLine: Record "Transfer Line"; CommitIsSuppressed: Boolean; TransferReceiptHeader: Record "Transfer Receipt Header")
    begin
        TransRcptLine.BarCode := TransLine.BarCode;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"TransferOrder-Post (Yes/No)", 'OnBeforePost', '', false, false)]

    local procedure OnBeforePost(var TransHeader: Record "Transfer Header"; var IsHandled: Boolean; var TransferOrderPostShipment: Codeunit "TransferOrder-Post Shipment"; var TransferOrderPostReceipt: Codeunit "TransferOrder-Post Receipt"; var PostBatch: Boolean; var TransferOrderPost: Enum "Transfer Order Post")
    begin
        TransHeader.TestField("Carrier Code");
        TransHeader.TestField("Trunk Code");
    end;

    //>>WDC04

    //<<WDC02 

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnBeforeFinalizePosting', '', false, false)]
    local procedure KeepSalesOrdersAfterInvoiced(var EverythingInvoiced: Boolean)
    begin
        EverythingInvoiced := false;
    end;
    //>>WDC02
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Gen. Jnl.-Post", 'OnBeforeCode', '', false, false)]
    local procedure OnBeforeCode(var GenJournalLine: Record "Gen. Journal Line"; var HideDialog: Boolean)
    begin

        HideDialog := true;
    end;

    [EventSubscriber(ObjectType::Table, dataBase::"Sales Invoice Line", 'OnAfterInitFromSalesLine', '', false, false)]
    local procedure OnAfterInitFromSalesLine(var SalesInvLine: Record "Sales Invoice Line"; SalesInvHeader: Record "Sales Invoice Header"; SalesLine: Record "Sales Line")
    begin
        SalesInvLine.BarCode := SalesLine.BarCode;
    end;

    [EventSubscriber(ObjectType::Table, dataBase::"Sales Cr.Memo Line", 'OnAfterInitFromSalesLine', '', false, false)]
    local procedure OnAfterInitFromSalesLine1(var SalesCrMemoLine: Record "Sales Cr.Memo Line"; SalesCrMemoHeader: Record "Sales Cr.Memo Header"; SalesLine: Record "Sales Line")
    begin
        SalesCrMemoLine."Invoice No." := SalesLine."Invoice No.";
    end;

    Procedure ReleaseOpenPaiement(pReturnTicketNo: Code[20])
    var
        lOpenPaiement: Record "WDC Open Payments";
    begin
        lOpenPaiement.Reset();
        lOpenPaiement.SetRange("Piece No.", pReturnTicketNo);
        lOpenPaiement.SetRange("Payment Type", lOpenPaiement."Payment Type"::"Return Amount");
        if lOpenPaiement.FindFirst() then begin
            lOpenPaiement.Status := lOpenPaiement.Status::Released;
            lOpenPaiement.Modify(true);
        end;
    end;

    Procedure ReleaseCustomerPaymentEntries(pTicketNo: Code[20])
    var
        lCustomerPaymentEntries: Record "WDC Customer Payment Entries";
    begin
        lCustomerPaymentEntries.Reset();
        lCustomerPaymentEntries.SetRange("Document No.", pTicketNo);
        if lCustomerPaymentEntries.FindFirst() then begin
            repeat
                lCustomerPaymentEntries.Status := lCustomerPaymentEntries.Status::Released;
                lCustomerPaymentEntries.Modify();
            until lCustomerPaymentEntries.Next() = 0;
        end;
    end;

    [EventSubscriber(ObjectType::Page, Page::"Items by Location", 'OnSetColumnsOnAfterSetTempMatrixLocationFilters', '', false, false)]
    local procedure OnSetColumnsOnAfterSetTempMatrixLocationFilters(var TempMatrixLocation: Record Location temporary)
    var
        lUserSetup: Record "User Setup";
    begin
        if lUserSetup.Get(UserId) then
            if (lUserSetup."Not Allow Sales Location") then
                TempMatrixLocation.SetRange("Enable to Caisse", true);

    end;

    procedure TransferLocation(pDocumentNo: Code[20]; pPostingDate: Date)
    var
        lSalesHeader: Record "Sales Header";
        lItemJnlLine: Record 83;
        ModeleFeuille: text;
        lSalesLines: Record "Sales Line";
        lItem: Record item;
        lReservationEntry: Record 337;
        lSalesSetup: record "Sales & Receivables Setup";
        lSalesperson: record "Salesperson/Purchaser";
        p: record "Warehouse Request";
    begin
        lSalesSetup.get;
        lSalesperson.get(GetCashier());
        ModeleFeuille := 'TRANSFERT';
        Init_ItemJNLLine(lSalesperson."Ticket Batch Name", ModeleFeuille);
        InitIndex(lSalesperson."Ticket Batch Name", ModeleFeuille);
        lSalesLines.Reset();
        lSalesLines.SetRange("Document No.", pDocumentNo);
        if lSalesLines.FindFirst() then
            repeat
                if not lItem.Get(lSalesLines."No.") then
                    exit;
                if lItem.Type = lItem.Type::Inventory then begin

                    if lSalesLines."Line No." = 0 then
                        Error('Veuillez supprimer et recréer la ligne 0 de l''article %1', lSalesLines."No.");
                    lSalesLines.TestField("Location Code");
                    lSalesLines.TestField(Quantity);
                    lItemJnlLine.INIT;
                    lItemJnlLine.VALIDATE("Journal Template Name", ModeleFeuille);
                    lItemJnlLine.VALIDATE("Journal Batch Name", lSalesperson."Ticket Batch Name");//27/12/2024
                    lItemJnlLine."Line No." := lSalesLines."Line No.";
                    lItemJnlLine."Posting Date" := pPostingDate;
                    lItemJnlLine."Entry Type" := lItemJnlLine."Entry Type"::"Transfer";
                    lItemJnlLine."Document No." := lSalesLines."Document No.";
                    lItemJnlLine."Document Type" := lItemJnlLine."Document Type"::"Cash Ticket";//WDC07 27/12/2024
                    lItemJnlLine.VALIDATE("Item No.", lSalesLines."No.");
                    lItemJnlLine.VALIDATE(Quantity, lSalesLines.Quantity);
                    lItemJnlLine.VALIDATE("Unit of Measure Code", lItem."Base Unit of Measure");
                    lItemJnlLine.VALIDATE("Location Code", lSalesLines."Location Code");
                    lItemJnlLine."New Location Code" := lSalesperson."Sales Store";
                    lItemJnlLine.Insert(true);
                    IF (lItem."Item Tracking Code" <> '') THEN
                        ERROR('article %1 sans lot', lItem."No.")
                    ELSE Begin
                        IF (lItem."Item Tracking Code" <> '') then begin
                            if (lItem."Item Tracking Code" <> 'PF') THEN BEGIN
                                Clear(lReservationEntry);
                                lReservationEntry."Entry No." := lReservationEntry.GetLastEntryNo + 1;
                                lReservationEntry.Positive := false;
                                lReservationEntry."Item Tracking" := lReservationEntry."Item Tracking"::"Lot No.";
                                lReservationEntry."Item No." := lItemJnlLine."Item No.";
                                lReservationEntry."Location Code" := lItemJnlLine."Location Code";
                                lReservationEntry.Validate("Quantity (Base)", lItemJnlLine."Quantity (Base)" * (-1));
                                lReservationEntry.Validate("Qty. per Unit of Measure", lItemJnlLine."Qty. per Unit of Measure");
                                lReservationEntry.Validate(Quantity, lSalesLines.Quantity * (-1));
                                lReservationEntry.validate("Qty. to Handle (Base)", lItemJnlLine."Quantity (Base)" * (-1));
                                lReservationEntry."Qty. to Invoice (Base)" := lItemJnlLine."Quantity (Base)" * (-1);
                                lReservationEntry."Reservation Status" := lReservationEntry."Reservation Status"::Prospect;
                                lReservationEntry."Creation Date" := lItemJnlLine."Posting Date";
                                lReservationEntry."Source Type" := 83;
                                lReservationEntry."Source Subtype" := 3;
                                lReservationEntry."Source ID" := ModeleFeuille;
                                lReservationEntry."Source Batch Name" := lSalesperson."Ticket Batch Name";
                                lReservationEntry."Source Ref. No." := lItemJnlLine."Line No.";
                                lReservationEntry."Creation Date" := lItemJnlLine."Posting Date";
                                lReservationEntry."Created By" := USERID;
                                lReservationEntry."Planning Flexibility" := lReservationEntry."Planning Flexibility"::Unlimited;
                                lReservationEntry.INSERT(true);
                                IndexReserv := IndexReserv + 1;
                            end;
                        end;
                    end;
                    ItemJnlPostBatch.Run(lItemJnlLine);
                end;
            until lSalesLines.Next() = 0;
    end;
    //<<WDC03
    procedure TransferLocationVente(pDocumentNo: Code[20]; pPostingDate: Date)
    var
        lSalesHeader: Record "Sales Header";
        lItemJnlLine: Record 83;
        ModeleFeuille: text;
        lSalesLines: Record "Sales Line";
        lItem: Record item;
        lReservationEntry: Record 337;
        lSalesSetup: record "Sales & Receivables Setup";
        lSalesperson: record "Salesperson/Purchaser";
    begin
        lSalesSetup.get;
        ModeleFeuille := 'TRANSFERT';
        lSalesperson.get(GetCashier()); //WDC08
        Init_ItemJNLLine(lSalesperson."Return Batch Name", ModeleFeuille); ////WDC08
        InitIndex(lSalesperson."Ticket Batch Name", ModeleFeuille); ////WDC08
        lSalesLines.Reset();
        lSalesLines.SetRange("Document No.", pDocumentNo);
        lSalesLines.SetFilter("Return Document No.", '<>%1', '');
        if lSalesLines.FindFirst() then
            repeat
                lSalesperson.get(lSalesLines.GetCashier());
                lItem.Get(lSalesLines."No.");
                if lItem.Type = lItem.Type::Inventory then begin
                    if lSalesLines."Line No." = 0 then
                        Error('Veuillez supprimer et recréer la ligne 0 de l''article %1', lSalesLines."No.");
                    lSalesLines.TestField("Location Code");
                    lSalesLines.TestField(Quantity);
                    lSalesLines.CalcFields("Location Item Inventory");

                    if lSalesLines.Quantity > lSalesLines."Location Item Inventory" Then
                        if lSalesSetup."Adjust need return qty" then
                            AdjustReturnLocationInventory(lSalesLines."Document No.", lSalesLines."Line No.");
                    lItemJnlLine.INIT;
                    lItemJnlLine.VALIDATE("Journal Template Name", ModeleFeuille);
                    lItemJnlLine.VALIDATE("Journal Batch Name", lSalesperson."Return Batch Name");//27/12/2024
                    lItemJnlLine."Line No." := lSalesLines."Line No.";
                    lItemJnlLine."Posting Date" := pPostingDate;
                    lItemJnlLine."Entry Type" := lItemJnlLine."Entry Type"::"Transfer";
                    lItemJnlLine."Document Type" := lItemJnlLine."Document Type"::"Cash Return";//WDC07
                    lItemJnlLine."Document No." := lSalesLines."Document No.";
                    lItemJnlLine.VALIDATE("Item No.", lSalesLines."No.");
                    lItemJnlLine.VALIDATE(Quantity, lSalesLines.Quantity);
                    lItemJnlLine.VALIDATE("Unit of Measure Code", lItem."Base Unit of Measure");
                    if lSalesLines."Broken Store" = lSalesLines."Broken Store"::" " then begin   ///WDC06
                        lItemJnlLine.VALIDATE("Location Code", lSalesLines."Location Code");
                        lItemJnlLine."New Location Code" := lSalesperson."Default Location Code";
                    end
                    else begin
                        lItemJnlLine.VALIDATE("Location Code", lSalesLines."Location Code");
                        lItemJnlLine."New Location Code" := lSalesperson."Spare Parts Store";///WDC06
                    end;
                    lItemJnlLine.Insert(true);
                    IF (lItem."Item Tracking Code" <> '') THEN
                        ERROR('article %1 sans lot', lItem."No.")
                    ELSE Begin
                        IF (lItem."Item Tracking Code" <> '') then begin
                            if (lItem."Item Tracking Code" <> 'PF') THEN BEGIN
                                Clear(lReservationEntry);
                                lReservationEntry."Entry No." := lReservationEntry.GetLastEntryNo + 1;
                                lReservationEntry.Positive := false;
                                lReservationEntry."Item Tracking" := lReservationEntry."Item Tracking"::"Lot No.";
                                lReservationEntry."Item No." := lItemJnlLine."Item No.";
                                lReservationEntry."Location Code" := lItemJnlLine."Location Code";
                                lReservationEntry.Validate("Quantity (Base)", lItemJnlLine."Quantity (Base)" * (-1));
                                lReservationEntry.Validate("Qty. per Unit of Measure", lItemJnlLine."Qty. per Unit of Measure");
                                lReservationEntry.Validate(Quantity, lSalesLines.Quantity * (-1));
                                lReservationEntry.validate("Qty. to Handle (Base)", lItemJnlLine."Quantity (Base)" * (-1));
                                lReservationEntry."Qty. to Invoice (Base)" := lItemJnlLine."Quantity (Base)" * (-1);
                                lReservationEntry."Reservation Status" := lReservationEntry."Reservation Status"::Prospect;
                                lReservationEntry."Creation Date" := lItemJnlLine."Posting Date";
                                lReservationEntry."Source Type" := 83;
                                lReservationEntry."Source Subtype" := 3;
                                lReservationEntry."Source ID" := ModeleFeuille;
                                lReservationEntry."Source Batch Name" := lSalesperson."Return Batch Name";//27/12/2024
                                lReservationEntry."Source Ref. No." := lItemJnlLine."Line No.";
                                lReservationEntry."Creation Date" := lItemJnlLine."Posting Date";
                                lReservationEntry."Created By" := USERID;
                                lReservationEntry."Planning Flexibility" := lReservationEntry."Planning Flexibility"::Unlimited;
                                lReservationEntry.INSERT(true);
                                IndexReserv := IndexReserv + 1;
                            end;
                        end;
                    end;
                    ItemJnlPostBatch.Run(lItemJnlLine);
                end;
            until lSalesLines.Next() = 0
    end;
    //>>WDC03
    procedure Init_ItemJNLLine(pJournalBatchName: Code[10]; pJournalTemplateName: Code[10])
    var
        lItemJnlLine: Record 83;
        ItemJournal: page 40;
    begin
        lItemJnlLine.Reset();
        lItemJnlLine.SetFilter("Journal Batch Name", pJournalBatchName);
        lItemJnlLine.SetRange("Journal Template Name", pJournalTemplateName);
        lItemJnlLine.DeleteAll();
    end;

    procedure InitIndex(pModeleFeuille: text; NomFeuille: Text)
    var
        lItemJournalLine: Record 83;
        lResvEntries: Record 337;
    begin
        lItemJournalLine.Reset();
        lItemJournalLine.SetRange("Journal Template Name", pModeleFeuille);
        lItemJournalLine.SetRange("Journal Batch Name", NomFeuille);
        if lItemJournalLine.FindLast() then
            Index := lItemJournalLine."Line No." + 10000
        else
            Index := 10000;
        lResvEntries.Reset();
        IF lResvEntries.FINDLAST THEN
            IndexReserv := lResvEntries."Entry No." + 1
        ELSE
            IndexReserv := 1;
    end;


    procedure TransferLocationAvoir(pDocumentNo: Code[20]; pPostingDate: Date)
    var
        lItemJnlLine: Record 83;
        ModeleFeuille: text;
        lSalesLines: Record "Sales Line";
        lItem: Record item;
        lReservationEntry: Record 337;
        lSalesperson: record "Salesperson/Purchaser";
    begin
        ModeleFeuille := 'TRANSFERT';
        Init_ItemJNLLine('TAVOIR_SO', ModeleFeuille);
        lSalesLines.Reset();
        lSalesLines.SetRange("Document No.", pDocumentNo);
        if lSalesLines.FindFirst() then
            repeat
                lItem.Get(lSalesLines."No.");
                if lSalesLines."Line No." = 0 then
                    Error('Veuillez supprimer et recréer la ligne 0 de l''article %1', lSalesLines."No.");
                lSalesLines.TestField("Location Code");
                lSalesLines.TestField(Quantity);
                lItemJnlLine.INIT;
                lItemJnlLine.VALIDATE("Journal Template Name", ModeleFeuille);
                lItemJnlLine.VALIDATE("Journal Batch Name", 'TAVOIR_SO'); //27/12/2024
                lItemJnlLine."Line No." := lSalesLines."Line No.";
                lItemJnlLine."Posting Date" := pPostingDate;
                lItemJnlLine."Entry Type" := lItemJnlLine."Entry Type"::"Transfer";
                lItemJnlLine."Document No." := lSalesLines."Document No.";
                lItemJnlLine.VALIDATE("Item No.", lSalesLines."No.");
                lItemJnlLine.VALIDATE("Location Code", lSalesLines."Location Code");
                lItemJnlLine.VALIDATE(Quantity, lSalesLines.Quantity);
                lItemJnlLine.Insert(true);
                IF (lItem."Item Tracking Code" <> '') THEN
                    ERROR('article %1 sans lot', lItem."No.")
                ELSE Begin
                    IF (lItem."Item Tracking Code" <> '') then begin
                        if (lItem."Item Tracking Code" <> 'PF') THEN BEGIN
                            Clear(lReservationEntry);
                            lReservationEntry."Entry No." := lReservationEntry.GetLastEntryNo + 1;
                            lReservationEntry.Positive := false;
                            lReservationEntry."Item Tracking" := lReservationEntry."Item Tracking"::"Lot No.";
                            lReservationEntry."Item No." := lItemJnlLine."Item No.";
                            lReservationEntry."Location Code" := lItemJnlLine."Location Code";
                            lReservationEntry.Validate("Quantity (Base)", lItemJnlLine."Quantity (Base)" * (-1));
                            lReservationEntry.Validate("Qty. per Unit of Measure", lItemJnlLine."Qty. per Unit of Measure");
                            lReservationEntry.Validate(Quantity, lSalesLines.Quantity * (-1));
                            lReservationEntry.validate("Qty. to Handle (Base)", lItemJnlLine."Quantity (Base)" * (-1));
                            lReservationEntry."Qty. to Invoice (Base)" := lItemJnlLine."Quantity (Base)" * (-1);
                            lReservationEntry."Reservation Status" := lReservationEntry."Reservation Status"::Prospect;
                            lReservationEntry."Creation Date" := lItemJnlLine."Posting Date";
                            lReservationEntry."Source Type" := 83;
                            lReservationEntry."Source Subtype" := 3;
                            lReservationEntry."Source ID" := ModeleFeuille;
                            lReservationEntry."Source Batch Name" := lSalesperson."Credit Memo Batch Name";//27/12/2024
                            lReservationEntry."Source Ref. No." := lItemJnlLine."Line No.";
                            lReservationEntry."Creation Date" := lItemJnlLine."Posting Date";
                            lReservationEntry."Created By" := USERID;
                            lReservationEntry."Planning Flexibility" := lReservationEntry."Planning Flexibility"::Unlimited;
                            lReservationEntry.INSERT(true);
                            IndexReserv := IndexReserv + 1;
                        end;
                    end;
                end;
                ItemJnlPostBatch.Run(lItemJnlLine);
            until lSalesLines.Next() = 0
    end;

    procedure AdjustReturnLocationInventory(pDocumentNo: Code[20]; pLineNo: Integer)
    var
        lItemJnlLine: Record 83;
        ModeleFeuille: text;
        lItem: Record item;
        lSalesLines: record "Sales Line";
    begin
        if lSalesLines.get(lSalesLines."Document Type"::"Return Order", pDocumentNo, pLineNo) then begin
            lSalesLines.CalcFields("Location Item Inventory");
            Init_ItemJNLLine('AJUSTEMENT', 'ARTICLE');
            lItemJnlLine.INIT;
            lItemJnlLine.VALIDATE("Journal Template Name", 'ARTICLE');
            lItemJnlLine.VALIDATE("Journal Batch Name", 'AJUSTEMENT');
            lItemJnlLine."Line No." := 10000;
            lItemJnlLine."Posting Date" := WorkDate();
            lItemJnlLine."Entry Type" := lItemJnlLine."Entry Type"::"Positive Adjmt.";
            lItemJnlLine."Document No." := pDocumentNo + '-' + FORMAT(pLineNo);
            lItemJnlLine.VALIDATE("Item No.", lSalesLines."No.");
            lItemJnlLine.VALIDATE("Location Code", lSalesLines."Location Code");
            lItemJnlLine.VALIDATE(Quantity, lSalesLines.Quantity - lSalesLines."Location Item Inventory");
            lItemJnlLine.Insert(true);
            ItemJnlPostBatch.Run(lItemJnlLine);
            lSalesLines."Rtrn Adjusted Qty" := lSalesLines.Quantity - lSalesLines."Location Item Inventory";
            lSalesLines.Modify();
        end;
    end;

    procedure GetCashier(): code[20]
    var
        lSalesPerson: Record "Salesperson/Purchaser";
    begin
        lSalesPerson.reset;
        lSalesPerson.SetRange("Current Connected User", UserId);
        if lSalesPerson.FindFirst() then;
        exit(lSalesPerson.Code);
    end;

    var
        ItemJnlPostBatch: Codeunit "Item Jnl.-Post Batch";
        IndexReserv: Integer;
        Index: Integer;

}
