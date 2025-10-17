page 50025 "WDC Return Ticket Card"
{
    //*****************Documentation ***************
    //WDC01 CHG   23/07/2024  Create this current object 
    //WDC02 HD    26/04/2025  Add Launch Link Return open payment after release sales document.
    PageType = Card;
    SourceTable = "Sales Header";
    RefreshOnActivate = true;
    SourceTableView = where("Document Type" = filter("Return Order"));
    ApplicationArea = All;
    CaptionML = ENU = 'Return Cash Register', FRA = 'Retour Caisse';
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Ticket No."; rec."No.")
                {
                    CaptionML = ENU = 'Return Ticket No.', FRA = 'N° Retour Ticket';
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Cutomer No."; rec."Sell-to Customer No.")
                {
                    ShowMandatory = true;
                    ApplicationArea = all;
                    CaptionML = ENU = 'Customer No.', FRA = 'N° Client';

                    trigger OnValidate()

                    begin
                        CurrPage.Update();
                    end;
                }
                field("Cutomer Name"; rec."Sell-to Customer Name")
                {
                    CaptionML = ENU = 'Customer Name', FRA = 'Nom client';
                    ApplicationArea = All;
                    Editable = false;
                }
                field("SalesPerson"; rec."Salesperson")
                {
                    ApplicationArea = All;
                    ShowMandatory = true;

                }
                field("Cashier"; rec."Cashier")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Ticket Date "; rec."Order Date")
                {
                    CaptionML = ENU = 'Ticket Date', FRA = 'Date ticket';
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Ticket Time "; rec."Ticket Time")
                {
                    CaptionML = ENU = 'Ticket Time', FRA = 'Heure ticket';
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Customer Casch Amount"; rec."Customer Casch Amount")
                {
                    ApplicationArea = All;
                    Editable = false;
                }

                field("Ticket Amount"; Rec."Ticket Amount")
                {
                    CaptionML = ENU = 'Return Amount', FRA = 'Montant retour';
                    ApplicationArea = All;
                    Editable = false;
                    Style = Strong;

                }
                field("Open Amount"; Rec."Open Amount")
                {
                    ApplicationArea = All;

                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = Suite;
                    Importance = Promoted;
                    StyleExpr = StatusStyleTxt;
                    QuickEntry = false;
                }
                //WDC.IM
                field("Net Total Discount"; Rec."Net Total Discount")
                {
                    ApplicationArea = ALL;
                    Editable = false;
                    Visible = false;
                }
                //WDC.IM

                field("Total Return Qty"; Rec."Total Return Qty")
                {
                    ApplicationArea = all;
                }
            }
            part(Ligne; "WDC Return Ticket Subform")
            {
                ApplicationArea = All;
                SubPageLink = "Document No." = FIELD("No."),
                "Document Type" = field("Document Type");
                UpdatePropagation = Both;
            }
            part(LinkPaiement; "WDC Link Return payments")
            {
                ApplicationArea = All;

                SubPageLink = "Piece No." = FIELD("No."),
                "Line Type" = filter(Payment);
                UpdatePropagation = Both;
            }
        }
    }
    actions
    {
        area(Processing)
        {

            action(NavigateCustomer)
            {
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                ApplicationArea = basic, suite;
                CaptionML = ENU = 'Find Customer...', FRA = 'Chercher Client ...';
                Image = Navigate;
                ShortcutKey = 'F2';
                trigger OnAction()
                var
                    Customerlist: page "WDC Customer list";
                begin
                    Customer.RESET;
                    CLEAR(CustomerList);
                    CustomerList.SETTABLEVIEW(Customer);
                    CustomerList.SETRECORD(Customer);
                    CustomerList.Editable := false;
                    IF CustomerList.RUNMODAL = ACTION::OK THEN BEGIN
                        CustomerList.GETRECORD(Customer);
                        rec.validate("Sell-to Customer No.", Customer."No.");
                        rec.MODIFY;
                        CurrPage.Update();
                    END;
                end;
            }
            action("Print")
            {
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                CaptionML = ENG = 'Print', FRA = 'Imprimer';
                Ellipsis = true;
                Image = Print;
                ShortCutKey = 'Ctrl+F10';
                ApplicationArea = All;
                ToolTip = 'Print Packing Slip Based On Invoice';
                Enabled = Rec.Status = Rec.Status::Released;
                trigger OnAction()
                var
                    lSalesHeader: Record "Sales Header";
                    ReturnTicket: Report "WDC Return Ticket";
                begin
                    lSalesHeader.Reset();
                    lSalesHeader.SetRange("Document Type", rec."Document Type");
                    lSalesHeader.SetRange("No.", rec."No.");
                    if lSalesHeader.FindFirst() then begin
                        ReturnTicket.SetTableView(lSalesHeader);
                        ReturnTicket.run;
                    end;
                end;

            }
            action(Release)
            {
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                ApplicationArea = Suite;
                CaptionML = ENG = 'Re&lease', FRA = 'Lancer';
                Image = ReleaseDoc;
                ShortCutKey = 'Ctrl+F9';
                ToolTip = 'Release the document to the next stage of processing. You must reopen the document before you can make changes to it.';
                Enabled = Rec.Status <> Rec.Status::Released;
                trigger OnAction()
                var
                    lsalesline: Record "Sales Line";
                    page: page 9006;
                    rec36: record 9053;
                    Err01: TextConst FRA = 'Il n y a rien à lancer pour le retour %1',
                                     ENU = 'There is nothing to launch for the return';
                    Text10801: TextConst FRA = 'Confirmez-vous le lancement du retour avec le numéro %2',
                                         ENG = 'You confirm the return release with number %2.';

                begin
                    rec.TestField(Salesperson);
                    if Confirm(StrSubstNo(Text10801, Rec."Document Type", Rec."No.")) then begin
                        Return_Control();
                        CurrPage.Update();
                        PerformManualRelease();
                        LinkReturnOpenPayment(Rec."Sell-to Customer No."); //WDC02
                        CurrPage.Ligne.PAGE.ClearTotalSalesHeader();

                    end;
                end;
            }
            action(ReleasePrint)
            {

                ApplicationArea = Suite;
                CaptionML = ENG = 'Re&lease and Print', FRA = 'Lancer et imprimer';
                Image = PostPrint;
                ShortCutKey = 'Ctrl+F8';
                Enabled = Rec.Status <> Rec.Status::Released;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                trigger OnAction()
                var
                    Text10801: TextConst FRA = 'Confirmez-vous lancement du retour ticket avec le numéro %2',
                                         ENG = 'You confirm return ticket release with number %2.';
                    lSalesHeader: Record "Sales Header";
                    ReturnTicket: Report "WDC Return Ticket";
                begin
                    if not Confirm(StrSubstNo(Text10801, Rec."Document Type", Rec."No.")) then
                        exit;
                    Return_Control();
                    CurrPage.Update();
                    PerformManualRelease();
                    CurrPage.Ligne.PAGE.ClearTotalSalesHeader();
                    Commit();
                    lSalesHeader.Reset();
                    lSalesHeader.SetRange("Document Type", rec."Document Type");
                    lSalesHeader.SetRange("No.", rec."No.");
                    if lSalesHeader.FindFirst() then begin
                        ReturnTicket.SetTableView(lSalesHeader);
                        ReturnTicket.run;
                    end;
                    LinkReturnOpenPayment(Rec."Sell-to Customer No."); //WDC02
                end;
            }
            action(GetPostedDocumentLinesToReverse)
            {
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                ApplicationArea = Suite;
                CaptionML = ENG = 'Get ticket Lines to Reverse', FRA = 'Extraire lignes Ticket';
                Ellipsis = true;
                Image = ReverseLines;
                Enabled = Rec.Status <> Rec.Status::Released;
                trigger OnAction()
                begin
                    ExtractSalesLine();
                    CurrPage.Update();
                end;
            }
            action(CashReturnCaisse)
            {
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                ApplicationArea = all;
                CaptionML = ENG = 'Cash Return Caisse', FRA = 'Retour Caisse espèce';
                Ellipsis = true;
                Image = CashReceiptJournal;
                Enabled = Rec.Status = Rec.Status::Released;

                trigger OnAction()
                var
                    lOpenPayment: record "WDC Open Payments";
                    lReturnCashPage: page "WDC Return Cash Payment";
                    lPaymentNo: Code[20];
                    lPayment: Record "WDC Payments Ticket";
                    lSalesLine: record "Sales Line";
                    lTotalPayment: Decimal;
                    lErr001: TextConst FRA = 'Vous n''avez pas inserer des payments pour ce ticket',
                                       ENG = 'You have not entered any payments for this ticket';
                    lErr002: TextConst FRA = 'Vous avez déjà retourné la totalité du montant espèce',
                                       ENG = 'You have already returned the full cash amount';
                    lErr003: TextConst FRA = 'Ce retour a été lettré avec un autre ticket',
                                       ENG = 'This return has been reconciled with another ticket';
                begin
                    lPayment.Reset();
                    lPayment.SetRange("Line Type", lPayment."Line Type"::Payment);
                    lpayment.SetRange("Piece No.", rec."No.");
                    if lPayment.FindSet() then
                        repeat
                            IF lPayment.COUNT > 0 then
                                Error(lErr003);
                        until lPayment.Next() = 0;
                    lTotalPayment := 0;
                    lTotalPayment := GetTotalTicketsCashAmount(rec."No.");
                    if lTotalPayment <> 0 then begin
                        If Abs(GetCashReturnedAmount(Rec."No.")) >= lTotalPayment then
                            Error(lErr002)
                        else begin
                            lOpenPayment.Init();
                            lOpenPayment."Payment Type" := lOpenPayment."Payment Type"::"Return Cash";
                            lOpenPayment.Validate("Customer No.", rec."Sell-to Customer No.");
                            lOpenPayment."Piece No." := rec."No.";
                            rec.CalcFields("Ticket Amount");
                            If Abs(rec."Ticket Amount") > lTotalPayment then
                                //     lOpenPayment.Amount := -lTotalPayment - (GetCashReturnedAmount(Rec."No.") * -1)
                                // else
                                //     lOpenPayment.Amount := rec."Ticket Amount";
                                lOpenPayment.Validate(Amount, -lTotalPayment - (GetCashReturnedAmount(Rec."No.") * -1))
                            else
                                lOpenPayment.Validate(Amount, rec."Ticket Amount");
                            if lOpenPayment.Insert(true) then
                                lPaymentNo := lOpenPayment."No.";

                            lOpenPayment.Reset();
                            lOpenPayment.SetRange("No.", lPaymentNo);
                            if lOpenPayment.FindFirst() then begin
                                lReturnCashPage.SetTableView(lOpenPayment);
                                lReturnCashPage.SetMinAmountToReturn(lOpenPayment.Amount);
                                lReturnCashPage.Run();
                            end;
                        end;
                    end else
                        Error(lErr001);
                end;
            }
        }
    }
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        lsalesLine: record "Sales Line";
        lSalesSetup: Record "Sales & Receivables Setup";
        lSalespersonPurch: Record "Salesperson/Purchaser";

    begin
        Rec."Ticket Type" := rec."Ticket Type"::"Cash Return";
        rec."Ticket Time" := Time;//WDC09
        lSalespersonPurch.Reset();
        lSalespersonPurch.SetRange("Current Connected User", UserId);
        if lSalespersonPurch.FindFirst() Then begin
            rec.Validate(cashier, lSalespersonPurch.Code);
            //  rec.Salesperson := lSalespersonPurch.code;
        end else begin
            if lSalespersonPurch."Current Connected User" = '' then
                Page.RunModal(50007);
        end;
    end;

    trigger OnModifyRecord(): Boolean
    var
        lsalesLine: record "Sales Line";
        lSalesSetup: Record "Sales & Receivables Setup";
        lSalespersonPurch: Record "Salesperson/Purchaser";
    begin
        Rec."Ticket Type" := rec."Ticket Type"::"Cash Return";
        rec."Ticket Time" := Time;//WDC09
        lSalespersonPurch.Reset();
        lSalespersonPurch.SetRange("Current Connected User", UserId);
        if lSalespersonPurch.FindFirst() Then begin
            rec.Validate(cashier, lSalespersonPurch.Code);
            //   rec.Salesperson := lSalespersonPurch.code;
        end else begin
            if lSalespersonPurch."Current Connected User" = '' then
                Page.RunModal(50007);
        end;
    end;


    trigger OnNewRecord(BelowxRec: Boolean)
    var
        lsalesLine: record "Sales Line";
        lSalesSetup: Record "Sales & Receivables Setup";
        lSalespersonPurch: Record "Salesperson/Purchaser";

    begin
        Rec."Ticket Type" := rec."Ticket Type"::"Cash Return";
        Rec."Ticket Time" := Time;//WDC09
        lSalespersonPurch.Reset();
        lSalespersonPurch.SetRange("Current Connected User", UserId);
        if lSalespersonPurch.FindFirst() Then begin
            rec.cashier := lSalespersonPurch.Code;
            //rec.Salesperson := lSalespersonPurch.code;//WDC05
            Rec.UpdateLocationCode(lSalespersonPurch."Default Location Code");
        end else begin
            if lSalespersonPurch."Current Connected User" = '' then //WDC02
                Page.RunModal(50007);//WDC02
        end;
    end;



    trigger OnAfterGetRecord()
    var
        lsalesLine: record "Sales Line";
        lSalesSetup: Record "Sales & Receivables Setup";
        lSalespersonPurch: Record "Salesperson/Purchaser";
        lUserSetup: Record "User Setup";
    begin
        StyleTxt := Color();
        //<<chg16/07/2025
        if lUserSetup.Get(UserId) then begin
            If lUserSetup."Qty to invoice Visible" then
                IsVisible := true
            Else
                IsVisible := False;
        end;
        //>>chg16/07/2025
    end;

    procedure Return_Control()
    var
        lsalesline: Record "Sales Line";
    begin
        rec.TestField("Sell-to Customer No.");
        rec.TestField(Salesperson);
        lSalesLine.Reset();
        lSalesLine.SetRange("Document No.", Rec."No.");
        lSalesLine.SetRange("Document type", Rec."Document Type");
        IF lSalesLine.FindSet() then begin
            lsalesline.TestField(lsalesline."No.");
            lsalesline.TestField("Location Code");
        end;
    end;

    procedure GetTotalTicketsCashAmount(pReturnNo: code[20]): Decimal
    var
        lPayment: Record "WDC Payments Ticket";
        lSalesLine: Record "Sales Line";
        lTotalCashAmount: Decimal;
        lTicketNo: Code[20];
    begin
        lSalesLine.Reset();
        lSalesLine.SetCurrentKey("Document Type", "Document No.", "Line No.");
        lSalesLine.SetRange("Document Type", rec."Document Type"::"Return Order");
        lSalesLine.setrange("Ticket Line Type", lSalesLine."Ticket Line Type"::"Cash Return");
        lSalesLine.setrange("Document No.", Rec."No.");
        if lSalesLine.findset then
            repeat
                if lTicketNo <> lSalesLine."Return Document No." Then begin
                    lPayment.reset();
                    lPayment.SetRange("Order No.", lSalesLine."Return Document No.");
                    lPayment.SetRange("Line Type", lPayment."Line Type"::Payment);
                    //lPayment.SetRange("Payment Type", lPayment."Payment Type"::CASH); //HD28052025
                    if lPayment.FindSet() then
                        repeat
                            lTotalCashAmount += lPayment.Amount;
                        until lPayment.Next() = 0;
                    lTicketNo := lSalesLine."Return Document No.";
                end;
            until lSalesLine.Next() = 0;
        exit(lTotalCashAmount);
    end;

    procedure GetCashReturnedAmount(pDocumentNo: Code[20]): Decimal
    var
        lpaymentTicket: Record "WDC Payments Ticket";
        lTotalCashReturn: Decimal;

    begin
        lpaymentTicket.Reset();
        lpaymentTicket.SetRange("Piece No.", pDocumentNo);
        lpaymentTicket.SetRange("Payment Type", lpaymentTicket."Payment Type"::"Return Cash");
        if lpaymentTicket.FindFirst() then
            repeat
                lTotalCashReturn += lpaymentTicket.Amount;
            until lpaymentTicket.next = 0;
        exit(lTotalCashReturn);
    end;

    procedure Color(): text[30]
    begin
        if rec."Ticket Amount" > 0 then
            exit('unfavorable');
    end;
    //>>WDC
    procedure PerformManualRelease()
    var
        ReleaseSalesDoc: Codeunit "Release Sales Document";
    begin
        if Rec.Status <> Rec.Status::Released then begin
            ReleaseSalesDoc.PerformManualRelease(Rec);
        end;
    end;

    procedure ExtractSalesLine()
    var
        lSalesLine: Record "Sales Line";
        lreturnTicketList: page "WDC Ticket Lines to Return";
        lDialog: Dialog;
    begin
        //lDialog.Open('Update...Please wait');
        lSalesLine.Reset();
        lSalesLine.SetCurrentKey("Document Type", "Document No.", Type, "No.", "System-Created Entry");
        lSalesLine.SetRange("Document Type", rec."Document Type"::"Order");
        lSalesLine.SetRange("Sell-to Customer No.", Rec."Sell-to Customer No.");
        lSalesLine.SetRange("Ticket Line Type", lSalesLine."Ticket Line Type"::"Cash Ticket");
        //lSalesLine.CalcFields(Status);
        lSalesLine.SetRange(Type, lSalesLine.Type::Item);
        lSalesLine.SetRange("status", lSalesLine.status::Released);
        // lSalesLine.SetFilter("Returned Qty", '<> %1', 0);
        if lSalesLine.FindSet() then begin
            // repeat
            //     // lSalesLine.CalcFields("Returned Qty");
            //     //lSalesLine.CalcFields("Posted Invoiced Qty");
            //     // lSalesLine."Qty open to Return" := lSalesLine.Quantity - lSalesLine."Posted Invoiced Qty" - lSalesLine."Returned Qty";//add "Quantity Invoiced" 01/11/2024
            //     lSalesLine."Qty open to Return" := lSalesLine.Quantity -
            //                                        GetInvoicedQty(lSalesLine."Document No.", lSalesLine."No.") -
            //                                        GetReturnedQty(lSalesLine."Document No.", lSalesLine."No.");
            //     lSalesLine.Modify();
            // until lSalesLine.Next() = 0;
            //lDialog.Close();
            lreturnTicketList.SetTableView(lSalesLine);
            lreturnTicketList.SetDocumentNO(Rec."No.", rec."Sell-to Customer No.");
            lreturnTicketList.Run();
        end;
    end;

    procedure GetReturnedQty(pReturnNo: Code[20]; pItemNo: Code[20]): Decimal
    var
        lSalesLine: Record "Sales Line";
    begin
        lSalesLine.Reset();
        lSalesLine.SetCurrentKey("Document Type", "Document No.", Type, "No.", "System-Created Entry");
        lSalesLine.SetRange("Document Type", rec."Document Type"::"Return Order");
        lSalesLine.SetRange("Return Document No.", pReturnNo);
        lSalesLine.SetRange("Ticket Line Type", lSalesLine."Ticket Line Type"::"Cash Return");
        lSalesLine.SetRange(Type, lSalesLine.Type::Item);
        lSalesLine.SetRange("No.", pItemNo);
        if lSalesLine.FindFirst() then
            lSalesLine.CalcSums(Quantity);
        exit(lSalesLine.Quantity);
    end;

    procedure GetInvoicedQty(pDocNo: Code[20]; pItemNo: Code[20]): Decimal
    var
        lSalesinvoiceLines: record "Sales Invoice Line";
    begin
        lSalesinvoiceLines.Reset();
        lSalesinvoiceLines.SetCurrentKey(Type, "No.");
        lSalesinvoiceLines.SetRange("Document No. Invoiced", pDocNo);
        lSalesinvoiceLines.SetRange(Type, lSalesinvoiceLines.Type::Item);
        lSalesinvoiceLines.SetRange("No.", pItemNo);
        if lSalesinvoiceLines.FindFirst() then
            lSalesinvoiceLines.CalcSums("Quantity (Base)"); //J'ai utilisé "Quantity (Base)" car le Key contient pas qty
        exit(lSalesinvoiceLines."Quantity (Base)");
    end;

    procedure ControlInventoryLocation()
    var
        lItem: Record Item;
        lsalesLine: Record "Sales Line";
        Err001: TextConst FRA = 'Stock de l''article %1 est insuffisante',
                         ENG = 'Stock of item %1 is insufficient';
    begin
        lSalesLine.Reset();
        lSalesLine.SetRange("Document No.", Rec."No.");
        lSalesLine.SetRange("Document type", Rec."Document Type");
        lsalesLine.SetFilter("Return Document No.", '<>%1', '');
        IF lSalesLine.FindSet() then begin
            repeat
                lItem.Reset();
                lItem.SetRange(lItem."No.", lSalesLine."No.");
                lItem.SetRange(Type, lItem.Type::Inventory);
                lItem.SetFilter(lItem."Location Filter", lSalesLine."Location Code");
                if lItem.FindFirst() then begin
                    lItem.CalcFields(Inventory);
                    if (lItem.Inventory < lSalesLine.Quantity) OR (lItem.Inventory = 0) then
                        Error(Err001, lItem."No.")
                end;
            until lsalesLine.Next() = 0;

        end;
    end;
    //<<WDC02
    procedure LinkReturnOpenPayment(pCustomerCode: Code[20])
    var
        lSalesHeader: Record "Sales Header";
        lReturnpaymentApplication: Page "WDC Return Payment Application";
        Text02: TextConst FRA = 'Aucun paiement n''était requis pour ce client.',
                          ENU = 'No payment was required for this client.';
    begin
        lSalesHeader.Reset();
        lSalesHeader.SetCurrentKey("No.", "Sell-to Customer No.");
        lSalesHeader.SetRange("Sell-to Customer No.", pCustomerCode);
        lSalesHeader.SetRange("Document Type", lSalesHeader."Document Type"::Order);
        lSalesHeader.SetRange("Ticket Type", lSalesHeader."Ticket Type"::"Cash Ticket");
        lSalesHeader.CalcFields("Ticket Amount");
        lSalesHeader.SetFilter("Ticket Amount", '>%1', 0);
        if lSalesHeader.FindSet() then begin
            lReturnpaymentApplication.SetTableView(lSalesHeader);
            lReturnpaymentApplication.SetNeededVariable(Rec."Sell-to Customer No.", Rec."No.", Rec."Ticket Amount");
            lReturnpaymentApplication.Run();
        end else
            Message(Text02);
    end;
    //>>WDC02
    var
        Customer: record customer;
        StatusStyleTxt: Text;
        StyleTxt: Text;
        IsVisible: Boolean;

}