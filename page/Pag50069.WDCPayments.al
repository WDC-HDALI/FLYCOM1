page 50069 "WDC Payments"
{
    ApplicationArea = All;
    CaptionML = ENU = 'Tickets Payments', FRA = 'Paiments ticket ';
    SourceTableView = sorting("Line No.", "Order No.") where("Payment Type" = filter(CHEQUE | Draft | Cash | TRANSFER | RS | Discount));
    PageType = List;
    SourceTable = "WDC Payments Ticket";
    UsageCategory = Lists;
    RefreshOnActivate = true;
    Editable = false;
    DeleteAllowed = false;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Posting Date"; Rec."Posting Date")
                {
                    ApplicationArea = all;
                }
                field(Cashier; Rec.Cashier)
                {
                    ApplicationArea = all;
                }
                field("Payment Type"; Rec."Payment Type")
                {
                    ApplicationArea = all;
                }
                field("Paiement Amount"; Rec.Amount)
                {
                    ApplicationArea = all;
                }
                field("Sign Amount"; Rec."Sign Amount")
                {
                    ApplicationArea = all;
                }
                field("Piece No."; Rec."Piece No.")
                {
                    ShowMandatory = true;
                    ApplicationArea = all;
                    Editable = (Rec."Payment Type" = Rec."Payment Type"::CHEQUE) or (Rec."Payment Type" = Rec."Payment Type"::Draft) or (Rec."Payment Type" = Rec."Payment Type"::TPE);
                }
                field("Due Date"; Rec."Due Date")
                {
                    ShowMandatory = true;
                    ApplicationArea = all;
                    Editable = (Rec."Payment Type" = Rec."Payment Type"::CHEQUE) or (Rec."Payment Type" = Rec."Payment Type"::Draft) or (Rec."Payment Type" = Rec."Payment Type"::TPE);
                }
                field("sell-to customerNo."; Rec."Sell-to Customer No.")
                {
                    CaptionMl = ENG = 'Customer Name', FRA = 'Nom Client';
                    ApplicationArea = all;
                    Editable = (Rec."Payment Type" = Rec."Payment Type"::CHEQUE) or (Rec."Payment Type" = Rec."Payment Type"::Draft) or (Rec."Payment Type" = Rec."Payment Type"::TPE);
                }
                field("bank code"; Rec."Bank code")
                {
                    ShowMandatory = true;
                    ApplicationArea = all;
                    Editable = (Rec."Payment Type" = Rec."Payment Type"::CHEQUE) or (Rec."Payment Type" = Rec."Payment Type"::Draft) or (Rec."Payment Type" = Rec."Payment Type"::TPE);
                }
                field("bank Name"; Rec."Bank Name")
                {
                    Editable = false;
                    ApplicationArea = all;
                }
                field("RS Amount"; Rec."RS Amount")
                {
                    ApplicationArea = all;
                }
                field("Order No."; Rec."Order No.")
                {
                    ApplicationArea = all;
                    Editable = false;
                    // DrillDownPageId = "WDC Sales Ticket card";
                    //LookupPageId = "WDC Sales Ticket card";
                    CaptionML = FRA = 'N° Ticket', ENU = 'Ticket No.';
                    trigger OnDrillDown()
                    var
                        lSalesHeader: record "Sales Header";
                        lTicketCard: Page "WDC Sales Ticket card";
                    begin
                        lSalesHeader.Reset();
                        lSalesHeader.SetRange("No.", rec."Order No.");
                        lSalesHeader.SetRange("Ticket Type", lSalesHeader."Ticket Type"::"Cash Ticket");
                        if lSalesHeader.FindSet() then begin
                            lTicketCard.SetTableView(lSalesHeader);
                            lTicketCard.Run();
                        end;


                    end;
                }
            }
        }
    }
    trigger OnOpenPage()
    var
    begin
        rec.SetFilter("Payment Type", '<>%1', rec."Payment Type"::" ");
        IsEditable := (Rec."Payment Type" = Rec."Payment Type"::CHEQUE) or (Rec."Payment Type" = Rec."Payment Type"::Draft) or (Rec."Payment Type" = Rec."Payment Type"::TPE);
    end;

    var
        IsEditable: Boolean;
        cu: Codeunit "Sales-Post";
}
