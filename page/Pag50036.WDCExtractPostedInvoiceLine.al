page 50036 "WDCExtract Posted Invoice Line"
{
    ApplicationArea = All;
    CaptionML = ENG = 'Extract Posted Invoice Line', FRA = 'Extraire ligne facture enregistrée';
    PageType = StandardDialog;
    SourceTable = "Sales Invoice Line";
    SourceTableView = where("type" = filter(Item), "Qty open to credit" = filter(> 0));
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Type"; Rec."Type")
                {
                    ToolTip = 'Specifies the line type.';
                }
                field("No."; Rec."No.")
                {
                    ToolTip = 'Specifies the number of the involved entry or record, according to the specified number series.';
                }
                field(Description; Rec.Description)
                {
                    ToolTip = 'Specifies a description of the item or service on the line.';
                }
                field(Quantity; Rec.Quantity)
                {
                    ToolTip = 'Specifies the number of units of the item specified on the line.';
                }
                field("Qty open to credit"; Rec."Qty open to credit")
                {
                    ToolTip = 'Specifies the number of units of the item specified on the line.';
                }
                field("Posting Date"; Rec."Posting Date")
                {
                    ToolTip = 'Specifies the value of the Posting Date field.', Comment = '%';
                }
                field("Line Amount"; Rec."Line Amount")
                {
                    ToolTip = 'Specifies the net amount, excluding any invoice discount amount, that must be paid for products on the line.';
                }
                field("Line Discount %"; Rec."Line Discount %")
                {
                    ToolTip = 'Specifies the discount percentage that is granted for the item on the line.';
                }
                field("Document No."; Rec."Document No.")
                {
                    ToolTip = 'Specifies the invoice number.';
                }
                field("Unit Price"; Rec."Unit Price")
                {
                    ToolTip = 'Specifies the price for one unit on the sales line.';
                }
                field("Unit of Measure"; Rec."Unit of Measure")
                {
                    ToolTip = 'Specifies the unit of measure code for the item.';
                }
            }
        }
    }
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        lSalesLineCrMemo: Record "Sales Line";
        lSalesInvLine: Record "Sales Invoice Line";
        lSalesHeader: Record "Sales Header";
        lSalesperson: record "Salesperson/Purchaser";
    begin
        IF CloseAction = ACTION::OK THEN BEGIN
            CurrPage.SetSelectionFilter(lSalesInvLine);

            if lSalesInvLine.findset then
                repeat
                    if lSalesHeader.Get(lSalesHeader."Document Type"::Order, lSalesInvLine."Document No. Invoiced") then
                        if lSalesperson.get(lSalesHeader.Cashier) then;
                    lSalesLineCrMemo.Init();
                    lSalesLineCrMemo."Document Type" := lSalesLineCrMemo."Document Type"::"Credit Memo";
                    lSalesLineCrMemo."Document No." := DocumentNo;
                    lSalesLineCrMemo."Line No." := GetLineNo(DocumentNo);
                    lSalesLineCrMemo."Order Line No." := lSalesInvLine."Line No.";
                    lSalesLineCrMemo."Ticket Line Type" := lSalesLineCrMemo."Ticket Line Type"::"Cash Ticket";
                    lSalesLineCrMemo."Gen. Bus. Posting Group" := lSalesInvLine."Gen. Bus. Posting Group";
                    lSalesLineCrMemo."Gen. Prod. Posting Group" := lSalesInvLine."Gen. Prod. Posting Group";
                    lSalesLineCrMemo.Type := lSalesLineCrMemo.Type::Item;
                    if Item.get(rec."No.") then begin
                        lSalesLineCrMemo.validate("No.", Item."No.");
                        lSalesLineCrMemo.BarCode := item.BarCode;
                        lSalesInvLine.CalcFields("Credit Memo Qty");
                        lSalesInvLine.CalcFields("Qty to Credit");
                        lSalesLineCrMemo."Location Code" := lSalesperson."Default Location Code";
                        lSalesInvLine."Qty open to credit" := lSalesInvLine.Quantity - (lSalesInvLine."Qty to credit" + lSalesInvLine."Credit Memo Qty");
                        lSalesLineCrMemo.Validate(Quantity, lSalesInvLine."Qty open to credit");
                        lSalesLineCrMemo."Invoice No." := lSalesInvLine."Document No.";
                        lSalesLineCrMemo."Document No. Invoiced" := lSalesInvLine."Document No. Invoiced";

                    end;
                    lSalesLineCrMemo.Insert();
                until lSalesInvLine.Next() = 0;


        end;

    end;

    procedure SetDocumentNO(pDocNo: code[20])
    var
    begin
        DocumentNo := pDocNo;
    end;

    procedure GetLineNo(docNo: code[20]): Integer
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


        DocumentNo: Code[20];
        locationCode: code[10];
        Item: record Item;
        VATPostingSetup: Record "VAT Posting Setup";
        Vat: Decimal;




}
