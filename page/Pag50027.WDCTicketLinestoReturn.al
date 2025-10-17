page 50027 "WDC Ticket Lines to Return"
{
    //*****************Documentation ***************
    //WDC01 HD 25/07/2024  Create the current object
    //WDC02 CHG  14/08/2024 Add filtrage 
    //WDC03 HD 14/01/2025  Add filter fields group

    CaptionML = ENG = 'Tickets Lines', FRA = 'Lignes Tickets';
    PageType = Worksheet;
    RefreshOnActivate = true;
    SourceTable = "Sales Line";
    SourceTableView = sorting() where("Document Type" = filter(Order),
                                      "type" = filter(Item));
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(content)
        {
            //<<WDC03
            grid(Filters)

            {
                CaptionML = ENU = 'Filters', FRA = 'Filtres';
                field(TicketNoFilter; TicketNoFilter)
                {
                    CaptionML = ENU = 'Ticket No.', FRA = 'N° ticket';
                    ApplicationArea = all;
                    TableRelation = "Sales header"."No." where("Document Type" = filter(1),
                           "Ticket Type" = filter(1),
                           "Sell-to Customer No." = field("Sell-to Customer No."),
                            Status = filter(1));
                    trigger OnValidate()
                    begin
                        Window.Open('Filtre en cours..');
                        CurrentPageFilter();
                        Window.Close();
                    end;
                }
                field(DateFilter; DateFilter)
                {
                    CaptionML = ENU = 'Posting Date', FRA = 'Date ticket';
                    ApplicationArea = all;
                    trigger OnValidate()
                    begin
                        Window.Open('Filtre en cours..');
                        CurrentPageFilter();
                        Window.Close();
                    end;
                }
                field(DescriptionFilter; DescriptionFilter)
                {
                    CaptionML = ENU = 'Description', FRA = 'Description';
                    ApplicationArea = all;
                    trigger OnValidate()
                    begin
                        Window.Open('Filtre en cours..');
                        CurrentPageFilter();
                        Window.Close();
                    end;
                }
                field(BarcodeFilter; BarcodeFilter)
                {
                    CaptionML = ENU = 'Barcode', FRA = 'Code à barre';
                    ApplicationArea = all;
                    trigger OnValidate()
                    begin
                        Window.Open('Filtre en cours..');
                        CurrentPageFilter();
                        Window.Close();
                    end;
                }
            }
            //>>WDC03
            repeater(Control1)

            {
                ShowCaption = false;


                field("Document No."; Rec."Document No.")
                {
                    ApplicationArea = Basic, Suite;
                    CaptionML = ENU = 'Ticket No.', FRA = 'N° Ticket';
                }
                field(BarCode; Rec.BarCode)
                {
                    ApplicationArea = Basic, Suite;
                }
                field("No."; Rec."No.")
                {
                    ApplicationArea = Basic, Suite;
                    Editable = false;
                    QuickEntry = false; //WDC02
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = Basic, Suite;
                    QuickEntry = false;
                    Editable = false;
                }


                field("Location Code"; Rec."Location Code")
                {
                    ApplicationArea = Basic, Suite;
                    Editable = false;
                    QuickEntry = false; //WDC02

                }
                field(Quantity; Rec.Quantity)
                {
                    ApplicationArea = Basic, Suite;
                    BlankZero = true;
                    ShowMandatory = (Rec.Type <> Rec.Type::" ") and (Rec."No." <> '');
                    QuickEntry = false; //WDC02
                    Visible = false;
                }
                field(QuantityToReturn; Rec."Qty open to Return")
                {
                    CaptionML = ENU = 'Qty to return', FRA = 'Qte à retourner';
                    ApplicationArea = Basic, Suite;
                }
                field("Shipment Date"; Rec."Shipment Date")
                {
                    ApplicationArea = Basic, Suite;
                }
                field("Unit Price Including VAT"; rec."Unit Price Including VAT")
                {
                    ApplicationArea = all;
                }

                field("Line Discount %"; Rec."Line Discount %")
                {
                    ApplicationArea = all;
                }
                field("Line Amount Inc. VAT"; Rec."Line Amount Inc. VAT")
                {
                    ApplicationArea = all;
                    BlankZero = true;
                    DecimalPlaces = 0 : 6;//hd
                    Style = Strong;
                }
                field("Line Discount Amount"; Rec."Line Discount Amount")
                {
                    ApplicationArea = all;
                }
                // field("Location Item Inventory"; Rec."Location Item Inventory")
                // {
                //     ApplicationArea = all;
                // }
            }
        }


    }


    actions
    {
        area(processing)
        {
            action("Appear not returned lines")
            {
                ApplicationArea = all;
                CaptionML = ENU = 'Appear not returned lines', FRA = 'afficher lignes non retournées';
                Image = AddAction;
                Promoted = true;
                PromotedCategory = Process;
                PromotedOnly = true;
                trigger OnAction()
                begin
                    Window.Open('Filtre en cours..');
                    rec.SetFilter("Qty open to Return", '>%1', 0);
                    Window.Close();
                    CurrPage.Update(false);
                end;
            }
            action("Add to Return")
            {
                ApplicationArea = all;
                CaptionML = ENU = 'Add to Return', FRA = 'Ajouter au retour';
                Image = AddAction;
                Promoted = true;
                PromotedCategory = Process;
                PromotedOnly = true;

                trigger OnAction()
                // trigger OnQueryClosePage(CloseAction: Action): Boolean
                var
                    Dialog1: Dialog;
                    lSalesLineOrd: Record "Sales Line";
                    lSalesLineRtrn: Record "Sales Line";
                    lPaymentsTicket: Record "WDC Payments Ticket";
                    lSalesHeaderRetr: Record "Sales Header";
                    lTotalReturn: Decimal;
                    lTotalDiscount: Decimal;
                    lText001: TextConst ENU = 'Item No. %1, Ticket No. %2 is already returned)',
                                        FRA = 'l''article %1, N° de ticket %2 est déja retourné';

                begin
                    Dialog1.Open('Ajout en cours..');
                    if lSalesHeaderRetr.get(lSalesHeaderRetr."Document Type"::"Return Order", DocumentNo) Then begin
                        lSalesLineOrd.Reset();
                        CurrPage.SetSelectionFilter(lSalesLineOrd);
                        if lSalesLineOrd.findset then
                            repeat
                                if lSalesLineOrd.Quantity = lSalesLineOrd."Returned Qty" then
                                    error(ltext001, lSalesLineOrd."No.", lSalesLineOrd."Document No.");
                                lSalesLineRtrn.Init();
                                lSalesLineRtrn."Document Type" := lSalesLineOrd."Document Type"::"Return Order";
                                lSalesLineRtrn."Document No." := DocumentNo;
                                lSalesLineRtrn."Line No." := GetLineNo_Return(DocumentNo);
                                lSalesLineRtrn."Ticket Line Type" := Rec."Ticket Line Type"::"Cash Return";
                                lSalesLineRtrn.Type := lSalesLineOrd.Type;
                                lSalesLineRtrn.Validate("No.", lSalesLineOrd."No.");
                                lSalesLineRtrn.Description := lSalesLineOrd.Description;
                                lSalesLineRtrn."Unit of Measure Code" := lSalesLineOrd."Unit of Measure Code";//chg29092024
                                lSalesLineRtrn.BarCode := lSalesLineOrd.BarCode;
                                lSalesLineRtrn."Location Code" := lSalesLineOrd."Location Code";
                                lSalesLineOrd.CalcFields("Returned Qty", "Posted Invoiced Qty");
                                lSalesLineRtrn.Validate(Quantity, lSalesLineOrd.Quantity - lSalesLineOrd."Returned Qty");
                                ///03/05/2025 lSalesLineRtrn.Validate("Unit Price Including VAT", lSalesLineOrd."Unit Price Including VAT");
                                lSalesLineRtrn."Unit Price Including VAT" := lSalesLineOrd."Unit Price Including VAT";//30/05/2025
                                lSalesLineRtrn."Discount Amount Including VAT" := lSalesLineOrd."Discount Amount Including VAT";
                                lSalesLineRtrn."Line Discount %" := lSalesLineOrd."Line Discount %";
                                lSalesLineRtrn."Line Amount Inc. VAT" := Round((lSalesLineRtrn.Quantity * lSalesLineRtrn."Unit Price Including VAT") - lSalesLineRtrn."Discount Amount Including VAT");
                                lSalesLineRtrn.Validate("Return Qty. to Receive", lSalesLineRtrn.Quantity);
                                lSalesLineRtrn.Validate("Qty. to Invoice", lSalesLineRtrn.Quantity);
                                lSalesLineRtrn."Return Document No." := lSalesLineOrd."Document No.";
                                lSalesLineRtrn."Ticket Line Type" := lSalesLineRtrn."Ticket Line Type"::"Cash Return";
                                lSalesLineRtrn.Validate("Inv. Disc. Amount to Invoice", lSalesLineOrd."Inv. Disc. Amount to Invoice");//CHG0506

                                if lSalesLineRtrn.Insert(true) then begin
                                    lTotalReturn += lSalesLineRtrn."Line Amount Inc. VAT";
                                    lSalesHeaderRetr.CalcFields("Ticket Amount", "Customer Casch Amount");
                                    UpdateOpenPayment_ReturnType(DocumentNo, Abs(lSalesHeaderRetr."Ticket Amount") + lSalesLineRtrn."Line Amount Inc. VAT" - Round(lSalesLineRtrn."Inv. Disc. Amount to Invoice" *
                               (1 + (lSalesLineRtrn."VAT %" / 100)), 0.1));//WDC.IM //CHG0206 remplacer champ inv.discount amount à "Inv. Disc. Amount to Invoice" 
                                end;
                                lPaymentsTicket.Reset();
                                lPaymentsTicket.SetRange("Order No.", lSalesHeaderRetr."No.");
                                lPaymentsTicket.SetRange("Line Type", lPaymentsTicket."Line Type"::"Return Line");
                                lPaymentsTicket.SetRange("Payment Type", lPaymentsTicket."Payment Type"::" ");
                                lPaymentsTicket.SetRange("Piece No.", lSalesHeaderRetr."No.");
                                if lPaymentsTicket.FindSet() then begin

                                    lPaymentsTicket."Amount" += lSalesLineRtrn."Line Amount Inc. VAT" - Round(lSalesLineRtrn."Inv. Disc. Amount to Invoice" * (1 + (lSalesLineRtrn."VAT %" / 100)), 0.1);//CHG0206 remplacer champ inv.discount amount à "Inv. Disc. Amount to Invoice" 
                                    lPaymentsTicket."Sign Amount" -= lSalesLineRtrn."Line Amount Inc. VAT" - Round(lSalesLineRtrn."Inv. Disc. Amount to Invoice" * (1 + (lSalesLineRtrn."VAT %" / 100)), 0.1);//CHG0206 remplacer champ inv.discount amount à "Inv. Disc. Amount to Invoice" 
                                                                                                                                                                                                              //>>WDC.IM
                                    lPaymentsTicket.Modify();
                                end else begin
                                    lPaymentsTicket.Init();
                                    lPaymentsTicket."Order No." := lSalesHeaderRetr."No.";
                                    lPaymentsTicket."Line No." := 10000;
                                    lPaymentsTicket."Line Type" := lPaymentsTicket."Line Type"::"Return Line";
                                    lPaymentsTicket."Piece No." := lSalesHeaderRetr."No.";
                                    lPaymentsTicket."Payment Type" := lPaymentsTicket."Payment Type"::" ";
                                    lPaymentsTicket."Amount" := lSalesLineRtrn."Line Amount Inc. VAT" - Round(lSalesLineRtrn."Inv. Disc. Amount to Invoice" * (1 + (lSalesLineRtrn."VAT %" / 100)), 0.1);////CHG0206 remplacer champ inv.discount amount à "Inv. Disc. Amount to Invoice" 
                                    lPaymentsTicket."Sign Amount" := -lSalesLineRtrn."Line Amount Inc. VAT" + Round(lSalesLineRtrn."Inv. Disc. Amount to Invoice" * (1 + (lSalesLineRtrn."VAT %" / 100)), 0.1);//HD1404 //CHG0206 remplacer champ inv.discount amount à "Inv. Disc. Amount to Invoice" 
                                    lPaymentsTicket."Posting Date" := lSalesHeaderRetr."Order Date";
                                    lPaymentsTicket.Cashier := lSalesHeaderRetr.Cashier;
                                    lPaymentsTicket."Location Code" := lSalesHeaderRetr."Location Code";
                                    lPaymentsTicket.Insert(true);
                                end;
                                lSalesLineOrd."Return Document No." := DocumentNo;
                                lSalesLineOrd.Modify();
                            until lSalesLineOrd.Next() = 0;
                        Dialog1.Close();
                        Message('Ligne ajoutée');
                        rec.SetFilter("Qty open to Return", '>%1', 0);
                        CurrPage.Update(false);
                    end;
                end;
            }
        }
    }
    procedure UpdateOpenPayment_ReturnType(pDocumentNo: code[20]; pReturnAmount: Decimal)
    var
        lOpenPayments: Record "WDC Open Payments";
        lSalesHeaderRetr: Record "Sales Header";
    begin
        if lSalesHeaderRetr.get(lSalesHeaderRetr."Document Type"::"Return Order", pDocumentNo) Then begin
            lOpenPayments.Reset();
            lOpenPayments.SetRange("Payment Type", lOpenPayments."Payment Type"::"Return Amount");
            lOpenPayments.SetRange("Piece No.", lSalesHeaderRetr."No.");
            if lOpenPayments.FindSet() then begin
                lOpenPayments.Validate("Amount", pReturnAmount);
                lOpenPayments.Modify();
            end else begin
                lOpenPayments.Init();
                lOpenPayments."Piece No." := lSalesHeaderRetr."No.";
                lOpenPayments.Validate("Customer No.", lSalesHeaderRetr."Sell-to Customer No.");
                lOpenPayments."Payment Type" := lOpenPayments."Payment Type"::"Return Amount";
                lOpenPayments.Validate("Amount", pReturnAmount);
                lOpenPayments."Posting Date" := WorkDate();
                lOpenPayments.Cashier := lSalesHeaderRetr.Cashier;
                lOpenPayments."Location Code" := lSalesHeaderRetr."Location Code";
                lOpenPayments.Status := lOpenPayments.Status::Open;
                lOpenPayments.Insert(true);
            end;
        end;
    end;



    trigger OnAfterGetRecord()
    var
        lSalespersonPurch: record "Salesperson/Purchaser";
    begin
        Rec.CalcFields("Returned Qty");
        Rec."Qty open to Return" := Rec.Quantity - rec."Returned Qty";
        Rec.Modify(false);
        CurrPage.Update(false);

        lSalespersonPurch.RESET;
        lSalespersonPurch.SetRange("Current Connected User", UserId);
        If lSalespersonPurch.FindSet() Then begin
            if (lSalespersonPurch."Store Manager" = false) and (lSalespersonPurch."Super Admin" = false) then
                Rec.SetFilter("Location Code", lSalespersonPurch."Sales Store");

        end else begin
            if lSalespersonPurch."Current Connected User" = '' then
                Page.RunModal(50007);
        end;
        CurrentPageFilter(); //WDC03
    end;

    trigger OnOpenPage()
    begin
        CurrPage.Update(false);
    end;

    procedure SetDocumentNO(pDocNo: code[20]; pCustomerNo: Code[20])
    var
    begin
        DocumentNo := pDocNo;
        CustomerNo := pCustomerNo;
    end;

    procedure GetLineNo_Return(docNo: code[20]): Integer
    var
        lSalesLine: record 37;
    begin
        lSalesLine.Reset();
        lSalesLine.SetRange("Document Type", lSalesLine."Document Type"::"Return Order");
        lSalesLine.SetRange("Document No.", docNo);
        if lSalesLine.FindLast() then
            exit(lSalesLine."Line No." + 10000)
        else
            exit(10000);
    end;

    procedure GetLineNopayment(docNo: code[20]): Integer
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

    var
        Window: Dialog;
        DocumentNo: code[20];
        CustomerNo: code[20];
        Currency: Record Currency;
        SalesSetup: Record "Sales & Receivables Setup";
        TempOptionLookupBuffer: Record "Option Lookup Buffer" temporary;
        DocumentTotals: Codeunit "Document Totals";
        LocationCodeMandatory: Boolean;
        TicketNoFilter: code[20];
        DateFilter: Date;
        DescriptionFilter: text[100];
        BarcodeFilter: code[20];


    //<<WDC03
    local procedure CurrentPageFilter()
    begin
        Rec.SetFilter("Document No.", TicketNoFilter);
        if DateFilter <> 0D then
            Rec.SetFilter("Posting Date", '%1', DateFilter);
        Rec.SetFilter(Description, DescriptionFilter);
        Rec.SetFilter(BarCode, BarcodeFilter);
        CurrPage.Update(false);
    end;
    //>>WDC03
}

