page 50071 "WDC Select Pst Trans. Receipts"
{
    ApplicationArea = All;
    CaptionML = ENU = 'Select transfer receipts', FRA = 'Sélectionner réceptions transférées';
    PageType = StandardDialog;
    SourceTable = "Transfer Receipt Header";
    CardPageId = "Posted Transfer Receipt";
    Editable = false;
    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = all;
                }
                field("Posting Date"; Rec."Posting Date")
                {
                    ApplicationArea = all;
                }
                field("Receipt Date"; Rec."Receipt Date")
                {
                    ApplicationArea = all;
                }
                field("Shipment Date"; Rec."Shipment Date")
                {
                    ApplicationArea = all;
                }
                field("Transfer Order No."; Rec."Transfer Order No.")
                {
                    ApplicationArea = all;
                }
                field("Transfer-from Code"; Rec."Transfer-from Code")
                {
                    ApplicationArea = all;
                }
                field("Transfer-to Code"; Rec."Transfer-to Code")
                {
                    ApplicationArea = all;
                }
                field("Trunk Code"; Rec."Trunk Code")
                {
                    ApplicationArea = all;
                }
                field("Carrier Code"; Rec."Carrier Code")
                {
                    ApplicationArea = all;
                }
                field(Comment; Rec.Comment)
                {
                    ApplicationArea = all;
                }
            }
        }
    }


    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        lTransfertReceiptHeader: Record "Transfer Receipt Header";
        lTransfertReceiptLine: Record "Transfer Receipt Line";
        lSalesLine: Record "Sales Line";
        lSalesHeader: Record "Sales Header";
    begin
        if CloseAction in [Action::OK] then begin
            if lSalesHeader.Get(lSalesHeader."Document Type"::Order, SalesTicketNo) then begin
                Progress.Open('Traitement en cours .. :\' +
             '  N° transfert  :###################1\' +
             '  N° article : ###################2\' +
             '  Avancement :   @3@@@@@@@@@@@@@');

                lTransfertReceiptHeader.Reset();
                CurrPage.SetSelectionFilter(lTransfertReceiptHeader);
                if lTransfertReceiptHeader.FindFirst() then
                    repeat
                        lTransfertReceiptLine.Reset();
                        lTransfertReceiptLine.SetRange("Document No.", lTransfertReceiptHeader."No.");
                        if lTransfertReceiptLine.FindFirst() then
                            repeat
                                lsalesline.init();
                                lsalesline."Document Type" := lsalesline."Document Type"::order;
                                lsalesline."Document No." := lSalesHeader."No.";
                                lsalesline."Line No." := lsalesline.GetLineNo(lSalesHeader."No.");
                                lsalesline.Type := lsalesline.type::item;
                                lsalesline.validate("No.", lTransfertReceiptLine."Item No.");
                                lsalesline.BarCode := lTransfertReceiptLine.BarCode;
                                lsalesline.Validate("Location Code", lSalesHeader."Location Code");
                                lsalesline.Validate(Quantity, lTransfertReceiptLine.Quantity);
                                lsalesline."Ticket Line Type" := lsalesline."Ticket Line Type"::"Cash Ticket";
                                lSalesLine."Rcp Transfer order No." := lTransfertReceiptHeader."No.";
                                lsalesline.Insert(true);
                                IncrementQty(lTransfertReceiptLine."Item No.", lTransfertReceiptLine.Quantity);
                                counter += 1;
                                Progress.Update(1, lTransfertReceiptLine."Document No.");
                                Progress.Update(2, lTransfertReceiptLine."Item No.");
                                Progress.Update(3, ROUND(Counter / lTransfertReceiptLine.COUNT * 10000, 1));
                            until lTransfertReceiptLine.Next() = 0;
                    until lTransfertReceiptHeader.Next() = 0;
                Progress.Close();
                lSalesHeader.CalcFields("Ticket Amount", "Total Amount TTC");
                Message('Traitement terminé');
                CurrPage.Update();
            end;
        end;
    end;

    procedure SetTicketData(pTicketNo: Code[20]; pLocationCode: code[20])
    begin
        SalesTicketNo := pTicketNo;
        LocationCode := pLocationCode;
    end;

    local procedure IncrementQty(pItemNo: Code[20]; pCurrentQty: Decimal)
    //<<WDC03
    var
        lSalesLine: Record "Sales Line";
    begin
        lSalesLine.Reset();
        lSalesLine.SetRange("Document Type", lSalesLine."Document Type"::Order);
        lSalesLine.SetRange("Document No.", SalesTicketNo);
        lSalesLine.SetRange("No.", pItemNo);
        if lSalesLine.Count > 1 then
            if lSalesLine.FindFirst() then begin
                lSalesLine.Validate(Quantity, lSalesLine.Quantity + pCurrentQty);
                lSalesLine.Modify();
                if lSalesLine.Next() > 0 then
                    repeat
                        lSalesLine.Delete(true);
                    until lSalesLine.next = 0;
            end;
    end;

    var
        SalesTicketNo: Code[20];
        LocationCode: Code[10];
        counter: Integer;
        Progress: Dialog;
}
