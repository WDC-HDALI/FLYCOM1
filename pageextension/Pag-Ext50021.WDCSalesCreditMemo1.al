pageextension 50021 "WDC Sales Credit Memo1" extends "Sales Credit Memo"
{

    actions
    {

        addafter("P&osting")
        {
            action(GetInvoicePostedLine)
            {
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                ApplicationArea = Suite;
                CaptionML = ENG = 'Get Invoice Posted Line', FRA = 'Extraire lignes facture enregistrée';
                Ellipsis = true;
                Image = ReverseLines;
                Enabled = Rec.Status <> Rec.Status::Released;
                trigger OnAction()
                begin
                    ExtractInvoicedLine();
                end;
            }
        }

    }

    procedure ExtractInvoicedLine()
    var
        lSalesInvLine: Record "Sales Invoice Line";
    begin
        Clear(TicketList);
        lSalesInvLine.Reset();
        lSalesInvLine.SetCurrentKey("Document No.", "Line No.");
        lSalesInvLine.SetRange("Sell-to Customer No.", Rec."Sell-to Customer No.");
        if lSalesInvLine.FindSet() then begin
            repeat
                lSalesInvLine.setfilter("Quantity", '>%1', 0);
                lSalesInvLine.CalcFields("Credit Memo Qty");
                lSalesInvLine.CalcFields("Qty to Credit");
                lSalesInvLine."Qty open to credit" := lSalesInvLine.Quantity - (lSalesInvLine."Qty to credit" + lSalesInvLine."Credit Memo Qty");
                lSalesInvLine.Modify();
            until lSalesInvLine.Next() = 0;
            TicketList.SetTableView(lSalesInvLine);
            TicketList.SetDocumentNO(Rec."No.");
            TicketList.RUN;
        end;

    end;

    var
        TicketList: page "WDCExtract Posted Invoice Line";

}
