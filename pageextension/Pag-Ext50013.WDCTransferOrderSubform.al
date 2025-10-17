pageextension 50013 "WDC Transfer Order Subform" extends "Transfer Order Subform"
{
    layout
    {
        modify("Item No.")
        {
            QuickEntry = true;
            Editable = false;
        }
        modify(Description)
        {
            QuickEntry = true;
            Editable = false;
        }
        modify("Unit of Measure Code")
        {
            QuickEntry = false;
            Editable = false;
        }
        modify(Quantity)
        {
            QuickEntry = false;
            trigger OnAfterValidate()
            begin
                rec."Qty. to Ship" := rec.Quantity;
                rec."Qty. to Ship (Base)" := rec.Quantity;

            end;
        }
        modify("Qty. to Ship")
        {
            QuickEntry = false;
        }
        modify("Qty. to Receive")
        {
            QuickEntry = false;

        }
        modify("Reserved Quantity Shipped")
        {
            Visible = false;
        }
        modify("Reserved Quantity Inbnd.")
        {
            Visible = false;
        }
        modify("Reserved Quantity Outbnd.")
        {
            Visible = false;
        }
        modify("Receipt Date")
        {
            QuickEntry = true;
            Editable = false;
        }
        modify("Shipment Date")
        {
            QuickEntry = true;
            Editable = false;
        }
        addbefore("Item No.")
        {
            field(BarCode; Rec.BarCode)
            {
                trigger OnLookup(var Text: Text): Boolean
                var
                    lItemList: page "WDC Item List";
                    lTransferHeader: record "Transfer Header";
                    lTransferLine: Record "Transfer Line";
                begin
                    Item.RESET;
                    CLEAR(lItemList);
                    lItemList.SETTABLEVIEW(Item);
                    lItemList.SETRECORD(Item);
                    lItemList.LOOKUPMODE(TRUE);
                    IF lItemList.RUNMODAL = ACTION::LookupOK THEN BEGIN
                        lTransferHeader.get(rec."Document No.");
                        lItemList.SetSelectionFilter(Item);
                        if Item.FindSet() then
                            repeat
                                if not IncrementQty(Item."No.", true) then begin
                                    lTransferLine."Document No." := lTransferHeader."No.";
                                    lTransferLine."Line No." := GetTransfertLineNo(rec."Document No.");
                                    lTransferLine.validate("Item No.", Item."No.");
                                    lTransferLine.Validate(BarCode, Item.BarCode);
                                    lTransferLine.Validate(Quantity, 1);
                                    lTransferLine.Validate("Qty. to Ship", 1);
                                    lTransferLine.Insert(true);
                                    CurrPage.update;
                                    CurrPage.SaveRecord();
                                end;
                            until Item.Next() = 0;
                    end;
                end;

                trigger OnValidate()
                var
                    lTransferHeader: record "Transfer Header";
                    Txt001: TextConst FRA = 'Cet article n''a pas de code à barre %1',
                                      ENU = 'This item does not have a barcode';
                begin
                    lTransferHeader.get(rec."Document No.");
                    rec."Document No." := lTransferHeader."No.";
                    Rec."Line No." := GetTransfertLineNo(rec."Document No.");
                    Item.Reset();
                    Item.SetRange(BarCode, Rec.BarCode);
                    if Item.FindSet() then begin
                        Rec.validate("Item No.", Item."No.");
                        rec.BarCode := item.BarCode;
                    end else
                        message(Txt001, Item."No.");
                    Rec.Validate(Quantity, 1);
                    rec."Qty. to Ship" := rec.Quantity;
                    Rec."Qty. to Ship (Base)" := Rec.Quantity;//WDC.IM
                    CurrPage.update;
                    CurrPage.SaveRecord();
                    IncrementQty(rec."Item No.", false); //WDC03 
                end;

            }

        }
        addbefore("Shipment Date")
        {
            field(Inventory; Rec.Inventory)
            {
                ApplicationArea = all;
                DrillDown = false;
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
            action(NavigateItem)
            {
                ApplicationArea = basic, suite;
                CaptionML = ENU = 'Select Item...', FRA = 'Sélectionner des Articles...';
                Image = Navigate;
                ShortcutKey = 'F1';
                trigger OnAction()
                // var
                //     lItemList: page 50004;
                //     lSalesHeader: record "Sales Header";
                //     lSalesLine: Record "Sales Line";
                //     lSalesPerson: Record "Salesperson/Purchaser";
                // begin
                //     Item.RESET;
                //     CLEAR(lItemList);
                //     lItemList.SETTABLEVIEW(Item);
                //     lItemList.SETRECORD(Item);
                //     lItemList.LOOKUPMODE(TRUE);
                //     IF lItemList.RUNMODAL = ACTION::LookupOK THEN BEGIN
                //         lSalesHeader.Get(Rec."Document Type", Rec."Document No.");
                //         lItemList.SetSelectionFilter(Item);
                //         if Item.FindSet() then
                //             repeat
                //                 if not IncrementQty(Item."No.", true) then begin  //WDC03
                //                     lSalesLine.Init();
                //                     lSalesLine."Document Type" := lSalesLine."Document Type"::order;
                //                     lSalesLine."Document No." := lSalesHeader."No.";
                //                     lSalesLine."Line No." := GetLineNoOrder(lSalesLine."Document No.");
                //                     lSalesLine.Type := lSalesLine.type::item;
                //                     lSalesLine.validate("No.", Item."No.");
                //                     lSalesLine.BarCode := item.BarCode;
                //                     lSalesLine.Validate(Quantity, 1);
                //                     lSalesLine."Ticket Line Type" := lSalesLine."Ticket Line Type"::"Cash Ticket";
                //                     lSalesPerson.Reset();
                //                     lSalesPerson.SetRange(code, lSalesHeader.Cashier);
                //                     if lSalesPerson.FindFirst() then
                //                         lSalesLine."Location Code" := lSalesPerson."Default Location Code";
                //                     if lSalesLine.BarCode <> '' then//HD
                //                         lSalesLine.Insert(true);
                //                     CurrPage.update;
                //                     CurrPage.SaveRecord();
                //                 end;
                //             until Item.Next() = 0;
                //     end;
                // end;
                var
                    lItemList: page "WDC Item List";
                    lTransferHeader: record "Transfer Header";
                    lTransferLine: Record "Transfer Line";
                begin
                    Item.RESET;
                    CLEAR(lItemList);
                    lItemList.SETTABLEVIEW(Item);
                    lItemList.SETRECORD(Item);
                    lItemList.LOOKUPMODE(TRUE);
                    IF lItemList.RUNMODAL = ACTION::LookupOK THEN BEGIN
                        lTransferHeader.get(rec."Document No.");
                        lItemList.SetSelectionFilter(Item);
                        if Item.FindSet() then
                            repeat
                                if not IncrementQty(Item."No.", true) then begin
                                    lTransferLine."Document No." := lTransferHeader."No.";
                                    lTransferLine."Line No." := GetTransfertLineNo(rec."Document No.");
                                    lTransferLine.validate("Item No.", Item."No.");
                                    lTransferLine.Validate(BarCode, Item.BarCode);
                                    lTransferLine.Validate(Quantity, 1);
                                    lTransferLine.Validate("Qty. to Ship", 1);
                                    lTransferLine.Insert(true);
                                    CurrPage.update;
                                    CurrPage.SaveRecord();
                                end;
                            until Item.Next() = 0;
                    end;
                end;
            }
            action(incrémenter)
            {
                ApplicationArea = basic, suite;
                CaptionML = ENU = 'increment Quantity ..', FRA = 'Incrémenter quantité ...';
                ShortcutKey = 'Ctrl+B';
                trigger OnAction()
                begin

                    rec.Validate(Quantity, rec.Quantity + 1);
                    rec.Validate("Qty. to Ship", rec.Quantity);
                    CurrPage.Update();//wdc01
                end;
            }
            action(décrementer)
            {
                ApplicationArea = basic, suite;
                CaptionML = ENU = 'decrement Quantity ..', FRA = 'décrementer quantité ...';
                ShortcutKey = 'Ctrl+J';
                trigger OnAction()

                begin
                    if rec.Quantity > 1 THEN begin
                        rec.Validate(Quantity, rec.Quantity - 1);
                        rec.Validate("Qty. to Ship", rec.Quantity);
                        CurrPage.Update();//wdc01
                    end;

                end;
            }
        }
    }
    trigger OnAfterGetRecord()
    begin
        rec.SetFilter("Location Filter", rec."Transfer-from Code");
    end;

    procedure GetTransfertLineNo(docNo: code[20]): Integer
    var
        lTransferLine: record "Transfer Line";
    begin
        lTransferLine.Reset();
        lTransferLine.SetRange("Document No.", docNo);
        if lTransferLine.FindLast() then
            exit(lTransferLine."Line No." + 10000)
        else
            exit(10000);
    end;

    local procedure IncrementQty(pItemNo: Code[20]; pLookUp: Boolean): Boolean
    //<<WDC03
    var
        lTransfertLine: Record "Transfer Line";
        i: Integer;
    begin
        if pLookUp then
            i := 0
        else
            i := 1;
        lTransfertLine.Reset();
        lTransfertLine.SetRange("Document No.", Rec."Document No.");
        lTransfertLine.SetRange("Item No.", pItemNo);
        if lTransfertLine.Count > i then
            if lTransfertLine.FindFirst() then begin
                lTransfertLine.Validate(Quantity, lTransfertLine.Quantity + 1);
                lTransfertLine.Validate("Qty. to Ship", lTransfertLine.Quantity);
                lTransfertLine.Modify();
                if lTransfertLine.Next() > 0 then
                    repeat
                        lTransfertLine.Delete(true);
                    until lTransfertLine.next = 0;
                exit(true);
            end;
        exit(false);
    end;

    var
        Item: record Item;


}