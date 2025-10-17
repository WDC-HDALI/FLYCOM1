page 50003 "WDC Sales Ticket Subform"
{
    //*****************Documentation ***************
    //WDC01 CHG 21/05/2024  Update Ticket and Customer amount
    //WDC02 SH  11/07/2024  Add ppts QuickEntry = false;
    //WDC03 SH  11/07/2024  add fct IncrementQty
    //WDC04 SH  12/08/2024  Add Discount Amount Including VAT
    //WDC06 CHG  04/10/2024  Add condition for  fields visibility

    CaptionML = ENG = 'Lines', FRA = 'lignes';
    PageType = ListPart;
    RefreshOnActivate = true;
    SourceTable = "Sales Line";
    SourceTableView = where("Document Type" = filter(Order), "type" = filter(Item));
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
                        lItemList.LOOKUPMODE(TRUE);
                        IF lItemList.RUNMODAL = ACTION::LookupOK THEN BEGIN
                            lSalesHeader.Get(Rec."Document Type", Rec."Document No.");
                            lItemList.SetSelectionFilter(Item);
                            if Item.FindSet() then
                                repeat
                                    if not IncrementQty(Item."No.", true) then begin  //WDC03
                                        lSalesLine.Init();
                                        lSalesLine."Document Type" := lSalesLine."Document Type"::order;
                                        lSalesLine."Document No." := lSalesHeader."No.";
                                        lSalesLine."Line No." := GetLineNoOrder(lSalesLine."Document No.");
                                        lSalesLine.Type := lSalesLine.type::item;
                                        lSalesLine.validate("No.", Item."No.");
                                        lSalesLine.BarCode := item.BarCode;
                                        lSalesLine.Validate(Quantity, 1);
                                        lSalesLine."Ticket Line Type" := lSalesLine."Ticket Line Type"::"Cash Ticket";
                                        lSalesPerson.Reset();
                                        lSalesPerson.SetRange(code, lSalesHeader.Cashier);
                                        if lSalesPerson.FindFirst() then
                                            lSalesLine."Location Code" := lSalesPerson."Default Location Code";
                                        if lSalesLine.BarCode <> '' then//HD
                                            lSalesLine.Insert(true);
                                        CurrPage.update;
                                        CurrPage.SaveRecord();
                                    end;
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
                        Rec."Document Type" := lSalesHeader."Document Type"::order;
                        rec."Document No." := lSalesHeader."No.";
                        Rec."Line No." := GetLineNoOrder(rec."Document No.");
                        Rec.Type := Rec.type::item;
                        Item.Reset();
                        Item.SetRange(BarCode, Rec.BarCode);
                        if Item.FindSet() then begin
                            Rec.validate("No.", Item."No.");
                            rec.BarCode := item.BarCode;
                        end else
                            message(Txt001, Item."No.");
                        Rec.Validate(Quantity, 1);
                        Rec."Ticket Line Type" := Rec."Ticket Line Type"::"Cash Ticket";
                        lSalesPerson.Reset();
                        lSalesPerson.SetRange(code, lSalesHeader.Cashier);
                        if lSalesPerson.FindFirst() then
                            rec."Location Code" := lSalesPerson."Default Location Code";
                        CurrPage.update;
                        CurrPage.SaveRecord();
                        IncrementQty(rec."No.", false); //WDC03 

                    end;
                }
                field("No."; Rec."No.")
                {
                    ApplicationArea = Basic, Suite;
                    ShowMandatory = not IsCommentLine;
                    Editable = false;
                    QuickEntry = false; //WDC02
                    trigger OnValidate()
                    var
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
                    Editable = UnitofMeasureCodeIsChangeable;
                    Enabled = UnitofMeasureCodeIsChangeable;
                    QuickEntry = false; //WDC02
                    Visible = false; //WDC.sh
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
                    QuickEntry = false; //WDC02
                }

                //>>WDC04
                field(Quantity; Rec.Quantity)
                {
                    ApplicationArea = Basic, Suite;
                    BlankZero = true;
                    Editable = not IsCommentLine;
                    Enabled = not IsCommentLine;
                    ShowMandatory = (Rec.Type <> Rec.Type::" ") and (Rec."No." <> '');
                    AboutTitle = 'How much is being ordered';
                    AboutText = 'The quantity on a line specifies how much of an item a customer is ordering. This quantity determines whether the order qualifies for special prices or discounts.';
                    QuickEntry = false; //WDC02
                    trigger OnValidate()
                    var
                        lSalesHeader: Record "Sales Header";
                    begin
                        QuantityOnAfterValidate();
                        DeltaUpdateTotals();
                        SetItemChargeFieldsStyle();
                        if SalesSetup."Calc. Inv. Discount" and (Rec.Quantity = 0) then
                            CurrPage.Update(false);
                        //<<wdc01
                        lSalesHeader.Reset();
                        lSalesHeader.SetRange(lSalesHeader."No.", rec."Document No.");
                        lSalesHeader.SetRange("document type", rec."Document type");
                        If lSalesHeader.FindSet() then begin
                            lSalesHeader.CalcFields("Ticket Amount", "Customer Casch Amount");
                            CurrPage.Update();
                        end;
                        CurrPage.Update();
                    end;
                }
                field("Unit Price Including VAT"; rec."Unit Price Including VAT")
                {
                    ApplicationArea = all;
                    Editable = UnitPriceEditable;
                    QuickEntry = false; //WDC02
                }

                field("Line Discount %"; Rec."Line Discount %")
                {
                    ApplicationArea = Basic, Suite;
                    BlankZero = true;
                    Editable = not IsBlankNumber;
                    Enabled = not IsBlankNumber;
                    QuickEntry = false; //WDC02
                    trigger OnValidate()
                    var
                        lSalesHeader: Record "Sales Header";
                    begin
                        DeltaUpdateTotals();
                        //<<wdc01
                        lSalesHeader.Reset();
                        lSalesHeader.SetRange(lSalesHeader."No.", rec."Document No.");
                        lSalesHeader.SetRange("document type", rec."Document type");
                        If lSalesHeader.FindSet() then begin
                            lSalesHeader.CalcFields("Ticket Amount", "Customer Casch Amount");
                            CurrPage.Update();
                        end;
                        //>>wdc01
                    end;
                }
                //<<WDC04
                field("Discount Amount Including VAT"; rec."Discount Amount Including VAT")
                {
                    QuickEntry = false;
                    trigger OnValidate()
                    var
                        lSalesHeader: Record "Sales Header";
                    begin
                        DeltaUpdateTotals();
                        //<<wdc01
                        lSalesHeader.Reset();
                        lSalesHeader.SetRange(lSalesHeader."No.", rec."Document No.");
                        lSalesHeader.SetRange("document type", rec."Document type");
                        If lSalesHeader.FindSet() then begin
                            lSalesHeader.CalcFields("Ticket Amount", "Customer Casch Amount");
                            CurrPage.Update();
                        end;
                        //>>wdc01
                    end;
                }
                field("Amount Including VAT Excl. Discount"; Rec."Line Amount Inc. VAT")
                {
                    ApplicationArea = Basic, Suite;
                    BlankZero = true;
                    QuickEntry = false; //WDC02
                    Enabled = not IsBlankNumber;
                    DecimalPlaces = 0 : 3;//hd
                    ShowMandatory = (Rec.Type <> Rec.Type::" ") and (Rec."No." <> '');
                    trigger OnValidate()
                    begin
                        DeltaUpdateTotals();
                    end;
                }
                //<<WDC04
                field("Amount Including VAT"; Rec."Amount Including VAT")
                {
                    Visible = false;
                    ApplicationArea = Basic, Suite;
                    BlankZero = true;
                    QuickEntry = false; //WDC02
                    Enabled = not IsBlankNumber;
                    DecimalPlaces = 0 : 3;//hd
                    ShowMandatory = (Rec.Type <> Rec.Type::" ") and (Rec."No." <> '');
                    trigger OnValidate()
                    begin
                        DeltaUpdateTotals();
                    end;
                }
                field("Line Discount Amount"; Rec."Line Discount Amount")
                {
                    QuickEntry = false; //WDC02
                    ApplicationArea = Basic, Suite;
                    Visible = false;//WDC04
                    trigger OnValidate()
                    begin
                        DeltaUpdateTotals();
                    end;
                }
                field("Location Item Inventory"; Rec."Location Item Inventory")
                {
                    QuickEntry = false;
                    DrillDown = false;
                }
                field("Returned Qty"; rec."Returned Qty")
                {
                    ApplicationArea = all;
                    QuickEntry = false;
                    Editable = false;
                }
                field("Invoiced Qty"; Rec."Qty to invoice")
                {
                    ApplicationArea = all;
                    Visible = IsVisible;
                }
                field("Posted Invoiced Qty"; Rec."Posted Invoiced Qty")
                {
                    ApplicationArea = all;
                    Visible = IsVisible;
                }

            }

        }
    }
    actions
    {

        area(processing)
        {

            // action("Delete All item")
            // {
            //     Promoted = true;
            //     PromotedIsBig = true;
            //     PromotedCategory = Process;
            //     ApplicationArea = all;
            //     image = Delete;

            //     trigger OnAction()
            //     var
            //         lItem: record "Sales Line";
            //     begin

            //         IF lItem.get(rec."Document Type", rec."No.") then begin
            //             if Confirm('Voulez vous modifier les devises des clients') Then begin
            //                 litem.Reset();
            //                 litem.SetRange(BarCode, '');
            //                 if litem.FindSet() then
            //                     lItem.DeleteAll();
            //             end;
            //         end;


            //     end;
            // }

            action(NavigateItem)
            {
                ApplicationArea = basic, suite;
                CaptionML = ENU = 'Find Item...', FRA = 'Chercher Article ...';
                Image = Navigate;
                ShortcutKey = 'F1';
                trigger OnAction()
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
                    lItemList.LOOKUPMODE(TRUE);
                    IF lItemList.RUNMODAL = ACTION::LookupOK THEN BEGIN
                        lSalesHeader.Get(Rec."Document Type", Rec."Document No.");
                        lItemList.SetSelectionFilter(Item);
                        if Item.FindSet() then
                            repeat
                                if not IncrementQty(Item."No.", true) then begin  //WDC03
                                    lSalesLine.Init();
                                    lSalesLine."Document Type" := lSalesLine."Document Type"::order;
                                    lSalesLine."Document No." := lSalesHeader."No.";
                                    lSalesLine."Line No." := GetLineNoOrder(lSalesLine."Document No.");
                                    lSalesLine.Type := lSalesLine.type::item;
                                    lSalesLine.validate("No.", Item."No.");
                                    lSalesLine.BarCode := item.BarCode;
                                    lSalesLine.Validate(Quantity, 1);
                                    lSalesLine."Ticket Line Type" := lSalesLine."Ticket Line Type"::"Cash Ticket";
                                    lSalesPerson.Reset();
                                    lSalesPerson.SetRange(code, lSalesHeader.Cashier);
                                    if lSalesPerson.FindFirst() then
                                        lSalesLine."Location Code" := lSalesPerson."Default Location Code";
                                    if lSalesLine.BarCode <> '' then//HD
                                        lSalesLine.Insert(true);
                                    CurrPage.update(true);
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
                    rec.Quantity := rec.Quantity + 1;
                    rec.Validate(Quantity);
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
                        rec.Quantity := rec.Quantity - 1;
                        rec.Validate(Quantity);
                        CurrPage.Update();//wdc01
                    end;
                end;
            }
            //<<WDC07
            action("Import Transfert")
            {
                ApplicationArea = All;

                Image = ImportExcel;
                CaptionML = ENU = 'Import transfert', FRA = 'Importer transfert';
                trigger OnAction()
                var
                    lSelectTransferReceipt: page "WDC Select Pst Trans. Receipts";
                    lTransfertReceiptHeader: Record "Transfer Receipt Header";
                    lSalesHeader: Record "Sales Header";
                begin
                    Clear(lSelectTransferReceipt);
                    lSalesHeader.Get(lSalesHeader."Document Type"::Order, rec."Document No.");
                    lTransfertReceiptHeader.Reset();
                    lTransfertReceiptHeader.SetRange("Transfer-to Code", lSalesHeader."Location Code");
                    if lTransfertReceiptHeader.FindFirst() then begin
                        lSelectTransferReceipt.SetTableView(lTransfertReceiptHeader);
                        lSelectTransferReceipt.SetTicketData(Rec."Document No.", Rec."Location Code");
                        lSelectTransferReceipt.Run();
                    end;
                    CurrPage.Update();
                end;
            }
            //>>WDC07
        }
    }
    procedure GetLineNoOrder(docNo: code[20]): Integer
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

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        lSalesHeader: record "Sales Header";
    begin
        rec."Ticket Line Type" := rec."Ticket Line Type"::"Cash Ticket";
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
        UpdateEditablePrice;
    end;

    trigger OnAfterGetRecord()
    var
        lUserSetup: Record "User Setup";
        lsalesHeader: Record "Sales Header";
        lSalespersonPurch: record "Salesperson/Purchaser";
    begin
        Rec.ShowShortcutDimCode(ShortcutDimCode);
        UpdateTypeText();
        rec.CalcFields(Status);
        SetItemChargeFieldsStyle();
        if Rec."Variant Code" = '' then
            VariantCodeMandatory := Item.IsVariantMandatory(Rec.Type = Rec.Type::Item, Rec."No.");
        //<<WDC06
        if lUserSetup.Get(UserId) then begin
            if lUserSetup."Is Accounter" = false then begin
                lSalespersonPurch.RESET;
                lSalespersonPurch.SetRange("Current Connected User", UserId);
                If lSalespersonPurch.FindSet() Then begin
                    If lUserSetup."Qty to invoice Visible" then
                        IsVisible := true
                    Else
                        IsVisible := False;
                end;
            end
            else
                IsVisible := true



        end;
        //>>WDC06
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
        lSalesHeader: Record "Sales Header";
        lPayment: Record "WDC Payments Ticket";
    begin
        DocumentTotals.SalesCheckIfDocumentChanged(Rec, xRec);
        if lSalesHeader.get(rec."Document Type", rec."Document No.") then begin
            if lSalesHeader."Net Total Discount" <> 0 then
                Error('Vous ne pouvez pas affecter cette modification car le montant remis total différant de 0');
        end;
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
        lUserSetup: Record "User Setup";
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
        SalesCalcDiscountByType: Codeunit "Sales - Calc Discount By Type";
        DocumentTotals: Codeunit "Document Totals";
        LocationCodeMandatory: Boolean;
        VariantCodeMandatory: Boolean;
        LocationCodeVisible: Boolean;
        IsFoundation: Boolean;
        CurrPageIsEditable: Boolean;
        BackgroundErrorCheck: Boolean;
        IsSaaSExcelAddinEnabled: Boolean;
        ExtendedPriceEnabled: Boolean;
        AttachingLinesEnabled: Boolean;
        ItemChargeStyleExpression: Text;
        ItemChargeToHandleStyleExpression: Text;
        TypeAsText: Text[30];
        SuppressTotals: Boolean;
        UseAllocationAccountNumber: Boolean;

    protected var
        TotalSalesHeader: Record "Sales Header";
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
        //InvoiceDiscountAmountIncVAT: Decimal; //WDC.SH
        NetInvDiscountAmount: Decimal; //WDC.SH
        InvoiceDiscountPct: Decimal;
        IsCommentLine: Boolean;
        IsBlankNumber: Boolean;
        UnitPriceEditable: Boolean;
        ItemReferenceVisible: Boolean;
        UnitofMeasureCodeIsChangeable: Boolean;
        AttachToInvtItemEnabled: Boolean;
        VATAmount: Decimal;
        IsVisible: Boolean;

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


    procedure UpdateForm(SetSaveRecord: Boolean)
    begin
        CurrPage.Update(SetSaveRecord);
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


    protected procedure UnitofMeasureCodeOnAfterValidate()
    begin

        DeltaUpdateTotals();
        if Rec.Reserve = Rec.Reserve::Always then begin
            CurrPage.SaveRecord();
            Rec.AutoReserve();
            CurrPage.Update(false);
        end;

    end;

    protected procedure SaveAndAutoAsmToOrder()
    begin
        if (Rec.Type = Rec.Type::Item) and Rec.IsAsmToOrderRequired() then begin
            CurrPage.SaveRecord();
            Rec.AutoAsmToOrder();
            CurrPage.Update(false);
        end;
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

        NetInvDiscountAmount := Round(InvoiceDiscountAmount * (1 + Rec."VAT %" / 100), Currency."Amount Rounding Precision");//WDC.SH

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

    procedure UpdateEditablePrice()
    var
        lItem: Record Item;
    begin
        UnitPriceEditable := Item."Ticket Unit Price Editable";
    end;

    procedure UpdateEditableOnRow()
    var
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



    local procedure IncrementQty(pItemNo: Code[20]; pLookUp: Boolean): Boolean
    //<<WDC03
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
    //>>WDC03
    //<<WDC05
    procedure UpdateNetDiscount(pValue: Decimal)
    var
        lSalesHeader: Record "Sales Header";
    begin
        If lSalesHeader.get(lSalesHeader."Document Type"::Order, Rec."Document No.") then Begin
            if lSalesHeader."Net Total Discount" <> 0 then begin
                lSalesHeader.Validate("Net Total Discount", pValue);
                lSalesHeader.Modify(true);
                CurrPage.Update();
            end;
        End;
    end;
    //<<WDC05

}

