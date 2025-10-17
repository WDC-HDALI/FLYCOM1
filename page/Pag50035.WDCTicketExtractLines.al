page 50035 "WDC Ticket Extract Lines"
{
    //WDC01  CHG 29/08/2024 Create this current object 

    CaptionML = ENG = 'Tickets Lines', FRA = 'Lignes Tickets';
    PageType = Worksheet;
    RefreshOnActivate = true;
    SourceTable = "Sales Line";
    SourceTableView = where(BarCode = filter(<> ''),
                           "Document Type" = filter(Order),
                           "Ticket Line Type" = filter("Cash Ticket"),
                           Status = filter(Released),
                           "No." = filter(<> ''),
                           Type = filter(Item));
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    //Editable = false;

    layout
    {
        area(content)
        {
            grid(Filters)

            {
                CaptionML = ENU = 'Filters', FRA = 'Filtres';
                field(AvoidQtyZero; AvoidQtyZero)
                {
                    CaptionML = ENU = 'Avoid Qty Zero', FRA = 'Eviter Quantité Zéro';
                    ApplicationArea = all;
                    trigger OnValidate()
                    begin
                        Window.Open('Filtre en cours..');
                        CurrentPageFilter();
                        Window.Close();

                    end;
                }
                field(TicketNoFilter; TicketNoFilter)
                {
                    CaptionML = ENU = 'Ticket No.', FRA = 'N° ticket';
                    ApplicationArea = all;
                    TableRelation = "Sales header"."No." where("Document Type" = filter(1),
                           "Ticket Type" = filter(1),
                           Status = filter(1));
                    trigger OnValidate()
                    begin
                        Window.Open('Filtre en cours..');
                        CurrentPageFilter();
                        Window.Close();
                    end;
                }
                field(SellToCustomerNameFilter; SellToCustomerNameFilter)
                {
                    ApplicationArea = all;
                    CaptionML = ENU = 'Customer Name', FRA = 'Nom client';
                    TableRelation = Customer."No.";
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
            repeater(Control1)

            {
                ShowCaption = false;
                field(BarCode; Rec.BarCode)
                {
                    ApplicationArea = all;
                    DrillDown = false;
                }
                field("Document No."; Rec."Document No.")
                {
                    ApplicationArea = all;

                    DrillDown = false;
                    Enabled = false;
                }
                field("Sell-to Customer No."; Rec."Sell-to Customer No.")
                {
                    ApplicationArea = Basic, Suite;
                    // BlankZero = true;
                    QuickEntry = false;
                    CaptionML = ENU = 'Customer No.', FRA = 'N° client';
                }
                field(SellToCustomerName; SellToCustomerName)
                {
                    ApplicationArea = all;
                    QuickEntry = false;
                    CaptionML = ENU = 'Customer Name', FRA = 'Nom client';
                }
                field("Order No."; Rec."Document No. Invoiced")
                {
                    ApplicationArea = all;

                    DrillDown = false;
                    Enabled = false;
                }
                field("No."; Rec."No.")
                {
                    ApplicationArea = Basic, Suite;

                    QuickEntry = false;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = Basic, Suite;
                    QuickEntry = false;

                }
                field(locationCode; Rec."Location Code")
                {
                    ApplicationArea = Basic, Suite;
                    QuickEntry = false;

                }
                field(Quantity; Rec.Quantity)
                {
                    ApplicationArea = Basic, Suite;
                    //BlankZero = true;
                    //QuickEntry = false;
                }
                field(QuantityToInv; Rec."Qty open to Invoice")
                {
                    ApplicationArea = Basic, Suite;
                }


                field("Unit of Measure Code"; Rec."Unit of Measure Code")
                {
                    ApplicationArea = Basic, Suite;
                    QuickEntry = false;
                }
                field("Unit Price"; Rec."Unit Price")
                {
                    ApplicationArea = Basic, Suite;
                    BlankZero = true;
                    QuickEntry = false;

                }
                field("Line Discount %"; Rec."Line Discount %")
                {
                    ApplicationArea = Basic, Suite;
                    BlankZero = true;
                    QuickEntry = false;

                }
                field("Line Amount"; Rec."Line Amount")
                {
                    ApplicationArea = Basic, Suite;
                    BlankZero = true;
                    QuickEntry = false;
                }

            }

        }

    }
    actions
    {
        area(processing)
        {

            action("Add to invoice")
            {
                ApplicationArea = all;
                CaptionML = ENU = 'Add to invoice', FRA = 'Ajouter à la facture';
                Image = AddAction;
                Promoted = true;
                PromotedCategory = Process;
                PromotedOnly = true;

                trigger OnAction()
                var
                    Dialog1: Dialog;
                    lSalesLine: Record "Sales Line";
                    lSalesLineInv: Record "Sales Line";
                    lSalesLineInv1: Record "Sales Line";
                    lSalesHeaderInv: Record "Sales Header";
                    lText001: TextConst ENU = 'You cannot invoice a line with zero quantity. ( Item No. %1, Ticket No. %2)',
                                FRA = 'Vous ne pouvez pas facturer une ligne avec une quantité nulle. (article %1, N° de ticket %2)';
                begin
                    //IF CloseAction = ACTION::OK THEN BEGIN
                    Dialog1.Open('Ajout en cours..');
                    CurrPage.SetSelectionFilter(lSalesLine);
                    lSalesHeaderInv.get(lSalesHeaderInv."Document Type"::invoice, DocumentNo);
                    if lSalesLine.findset then
                        repeat
                            if lSalesLine."Qty open to Invoice" = 0 then
                                Error(lText001, lSalesLine."Line No.", lSalesLine."Document No.");
                            lSalesLine."Document No. Invoiced" := '';
                            lSalesLineInv.Init();
                            lSalesLineInv := lSalesLine;
                            lSalesLineInv."Document Type" := lSalesLineInv."Document Type"::"Invoice";
                            lSalesLineInv."Document No." := DocumentNo;
                            lSalesLineInv."Line No." := GetLineNoSalesInvoice(DocumentNo);
                            lSalesLineInv."Order Line No." := lSalesLine."Line No.";
                            //lSalesLineInv."Document No. Invoiced" := lSalesLine."Document No.";
                            lSalesLineInv."Ticket Line Type" := lSalesLineInv."Ticket Line Type"::"Cash Ticket";
                            lSalesLineInv."Gen. Bus. Posting Group" := lSalesLine."Gen. Bus. Posting Group";
                            lSalesLineInv."Gen. Prod. Posting Group" := lSalesLine."Gen. Prod. Posting Group";
                            lSalesLineInv.Type := lSalesLineInv.Type::Item;
                            lSalesLineInv."No." := lSalesLine."No.";
                            lSalesLineInv.Validate(BarCode, lSalesLine.BarCode);
                            lSalesLineInv.validate("Sell-to Customer No.", lSalesLine."Sell-to Customer No.");
                            if lSalesLineInv.Insert() then begin
                                lSalesLine.CalcFields("Posted Invoiced Qty");
                                lSalesLine.CalcFields("Qty to invoice");
                                lSalesLine.CalcFields("Returned Qty");//04/12/2024
                                                                      // lSalesLineInv.Validate(Quantity, lSalesLine.Quantity - (lSalesLine."Returned Qty" + lSalesLine."Qty to invoice" + lSalesLine."Posted Invoiced Qty"));
                                                                      // lSalesLineInv.Validate("Qty. to Ship", lSalesLineInv.Quantity);
                                lSalesLineInv."Unit of Measure code" := lSalesLine."Unit of Measure code";
                                if Item.Get(lSalesLine."No.") then begin
                                    Vat := (lSalesLine."VAT %" / 100 + 1);
                                    if item.SalesPrice = item.SalesPrice::"Margin Amount" then
                                        lSalesLineInv.validate("Unit Price", (Item."Unit Cost of Sales" + Item."Margin Amount"))
                                    else if item.SalesPrice = item.SalesPrice::"Margin Coefficient" then
                                        lSalesLineInv.validate("Unit Price", Item."Unit Cost of Sales" * (1 + Item."Margin Coefficient" / 100))
                                    else if item.SalesPrice = item.SalesPrice::"Sales Price HT" then
                                        lSalesLineInv.validate("Unit Price", Item."Unit Price" / Vat)
                                    else
                                        lSalesLineInv.validate("Unit Price", Round(lsalesLine."Unit Price", 0.001));
                                end;


                                lSalesLineInv.Validate(Quantity, lSalesLine.Quantity - (lSalesLine."Returned Qty" + lSalesLine."Qty to invoice" + lSalesLine."Posted Invoiced Qty"));
                                lSalesLineInv.Validate("Qty. to Ship", lSalesLineInv.Quantity);

                                lSalesLineInv."Line Discount %" := lSalesLine."Line Discount %";
                                lSalesLineInv."Line Amount" := lSalesLineInv."Unit Price" * lSalesLineInv.Quantity - (lSalesLineInv."Unit Price" * lSalesLineInv.Quantity * lSalesLineInv."Line Discount %" / 100);
                                lSalesLineInv.Validate("Sell-to Customer No.", lSalesHeaderInv."Sell-to Customer No.");
                                lSalesLineInv."Document No. Invoiced" := lSalesLine."Document No.";
                                lSalesLine."Order Line No." := lSalesLine."Line No.";
                                if lSalesLineInv.Modify() then begin
                                    lSalesLine."Document No. Invoiced" := DocumentNo;
                                    lSalesLine.Modify();
                                end;

                            end;


                        //repeat//<<WDC.CHG 21/04/2025

                        // until lSalesLineInv.next = 0;//>>WDC.CHG 21/04/2025
                        until lSalesLine.Next() = 0;
                    Dialog1.Close();
                    CurrPage.Update();
                    CurrPage.CancelBackgroundTask(150);
                end;
            }

        }
    }
    //<<WDC.IM
    trigger OnAfterGetRecord()
    var
        lCutomer: Record Customer;
    begin
        Clear(SellToCustomerName);
        if lCutomer.get(Rec."Sell-to Customer No.") then
            SellToCustomerName := lCutomer.Name;

        Rec.CalcFields("Returned Qty");
        Rec.CalcFields("Posted Invoiced Qty");
        Rec.CalcFields("Qty to invoice");

        Rec."Qty open to Invoice" := Rec.Quantity - (Rec."Returned Qty" + Rec."Posted Invoiced Qty" + Rec."Qty to invoice");

        if rec."Qty open to Invoice" = rec.Quantity then
            rec."Document No. Invoiced" := '';
        Rec.Modify();
        CurrPage.Update(false);
    end;
    //>>WDC.IM
    // trigger OnQueryClosePage(CloseAction: Action): Boolean
    // var
    //     lSalesLine: Record "Sales Line";
    //     lSalesLineInv: Record "Sales Line";
    //     lSalesLineInv1: Record "Sales Line";
    //     lSalesHeaderInv: Record "Sales Header";
    // begin
    //     IF CloseAction = ACTION::OK THEN BEGIN
    //         CurrPage.SetSelectionFilter(lSalesLine);
    //         lSalesHeaderInv.get(lSalesHeaderInv."Document Type"::invoice, DocumentNo);
    //         if lSalesLine.findset then
    //             repeat
    //                 lSalesLine."Document No. Invoiced" := '';
    //                 lSalesLineInv.Init();
    //                 lSalesLineInv := lSalesLine;
    //                 lSalesLineInv."Document Type" := lSalesLineInv."Document Type"::"Invoice";
    //                 lSalesLineInv."Document No." := DocumentNo;
    //                 lSalesLineInv."Line No." := GetLineNoSalesInvoice(DocumentNo);
    //                 lSalesLineInv."Order Line No." := lSalesLine."Line No.";
    //                 //lSalesLineInv."Document No. Invoiced" := lSalesLine."Document No.";
    //                 lSalesLineInv."Ticket Line Type" := lSalesLineInv."Ticket Line Type"::"Cash Ticket";
    //                 lSalesLineInv."Gen. Bus. Posting Group" := lSalesLine."Gen. Bus. Posting Group";
    //                 lSalesLineInv."Gen. Prod. Posting Group" := lSalesLine."Gen. Prod. Posting Group";
    //                 lSalesLineInv.Type := lSalesLineInv.Type::Item;
    //                 lSalesLineInv."No." := lSalesLine."No.";
    //                 lSalesLineInv.Validate(BarCode, lSalesLine.BarCode);
    //                 lSalesLineInv.validate("Sell-to Customer No.", lSalesLine."Sell-to Customer No.");
    //                 if lSalesLineInv.Insert() then begin
    //                     lSalesLine.CalcFields("Posted Invoiced Qty");
    //                     lSalesLine.CalcFields("Qty to invoice");
    //                     lSalesLine.CalcFields("Returned Qty");//04/12/2024
    //                                                           // lSalesLineInv.Validate(Quantity, lSalesLine.Quantity - (lSalesLine."Returned Qty" + lSalesLine."Qty to invoice" + lSalesLine."Posted Invoiced Qty"));
    //                                                           // lSalesLineInv.Validate("Qty. to Ship", lSalesLineInv.Quantity);
    //                     lSalesLineInv."Unit of Measure code" := lSalesLine."Unit of Measure code";
    //                     if Item.Get(lSalesLine."No.") then begin
    //                         Vat := (lSalesLine."VAT %" / 100 + 1);
    //                         if item.SalesPrice = item.SalesPrice::"Margin Amount" then
    //                             lSalesLineInv.validate("Unit Price", (Item."Unit Cost of Sales" + Item."Margin Amount"))
    //                         else if item.SalesPrice = item.SalesPrice::"Margin Coefficient" then
    //                             lSalesLineInv.validate("Unit Price", Item."Unit Cost of Sales" * (1 + Item."Margin Coefficient" / 100))
    //                         else if item.SalesPrice = item.SalesPrice::"Sales Price HT" then
    //                             lSalesLineInv.validate("Unit Price", Item."Unit Price" / Vat)
    //                         else
    //                             lSalesLineInv.validate("Unit Price", Round(lsalesLine."Unit Price", 0.001));
    //                     end;


    //                     lSalesLineInv.Validate(Quantity, lSalesLine.Quantity - (lSalesLine."Returned Qty" + lSalesLine."Qty to invoice" + lSalesLine."Posted Invoiced Qty"));
    //                     lSalesLineInv.Validate("Qty. to Ship", lSalesLineInv.Quantity);

    //                     lSalesLineInv."Line Discount %" := lSalesLine."Line Discount %";
    //                     lSalesLineInv."Line Amount" := lSalesLineInv."Unit Price" * lSalesLineInv.Quantity - (lSalesLineInv."Unit Price" * lSalesLineInv.Quantity * lSalesLineInv."Line Discount %" / 100);
    //                     lSalesLineInv.Validate("Sell-to Customer No.", lSalesHeaderInv."Sell-to Customer No.");
    //                     lSalesLineInv."Document No. Invoiced" := lSalesLine."Document No.";
    //                     lSalesLine."Order Line No." := lSalesLine."Line No.";
    //                     if lSalesLineInv.Modify() then begin
    //                         lSalesLine."Document No. Invoiced" := DocumentNo;
    //                         lSalesLine.Modify();
    //                     end;

    //                 end;


    //             //repeat//<<WDC.CHG 21/04/2025

    //             // until lSalesLineInv.next = 0;//>>WDC.CHG 21/04/2025
    //             until lSalesLine.Next() = 0;

    //     end;
    // end;


    procedure SetDocumentNO(pDocNo: code[20])
    var
    begin
        DocumentNo := pDocNo;
    end;

    procedure GetLineNoSalesInvoice(docNo: code[20]): Integer
    var
        lSalesLine: record 37;
    begin
        lSalesLine.Reset();
        lSalesLine.SetRange("Document Type", lSalesLine."Document Type"::"Invoice");
        lSalesLine.SetRange("Document No.", docNo);
        if lSalesLine.FindLast() then
            exit(lSalesLine."Line No." + 10000)
        else
            exit(10000);
    end;

    local procedure CurrentPageFilter()
    var

    begin
        Rec.SetFilter("Document No.", TicketNoFilter);
        if DateFilter <> 0D then
            Rec.SetFilter("Posting Date", '%1', DateFilter);
        Rec.SetFilter(Description, DescriptionFilter);
        Rec.SetFilter(BarCode, BarcodeFilter);
        Rec.SetFilter("Sell-to Customer No.", SellToCustomerNameFilter);
        if AvoidQtyZero then
            Rec.SetFilter("Qty open to Invoice", '>%1', 0);
        CurrPage.Update(false);
    end;


    var
        Window: Dialog;
        DocumentNo: Code[20];
        Item: record Item;
        Vat: Decimal;
        TicketNoFilter: code[20];
        DateFilter: Date;
        DescriptionFilter: text[100];
        BarcodeFilter: code[20];
        SellToCustomerName: Text[250];
        SellToCustomerNameFilter: Text[250];
        AvoidQtyZero: Boolean;
}