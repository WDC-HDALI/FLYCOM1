page 50056 "WDC Tickets Payments "
{
    //********************Documentation ***************************
    //WDC01  CHG  25/12/2024  create this current objects

    ApplicationArea = All;
    CaptionML = ENU = 'Tickets Payments', FRA = 'Paiments ticket ';
    SourceTableView = sorting("Order No.");
    PageType = ListPart;
    SourceTable = "WDC Payments Ticket";
    UsageCategory = Tasks;
    RefreshOnActivate = true;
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
                field("Line Type"; Rec."Line Type")
                {
                    ApplicationArea = all;
                }
                field("Starting balance"; Rec."Starting balance")
                {
                    ApplicationArea = all;
                }
                field("Payment Type"; Rec."Payment Type")
                {
                    ApplicationArea = all;
                }
                field("Sign Amount"; Rec."Sign Amount")
                {
                    ApplicationArea = all;
                    CaptionML = ENG = 'Amount', FRA = 'Montant';

                }
                field("Piece No."; Rec."Piece No.")
                {
                    ShowMandatory = true;
                    ApplicationArea = all;
                    Editable = (Rec."Payment Type" = Rec."Payment Type"::CHEQUE) or (Rec."Payment Type" = Rec."Payment Type"::Draft) or (Rec."Payment Type" = Rec."Payment Type"::TPE);
                }
                field("Order No."; Rec."Order No.")
                {
                    ApplicationArea = all;
                    Editable = false;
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
                field("Bank code"; Rec."Bank code")
                {
                    ShowMandatory = true;
                    ApplicationArea = all;
                    Editable = (Rec."Payment Type" = Rec."Payment Type"::CHEQUE) or (Rec."Payment Type" = Rec."Payment Type"::Draft) or (Rec."Payment Type" = Rec."Payment Type"::TPE);
                }
                field("Bank Name"; Rec."Bank Name")
                {
                    Editable = false;
                    ApplicationArea = all;
                }

                field("RS Amount"; Rec."RS Amount")
                {
                    ApplicationArea = all;
                }
            }
        }
    }
    var
        p: record "Transfer Shipment Header";

}
