pageextension 50018 "WDC Sales Invoice Subform" extends "Sales Invoice Subform"
{
    layout
    {
        modify("Invoice Discount Amount")
        {
            Editable = true;

        }
        modify("Invoice Disc. Pct.")
        {
            editable = true;
        }
        modify(Type)
        {
            QuickEntry = false;
        }
        modify("No.")
        {
            // editable = false;
            QuickEntry = false;

        }
        modify(Description)
        {
            editable = false;
            QuickEntry = false;
        }
        modify("Location Code")
        {
            //editable = false;
            QuickEntry = false;
        }
        modify("Unit of Measure Code")
        {
            editable = false;
            QuickEntry = false;
        }
        modify("Unit Price")
        {
            QuickEntry = false;
        }
        modify("Tax area code")
        {
            QuickEntry = false;
        }
        modify("Tax group code")
        {
            QuickEntry = false;
        }
        modify("Line Discount %")
        {
            QuickEntry = false;
        }
        modify("Line Amount")
        {
            QuickEntry = false;
        }
        modify("Qty. to Assign")
        {
            QuickEntry = false;
        }



        modify(Quantity)
        {
            QuickEntry = false;
            trigger OnafterValidate()
            var
                lSalesOrderLine: Record "Sales Line";
                Err001: TextConst ENG = 'Quantity cannot exceed %1', FRA = 'La quantité ne peut pas dépasser %1';
            begin
                lSalesOrderLine.Reset();
                lSalesOrderLine.SetRange("Document Type", lSalesOrderLine."Document Type"::Order);
                lSalesOrderLine.SetRange("Document No.", rec."Document No. Invoiced");
                lSalesOrderLine.SetRange("Ticket Line Type", lSalesOrderLine."Ticket Line Type"::"Cash Ticket");
                lSalesOrderLine.SetRange(type, lSalesOrderLine.Type::Item);
                lSalesOrderLine.SetRange("No.", Rec."No.");
                if lSalesOrderLine.FindSet() then begin
                    lSalesOrderLine.CalcFields("Posted Invoiced Qty");
                    lSalesOrderLine.CalcFields("Qty to invoice");
                    lSalesOrderLine.CalcFields("Returned Qty");//04/12/2024
                    if rec.Quantity > lSalesOrderLine.Quantity - (lSalesOrderLine."Returned Qty" + lSalesOrderLine."Posted Invoiced Qty" + lSalesOrderLine."Qty to invoice" - xRec.Quantity) then
                        Error(Err001, lSalesOrderLine.Quantity - (lSalesOrderLine."Returned Qty" + lSalesOrderLine."Posted Invoiced Qty" + lSalesOrderLine."Qty to invoice" - xRec.Quantity));
                end;

            end;
        }
        addbefore("No.")
        {
            field(BarCode; Rec.BarCode)
            {
                ApplicationArea = all;

                trigger OnLookup(var Text: Text): Boolean
                var
                    lItemList: page 50004;
                    lSalesHeader: record "Sales Header";
                    lSalesLine: Record "Sales Line";
                    lSalesPerson: Record "Salesperson/Purchaser";
                begin
                    Item.RESET;
                    CLEAR(lItemList);
                    lItemList.SETTABLEVIEW(Item);
                    lItemList.SETRECORD(Item);
                    lItemList.LookupMode;
                    iF lItemList.RUNMODAL = ACTION::OK THEN BEGIN
                        lSalesHeader.Get(Rec."Document Type", Rec."Document No.");
                        lItemList.SetSelectionFilter(Item);
                        if Item.FindSet() then
                            repeat
                                lSalesLine.Init();
                                lSalesLine."Document Type" := lSalesLine."Document Type"::"Invoice";
                                lSalesLine."Document No." := lSalesHeader."No.";
                                lSalesLine."Line No." := GetLineNoSalesInvoice(lSalesLine."Document No.");
                                lSalesLine.Type := lSalesLine.type::item;
                                lSalesLine.validate("No.", Item."No.");
                                lSalesLine.BarCode := item.BarCode;
                                lSalesLine.Validate(Quantity, 1);
                                Vat := (lSalesLine."VAT %" / 100 + 1);
                                if item.SalesPrice = item.SalesPrice::"Margin Amount" then
                                    lSalesLine.validate("Unit Price", (Item."Unit Cost of Sales" + Item."Margin Amount"))
                                else if item.SalesPrice = item.SalesPrice::"Margin Coefficient" then
                                    lSalesLine.validate("Unit Price", Item."Unit Cost of Sales" * (1 + Item."Margin Coefficient" / 100))
                                else if item.SalesPrice = item.SalesPrice::"Sales Price HT" then
                                    lSalesLine.validate("Unit Price", Item."Unit Price" / Vat)
                                else
                                    lSalesLine.validate("Unit Price", Round(lsalesLine."Unit Price", 0.001));
                                lSalesPerson.Reset();
                                lSalesPerson.SetRange(code, lSalesHeader.Cashier);
                                if lSalesPerson.FindFirst() then
                                    lSalesLine."Location Code" := lSalesPerson."Default Location Code";
                                lSalesLine.Insert(true);
                                CurrPage.update;
                                CurrPage.SaveRecord();
                            until Item.Next() = 0;
                    end;
                end;


                trigger OnValidate()
                var
                    lItemList: page 50004;
                    lSalesHeader: record "Sales Header";
                    lSalesLine: Record "Sales Line";
                    lSalesPerson: Record "Salesperson/Purchaser";
                    Txt001: TextConst FRA = 'Cet article n''a pas de code à barre %1',
                                      ENU = 'This item does not have a barcode';

                begin
                    lSalesHeader.Get(Rec."Document Type", Rec."Document No.");
                    Rec."Document Type" := lSalesHeader."Document Type"::"Invoice";
                    rec."Document No." := lSalesHeader."No.";
                    Rec."Line No." := GetLineNoSalesInvoice(rec."Document No.");
                    Rec.Type := Rec.type::item;
                    Item.Reset();
                    Item.SetRange(BarCode, Rec.BarCode);
                    if Item.FindSet() then begin
                        Rec.validate("No.", Item."No.");
                        rec.BarCode := item.BarCode;
                    end else
                        message(Txt001, Item."No.");
                    Rec.Validate(Quantity, 1);
                    Rec."Ticket Line Type" := rec."Ticket Line Type"::"Cash Ticket";
                    lSalesPerson.Reset();
                    lSalesPerson.SetRange(code, lSalesHeader.Cashier);
                    if lSalesPerson.FindFirst() then
                        rec."Location Code" := lSalesPerson."Default Location Code";
                    CurrPage.update;
                    CurrPage.SaveRecord();

                end;
            }
        }
        addafter("No.")
        {
            field("Sell-to Customer No."; Rec."Sell-to Customer No.")
            {
                ApplicationArea = all;
                Editable = true;
            }
            field("Invoice No."; Rec."Document No. Invoiced")
            {
                ApplicationArea = all;

            }
            field(VAT; rec."VAT %")
            {

            }

        }
        addafter("Unit Price")
        {
            field("Unit Price Including VAT"; rec."Unit Price Including VAT")
            {
                ApplicationArea = all;
            }
        }


    }
    actions
    {
        modify(SelectMultiItems)
        {
            Visible = false;
        }
        addafter(SelectMultiItems)
        {
            // action(UpdateLineAmount)
            // {
            //     ApplicationArea = Suite;
            //     CaptionML = ENG = 'UpdateLineAmount', FRA = 'modifier montant ligne';
            //     Image = UpdateDescription;
            //     trigger OnAction()
            //     var
            //         lSalesLine: Record "Sales Line";
            //     begin
            //         lSalesLine.Reset();
            //         lSalesLine.SetRange("Document Type", Rec."Document Type"::Invoice);
            //         lSalesLine.Setfilter("Line Discount %", '<>%1', 0);
            //         if lSalesLine.findset then begin
            //             lSalesLine."Line Amount" := lSalesLine."Unit Price" * lSalesLine.Quantity - (lSalesLine."Unit Price" * lSalesLine.Quantity * lSalesLine."Line Discount %" / 100);
            //             lSalesLine.Modify(true);
            //         end;
            //     end;
            // }

        }

    }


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

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        lItem: Record Item;

    begin
        rec.Type := rec.type::Item;

    end;

    var
        Item: Record Item;
        Vat: Decimal;

}