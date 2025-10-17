Tableextension 50002 "WDC Sales Header" extends "Sales Header"
{
    //********************Documentation****************
    //WDC01  HD   26/06/2024 : Add Fileds & Add cashier to Discount payment line
    //WDC02  CHG  18/07/2024 : Add Location Code& Customer No. to discount payment Line 
    //WDC03  CHG  18/07/2024 : Add New field
    //WDC04  HD  04/10/2024 : Add New field
    fields
    {

        modify("Payment Discount %")
        {
            CaptionML = ENU = 'Global Discount %', FRA = 'Remise global %';
        }
        field(50000; "Cashier"; Code[20])
        {
            CaptionML = ENU = 'Cashier Code', FRA = 'Code caissier';
            trigger OnValidate()
            var
                lSalesPerson: Record 13;
            begin
                If lSalesPerson.Get(Rec.Cashier) Then
                    rec.Validate("Location Code", lSalesPerson."Default Location Code");
            end;
        }

        field(50001; "Salesperson"; Code[20])
        {
            CaptionML = ENU = 'Salesperson No.', FRA = 'N° Vendeur';
            TableRelation = "Salesperson/Purchaser" where(Blocked = const(false), "Staff Type" = filter(1));
        }
        field(50002; "Customer Casch Amount"; Decimal)
        {
            CaptionML = ENU = 'Customer Casch Amount', FRA = 'Solde caisse client';
            FieldClass = FlowField;
            CalcFormula = sum("WDC Payments Ticket"."Sign Amount" where("Customer No." = field("Sell-to Customer No."),
                                                                        "Line Type" = filter(<> "Return Line"),
                                                                         "Posting Date" = field("Date Filter"),
                                                                        "Order No." = Field("Document No. Filter"),
                                                                        "Payment Type" = filter(<> "Return Cash")
                                                                        ));
            Editable = false;
        }

        field(50003; "Total Amount TTC"; Decimal)
        {
            CaptionML = ENU = 'Total Amount Incl. VAT', FRA = 'Montant total TTC';
            FieldClass = FlowField;
            CalcFormula = sum("WDC Payments Ticket"."Sign Amount" where("Order No." = field("No."),
                                                                         "Line Type" = filter(1 | 2)));
            editable = false;
        }
        field(50004; "Net Total Discount"; Decimal)
        {
            CaptionML = ENU = 'Net Invoice Discount', FRA = 'Montant remise TTC';
            DecimalPlaces = 0 : 3;
            trigger OnValidate()
            var
                lTotalDiscountPer: Decimal;
                lSalesLine: Record "Sales Line";
                lCurrency: Record Currency;
                lSalesPerson: Record "Salesperson/Purchaser";
                lText001: TextConst FRA = 'La remise ne peut pas excéder %1%.',
                                    ENU = 'The discount cannot exceed %1%.';
            begin
                lTotalDiscountPer := 0;
                lSalesLine.SetRange("Document Type", rec."Document Type");
                lSalesLine.SetRange("Document No.", "No.");
                lSalesLine.CalcSums("Line Amount Inc. VAT");
                if lSalesLine."Line Amount Inc. VAT" <> 0 then begin
                    lCurrency.InitRoundingPrecision();
                    lTotalDiscountPer := Round(("Net Total Discount" * 100) / lSalesLine."Line Amount Inc. VAT", lCurrency."Amount Rounding Precision");
                end;
                rec."Net Total Discount %" := lTotalDiscountPer;

                if lSalesPerson.get(rec.Cashier) then
                    if (rec."Net Total Discount %" > lSalesPerson."Max Discount %") and (lSalesPerson."Max Discount %" <> 0) then
                        Error(lText001, lSalesPerson."Max Discount %");
                UpdateDiscountSalesLines();
                UpdatePaymentLines();
            end;
        }
        //<<WDC05
        field(50010; "Net Total Discount %"; Decimal)
        {
            CaptionML = ENU = 'Invoice Discount %',
                        FRA = '% Remise';
            DecimalPlaces = 0 : 3;

            trigger OnValidate()
            var
                lTotalDiscountAmount: Decimal;
                lSalesLine: Record "Sales Line";
                lCurrency: Record Currency;
            begin
                lTotalDiscountAmount := 0;
                lSalesLine.SetRange("Document Type", rec."Document Type");
                lSalesLine.SetRange("Document No.", "No.");
                lSalesLine.CalcSums("Line Amount Inc. VAT");
                if lSalesLine."Line Amount Inc. VAT" <> 0 then begin
                    lCurrency.InitRoundingPrecision();
                    lTotalDiscountAmount := Round((lSalesLine."Line Amount Inc. VAT" * "Net Total Discount %" / 100), lCurrency."Amount Rounding Precision");
                end;
                rec.Validate("Net Total Discount", lTotalDiscountAmount);
            end;
        }
        //<<WDC05


        field(50007; "Ticket Amount"; Decimal)
        {
            CaptionML = ENU = 'Ticket Amount', FRA = 'Solde ticket';
            FieldClass = FlowField;
            CalcFormula = sum("WDC Payments Ticket"."Sign Amount" where("Order No." = field("No."),
                                                                        "Payment Type" = filter(<> 8)//24/01/2025
                                                                      ));
            editable = false;
        }
        field(50008; PayUser; Code[50])
        {
            CaptionML = ENG = 'Pay User', FRA = 'Payeur';
            Editable = false;
        }
        field(50011; "Return Total Amount TTC"; Decimal)
        {
            CaptionML = ENU = 'Total Amount Incl. VAT', FRA = 'Montant total TTC';
            FieldClass = FlowField;
            CalcFormula = sum("WDC Payments Ticket"."Sign Amount" where("Order No." = field("No."),
                                                                         "Line Type" = filter(3)));
            editable = false;
        }
        field(50012; "Ticket Time"; Time) //WDC04
        {
            CaptionML = ENU = 'Ticket Date', FRA = 'Date Ticket';
            Editable = false;
        }
        field(50013; "Ticket Type"; Enum "WDC Ticket Type")
        {
            CaptionML = ENU = 'Ticket Type', FRA = 'Type ticket';
            Editable = false;
        }
        field(50014; "Open Amount"; Decimal)
        {
            CaptionML = ENU = 'Open Amounts', FRA = 'Avances/Paiements ouverts';
            FieldClass = FlowField;
            CalcFormula = sum("WDC Open Payments"."Remaining Amount" where("Customer No." = field("Sell-to Customer No."),
                                                                            "Posting Date" = field("Date Filter"),
                                                                             Status = filter(<> Canceled)));
            Editable = false;
        }
        field(50015; "Recovery"; Boolean)
        {
            CaptionML = ENG = 'Recovery', FRA = 'Recouvrement';
            trigger OnValidate()
            var
                lText001: TextConst ENU = 'Ticket is already paied!!',
                                    FRA = 'Ticket déjà payé!!';

                LsalesLine: Record "Sales Line";
            begin
                lSalesLine.reset;
                lSalesLine.SetRange("Document Type", rec."Document Type");
                lSalesLine.SetRange("Document No.", rec."No.");
                LsalesLine.setrange(Type, LsalesLine.Type::Item);
                LsalesLine.Setfilter("Line Amount Inc. VAT", '<>%1', 0);
                if LsalesLine.FindFirst() then begin
                    rec.CalcFields("Ticket Amount");
                    if rec."Ticket Amount" = 0 then
                        if rec.Recovery then
                            error(lText001)
                end;
            end;
        }
        field(50016; "Starting balance"; Boolean)
        {
            CaptionML = ENU = 'Starting balance', FRA = 'Solde départ';
            Editable = false;
        }

        field(50017; "Total Ticket Qty"; Decimal)
        {
            CaptionML = ENU = 'Total Ticket Qty', FRA = 'Quantité Totale ticket';
            FieldClass = FlowField;
            CalcFormula = sum("Sales Line".Quantity where("Document Type" = filter(Order),
                                                          "Document No." = field("No."),
                                                          Type = filter(Item)));
            Editable = false;
        }
        field(50018; "Customer Credit Limit"; decimal)
        {
            CaptionML = ENU = 'Customer Credit Limit', FRA = 'Plafond client';
            FieldClass = FlowField;
            CalcFormula = lookup(customer."Customer Credit Limit" where("No." = field("Sell-to Customer No.")));
            Editable = false;

        }
        //<<WDC.IM
        field(50019; "Invoiced"; Boolean)
        {
            CaptionML = ENU = 'Invoiced', FRA = 'Facturée';
            Editable = false;
        }
        field(50020; "Payment Type"; Text[250])
        {
            CaptionML = ENU = 'Payment Type', FRA = 'Type de paiment';
        }
        field(50021; "Payment Amount"; Decimal)
        {
            CaptionML = ENU = 'Payment Amount', FRA = 'Montant paiement';
        }
        field(50022; "Starting Date Filter"; Date)
        {
            CaptionML = ENU = 'Starting Date', FRA = 'Date début';
        }
        field(50023; "Ending Date Filter"; Date)
        {
            CaptionML = ENU = 'Ending Date', FRA = 'Date Fin';
        }
        //>>WDC.IM
        field(50024; "Total Return Qty"; Decimal)
        {
            CaptionML = ENU = 'Total Return Qty', FRA = 'Quantité totale retour';
            FieldClass = FlowField;
            CalcFormula = sum("Sales Line".Quantity where("Document Type" = filter("Return Order"),
                                                          "Document No." = field("No."),
                                                          Type = filter(Item)));
            Editable = false;
        }
        field(50025; "Document No. Filter"; Code[20])
        {
            CaptionML = ENU = 'Document No. Filter', FRA = 'Filtre N° document';
            FieldClass = FlowFilter;
        }

    }
    trigger OnAfterDelete()
    var
        lopenPaiment: record "WDC Open Payments";
        lPaymentTicket: Record "WDC Payments Ticket";
        lText001: TextConst FRA = 'Vous ne pouvez pas supprimer un ticket lancé',
                            ENU = 'You Cannot Delete a Released Ticket';
        lText002: TextConst FRA = 'Vous ne pouvez pas supprimer un retour lancé',
                            ENU = 'You Cannot Delete a Released return';
        lCustPayEntriesMgmt: Codeunit "WDC Cust. Pay. Entries Mgmt.";
    begin
        If (rec.Status = rec.Status::Released) and (rec."Ticket Type" = rec."Ticket Type"::"Cash Ticket") then
            Error(lText001);

        If (rec."Ticket Type" = rec."Ticket Type"::"Cash Return") then begin
            If rec.Status = rec.Status::Released then
                Error(lText002)
            else begin
                lopenPaiment.Reset();
                lopenPaiment.SetRange("Piece No.", rec."No.");
                lopenPaiment.SetRange("Payment Type", lopenPaiment."Payment Type"::"Return Amount");
                if lopenPaiment.FindFirst() then begin
                    lopenPaiment.Delete(true);
                    lCustPayEntriesMgmt.DeleteCustPayEntries(lopenPaiment."Cust. Payment entry No.", lopenPaiment."Customer No.");
                    //HD0810
                end;

            end;
        end;
        lPaymentTicket.Reset();
        lPaymentTicket.SetRange("Order No.", Rec."No.");
        if lPaymentTicket.FindFirst() then
            repeat
                lPaymentTicket.Delete(true);
                rec.CalcFields("Ticket Amount", "Customer Casch Amount");
                lCustPayEntriesMgmt.DeleteCustPayEntries(lPaymentTicket."Cust. Payment entry No.", lPaymentTicket."Customer No.");
            //HD0810
            until lPaymentTicket.Next() = 0;
    end;

    //<< WDC01
    procedure GetCashier(): code[20]
    var
        lSalesPerson: Record "Salesperson/Purchaser";
    begin
        lSalesPerson.reset;
        lSalesPerson.SetRange("Current Connected User", UserId);
        if lSalesPerson.FindFirst() then;
        exit(lSalesPerson.Code);
    end;

    procedure UpdateDiscountSalesLines()
    var
        lSalesLine: Record "Sales Line";
        lCurrency: Record Currency;
        lInvDiscountAmount: Decimal;
        Err001: TextConst ENG = 'Status must be equal to ''Open'' for Ticket %1',
                          FRA = 'Statut doit être  égal à ''Ouvert'' pour le Ticket %1';

    begin
        if rec."Document Type" = rec."Document Type"::order then
            if rec.Status = rec.Status::Released then
                Error(Err001, Rec."No.");
        lSalesLine.Reset();
        lSalesLine.SetRange("Document No.", rec."No.");
        lSalesLine.SetRange("Document Type", rec."Document Type");
        if lSalesLine.FindSet() then begin
            repeat
                lCurrency.InitRoundingPrecision();
                lInvDiscountAmount := (lSalesLine."Line Amount Inc. VAT" / (1 + lSalesLine."VAT %" / 100) * rec."Net Total Discount %" / 100);
                lSalesLine.Validate("Inv. Discount Amount", lInvDiscountAmount);
                lSalesLine.Modify();
            until lSalesLine.Next() = 0;
            rec.CalcFields(Amount, "Amount Including VAT");
        end;
    end;

    procedure UpdatePaymentLines()
    var
        lPaymentTicket: Record "WDC Payments Ticket";
        lPymtTckt2: Record "WDC Payments Ticket";

    begin
        lPaymentTicket.Reset();
        lPaymentTicket.SetRange("Order No.", Rec."No.");
        lPaymentTicket.SetRange("Line Type", lPaymentTicket."Line Type"::"Sales Discount");
        if lPaymentTicket.FindFirst() then begin
            if Rec."Net Total Discount" <> 0 then begin
                lPaymentTicket."Sign Amount" := Rec."Net Total Discount" * -1;
                lPaymentTicket."Posting Date" := WorkDate();
                lPaymentTicket.Modify();
            end else
                lPaymentTicket.Delete();
        end else if Rec."Net Total Discount" <> 0 then begin
            lPymtTckt2.Init();
            lPaymentTicket."Order No." := Rec."No.";
            lPaymentTicket."Line Type" := lPaymentTicket."Line Type"::"Sales Discount";
            lPaymentTicket."Piece No." := Rec."No.";
            lPaymentTicket."Payment Type" := lPaymentTicket."Payment Type"::" ";
            lPaymentTicket."Customer No." := rec."Sell-to Customer No.";
            lPaymentTicket."Location Code" := rec."Location Code";
            lPaymentTicket."Customer No." := rec."Sell-to Customer No.";
            lPaymentTicket."Sign Amount" := Rec."Net Total Discount" * -1;
            lPaymentTicket."Posting Date" := WorkDate();
            lPaymentTicket.Cashier := GetCashier();
            lPaymentTicket.Insert();
        End;
    end;


}

