page 50002 "WDC Sales Ticket Card"
{
    //*****************Documentation ***************
    //WDC    CHG   13/05/2024 Check the ticket amount if the ticket amount >0 we colored with red color
    //WDC01  CHG  21/06/2024  TEST Amount payment Amount paymentif > Ticket Amount error
    //WDC02  HD   02/07/2024  Add Pop-up Login in open page if connected Current user is empty.
    //WDC03  CHG  04/07/2024  calculate amount including VAT
    //WDC04  SH   11/07/2024  Add new action ReleasePrint and add promoted ppts  
    //WDC05  CHG  18/07/2024  Add salesperson Code when we insert cashier
    //WDC06  SH   08/08/2024  Add RS Calculation
    //WDC07  CHG  14/08/2024  Add new Action 
    //WDC08  HD   04/10/2024  Resolve Release and print problem
    //WDC09  HD   04/10/2024  Add Ticket Time
    //WDC10  CHG  21/10/2024  Add condition to calculate RS 

    PageType = Card;
    SourceTable = "Sales Header";
    RefreshOnActivate = true;
    SourceTableView = where("Document Type" = filter(Order));
    ApplicationArea = All;
    CaptionML = ENU = 'Sales Cash Register', FRA = 'Caisse vente';
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Ticket No."; rec."No.")
                {
                    CaptionML = ENU = 'Ticket No.', FRA = 'N° Ticket';
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Cutomer No."; rec."Sell-to Customer No.")
                {
                    ShowMandatory = true; //WDC04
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
                    ShowMandatory = true; //WDC04
                    QuickEntry = false;//WDC.SH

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

                field("Open Amount"; Rec."Open Amount")
                {
                    ApplicationArea = All;

                }
                field("Ticket Amount"; Rec."Ticket Amount")
                {
                    ApplicationArea = All;
                    Editable = false;
                    StyleExpr = StyleTxt; //WDC

                }
                field("Customer Credit Limit"; Rec."Customer Credit Limit")
                {
                    ApplicationArea = all;
                    editable = false;
                    Enabled = false;
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = Suite;
                    Importance = Promoted;
                    StyleExpr = StatusStyleTxt;
                    QuickEntry = false;
                }
                field(Recovery; Rec.Recovery)
                {
                    ApplicationArea = Suite;
                    Importance = Promoted;
                    StyleExpr = StatusStyleTxt;
                    QuickEntry = false;
                }
                field("Total Ticket Qty"; Rec."Total Ticket Qty")
                {
                    ApplicationArea = all;
                }
            }
            part(Ligne; "WDC Sales Ticket Subform")
            {
                ApplicationArea = All;
                SubPageLink = "Document No." = FIELD("No."),
                "Document Type" = field("Document Type");
                UpdatePropagation = Both;
            }
            group("")
            {
                group(Control28)
                {
                    ShowCaption = false;
                    field("Net Total Discount"; rec."Net Total Discount")
                    {
                        ApplicationArea = Basic, Suite;
                        AutoFormatType = 1;
                    }
                    field("Net Total Discount %"; rec."Net Total Discount %")
                    {
                        ApplicationArea = Basic, Suite;
                        AutoFormatType = 1;
                    }
                    field("Total Amount TTC"; Rec."Total Amount TTC")
                    {
                        ApplicationArea = all;
                    }

                }

            }
            group("GroupName")
            {
                ShowCaption = false;
                field("Payment Rest"; Rec."Ticket Amount")
                {
                    ApplicationArea = All;
                    Editable = false;
                    StyleExpr = StyleTxt; //WDC
                    CaptionML = FRA = 'Reste à payer', ENU = 'Payment Rest';

                }
            }
            part(Paiement; "WDC Tickets Payments")
            {
                ApplicationArea = All;

                SubPageLink = "Order No." = FIELD("No."),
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
                    CustomerList.LOOKUPMODE(TRUE);
                    IF CustomerList.RUNMODAL = ACTION::LookupOK THEN BEGIN
                        CustomerList.GETRECORD(Customer);
                        rec.validate("Sell-to Customer No.", Customer."No.");
                        rec.MODIFY;
                        CurrPage.Update();
                    END;
                end;
            }

            //<<WDC07
            action("Print RS")
            {
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                CaptionML = ENG = 'RS print', FRA = 'Imprimer RS';
                Ellipsis = true;
                Image = TaxPayment;
                ApplicationArea = All;
                Enabled = Rec.Status = Rec.Status::Released;
                trigger OnAction()
                var
                    lSalesHeader: Record "Sales Header";
                    lPaymentsTicket: Record "WDC Payments Ticket";
                    WDCRS: Report "WDC RS";
                    err001: TextConst FRA = 'Le RS n''est pas calculé',
                                     ENG = 'RS is not calculated';
                begin
                    Clear(WDCRS);
                    lSalesHeader.Reset();
                    lSalesHeader.SetRange("Document type", rec."Document Type");
                    lSalesHeader.SetRange("No.", rec."No.");
                    if lSalesHeader.findset then begin
                        lPaymentsTicket.Reset();
                        lPaymentsTicket.SetRange("Order No.", lSalesHeader."No.");
                        lPaymentsTicket.SetRange("Payment Type", lPaymentsTicket."Payment Type"::RS);
                        if lPaymentsTicket.FindSet() then begin
                            WDCRS.SetTableView(lSalesHeader);
                            WDCRS.RunModal();
                        end else
                            Error(err001);
                    end;

                end;
            }
            //>>WDC07
            action(Release)
            {
                Promoted = true;            //WDC04
                PromotedCategory = Process; //WDC04
                PromotedIsBig = true;       //WDC04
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
                    Err01: TextConst FRA = 'Il n y a rien à lancer pour le ticket %1',
                                     ENU = 'There is nothing to launch for the ticket';
                    Text10801: TextConst FRA = 'Confirmez-vous lancement du ticket avec le numéro %2',
                                         ENG = 'You confirm ticket release with number %2.';
                    lPaymentTicket: Record "WDC Payments Ticket";
                    Text001: TextConst FRA = 'Voulez-vous lancer un ticket sans paiement?',
                                       ENG = 'Do you want to  release a ticket without payment?';

                begin
                    Control_Customer_Credit_Limit;
                    rec.TestField(Salesperson);
                    if not Confirm(StrSubstNo(Text10801, Rec."Document Type", Rec."No.")) then
                        exit;
                    Clear(lPaymentTicket);
                    lPaymentTicket.SetCurrentKey("Order No.", "Line type", "Payment Type", "Line No.", "Customer No.");
                    lPaymentTicket.SetRange("Order No.", Rec."No.");
                    lPaymentTicket.SetFilter("Payment Type", '<>%1', lPaymentTicket."Payment Type"::" ");
                    if lPaymentTicket.Count = 0 then
                        if not Confirm(StrSubstNo(Text001, Rec."Document Type", Rec."No.")) then
                            exit;
                    ticket_Control();
                    CurrPage.Update();
                    PerformManualRelease();
                    CurrPage.Ligne.PAGE.ClearTotalSalesHeader();
                end;
            }

            action(Cash)
            {
                ApplicationArea = basic, suite;
                CaptionML = ENU = 'Cash payment & Release', FRA = 'Payer espèce & Lancer';
                Image = Payment;
                Enabled = Rec.Status <> Rec.Status::Released;
                trigger OnAction()
                var
                    lText001: TextConst ENU = 'Would you like to pay by %1 and release this ticket',
                                        FRA = 'Vous confirmez de payer par %1 et lancer ticket';
                    lsalesline: Record "Sales Line";
                    page: page 9006;
                    rec36: record 9053;
                    Err01: TextConst FRA = 'Il n y a rien à lancer pour le ticket %1',
                                     ENU = 'There is nothing to launch for the ticket';
                    Text10801: TextConst FRA = 'Confirmez-vous lancement du ticket avec le numéro %2',
                                         ENG = 'You confirm ticket release with number %2.';
                    lPaymentTicket: Record "WDC Payments Ticket";
                    Text001: TextConst FRA = 'Voulez-vous lancer un ticket sans paiement?',
                                       ENG = 'Do you want to  release a ticket without payment?';
                begin
                    if Confirm(StrSubstNo(lText001, Enum::"WDC Payment Type"::Cash)) then begin
                        AddTicketPayment;
                        Control_Customer_Credit_Limit;
                        rec.TestField(Salesperson);
                        if not Confirm(StrSubstNo(Text10801, Rec."Document Type", Rec."No.")) then
                            exit;
                        Clear(lPaymentTicket);
                        lPaymentTicket.SetCurrentKey("Order No.", "Line type", "Payment Type", "Line No.", "Customer No.");
                        lPaymentTicket.SetRange("Order No.", Rec."No.");
                        lPaymentTicket.SetFilter("Payment Type", '<>%1', lPaymentTicket."Payment Type"::" ");
                        if lPaymentTicket.Count = 0 then
                            if not Confirm(StrSubstNo(Text001, Rec."Document Type", Rec."No.")) then
                                exit;
                        ticket_Control();
                        CurrPage.Update();
                        PerformManualRelease();
                        CurrPage.Ligne.PAGE.ClearTotalSalesHeader();

                    end;

                end;
            }
            action(ReleasePrint)
            {
                //WDC04
                ApplicationArea = Suite;
                CaptionML = ENG = 'Re&lease and Print', FRA = 'Lancer et imprimer';
                Image = PostPrint;// ReleaseDoc;
                ShortCutKey = 'Ctrl+F8';
                ToolTip = 'Release the document to the next stage of processing. You must reopen the document before you can make changes to it.';
                Enabled = Rec.Status <> Rec.Status::Released;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                trigger OnAction()
                var
                    lsalesline: Record "Sales Line";
                    page: page 9006;
                    rec36: record 9053;
                    Err01: TextConst FRA = 'Il n y a rien à lancer pour le ticket %1',
                                     ENU = 'There is nothing to launch for the ticket';
                    Text10801: TextConst FRA = 'Confirmez-vous lancement du ticket avec le numéro %2',
                                         ENG = 'You confirm ticket release with number %2.';
                    lSalesHeader: Record "Sales Header";
                    Ticket: Report 50001;
                    lPaymentTicket: Record "WDC Payments Ticket";
                    lText001: TextConst FRA = 'Voulez-vous lancer un ticket sans paiement?',
                                        ENG = 'Do you want to  release a ticket without payment?';

                begin
                    Control_Customer_Credit_Limit;
                    if not Confirm(StrSubstNo(Text10801, Rec."Document Type", Rec."No.")) then
                        exit;
                    Clear(lPaymentTicket);
                    lPaymentTicket.SetCurrentKey("Order No.", "Line type", "Payment Type", "Line No.", "Customer No.");
                    lPaymentTicket.SetRange("Order No.", Rec."No.");
                    lPaymentTicket.SetFilter("Payment Type", '<>%1', lPaymentTicket."Payment Type"::" ");
                    if lPaymentTicket.Count = 0 then
                        if not Confirm(StrSubstNo(lText001, Rec."Document Type", Rec."No.")) then
                            exit;
                    lPaymentTicket.Reset();
                    lPaymentTicket.SetCurrentKey("Order No.", "Line type", "Payment Type", "Line No.", "Customer No.");
                    lPaymentTicket.SetRange("Order No.", Rec."No.");
                    lPaymentTicket.SetRange("Payment Type", lPaymentTicket."Payment Type"::RS);
                    ticket_Control();
                    CurrPage.Update();
                    PerformManualRelease();
                    CurrPage.Ligne.PAGE.ClearTotalSalesHeader();
                    Commit();  //WDC08
                    Clear(lSalesHeader);
                    lSalesHeader := rec;
                    lSalesHeader.SetRecFilter;
                    Ticket.SetTableView(lSalesHeader);
                    Ticket.RunModal();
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
                ShortCutKey = 'Ctrl+p';
                ApplicationArea = All;
                Enabled = Rec.Status = Rec.Status::Released;
                trigger OnAction()
                var
                    lSalesHeader: Record "Sales Header";
                    Ticket: Report 50001;
                begin
                    lSalesHeader.reset;
                    lSalesHeader.SetRange("Document Type", rec."Document Type");
                    lSalesHeader.SetRange("No.", rec."No.");
                    if lSalesHeader.FindSet() then begin
                        Ticket.SetTableView(lSalesHeader);
                        Ticket.RunModal();
                    end;

                end;

            }
            action("Exit Voutcher Ticket")
            {
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                CaptionML = ENG = 'Exit Voutcher Ticket', FRA = 'Bon de sortie ticket';
                Ellipsis = true;
                Image = Print;
                ApplicationArea = All;
                Enabled = Rec.Status = Rec.Status::Released;
                trigger OnAction()
                var
                    lSalesHeader: Record "Sales Header";
                    lExitVoutcherTicket: Report 50014;
                begin
                    Clear(lSalesHeader);
                    lSalesHeader := rec;
                    lSalesHeader.SetRecFilter;
                    lExitVoutcherTicket.SetTableView(lSalesHeader);
                    lExitVoutcherTicket.RunModal();

                end;

            }
            action("Pay by return amount")
            {
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                CaptionML = ENG = 'Pay by return amount', FRA = 'Payer par montant retour';
                Ellipsis = true;
                Image = Payment;
                ApplicationArea = All;
                Enabled = Rec.Status = Rec.Status::Released;
                trigger OnAction()
                var
                    lSalesHeader: Record "Sales Header";
                    lPaymentReturn: page "WDC Select Payment Returns ";
                    lText001: textconst ENG = 'Ticket is already paid', FRA = 'Ticket déjà payé';
                begin
                    rec.CalcFields("Ticket Amount");
                    if rec."Ticket Amount" <> 0 then begin
                        Clear(lPaymentReturn);
                        lPaymentReturn.SetFilterFileds(rec."No.", rec."Sell-to Customer No.");
                        lPaymentReturn.RunModal();
                    end else
                        Error(lText001);
                end;

            }
            //<<WDC06


            action("Calculate RS")
            {
                ApplicationArea = All;
                CaptionML = FRA = 'Calculer RS', ENU = 'Calculate RS';
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Image = Calculate;
                trigger OnAction()
                var
                    lText001: TextConst FRA = 'Voulez-vous calculez le retenu à la source pour le client %1 ?',
                                        ENG = 'Do you want to  Calculate RS for this customer %1?';
                begin
                    if Confirm(StrSubstNo(lText001, rec."Sell-to Customer No.")) then
                        Calcul_RS;
                end;
            }
            //<<WDC06
            action("Add To recovery")
            {
                ApplicationArea = All;
                CaptionML = FRA = 'Mettre en recouverement', ENU = 'Add To recovery';
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Image = Revenue;
                trigger OnAction()
                var
                    lSalesHeader: Record "Sales Header";
                    lText001: TextConst ENG = 'Do you want to make this ticket as recovery?',
                                        FRA = 'Voulez-vous mettre ce ticket en recouverement?';
                begin
                    rec.TestField(Recovery, false);
                    rec.TestField("Ticket Amount");
                    if Confirm(lText001) then begin
                        CurrPage.SetSelectionFilter(lSalesHeader);
                        if lSalesHeader.FindFirst() then begin
                            lSalesHeader.Recovery := true;
                            lSalesHeader.Modify(false);
                            CurrPage.Update();
                        end;
                    end;
                end;
            }

        }
    }


    procedure Calcul_RS()
    var
        lWDCPaymentsTicket: Record "WDC Payments Ticket";
        lWDCPaymentsRS: Record "WDC Payments Ticket";
        lSalesSetup: Record "Sales & Receivables Setup";
        lAmountRS: Decimal;
        lMontantTotalRS: Decimal;
        lTotalPayment: Decimal;
        lCustomer: Record Customer;
        lPayment: record "WDC Payments Ticket";
        TotalRSAmount: Decimal;
        lPaymentPage: page 50000;
        Err001: TextConst FRA = 'RS ne peut pas être calculé pour le client %1',
                          ENG = 'RS cannot be calculated for customer %1';
        Err002: TextConst FRA = 'Le total est inférieur à 1 000 TND',
                          ENG = 'The total is less than 1 000 TND';
        Err003: TextConst FRA = 'le Montant Total de paiement est inférieur à 1000',
                          ENG = 'Total Payment Amount is less than 1000';
        Err004: textConst FRA = 'Le RS est déjà calculé',
                          ENG = 'The RS is already calculated';
        Err005: textConst FRA = 'Total paiement est supérieur à montant Ticket',
                          ENG = 'Total payment is greater than Ticket amount';
        txt001: textConst FRA = 'Valeur RS mise à jour',
                          ENG = 'Updated RS value';
        txt002: textConst FRA = 'RS calculé avec succé',
                          ENG = 'RS successfully calculated';
    begin
        if lCustomer.get(rec."Sell-to Customer No.") then
            if (lCustomer.CIN <> '') THEN
                Error(Err001, rec."Sell-to Customer No.");
        if Rec."Total Amount TTC" < 1000 then
            Error(Err002);
        //<<WDC10
        lTotalPayment := 0;
        TotalRSAmount := 0;
        lSalesSetup.GET;
        lPayment.Reset();
        lPayment.SetRange("Order No.", rec."No.");
        lPayment.SetRange("Line Type", lPayment."Line Type"::Payment);
        if lPayment.FindSet() then
            repeat
                lTotalPayment := lTotalPayment + lPayment.amount;
            until lPayment.Next() = 0;
        if lTotalPayment < 1000 then
            Error(Err003);
        lPayment.setFilter("Payment Type", '<>%1', lPayment."Payment Type"::RS);
        lPayment.SetRange("RS Calculated", false);
        if lPayment.FindSet() then
            repeat
                lPayment."RS Amount" := (lPayment.amount * lSalesSetup."Taux RS") / 100;
                lPayment.validate(amount, lPayment.amount - lPayment."RS Amount");
                lPayment."RS Calculated" := true;
                lPayment.Modify();
            until lPayment.Next() = 0;
        lPayment.Reset();
        lPayment.SetRange("Order No.", rec."No.");
        lPayment.SetRange("Line Type", lPayment."Line Type"::Payment);
        lPayment.setFilter("Payment Type", '<>%1', lPayment."Payment Type"::RS);
        lPayment.SetRange("RS Calculated", true);
        if lPayment.FindSet() then
            repeat
                TotalRSAmount := TotalRSAmount + lPayment."RS Amount";
            until lPayment.Next() = 0;
        //>>WDC10
        rec.CalcFields("Amount Including VAT");
        lWDCPaymentsTicket.Reset();
        lWDCPaymentsTicket.SetRange("Order No.", Rec."No.");
        lWDCPaymentsTicket.SetRange("Line Type", lWDCPaymentsTicket."Line Type"::Payment);
        lWDCPaymentsTicket.SetRange("Payment Type", lWDCPaymentsTicket."Payment Type"::RS);
        if lWDCPaymentsTicket.FindSet() then begin
            if lTotalPayment = rec."Amount Including VAT" then
                Error(Err004);
            if lTotalPayment > rec."Amount Including VAT" then
                Error(Err005)
            else begin
                lWDCPaymentsTicket.validate(Amount, TotalRSAmount);
                lWDCPaymentsTicket.Modify();
                Message(txt001);
            end;
        end else begin
            lWDCPaymentsRS.Init();
            lWDCPaymentsRS."Order No." := Rec."No.";
            lWDCPaymentsRS."Line Type" := lWDCPaymentsRS."Line Type"::Payment;
            lWDCPaymentsRS."Payment Type" := lWDCPaymentsRS."Payment Type"::RS;
            lWDCPaymentsRS."Line No." := lPaymentPage.GetLineNo(Rec."No.");
            lWDCPaymentsRS."Posting Date" := WorkDate();
            lWDCPaymentsRS."Customer No." := Rec."Sell-to Customer No.";
            lWDCPaymentsRS.validate(Amount, TotalRSAmount);
            lWDCPaymentsRS."Location Code" := rec."Location Code";
            lWDCPaymentsRS.Insert();
            CurrPage.Update();
            Message(txt002);
        end;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        lSalespersonPurch: Record "Salesperson/Purchaser";
    begin
        Rec."Ticket Type" := rec."Ticket Type"::"Cash Ticket";
        rec."Ticket Time" := Time;//WDC09
        lSalespersonPurch.Reset();
        lSalespersonPurch.SetRange("Current Connected User", UserId);
        if lSalespersonPurch.FindFirst() Then begin
            rec.cashier := lSalespersonPurch.Code;
            //  rec.Salesperson := lSalespersonPurch.code;//WDC05
            Rec.UpdateLocationCode(lSalespersonPurch."Default Location Code");
        end else begin
            if lSalespersonPurch."Current Connected User" = '' then //WDC02
                Page.RunModal(50007);//WDC02
        end;
    end;

    //<<17/01/2025

    trigger OnModifyRecord(): Boolean
    var
        lSalespersonPurch: Record "Salesperson/Purchaser";
    begin
        Rec."Ticket Type" := rec."Ticket Type"::"Cash Ticket";
        rec."Ticket Time" := Time;//WDC09
        lSalespersonPurch.Reset();
        lSalespersonPurch.SetRange("Current Connected User", UserId);
        if lSalespersonPurch.FindFirst() Then begin
            rec.cashier := lSalespersonPurch.Code;
            // rec.Salesperson := lSalespersonPurch.code;//WDC05
            Rec.UpdateLocationCode(lSalespersonPurch."Default Location Code");
        end else begin
            if lSalespersonPurch."Current Connected User" = '' then //WDC02
                Page.RunModal(50007);//WDC02
        end;
    end;
    //>>17/01/2025

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        lsalesLine: record "Sales Line";
        lSalesSetup: Record "Sales & Receivables Setup";
        lSalespersonPurch: Record "Salesperson/Purchaser";
    begin
        Rec."Ticket Type" := rec."Ticket Type"::"Cash Ticket";
        rec."Ticket Time" := Time;//WDC09
        lSalespersonPurch.Reset();
        lSalespersonPurch.SetRange("Current Connected User", UserId);
        if lSalespersonPurch.FindFirst() Then begin
            rec.Validate(cashier, lSalespersonPurch.Code);
            // rec.Salesperson := lSalespersonPurch.code;//WDC05 13/05/2025
        end else begin
            if lSalespersonPurch."Current Connected User" = '' then //WDC02
                Page.RunModal(50007);//WDC02
        end;
    end;
    //<<WDC
    trigger OnAfterGetRecord()
    begin
        StyleTxt := Color();
        CurrPage.Update(false);
    end;

    trigger OnOpenPage()
    var
        lSalespersonPurch: Record "Salesperson/Purchaser";
        lUserSetup: Record "User Setup";
    begin
        lUserSetup.Get(UserId);
        if lUserSetup."Is Accounter" = false then begin
            lSalespersonPurch.Reset();
            lSalespersonPurch.SetRange("Current Connected User", UserId);
            if not lSalespersonPurch.FindFirst() Then begin
                if lSalespersonPurch."Current Connected User" = '' then //WDC02
                    Page.RunModal(50007);//WDC02
            end;
        end;


    end;

    procedure ticket_Control()
    var
        lText001: Label 'Vous devez saisir le N° de %1.';
        lText002: Label 'Vous devez entrer date d''échéance pour %1.';
        lText003: Label 'Vous devez entrer Code Banque pour %1.';
        lPaymentTicket: Record "WDC Payments Ticket";
        Text001: TextConst FRA = 'Voulez-vous lancer un ticket sans paiement?',
                           ENG = 'Do you want to  release a ticket without payment?';
        lsalesline: Record "Sales Line";
        lTotalPaymentAmount: Decimal;
        Err01: TextConst FRA = 'Il n y a rien à lancer pour le ticket %1',
                         ENU = 'There is nothing to launch for the ticket';
        RSCalculated: Boolean;
        Err002: TextConst FRA = 'Il n''y a rien à lancer',
                          ENG = 'There is nothing to release';
        Err003: TextConst FRA = 'Montant de paiement %1 > solde Ticket %2',
                          ENG = 'Payment amount %1 > Ticket balance %2';
        Err004: TextConst FRA = 'Montant de  %1 doit être supérieur à 0',
                          ENG = '%1 amount must be greater than 0';
    begin
        RSCalculated := false;
        rec.TestField("Sell-to Customer No.");
        if rec."Document Type" <> rec."Document Type"::"Credit Memo" then
            rec.TestField(Salesperson);
        lSalesLine.Reset();
        lSalesLine.SetRange("Document No.", Rec."No.");
        lSalesLine.SetRange("Document type", Rec."Document Type");
        IF lSalesLine.FindSet() then begin
            ControlInventoryLocation();
            repeat
                lsalesline.TestField("Unit Price");
            until lsalesline.Next() = 0;
            Clear(lPaymentTicket);
            lPaymentTicket.SetCurrentKey("Order No.", "Line type", "Payment Type", "Line No.", "Customer No.");
            lPaymentTicket.SetRange("Order No.", Rec."No.");
            lPaymentTicket.SetFilter("Payment Type", '%1|%2', lPaymentTicket."Payment Type"::CHEQUE, lPaymentTicket."Payment Type"::Draft);
            if lPaymentTicket.FindFirst() then
                repeat
                    if lPaymentTicket.Amount <= 0 then
                        Error(Err004, lPaymentTicket."Payment Type");
                    if lPaymentTicket."Piece No." = '' then
                        Error(lText001, lPaymentTicket."Payment Type");
                    if lPaymentTicket."Due Date" = 0D then//chg17/10/2024
                        Error(lText002, lPaymentTicket."Payment Type");
                    if lPaymentTicket."Bank code" = '' then//chg17/10/2024
                        Error(lText003, lPaymentTicket."Payment Type");
                until lPaymentTicket.Next = 0;
            if lsalesline."No." = '' then
                lsalesline.delete();
        end
        else
            error(Err002);

        //<<WDC01 
        Clear(lPaymentTicket);
        lPaymentTicket.SetCurrentKey("Order No.", "Line type", "Payment Type", "Line No.", "Customer No.");
        lPaymentTicket.SetRange("Order No.", Rec."No.");
        lPaymentTicket.SetRange("Line Type", lPaymentTicket."Line Type"::Payment);
        if lPaymentTicket.FindSet() then
            repeat
                lTotalPaymentAmount := lTotalPaymentAmount + lPaymentTicket.Amount;
                if lPaymentTicket."Payment Type" = lPaymentTicket."Payment Type"::RS then
                    RSCalculated := true;
            until lPaymentTicket.Next() = 0;
        if lTotalPaymentAmount > Rec."Total Amount TTC" then
            Error(Err003, lTotalPaymentAmount, Rec."Total Amount TTC");
        //>>WDC01 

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

    procedure ControlInventoryLocation()
    var
        lItem: Record Item;
        lsalesLine: Record "Sales Line";
        Err001: TextConst FRA = 'Stock de l''article %1 est insuffisante',
                         ENU = 'Stock of item %1 is insufficient';
    begin
        lSalesLine.Reset();
        lSalesLine.SetRange("Document No.", Rec."No.");
        lSalesLine.SetRange("Document type", Rec."Document Type");
        IF lSalesLine.FindSet() then begin
            repeat
                lItem.Reset();
                lItem.SetRange(lItem."No.", lSalesLine."No.");
                lItem.SetRange(Type, lItem.Type::Inventory);
                lItem.SetFilter(lItem."Location Filter", Rec."Location Code");
                if lItem.FindFirst() then begin
                    lItem.CalcFields(Inventory);
                    if (lItem.Inventory < lSalesLine.Quantity) OR (lItem.Inventory = 0) then
                        Error(Err001, lItem."No.")
                end;
            until lsalesLine.Next() = 0;
        end;
    end;

    procedure Control_Customer_Credit_Limit()
    var
        lCustomer: record customer;
        lCustomerAmount: Decimal;
        err001: TextConst ENG = 'Insertion not possible: the allowed limit has been reached',
                       FRA = 'Impossible d''insérer une nouvelle ligne : vous avez dépassé le plafond autorisé.';
    begin
        //27/05/2025
        lCustomer.Reset();
        lCustomer.setrange("No.", rec."Sell-to Customer No.");
        if lCustomer.FindSet() then begin
            lCustomer.CalcFields("Customer Amount", "Open Payments");
            if rec.Recovery = false then
                if lCustomer."Customer Credit Limit" <> 0 then begin
                    lCustomerAmount := lCustomer."Customer Amount" - lCustomer."Open Payments";
                    if lCustomerAmount > lCustomer."Customer Credit Limit" then
                        Error(err001);
                end;
            //27/05/2025
        end;
    end;

    procedure AddTicketPayment()
    var
        lPayment: Record "WDC Payments Ticket";
        lSalesHeader: Record "Sales Header";
        lPaymentTotal: Decimal;
        lTicketCard: page "WDC Sales Ticket Card";
        lpaymentTicket: page 50000;
    begin
        lPaymentTotal := 0;
        lPayment.Reset();
        lPayment.SetRange("Order No.", rec."No.");
        if lPayment.FindSet() then
            if lSalesHeader.get(lSalesHeader."Document Type"::Order, lPayment."Order No.") then begin
                lSalesHeader.CalcFields("Ticket amount", "Return Total Amount TTC");
                if lSalesHeader."Ticket amount" > 0 then begin
                    lPayment.Init();
                    lPayment."Line Type" := lPayment."Line Type"::Payment;
                    lPayment."Payment Type" := lPayment."Payment Type"::Cash;
                    lPayment."Order No." := lSalesHeader."No.";
                    lPayment.Validate(Amount, lSalesHeader."Ticket amount");
                    lPayment."Customer No." := lSalesHeader."Sell-to Customer No.";
                    lPayment."Posting Date" := WorkDate();
                    lPayment.Cashier := lSalesHeader.Cashier;
                    lPayment."Line No." := lpaymentTicket.GetLineNo(Rec."No.");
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

    var

        Customer: record customer;
        StatusStyleTxt: Text;
        StyleTxt: Text;
        Err01: TextConst FRA = 'Vous avez réglé l''intégralité du montant du ticket',
                         ENU = 'You have paid the full amount of the ticket';

}