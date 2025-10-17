pageextension 50020 "WDC Sales Cr.Memo Sub" extends "Sales Cr. Memo Subform"
{
    //************Documentation*******************
    //WDC01  CHG  04/11/2024  Add new field 

    layout
    {
        modify(Type)
        {
            QuickEntry = false;
        }
        modify("No.")
        {
            editable = false;
            QuickEntry = false;
        }
        modify(Description)
        {
            editable = false;
            QuickEntry = false;
        }
        modify("Location Code")
        {
            Visible = true;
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
                lSalesCreditLine: Record "Sales invoice Line";
                lSalesLine: Record "Sales Line";
                Err001: TextConst ENG = 'Quantity cannot exceed %1', FRA = 'La quantité ne peut pas dépasser %1';
            begin
                lSalesCreditLine.Reset();
                lSalesCreditLine.SetRange("Document No.", rec."Invoice No.");
                lSalesCreditLine.SetRange(type, lSalesCreditLine.Type::Item);
                lSalesCreditLine.SetRange("No.", Rec."No.");
                if lSalesCreditLine.FindSet() then begin
                    lSalesCreditLine.CalcFields("Credit Memo Qty");
                    lSalesCreditLine.CalcFields("Qty to Credit");
                    if rec.Quantity > lSalesCreditLine.Quantity - (lSalesCreditLine."Qty to credit" + lSalesCreditLine."Credit Memo Qty" - xRec.Quantity) then
                        Error(Err001, lSalesCreditLine.Quantity - (lSalesCreditLine."Credit Memo Qty" + lSalesCreditLine."Qty to credit" - xRec.Quantity));
                end;

            end;
        }
        addafter(Description)
        {
            field("Invoice No."; Rec."Invoice No.")
            {
                ApplicationArea = all;
            }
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
                    iF lItemList.RUNMODAL = ACTION::OK THEN BEGIN
                        lSalesHeader.Get(Rec."Document Type", Rec."Document No.");
                        lItemList.GETRECORD(Item);
                        if not IncrementQty(Item."No.", true) then begin
                            lSalesLine.Init();
                            lSalesLine."Document Type" := lSalesLine."Document Type"::"Credit Memo";
                            lSalesLine."Document No." := lSalesHeader."No.";
                            lSalesLine."Line No." := GetLineNoCreditMemo(lSalesLine."Document No.");
                            lSalesLine.Type := lSalesLine.type::item;
                            lSalesLine.validate("No.", Item."No.");
                            lSalesLine.BarCode := item.BarCode;
                            lSalesPerson.Reset();
                            lSalesPerson.SetRange(code, lSalesHeader.Cashier);
                            if lSalesPerson.FindFirst() then
                                lSalesLine."Location Code" := lSalesPerson."Default Location Code";
                            lSalesLine.Insert(true);
                        end;
                        CurrPage.update;
                        CurrPage.SaveRecord();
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
                    Rec."Document Type" := lSalesHeader."Document Type"::"Credit Memo";
                    rec."Document No." := lSalesHeader."No.";
                    Rec."Line No." := GetLineNoCreditMemo(rec."Document No.");
                    Rec.Type := Rec.type::item;
                    Item.Reset();
                    Item.SetRange(BarCode, Rec.BarCode);
                    if Item.FindSet() then begin
                        Rec.validate("No.", Item."No.");
                        rec.BarCode := item.BarCode;
                    end else
                        message(Txt001, Item."No.");
                    //Rec.Validate(Quantity, 1);
                    Rec."Ticket Line Type" := Rec."Ticket Line Type"::"Cash Ticket";
                    CurrPage.update;
                    CurrPage.SaveRecord();
                    IncrementQty(rec."No.", false);
                end;
            }


        }
        addafter("Qty. to Assign")
        {
            field("Spare Parts Store"; rec."Broken Store")
            {
                ApplicationArea = all;
                Editable = Rec.Status <> Rec.Status::Released;
            }
        }


    }
    local procedure IncrementQty(pItemNo: Code[20]; pLookUp: Boolean): Boolean
    var
        lSalesLine: Record "Sales Line";
        i: Integer;
    begin
        if pLookUp then
            i := 0
        else
            i := 1;
        lSalesLine.Reset();
        lSalesLine.SetRange("Document Type", rec."Document Type"::"Credit Memo");
        lSalesLine.SetRange("Document No.", Rec."Document No.");
        lSalesLine.SetRange("No.", pItemNo);
        if lSalesLine.Count > i then
            if lSalesLine.FindFirst() then begin
                lSalesLine.Validate(Quantity, lSalesLine.Quantity + 1);
                lSalesLine.Modify();
                if lSalesLine.Next() > 0 then
                    repeat
                        lSalesLine.Delete(true);
                    until lSalesLine.next = 0;
                exit(true);
            end;
        exit(false);
    end;

    procedure GetLineNoCreditMemo(docNo: code[20]): Integer
    var
        lSalesLine: record 37;
    begin
        lSalesLine.Reset();
        lSalesLine.SetRange("Document Type", lSalesLine."Document Type"::"Credit Memo");
        lSalesLine.SetRange("Document No.", docNo);
        if lSalesLine.FindLast() then
            exit(lSalesLine."Line No." + 10000)
        else
            exit(10000);
    end;



    var
        Item: Record Item;
}