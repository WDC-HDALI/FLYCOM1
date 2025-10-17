page 50026 "WDC Return Ticket Subform"
{
    //*****************Documentation ***************
    //WDC01 CHG 23/07/2024  create this current object

    CaptionML = ENG = 'Lines', FRA = 'lignes';
    PageType = ListPart;
    RefreshOnActivate = true;
    SourceTable = "Sales Line";
    SourceTableView = where("Document Type" = filter("Return Order"), "type" = filter(Item));
    layout
    {
        area(content)
        {
            repeater(Control1)

            {
                ShowCaption = false;
                field(FilteredTypeField; TypeAsText)
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Type';
                    Editable = CurrPageIsEditable;
                    LookupPageID = "Option Lookup List";
                    TableRelation = "Option Lookup Buffer"."Option Caption" where("Lookup Type" = const(Sales));
                    Visible = IsFoundation;
                    trigger OnValidate()
                    begin
                        TempOptionLookupBuffer.SetCurrentType(Rec.Type.AsInteger());
                        if TempOptionLookupBuffer.AutoCompleteLookup(TypeAsText, TempOptionLookupBuffer."Lookup Type"::Sales) then
                            Rec.Validate(Type, TempOptionLookupBuffer.ID);
                        TempOptionLookupBuffer.ValidateOption(TypeAsText);
                        UpdateEditableOnRow();
                        UpdateTypeText();
                        DeltaUpdateTotals();
                    end;

                }

                field(BarCode; Rec.BarCode)
                {
                    ApplicationArea = Basic, Suite;
                    Editable = false;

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
                        IF lItemList.RUNMODAL = ACTION::OK THEN BEGIN
                            lSalesHeader.Get(Rec."Document Type", Rec."Document No.");
                            lItemList.GETRECORD(Item);
                            if not IncrementQty(Item."No.", true) then begin
                                lSalesLine.Init();
                                lSalesLine."Document Type" := lSalesLine."Document Type"::"Return Order";//WDC01
                                lSalesLine."Document No." := lSalesHeader."No.";
                                lSalesLine."Line No." := GetReturnLineNo(lSalesLine."Document No.");
                                lSalesLine.Type := lSalesLine.type::item;
                                lSalesLine.validate("No.", Item."No.");
                                lSalesLine.BarCode := item.BarCode;
                                lSalesLine.Quantity := 1;
                                lSalesLine."Ticket Line Type" := lSalesLine."Ticket Line Type"::"Cash Return";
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
                        Rec."Document Type" := lSalesHeader."Document Type"::"Return Order";//WDC01
                        rec."Document No." := lSalesHeader."No.";
                        Rec."Line No." := GetReturnLineNo(rec."Document No.");
                        Rec.Type := Rec.type::item;
                        Item.Reset();
                        Item.SetRange(BarCode, Rec.BarCode);
                        if Item.FindSet() then begin
                            Rec.validate("No.", Item."No.");
                            rec.BarCode := item.BarCode;
                        end else
                            message(Txt001, Item."No.");
                        Rec.Quantity := 1;
                        rec."Ticket Line Type" := rec."Ticket Line Type"::"Cash Return";
                        lSalesPerson.Reset();
                        lSalesPerson.SetRange(code, lSalesHeader.Cashier);
                        if lSalesPerson.FindFirst() then
                            rec."Location Code" := lSalesPerson."Default Location Code";
                        CurrPage.update;
                        CurrPage.SaveRecord();
                        IncrementQty(rec."No.", false);

                    end;
                }
                field("No."; Rec."No.")
                {
                    ApplicationArea = Basic, Suite;
                    ShowMandatory = not IsCommentLine;
                    Editable = false;
                    QuickEntry = false;
                    trigger OnValidate()
                    begin
                        NoOnAfterValidate();
                        UpdateEditableOnRow();
                        Rec.ShowShortcutDimCode(ShortcutDimCode);
                        QuantityOnAfterValidate();
                        UpdateTypeText();
                        DeltaUpdateTotals();
                        CurrPage.Update();
                    end;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = Basic, Suite;
                    QuickEntry = false;
                    Editable = false;
                    ShowMandatory = not IsCommentLine;
                    trigger OnValidate()
                    begin
                        UpdateEditableOnRow();

                        Rec.RestoreLookupSelection();

                        if Rec."No." = xRec."No." then
                            exit;

                        NoOnAfterValidate();
                        Rec.ShowShortcutDimCode(ShortcutDimCode);
                        UpdateTypeText();
                        DeltaUpdateTotals();
                    end;

                    trigger OnAfterLookup(Selected: RecordRef)
                    begin
                        Rec.SaveLookupSelection(Selected);
                    end;
                }

                field("Unit of Measure Code"; Rec."Unit of Measure Code")
                {
                    ApplicationArea = Basic, Suite;
                    Enabled = UnitofMeasureCodeIsChangeable;
                    QuickEntry = false;
                    Editable = false;
                    trigger OnValidate()
                    begin
                        UnitofMeasureCodeOnAfterValidate();
                    end;
                }
                field("Location Code"; Rec."Location Code")
                {
                    ApplicationArea = Basic, Suite;
                    Editable = false;
                    Enabled = not IsBlankNumber;
                    QuickEntry = false;
                }
                field(Quantity; Rec.Quantity)
                {
                    ApplicationArea = Basic, Suite;
                    BlankZero = true;
                    Editable = not IsCommentLine;
                    Enabled = not IsCommentLine;
                    ShowMandatory = (Rec.Type <> Rec.Type::" ") and (Rec."No." <> '');
                    ToolTip = 'Specifies how many units are being sold.';
                    AboutTitle = 'How much is being ordered';
                    trigger OnValidate()
                    var
                        lSalesOrderLine: Record "Sales Line";
                        lSalesHeader: Record "Sales Header";
                        Err001: TextConst FRA = 'La quantité de retour ne peut pas dépasser %1',
                                          ENG = 'Return quantity cannot exceed %1';
                    begin
                        lSalesOrderLine.Reset();
                        lSalesOrderLine.SetRange("Document Type", lSalesOrderLine."Document Type"::Order);
                        lSalesOrderLine.SetRange("Document No.", rec."Return Document No.");
                        lSalesOrderLine.SetRange("Ticket Line Type", lSalesOrderLine."Ticket Line Type"::"Cash Ticket");
                        lSalesOrderLine.SetRange(type, lSalesOrderLine.Type::Item);
                        lSalesOrderLine.SetRange("No.", Rec."No.");
                        lSalesOrderLine.SetFilter("Return Document No.", '<>%1', '');
                        if lSalesOrderLine.FindSet() then begin
                            lSalesOrderLine.CalcFields("Returned Qty");
                            if rec.Quantity > lSalesOrderLine.Quantity - (lSalesOrderLine."Returned Qty" - xRec.Quantity) then
                                Error(Err001, lSalesOrderLine.Quantity - (lSalesOrderLine."Returned Qty" - xRec.Quantity))
                            else
                                rec.Validate("Amount Including VAT", (lSalesOrderLine."Line Amount Inc. VAT" / lSalesOrderLine.Quantity) * Rec.Quantity);
                        end;
                        CurrPage.Update();
                    end;

                }
                field("Location Item Inventory"; Rec."Location Item Inventory")
                {
                    QuickEntry = false;
                    DrillDown = false;
                }
                field("Discount Amount Including VAT"; Rec."Discount Amount Including VAT")
                {
                    ApplicationArea = All;
                }
                field("Unit Price Including VAT"; rec."Unit Price Including VAT")
                {
                    ApplicationArea = all;
                    Editable = false;
                    QuickEntry = false;
                    Visible = false;
                }

                // field("Line Amount Inc. VAT"; Rec."Line Amount Inc. VAT")
                // {
                //     ApplicationArea = Basic, Suite;
                //     BlankZero = true;
                //     QuickEntry = false;
                //     Editable = false;
                //     Enabled = not IsBlankNumber;
                //     DecimalPlaces = 0 : 3;
                //     ShowMandatory = (Rec.Type <> Rec.Type::" ") and (Rec."No." <> '');
                // }
                field("Line Amount Inc. VAT"; Rec."Line Amount Inc. VAT")
                {
                    ApplicationArea = Basic, Suite;
                    BlankZero = true;
                    QuickEntry = false;
                    Editable = false;
                    Enabled = not IsBlankNumber;
                    DecimalPlaces = 0 : 3;
                    ShowMandatory = (Rec.Type <> Rec.Type::" ") and (Rec."No." <> '');
                }
                field("Return Document No."; Rec."Return Document No.")
                {
                    ApplicationArea = all;
                    Editable = false;
                }
                field("Spare Parts Store"; rec."Broken Store")
                {
                    ApplicationArea = all;
                    Editable = Rec.Status <> Rec.Status::Released;
                }
            }
        }
    }



    procedure GetReturnLineNo(docNo: code[20]): Integer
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

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        lSalesHeader: record "Sales Header";
    begin
        rec."Ticket Line Type" := Rec."Ticket Line Type"::"Cash Return";
    end;



    trigger OnAfterGetCurrRecord()
    var
        IsHandled: Boolean;
    begin
        IsHandled := false;
        if IsHandled then
            exit;

        GetTotalSalesHeader();
        CalculateTotals();
        SetLocationCodeMandatory();
        UpdateEditableOnRow();
        UpdateTypeText();
        SetItemChargeFieldsStyle();
        rec.CalcFields(Status);
    end;

    trigger OnAfterGetRecord()
    begin
        Rec.ShowShortcutDimCode(ShortcutDimCode);
        UpdateTypeText();
        SetItemChargeFieldsStyle();
        if Rec."Variant Code" = '' then
            VariantCodeMandatory := Item.IsVariantMandatory(Rec.Type = Rec.Type::Item, Rec."No.");
    end;

    trigger OnDeleteRecord(): Boolean
    var
        SalesLineReserve: Codeunit "Sales Line-Reserve";
    begin
        if (Rec.Quantity <> 0) and Rec.ItemExists(Rec."No.") then begin
            Commit();
            if not SalesLineReserve.DeleteLineConfirm(Rec) then
                exit(false);
            SalesLineReserve.DeleteLine(Rec);
        end;
        DocumentTotals.SalesDocTotalsNotUpToDate();
        if rec."Ticket Line Type" = Rec."Ticket Line Type"::"Cash Return" then begin
            UpdateorDeleteOpenPaymentLine();
            UpdateOrDeleteReturnLine();
        end;
    end;

    procedure UpdateorDeleteOpenPaymentLine()
    var
        lOpenPayment: Record "WDC Open Payments";
    begin
        lOpenPayment.Reset();
        lOpenPayment.SetRange("Payment Type", lOpenPayment."Payment Type"::"Return Amount");
        lOpenPayment.SetRange("Piece No.", rec."Document No.");
        if lOpenPayment.FindSet() then begin
            lOpenPayment.Validate("Amount", lOpenPayment.amount - rec."Amount Including VAT");
            if lOpenPayment."Amount" = 0 then
                lOpenPayment.Delete()
            else
                lOpenPayment.Modify();
        end;
    end;

    procedure UpdateOrDeleteReturnLine()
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
            lPaymentTicket."Amount" -= rec."Line Amount Inc. VAT" - Round(rec."Inv. Disc. Amount to Invoice" * (1 + (rec."VAT %" / 100)), 0.1);//HD1404 //
            lPaymentTicket."Sign Amount" := -lPaymentTicket."Amount";
            if lPaymentTicket."Amount" = 0 then
                lPaymentTicket.Delete()
            else
                lPaymentTicket.Modify();
        end;
    end;


    trigger OnFindRecord(Which: Text): Boolean
    var
    begin
        Rec.AddLoadFields(
            "Price Calculation Method", "Sell-to Customer No.", "Customer Disc. Group", "Customer Price Group",
            "VAT %", "VAT Calculation Type", "VAT Bus. Posting Group", "VAT Prod. Posting Group",
            "Dimension Set ID", "Currency Code", "Qty. per Unit of Measure", "Allow Line Disc.");
        DocumentTotals.SalesCheckAndClearTotals(Rec, xRec, TotalSalesLine, VATAmount, InvoiceDiscountAmount, InvoiceDiscountPct);
        exit(Rec.Find(Which));
    end;

    trigger OnInit()
    var
        ApplicationAreaMgmtFacade: Codeunit "Application Area Mgmt. Facade";
    begin
        SalesSetup.Get();
        Currency.InitRoundingPrecision();
        TempOptionLookupBuffer.FillLookupBuffer(Enum::"Option Lookup Type"::Sales);
        IsFoundation := ApplicationAreaMgmtFacade.IsFoundationEnabled();
    end;

    trigger OnModifyRecord(): Boolean
    var
        lPayment: Record "WDC Payments Ticket";
    begin
        DocumentTotals.SalesCheckIfDocumentChanged(Rec, xRec);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.InitType();
        SetDefaultType();
        Clear(ShortcutDimCode);
        UpdateTypeText();
    end;



    trigger OnOpenPage()
    var
        AllocationAccountMgt: Codeunit "Allocation Account Mgt.";
    begin
        UseAllocationAccountNumber := AllocationAccountMgt.UseAllocationAccountNoField();
        SetOpenPage();
        SetDimensionsVisibility();
        SetItemReferenceVisibility();
    end;

    var
        Currency: Record Currency;
        SalesSetup: Record "Sales & Receivables Setup";
        TempOptionLookupBuffer: Record "Option Lookup Buffer" temporary;
        TransferExtendedText: Codeunit "Transfer Extended Text";
        ItemAvailFormsMgt: Codeunit "Item Availability Forms Mgt";
        SalesCalcDiscountByType: Codeunit "Sales - Calc Discount By Type";
        DocumentTotals: Codeunit "Document Totals";
        AmountWithDiscountAllowed: Decimal;
        Text001: Label 'You cannot use the Explode BOM function because a prepayment of the sales order has been invoiced.';
        LocationCodeMandatory: Boolean;
        VariantCodeMandatory: Boolean;
        LocationCodeVisible: Boolean;
        IsFoundation: Boolean;
        i: integer;
        CurrPageIsEditable: Boolean;
        BackgroundErrorCheck: Boolean;
        ShowAllLinesEnabled: Boolean;
        IsSaaSExcelAddinEnabled: Boolean;
        ExtendedPriceEnabled: Boolean;
        AttachingLinesEnabled: Boolean;
        UpdateInvDiscountQst: Label 'One or more lines have been invoiced. The discount distributed to invoiced lines will not be taken into account.\\Do you want to update the invoice discount?';
        ItemChargeStyleExpression: Text;
        ItemChargeToHandleStyleExpression: Text;
        TypeAsText: Text[30];
        SuppressTotals: Boolean;
        UseAllocationAccountNumber: Boolean;
        ActionOnlyAllowedForAllocationAccountsErr: Label 'This action is only available for lines that have Allocation Account set as Type.';
        ExcelFileNameTxt: Label 'Sales Order %1 - Lines', Comment = '%1 = document number, ex. 10000';

    protected var
        TotalSalesHeader: Record "Sales Header";
        salesHeader: Record "Sales Header";
        TotalSalesLine: Record "Sales Line";
        ShortcutDimCode: array[8] of Code[20];
        Item: Record Item;
        DimVisible1: Boolean;
        DimVisible2: Boolean;
        DimVisible3: Boolean;
        DimVisible4: Boolean;
        DimVisible5: Boolean;
        DimVisible6: Boolean;
        DimVisible7: Boolean;
        DimVisible8: Boolean;
        InvDiscAmountEditable: Boolean;
        InvoiceDiscountAmount: Decimal;
        InvoiceDiscountPct: Decimal;
        IsCommentLine: Boolean;
        IsBlankNumber: Boolean;
        ItemReferenceVisible: Boolean;
        UnitofMeasureCodeIsChangeable: Boolean;
        AttachToInvtItemEnabled: Boolean;
        VATAmount: Decimal;

    local procedure SetOpenPage()
    var
        ServerSetting: Codeunit "Server Setting";
        PriceCalculationMgt: Codeunit "Price Calculation Mgt.";
        DocumentErrorsMgt: Codeunit "Document Errors Mgt.";
        Location: Record Location;
    begin

        if Location.ReadPermission then
            LocationCodeVisible := not Location.IsEmpty();

        IsSaaSExcelAddinEnabled := ServerSetting.GetIsSaasExcelAddinEnabled();
        SuppressTotals := CurrentClientType() = ClientType::ODataV4;
        ExtendedPriceEnabled := PriceCalculationMgt.IsExtendedPriceCalculationEnabled();
        BackgroundErrorCheck := DocumentErrorsMgt.BackgroundValidationEnabled();
        AttachingLinesEnabled :=
            SalesSetup."Auto Post Non-Invt. via Whse." = SalesSetup."Auto Post Non-Invt. via Whse."::"Attached/Assigned";
    end;

    procedure ApproveCalcInvDisc()
    begin
        CODEUNIT.Run(CODEUNIT::"Sales-Disc. (Yes/No)", Rec);
        DocumentTotals.SalesDocTotalsNotUpToDate();
    end;

    local procedure ValidateInvoiceDiscountAmount()
    var
        SalesHeader: Record "Sales Header";
        ConfirmManagement: Codeunit "Confirm Management";
    begin
        if SuppressTotals then
            exit;

        SalesHeader.Get(Rec."Document Type", Rec."Document No.");
        if SalesHeader.InvoicedLineExists() then
            if not ConfirmManagement.GetResponseOrDefault(UpdateInvDiscountQst, true) then
                exit;

        SalesCalcDiscountByType.ApplyInvDiscBasedOnAmt(InvoiceDiscountAmount, SalesHeader);
        DocumentTotals.SalesDocTotalsNotUpToDate();
        CurrPage.Update(false);
    end;

    procedure CalcInvDisc()
    var
        SalesCalcDiscount: Codeunit "Sales-Calc. Discount";
    begin
        SalesCalcDiscount.CalculateInvoiceDiscountOnLine(Rec);
        DocumentTotals.SalesDocTotalsNotUpToDate();
    end;

    procedure ExplodeBOM()
    begin
        if Rec."Prepmt. Amt. Inv." <> 0 then
            Error(Text001);
        CODEUNIT.Run(CODEUNIT::"Sales-Explode BOM", Rec);
        DocumentTotals.SalesDocTotalsNotUpToDate();
    end;

    procedure OpenPurchOrderForm()
    var
        PurchHeader: Record "Purchase Header";
        PurchOrder: Page "Purchase Order";
        IsHandled: Boolean;
        PageEditable: Boolean;
    begin
        IsHandled := false;
        if IsHandled then
            exit;

        Rec.TestField("Purchase Order No.");
        PurchHeader.SetRange("No.", Rec."Purchase Order No.");
        PurchOrder.SetTableView(PurchHeader);
        PurchOrder.Editable := PageEditable;
        PurchOrder.Run();
    end;

    procedure OpenSpecialPurchOrderForm()
    var
        PurchHeader: Record "Purchase Header";
        PurchRcptHeader: Record "Purch. Rcpt. Header";
        PurchOrder: Page "Purchase Order";
        IsHandled: Boolean;
        PageEditable: Boolean;
    begin
        IsHandled := false;
        if IsHandled then
            exit;

        Rec.TestField("Special Order Purchase No.");
        PurchHeader.SetRange("No.", Rec."Special Order Purchase No.");
        if not PurchHeader.IsEmpty() then begin
            PurchOrder.SetTableView(PurchHeader);
            PurchOrder.Editable := PageEditable;
            PurchOrder.Run();
        end else begin
            PurchRcptHeader.SetRange("Order No.", Rec."Special Order Purchase No.");
            if PurchRcptHeader.Count = 1 then
                PAGE.Run(PAGE::"Posted Purchase Receipt", PurchRcptHeader)
            else
                PAGE.Run(PAGE::"Posted Purchase Receipts", PurchRcptHeader);
        end;
    end;

    procedure InsertExtendedText(Unconditionally: Boolean)
    begin
        if TransferExtendedText.SalesCheckIfAnyExtText(Rec, Unconditionally) then begin
            CurrPage.SaveRecord();
            Commit();
            TransferExtendedText.InsertSalesExtText(Rec);
        end;
        if TransferExtendedText.MakeUpdate() then
            UpdateForm(true);
    end;

    procedure ShowNonstockItems()
    begin
        Rec.ShowNonstock();
    end;

    procedure ShowTracking()
    var
        TrackingForm: Page "Order Tracking";
    begin
        TrackingForm.SetSalesLine(Rec);
        TrackingForm.RunModal();
    end;

    procedure ItemChargeAssgnt()
    begin
        Rec.ShowItemChargeAssgnt();
    end;

    procedure UpdateForm(SetSaveRecord: Boolean)
    begin
        CurrPage.Update(SetSaveRecord);
    end;

    procedure ShowPrices()
    begin
        Rec.PickPrice();
        UpdateForm(true);
    end;

    procedure ShowLineDisc()
    begin
        Rec.PickDiscount();
    end;

    procedure OrderPromisingLine()
    var
        OrderPromisingLine: Record "Order Promising Line" temporary;
        OrderPromisingLines: Page "Order Promising Lines";
    begin
        OrderPromisingLine.SetRange("Source Type", Rec."Document Type");
        OrderPromisingLine.SetRange("Source ID", Rec."Document No.");
        OrderPromisingLine.SetRange("Source Line No.", Rec."Line No.");

        OrderPromisingLines.SetSource(OrderPromisingLine."Source Type"::Sales);
        OrderPromisingLines.SetTableView(OrderPromisingLine);
        OrderPromisingLines.RunModal();
    end;

    procedure NoOnAfterValidate()
    begin

        InsertExtendedText(false);
        if (Rec.Type = Rec.Type::"Charge (Item)") and (Rec."No." <> xRec."No.") and
           (xRec."No." <> '')
        then
            CurrPage.SaveRecord();


        SaveAndAutoAsmToOrder();


        if Rec.Reserve = Rec.Reserve::Always then begin
            CurrPage.SaveRecord();
            if (Rec."Outstanding Qty. (Base)" <> 0) and (Rec."No." <> xRec."No.") then begin
                Rec.AutoReserve();
                CurrPage.Update(false);
            end;
        end;

    end;

    protected procedure VariantCodeOnAfterValidate()
    begin
        SaveAndAutoAsmToOrder();
    end;

    procedure LocationCodeOnAfterValidate()
    begin
        SaveAndAutoAsmToOrder();

        if (Rec.Reserve = Rec.Reserve::Always) and
           (Rec."Outstanding Qty. (Base)" <> 0) and
           (Rec."Location Code" <> xRec."Location Code")
        then begin
            CurrPage.SaveRecord();
            Rec.AutoReserve();
            CurrPage.Update(false);
        end;

    end;

    protected procedure ReserveOnAfterValidate()
    begin
        if (Rec.Reserve = Rec.Reserve::Always) and (Rec."Outstanding Qty. (Base)" <> 0) then begin
            CurrPage.SaveRecord();
            Rec.AutoReserve();
        end;
    end;

    protected procedure QuantityOnAfterValidate()
    begin

        if Rec.Type = Rec.Type::Item then begin
            CurrPage.SaveRecord();
            case Rec.Reserve of
                Rec.Reserve::Always:
                    Rec.AutoReserve();
            end;
        end;

    end;

    protected procedure QtyToAsmToOrderOnAfterValidate()
    var
        IsHandled: Boolean;
    begin
        IsHandled := false;
        if IsHandled then
            exit;

        CurrPage.SaveRecord();
        if Rec.Reserve = Rec.Reserve::Always then
            Rec.AutoReserve();
        CurrPage.Update(true);
    end;

    protected procedure UnitofMeasureCodeOnAfterValidate()
    begin

        DeltaUpdateTotals();
        if Rec.Reserve = Rec.Reserve::Always then begin
            CurrPage.SaveRecord();
            Rec.AutoReserve();
            CurrPage.Update(false);
        end;

    end;

    protected procedure ShipmentDateOnAfterValidate()
    begin
        if (Rec.Reserve = Rec.Reserve::Always) and
           (Rec."Outstanding Qty. (Base)" <> 0) and
           (Rec."Shipment Date" <> xRec."Shipment Date")
        then begin
            CurrPage.SaveRecord();
            Rec.AutoReserve();
            CurrPage.Update(false);
        end else
            CurrPage.Update(true);
    end;

    protected procedure SaveAndAutoAsmToOrder()
    begin
        if (Rec.Type = Rec.Type::Item) and Rec.IsAsmToOrderRequired() then begin
            CurrPage.SaveRecord();
            Rec.AutoAsmToOrder();
            CurrPage.Update(false);
        end;
    end;

    procedure ShowDocumentLineTracking()
    var
        DocumentLineTracking: Page "Document Line Tracking";
    begin
        Clear(DocumentLineTracking);
        DocumentLineTracking.SetDoc(0, Rec."Document No.", Rec."Line No.", Rec."Blanket Order No.", Rec."Blanket Order Line No.", '', 0);
        DocumentLineTracking.RunModal();
    end;

    local procedure SetLocationCodeMandatory()
    var
        InventorySetup: Record "Inventory Setup";
    begin
        LocationCodeMandatory := InventorySetup."Location Mandatory" and (Rec.Type = Rec.Type::Item);
    end;

    local procedure GetTotalSalesHeader()
    begin
        DocumentTotals.GetTotalSalesHeaderAndCurrency(Rec, TotalSalesHeader, Currency);
    end;

    procedure ClearTotalSalesHeader();
    begin
        Clear(TotalSalesHeader);
    end;

    procedure CalculateTotals()
    var
        IsHandled: Boolean;
    begin
        IsHandled := false;
        if IsHandled then
            exit;

        if SuppressTotals then
            exit;

        DocumentTotals.SalesCheckIfDocumentChanged(Rec, xRec);
        DocumentTotals.CalculateSalesSubPageTotals(TotalSalesHeader, TotalSalesLine, VATAmount, InvoiceDiscountAmount, InvoiceDiscountPct);
        DocumentTotals.RefreshSalesLine(Rec);
    end;

    procedure DeltaUpdateTotals()
    var
        IsHandled: Boolean;
    begin
        IsHandled := false;
        if IsHandled then
            exit;

        if SuppressTotals then
            exit;

        DocumentTotals.SalesDeltaUpdateTotals(Rec, xRec, TotalSalesLine, VATAmount, InvoiceDiscountAmount, InvoiceDiscountPct);
        if Rec."Line Amount" <> xRec."Line Amount" then
            Rec.SendLineInvoiceDiscountResetNotification();
    end;

    procedure ForceTotalsCalculation()
    begin
        DocumentTotals.SalesDocTotalsNotUpToDate();
    end;

    procedure RedistributeTotalsOnAfterValidate()
    var
        SalesHeader: Record "Sales Header";
    begin
        if SuppressTotals then
            exit;

        CurrPage.SaveRecord();

        SalesHeader.Get(Rec."Document Type", Rec."Document No.");
        DocumentTotals.SalesRedistributeInvoiceDiscountAmounts(Rec, VATAmount, TotalSalesLine);
        CurrPage.Update(false);
    end;

    procedure UpdateEditableOnRow()
    begin
        IsCommentLine := not Rec.HasTypeToFillMandatoryFields();
        IsBlankNumber := IsCommentLine;
        UnitofMeasureCodeIsChangeable := not IsCommentLine;
        if AttachingLinesEnabled then
            AttachToInvtItemEnabled := not Rec.IsInventoriableItem();

        CurrPageIsEditable := CurrPage.Editable;
        InvDiscAmountEditable :=
            CurrPageIsEditable and not SalesSetup."Calc. Inv. Discount" and
            (TotalSalesHeader.Status = TotalSalesHeader.Status::Open);

    end;

    procedure UpdateTypeText()
    var
        RecRef: RecordRef;
    begin
        if not IsFoundation then
            exit;


        RecRef.GetTable(Rec);
        TypeAsText := TempOptionLookupBuffer.FormatOption(RecRef.Field(Rec.FieldNo(Type)));
    end;

    local procedure SetItemChargeFieldsStyle()
    begin
        ItemChargeStyleExpression := '';
        ItemChargeToHandleStyleExpression := '';
        if Rec.AssignedItemCharge() then begin
            if Rec."Qty. To Assign" <> (Rec.Quantity - Rec."Qty. Assigned") then
                ItemChargeStyleExpression := 'Unfavorable';
            if Rec."Item Charge Qty. to Handle" <> Rec."Qty. to Invoice" then
                ItemChargeToHandleStyleExpression := 'Unfavorable';
        end;
    end;

    local procedure SetDimensionsVisibility()
    var
        DimMgt: Codeunit DimensionManagement;
    begin
        DimVisible1 := false;
        DimVisible2 := false;
        DimVisible3 := false;
        DimVisible4 := false;
        DimVisible5 := false;
        DimVisible6 := false;
        DimVisible7 := false;
        DimVisible8 := false;

        DimMgt.UseShortcutDims(
          DimVisible1, DimVisible2, DimVisible3, DimVisible4, DimVisible5, DimVisible6, DimVisible7, DimVisible8);

        Clear(DimMgt);

    end;

    local procedure SetItemReferenceVisibility()
    var
        ItemReference: Record "Item Reference";
    begin
        ItemReferenceVisible := not ItemReference.IsEmpty();
    end;

    local procedure SetDefaultType()
    var
        IsHandled: Boolean;
    begin
        IsHandled := false;
        if IsHandled then
            exit;

        if xRec."Document No." = '' then
            Rec.Type := Rec.GetDefaultLineType();
    end;

    local procedure ValidateShortcutDimension(DimIndex: Integer)
    var
        AssembleToOrderLink: Record "Assemble-to-Order Link";
    begin
        Rec.ValidateShortcutDimCode(DimIndex, ShortcutDimCode[DimIndex]);
        AssembleToOrderLink.UpdateAsmDimFromSalesLine(Rec);

    end;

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
        lSalesLine.SetRange("Document Type", rec."Document Type"::Order);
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
}

