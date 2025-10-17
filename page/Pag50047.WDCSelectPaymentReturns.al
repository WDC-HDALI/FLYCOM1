page 50047 "WDC Select Payment Returns "
{
    ApplicationArea = All;
    CaptionML = ENU = 'Select Customer Payment', FRA = 'Sélectionner paiement';
    PageType = List;
    SourceTable = "WDC Open Payments";
    SourceTableView = where(Status = filter("WDC Open Payment Status"::Released),
                                  "Payment Type" = filter("WDC Payment Type"::"Return Amount"),
                                  "Remaining Amount" = filter(<> 0));
    RefreshOnActivate = true;
    CardPageId = "WDC Open Payment Card";
    Editable = false;

    layout
    {
        area(content)
        {
            group(Control)
            {
                field(TotalToPay; TotalToPay)
                {
                    CaptionML = ENU = 'Total Amount to apply', FRA = 'Montant Total à letter';
                    ApplicationArea = all;
                }

            }
            repeater(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = all;

                }
                field("Payment Type"; Rec."Payment Type")
                {
                    ApplicationArea = all;
                }

                field(Amount; Rec.Amount)
                {
                    ApplicationArea = all;

                }
                field("Linked Amount"; rec."Linked Amount")
                {
                    ApplicationArea = all;

                }
                field("Remaining Amount"; rec."Remaining Amount")
                {
                    ApplicationArea = all;

                }
                field("Piece No."; Rec."Piece No.")
                {
                    ApplicationArea = all;
                }
                field("Due Date"; Rec."Due Date")
                {
                    ApplicationArea = all;
                }
                field("sell-to customerNo."; Rec."Customer No.")
                {
                    ApplicationArea = all;
                }
                field("bank code"; Rec."Bank code")
                {
                    ApplicationArea = all;
                }
                field("bank Name"; Rec."Bank Name")
                {
                    Editable = false;
                    ApplicationArea = all;
                }
                field(Status; Rec.Status)
                {
                    Editable = false;
                    ApplicationArea = all;
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action("Application Payment")
            {
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                CaptionML = ENG = 'Application return', FRA = 'Lettrer retour';
                Image = PaymentJournal;
                ApplicationArea = All;
                trigger OnAction()
                var
                    lPayment: Record "WDC Payments Ticket";
                    lSalesHeader: Record "Sales Header";
                    lSalespersonPurch: record "Salesperson/Purchaser";
                    Text001: TextConst FRA = 'Voulez-confirmer le lettrage du montant retour avec les tickets séléctionnés ',
                                       ENG = 'Do you confirm The link return Amount with the selected ticket!!!';

                begin
                    if Confirm(StrSubstNo(Text001)) then begin
                        Rec.TestField(Status, rec.Status::Released);
                        lSalesHeader.reset();
                        lSalesHeader.setrange("No.", DocumentNo);
                        if lSalesHeader.FindFirst() then begin
                            lSalesHeader.CalcFields("Ticket Amount");
                            lPayment.Init();
                            lPayment."Order No." := lSalesHeader."No.";
                            lPayment."Payment Type" := Rec."Payment Type";
                            if Rec."Remaining Amount" > lSalesHeader."Ticket Amount" then begin
                                lPayment.validate(Amount, lSalesHeader."Ticket Amount");
                                Rec."Remaining Amount" := rec."Remaining Amount" - lSalesHeader."Ticket Amount";
                            end else begin
                                lPayment.validate(Amount, rec."Remaining Amount");
                                rec."Remaining Amount" := 0;
                                Rec.Status := rec.Status::Closed;
                            end;
                            lPayment."Piece No." := rec."Piece No.";
                            lPayment."Due Date" := rec."Due Date";
                            lPayment.Validate("Bank code", rec."Bank code");
                            lPayment."Customer No." := Rec."Customer No.";
                            lPayment."line type" := lPayment."line type"::Payment;
                            lPayment."Line No." := GetLineNo(lPayment."Order No.");
                            lPayment."Link Open Payment No." := rec."No.";
                            If lPayment.Insert(true) then
                                rec.Modify();
                        end;

                    end;
                end;
            }
        }
    }

    Local procedure GetLineNo(docNo: code[20]): Integer
    var
        lPaiementLine: record 50000;
    begin
        lPaiementLine.Reset();
        lPaiementLine.SetRange("line Type", lPaiementLine."line Type"::Payment);
        lPaiementLine.SetRange("Order No.", docNo);
        if lPaiementLine.FindLast() then
            exit(lPaiementLine."Line No." + 10000)
        else
            exit(10000);
    end;

    trigger OnOpenPage()
    var
        lSalespersonPurch: record "Salesperson/Purchaser";
    begin
        Rec.SetFilter("Customer No.", CustomerNo);
        lSalespersonPurch.RESET;
        lSalespersonPurch.SetRange("Current Connected User", UserId);
        If lSalespersonPurch.FindFirst() Then begin
            Rec.SetRange("Location Code", lSalespersonPurch."Default Location Code");
        end;
        if SalesHeader.Get(SalesHeader."Document Type"::Order, DocumentNo) Then begin
            SalesHeader.CalcFields("Ticket Amount");
            TotalToPay := SalesHeader."Ticket Amount";
        end;
    end;

    procedure SetFilterFileds(pDocNo: code[20]; pCustomerNo: Code[20])
    var
    begin
        DocumentNo := pDocNo;
        CustomerNo := pCustomerNo;
    end;

    Var
        DocumentNo: code[20];
        TotalToPay: decimal;
        SalesHeader: Record "Sales Header";
        CustomerNo: Code[20];

}

