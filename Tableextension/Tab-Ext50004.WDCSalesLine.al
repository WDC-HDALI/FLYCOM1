tableextension 50004 "WDC Sales Line" extends "Sales Line"
{

    //*****************Documentation***********
    //WDC01  CHG  21/06/2024 Add condition if Item No. Is Empty then delete Line 
    //WDC02  HD   27/06/2024 Add cashier onInsert payment Line with linetype= 1|2 
    //WDC03  CHG  18/07/2024  Add Location Code onInsert payment Line  
    //WDC04  CHG  23/07/2024  Add new field
    //WDC05  SH   12/08/2024  Add Discount Amount Including VAT
    //WDC06  CHG  06/09/2024  Add new Filelds 
    //WDC07  CHG  30/09/2024  trigger on insert pour return orders 
    //WDC08  CHG  07/10/2024  Add new filed 
    fields
    {

        modify(Quantity)
        {

            trigger OnafterValidate()
            var
                lPaymentTicket: Record "WDC Payments Ticket";
                lSalesLine: Record "Sales Line";
                lSalesHeader: Record "Sales Header";
                lItem: Record Item;
            begin
                Control_Customer_Credit_Limit;
                if rec."Ticket Line Type" = rec."Ticket Line Type"::"Cash Ticket" Then begin
                    lPaymentTicket.Reset();
                    lPaymentTicket.SetRange("Order No.", Rec."Document No.");
                    lPaymentTicket.SetRange("Line Type", lPaymentTicket."Line Type"::"Sales");
                    lPaymentTicket.SetRange("Line No.", Rec."Line No.");
                    if lPaymentTicket.FindFirst() then begin
                        lPaymentTicket."Sign Amount" := Rec."Line Amount Inc. VAT";
                        lPaymentTicket."Posting Date" := WorkDate();
                        lPaymentTicket.Modify();
                    end;
                end;
            end;

        }

        modify("Unit Price")
        {
            trigger OnAfterValidate()
            var
                lPaymentTicket: Record "WDC Payments Ticket";
                lPymtTckt2: Record "WDC Payments Ticket";
                Currency: Record Currency;
            begin
                if Rec."Currency Code" = '' then
                    Currency.get('TND')
                else
                    Currency.get(Rec."Currency Code");
                "Unit Price Including VAT" := Round("Unit Price" * (1 + "VAT %" / 100), Currency."Amount Rounding Precision"); //WDC02
                "Amount Including VAT" := Round("Unit Price Including VAT", Currency."Amount Rounding Precision") * rec.Quantity - "Discount Amount Including VAT"; //WDC02
                "Line Amount Inc. VAT" := Round("Unit Price Including VAT", Currency."Amount Rounding Precision") * rec.Quantity - "Discount Amount Including VAT";
                if rec."Ticket Line Type" = rec."Ticket Line Type"::"Cash Ticket" Then begin
                    lPaymentTicket.Reset();
                    lPaymentTicket.SetRange("Order No.", Rec."Document No.");
                    lPaymentTicket.SetRange("Line Type", lPaymentTicket."Line Type"::Sales);
                    lPaymentTicket.SetRange("Line No.", Rec."Line No.");
                    if lPaymentTicket.FindFirst() then begin
                        lPaymentTicket."Sign Amount" := rec."Line Amount Inc. VAT"; //Rec."Amount Including VAT";
                        lPaymentTicket."Posting Date" := WorkDate();
                        lPaymentTicket.Modify();
                    end;

                end;
            end;

        }
        modify("Line Discount %")
        {
            trigger OnBeforeValidate()
            var
                lSalesperson: Record "Salesperson/Purchaser";
                lSalesHeader: Record "Sales Header";
                lText001: TextConst FRA = 'La remise ne peut pas excéder %1%.', ENU = 'The discount cannot exceed %1%.';
            begin
                if lSalesHeader.Get(Rec."Document Type", Rec."Document No.") then begin
                    if lSalesPerson.get(lSalesHeader.Cashier) then
                        if (rec."Line Discount %" > lSalesPerson."Max Discount %") and (lSalesPerson."Max Discount %" <> 0) then
                            Error(lText001, lSalesPerson."Max Discount %");
                end;

            end;

            trigger OnAfterValidate()
            var
                lsalesLine: Record "Sales Line";
                lItemCategory: Record "Item Category";
                lPaymentTicket: Record "WDC Payments Ticket";
                lPymtTckt2: Record "WDC Payments Ticket";
                Currency: Record Currency;
                Err001: TextConst FRA = '% Remise doit être inférieure à %1', ENG = '% Discount must be less than %1';
            begin
                if lItemCategory.Get(Rec."Item Category Code") then
                    if (Rec."Line Discount %" > lItemCategory."Discount Ceiling %") And
                        (lItemCategory."Discount Ceiling %" <> 0) then
                        Error(Err001, lItemCategory."Discount Ceiling %");
                //<<WDC05
                Currency.InitRoundingPrecision();
                "Discount Amount Including VAT" := Round("Line Discount Amount" * (1 + "VAT %" / 100), Currency."Amount Rounding Precision", '>');//SH190824
                "Line Amount Inc. VAT" := ("Unit Price Including VAT" * Quantity) - "Discount Amount Including VAT";
                //>>WDC05
                if rec."Ticket Line Type" = rec."Ticket Line Type"::"Cash Ticket" Then begin
                    lPaymentTicket.Reset();
                    lPaymentTicket.SetRange("Order No.", Rec."Document No.");
                    lPaymentTicket.SetRange("Line Type", lPaymentTicket."Line Type"::Sales);
                    lPaymentTicket.SetRange("Line No.", Rec."Line No.");
                    if lPaymentTicket.FindFirst() then begin
                        lPaymentTicket."Sign Amount" := rec."Line Amount Inc. VAT";
                        lPaymentTicket."Posting Date" := WorkDate();
                        lPaymentTicket.Modify();
                    end;
                end;

            end;
        }
        field(50000; "BarCode"; Code[20])
        {
            CaptionML = ENU = 'BarCode', FRA = 'Code à barre';
        }

        field(50002; "Unit Price Including VAT"; Decimal)
        {
            CaptionML = ENG = 'Unit Price Including VAT', FRA = 'Prix unitaire TTC';
            Editable = false;
            trigger OnValidate()
            var
                Currency: Record Currency;

            begin
                if Rec."Currency Code" = '' then
                    Currency.get('TND')
                else
                    Currency.get(Rec."Currency Code");

                Rec.Validate("Unit Price", Round("Unit Price Including VAT" / (1 + "VAT %" / 100), Currency."Amount Rounding Precision"));
                Rec.Validate("Line Amount Inc. VAT", "Unit Price Including VAT" * Rec.Quantity);
                Rec.Validate("Amount Including VAT", "Unit Price Including VAT" * Rec.Quantity);
            end;

        }
        field(50005; "Status"; Enum "Sales Document Status")
        {
            CaptionML = ENG = 'Status', FRA = 'Statut';
            CalcFormula = lookup("sales Header".Status where("Document Type" = field("Document Type"), "No." = field("Document No.")));
            FieldClass = FlowField;
            Editable = false;

        }
        field(50006; "Return Document No."; Code[20])
        {
            CaptionML = ENG = 'Return Document No.', FRA = 'N° document retour';
            Editable = false;

        }
        //>>WDC04
        //<<WDC05

        field(50007; "Location Item Inventory"; Decimal)
        {
            CaptionML = ENU = 'Location Item Inventory', FRA = 'Stock magasin';
            FieldClass = FlowField;
            CalcFormula = sum("Item Ledger Entry".Quantity where("Item No." = field("No."),
                                                                  "Location Code" = field("Location Code")));
            DecimalPlaces = 0 : 3;
            Editable = false;

        }

        field(50008; "Discount Amount Including VAT"; Decimal)
        {
            DecimalPlaces = 0 : 3;
            CaptionML = ENG = 'Discount Amount Including VAT', FRA = 'Montant remise ligne TTC';
            trigger OnValidate()
            var
                lLineDiscountPer: Decimal;
            begin
                lLineDiscountPer := 0;
                if ("Unit Price Including VAT" * Quantity) <> 0 then begin
                    lLineDiscountPer := ("Discount Amount Including VAT" * 100) / ("Unit Price Including VAT" * Quantity);
                    rec.Validate("Line Discount %", lLineDiscountPer);
                end;

            end;
        }
        field(50009; "Line Amount Inc. VAT"; Decimal)
        {
            DecimalPlaces = 0 : 3;
            Editable = false;
            CaptionML = ENG = 'Amount Inc. VAT Including VAT', FRA = 'Montant ligne TTC';

        }
        field(50011; "Returned Qty"; Decimal)
        {
            DecimalPlaces = 0 : 3;
            Editable = false;
            CaptionML = ENG = 'Returned Qty', FRA = 'Quantité retournée';
            FieldClass = FlowField;
            CalcFormula = sum("Sales Line".Quantity where("Document Type" = filter("Return Order"),
                                                          "Ticket Line Type" = filter(2),
                                                          "Return Document No." = field("Document No."),
                                                          "No." = field("No.")));
        }
        field(50012; "Qty open to Return"; Decimal)
        {
            CaptionML = ENG = 'Qty Open to Return', FRA = 'Qté ouverte à retourner';
            DecimalPlaces = 0 : 3;
            Editable = false;
        }
        //>>WDC05

        //<<WDC06
        field(50013; "Order Line No."; Integer)
        {
            Editable = false;
            CaptionML = ENG = 'Order Line No.', FRA = 'N° ligne commande';
        }
        field(50014; "Document No. Invoiced"; code[20])
        {
            Editable = false;
            CaptionML = ENG = 'Document No. Invoiced', FRA = 'N° document Facturé';
        }
        field(50015; "Qty to invoice"; Decimal)
        {
            DecimalPlaces = 0 : 3;
            Editable = false;
            CaptionML = ENG = 'Qty to Invoice', FRA = 'Quantité à Facturer';
            FieldClass = FlowField;

            CalcFormula = sum("Sales Line".Quantity where("Document Type" = filter("Invoice"),
                                                          "Ticket Line Type" = filter("WDC Ticket Line Type"::"Cash Ticket"),
                                                          "Document No. Invoiced" = field("Document No."),
                                                          "Order Line No." = field("Line No."),//HD16092025
                                                          "No." = field("No.")));
        }
        field(50016; "Qty open to Invoice"; Decimal)
        {
            DecimalPlaces = 0 : 3;
            Editable = false;
            CaptionML = ENG = 'Qty Open to Invoice', FRA = 'Qté ouverte sur facture';
        }

        field(50017; "Posted Invoiced Qty"; Decimal)
        {
            DecimalPlaces = 0 : 3;
            Editable = false;
            CaptionML = ENG = 'Posted Invoiced Qty', FRA = 'Quantité Facturée';
            FieldClass = FlowField;
            CalcFormula = sum("Sales Invoice Line".Quantity where("Document No. Invoiced" = field("Document No."),
                                                                  // "Order Line No." = field("Line No."),//HD16092025
                                                                  "No." = field("No.")));
        }
        field(50018; "Qty open to Posted"; Decimal)
        {
            DecimalPlaces = 0 : 3;
            Editable = false;
        }
        field(50019; "Invoice No."; Code[20])
        {
            Editable = false;
            CaptionML = ENG = 'Invoice No.', FRA = 'N° facture';
        }
        //>>WDC06
        field(50020; "Ticket Line Type"; Enum "WDC Ticket Line Type")
        {
            CaptionML = ENG = 'Ticket Line Type', FRA = 'Type ligne ticket';
            Editable = false;
        }
        //<<WDC08
        field(50021; "Broken Store"; Enum "WDC Broken Store")
        {
            CaptionML = ENU = 'Broken Store', FRA = 'Magasin casse';
        }
        //>>WDC08

        field(50022; "Ticket No. Filter"; Code[20])
        {
            CaptionML = ENG = 'Ticket No. Filter', FRA = 'Filtre N° ticket';
            FieldClass = FlowFilter;
            Editable = false;

        }
        field(50023; "DocTeck Item Line"; Boolean)
        {
            CaptionML = ENG = 'DocTeck Item Line', FRA = 'Article DocTeck';
            FieldClass = FlowField;
            CalcFormula = lookup(Item."DocTech Item" where("No." = field("No.")));
            Editable = false;
        }
        field(50024; Salesperson; Code[20])
        {
            CaptionML = ENG = 'Salesperson', FRA = 'Code Vendeur';
            FieldClass = FlowField;
            CalcFormula = lookup("Sales Header".Salesperson where("No." = field("Document No."),
            "Document Type" = field("Document Type")));
            Editable = false;
        }

        field(50025; Cashier; Code[20])
        {
            CaptionML = ENG = 'Cashier', FRA = 'Code caissier';
            FieldClass = FlowField;
            CalcFormula = lookup("Sales Header".Cashier where("No." = field("Document No."),
            "Document Type" = field("Document Type")));
            Editable = false;
        }
        field(50026; "Rcp Transfer order No."; Code[20])
        {
            CaptionML = ENG = 'Rcp Transfer order No.', FRA = 'N° Réception transfert';
            Editable = false;
        }
        field(50027; "Rtrn Adjusted Qty"; Decimal)
        {
            CaptionML = ENG = 'Rtrn Adjusted Qty', FRA = 'Qté retour ajustée';
            Editable = false;
        }

        field(50028; "Affected to Bill Customer2"; Boolean)
        {
            CaptionML = ENG = 'Affected to Bill Customer2', FRA = 'Affecté au client facturé2';
            FieldClass = FlowField;
            CalcFormula = exist(Customer where("Bill-to Customer No. 2" = filter(<> ''),
                                               "Bill-to Customer No. 2" = field("Sell-to Customer No.")));
            Editable = false;
        }
        field(50029; "Affected to Bill Customer3"; Boolean)
        {
            CaptionML = ENG = 'Affected to Bill Customer3', FRA = 'Affecté au client facturé3';
            FieldClass = FlowField;
            CalcFormula = exist(Customer where("Bill-to Customer No. 3" = filter(<> ''),
                                               "Bill-to Customer No. 3" = field("Sell-to Customer No.")));
            Editable = false;
        }

    }
    trigger OnAfterModify()
    var
        inv: record "Sales Invoice Line";
    begin
        ClearNetDiscount;
    end;

    trigger OnInsert()
    begin
        Control_Customer_Credit_Limit;
    end;

    trigger OnAfterInsert()
    var
        lPaymentTicket: Record "WDC Payments Ticket";
        lPymtTckt2: Record "WDC Payments Ticket";
        lSalesLine: Record "Sales Line";
        lSalesHeader: Record "Sales Header";
    begin
        if (Rec."Ticket Line Type" = Rec."Ticket Line Type"::"Cash Ticket") and
        (rec."Document Type" <> rec."Document Type"::Invoice) then begin
            lPaymentTicket.Reset();
            lPaymentTicket.SetRange("Order No.", Rec."Document No.");
            lPaymentTicket.SetRange("Line Type", lPaymentTicket."Line Type"::Sales);
            lPaymentTicket.SetRange("Payment Type", lPaymentTicket."Payment Type"::" ");
            lPaymentTicket.SetRange("Line No.", Rec."Line No.");
            if lPaymentTicket.FindFirst() then begin
                lPaymentTicket."Sign Amount" := rec."Line Amount Inc. VAT";
                lPaymentTicket."Posting Date" := WorkDate();
                lPaymentTicket.Modify();
            end else Begin
                lPymtTckt2.Init();
                lPymtTckt2."Order No." := Rec."Document No.";
                lPymtTckt2."Line No." := Rec."Line No.";
                lPymtTckt2."Line Type" := lPymtTckt2."Line Type"::Sales;
                lPymtTckt2."Piece No." := Rec."Document No.";
                lPymtTckt2."Payment Type" := lPymtTckt2."Payment Type"::" ";
                lPymtTckt2."Sign Amount" := rec."Line Amount Inc. VAT";
                lPymtTckt2."Posting Date" := WorkDate();
                lPymtTckt2."Customer No." := Rec."Sell-to Customer No.";
                lPymtTckt2.Cashier := GetCashier;
                lPymtTckt2."Location Code" := rec."Location Code"; //WDC03
                lPymtTckt2.Insert();
            End;
        end;

    end;


    trigger OnAfterDelete()
    var
        lPaymentTicket: Record "WDC Payments Ticket";
        lSalesLine: Record "Sales Line";
        lSalesHeader: Record "Sales Header";
        NetTotalDiscount: Decimal;
    begin
        if (Rec."Ticket Line Type" = Rec."Ticket Line Type"::"Cash Ticket") then begin
            lPaymentTicket.Reset();
            lPaymentTicket.SetRange("Order No.", Rec."Document No.");
            lPaymentTicket.SetRange("Line Type", lPaymentTicket."Line Type"::Sales);
            lPaymentTicket.SetRange("Line No.", Rec."Line No.");
            if lPaymentTicket.FindFirst() then
                lPaymentTicket.Delete(true);

            If lSalesHeader.get(lSalesHeader."Document Type"::Order, Rec."Document No.") then Begin
                lSalesHeader.Validate("Net Total Discount", 0);
                lSalesHeader.Modify(true);
            End;

            lSalesline.Reset();
            lSalesline.SetRange("Document No.", rec."Document No.");
            lSalesline.SetRange("Line No.", Rec."Line No.");
            IF lSalesline.FindFirst() Then
                repeat
                    lSalesline.Validate("Unit Price");
                    lSalesLine.Modify(true)
                until lSalesLine.Next() = 0;
        end;
        //<<WDC07
        if Rec."Ticket Line Type" = Rec."Ticket Line Type"::"Cash Return" then begin
            lPaymentTicket.Reset();
            lPaymentTicket.SetRange("Order No.", Rec."Document No.");
            lPaymentTicket.SetRange("Line Type", lPaymentTicket."Line Type"::"Return Line");
            lPaymentTicket.SetRange("Line No.", Rec."Line No.");
            if lPaymentTicket.FindFirst() then
                if lPaymentTicket.Amount = 0 then
                    lPaymentTicket.Delete(true);
            //<<WDC.IM
            lPaymentTicket.Reset();
            lPaymentTicket.SetRange("Order No.", Rec."Document No.");
            lPaymentTicket.SetRange("Line Type", lPaymentTicket."Line Type"::"Sales Discount");
            if lPaymentTicket.FindFirst() then
                lPaymentTicket.Delete(true);
            //>>WDC.IM
            // If lSalesHeader.get(lSalesHeader."Document Type"::"Return Order", Rec."Document No.") then Begin
            //     lSalesHeader.Modify(true);
            // End;
            lSalesline.Reset();
            lSalesline.SetRange("Document No.", rec."Document No.");
            lSalesline.SetRange("Line No.", Rec."Line No.");
            IF lSalesline.FindFirst() Then
                repeat
                    lSalesline.Validate("Unit Price Including VAT");
                    lSalesLine.Modify(true)
                until lSalesLine.Next() = 0;

        end;
    end;
    //>>WDC07

    //<< WDC02
    trigger OnModify()
    var

        lSalesHeader: Record "Sales Header";
    begin
        if (Rec."Ticket Line Type" = Rec."Ticket Line Type"::"Cash Return") and
        (rec."Return Document No." <> '') then begin
            Insert_OpenPayment_ReturnAmount;
            Insert_PaymentLine_ReturnLine;
        end;
    end;

    Procedure Insert_OpenPayment_ReturnAmount()
    var
        lOpenPayments: Record "WDC Open Payments";
    begin
        lOpenPayments.Reset();
        lOpenPayments.SetRange("Payment Type", lOpenPayments."Payment Type"::"Return Amount");
        lOpenPayments.SetRange("Piece No.", rec."Document No.");
        if lOpenPayments.FindSet() then begin
            lOpenPayments.Validate("Amount", lOpenPayments.Amount - xRec."Amount Including VAT" + rec."Amount Including VAT");
            lOpenPayments.Modify();
        end
    end;

    procedure Insert_PaymentLine_ReturnLine()
    var
        lPaymentTicket: Record "WDC Payments Ticket";
    begin
        lPaymentTicket.Reset();
        lPaymentTicket.SetRange("Order No.", Rec."Document No.");
        lPaymentTicket.SetRange("Line Type", lPaymentTicket."Line Type"::"Return Line");
        lPaymentTicket.SetRange("Payment Type", lPaymentTicket."Payment Type"::" ");
        lPaymentTicket.SetRange("Line No.", 10000);
        lPaymentTicket.SetRange("Piece No.", rec."Document No.");
        if lPaymentTicket.FindSet() then begin
            lPaymentTicket."Amount" := lPaymentTicket."Amount" - xRec."Amount Including VAT" + rec."Amount Including VAT";
            lPaymentTicket."Sign Amount" := -lPaymentTicket."Amount";
            lPaymentTicket.Modify();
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
    //>>WDC02
    procedure GetLineNo(docNo: code[20]): Integer
    var
        lSalesLine: record 37;
    begin
        lSalesLine.Reset();
        lSalesLine.SetRange("Document Type", lSalesLine."Document Type"::order);
        lSalesLine.SetRange("Document No.", docNo);
        if lSalesLine.FindLast() then
            exit(lSalesLine."Line No." + 10000)
        else
            exit(10000);
    end;
    //<<WDC03
    procedure IncrementQty(pItemNo: Code[20]; pLookUp: Boolean): Boolean

    var
        lSalesLine: Record "Sales Line";
        i: Integer;
    begin
        if pLookUp then
            i := 0
        else
            i := 1;
        lSalesLine.Reset();
        lSalesLine.SetRange("Document Type", rec."Document Type"::Order);
        lSalesLine.SetRange("Document No.", Rec."Document No.");
        lSalesLine.SetRange("No.", pItemNo);
        if lSalesLine.Count > i then begin
            lSalesLine.Reset();
            lSalesLine.SetRange("Document Type", rec."Document Type"::Order);
            lSalesLine.SetRange("Document No.", Rec."Document No.");
            lSalesLine.SetRange("No.", pItemNo);
            if lSalesLine.FindFirst() then begin
                lSalesLine.Validate(Quantity, lSalesLine.Quantity + 1);
                lSalesLine.Modify();
                rec.Insert();
                rec.Delete();
                exit(true);
            end;
        end;
        exit(false);
    end;
    //>>WDC03
    //<<WDC04
    procedure ClearNetDiscount()
    var
        lSalesHeader: Record "Sales Header";
        lSalesLine: Record "Sales Line";
    begin
        lSalesLine.Reset();
        lSalesLine.SetRange("Document Type", "Document Type");
        lSalesLine.SetRange("Document No.", "Document No.");
        lSalesLine.ModifyAll("Inv. Discount Amount", 0);
    end;
    //>>WDC04
    procedure Control_Customer_Credit_Limit()
    var
        lCustomer: record customer;
        lCustomerAmount: Decimal;
        err001: TextConst ENG = 'Insertion not possible: the allowed limit has been reached',
                       FRA = 'Impossible d''insérer une nouvelle ligne : vous avez dépassé le plafond autorisé.';
        lSalesHeader: Record "Sales Header";
    begin
        //27/05/2025
        lSalesHeader.Reset();
        lSalesHeader.SetRange("Document Type", rec."Document Type");
        lSalesHeader.SetRange("No.", rec."Document No.");
        lSalesHeader.SetRange("Ticket Type", lSalesHeader."Ticket Type"::"Cash Ticket");
        if lSalesHeader.findset then begin
            lSalesHeader.CalcFields("Ticket Amount");
            lCustomer.Reset();
            lCustomer.setrange("No.", lSalesHeader."Sell-to Customer No.");
            if lCustomer.FindSet() then begin
                lCustomer.CalcFields("Customer Amount", "Open Payments");
                if lSalesHeader.Recovery = false then
                    if lCustomer."Customer Credit Limit" <> 0 then begin
                        lCustomerAmount := lCustomer."Customer Amount" - lCustomer."Open Payments" + rec."Amount";
                        if lCustomerAmount > lCustomer."Customer Credit Limit" then
                            Error(err001);
                    end;
                //27/05/2025
            end;
        end;

    end;


}






