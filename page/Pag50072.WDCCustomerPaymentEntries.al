page 50072 "WDC Customer Payment Entries"
{
    ApplicationArea = All;
    CaptionML = ENU = 'Extract Customer', FRA = 'Extraits clients';
    PageType = List;
    SourceTable = "WDC Customer Payment Entries";
    DeleteAllowed = false;
    ModifyAllowed = false;
    InsertAllowed = false;
    UsageCategory = History;
    layout
    {
        area(Content)
        {
            repeater(General)
            {
                Editable = false;
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = all;
                }

                field("Document No."; Rec."Document No.")
                {
                    ApplicationArea = all;
                    trigger OnDrillDown()
                    var
                        lTicketCard: page "WDC Sales Ticket Card";
                        lOpenPaymentCard: page "WDC Open Payment Card";
                        lTicketPayments: page "WDC Tickets Payments";
                        lSalesHeader: Record "Sales Header";
                        lWdcOpenPayment: record "WDC Open Payments";
                        lWdcticketPayment: Record "WDC Payments Ticket";
                    begin
                        if rec."Line Type" = rec."Line Type"::Sales then begin
                            lSalesHeader.Reset();
                            lSalesHeader.SetRange(lSalesHeader."Document Type", lSalesHeader."Document Type"::Order);
                            lSalesHeader.SetRange("No.", Rec."Document No.");
                            if lSalesHeader.FindFirst() then begin
                                lTicketCard.SetTableView(lSalesHeader);
                                lTicketCard.Run();
                            end;
                        end else if rec."Line Type" = rec."Line Type"::"Open Payment" then begin
                            lWdcOpenPayment.Reset();
                            lWdcOpenPayment.SetRange("No.", rec."Document No.");
                            if lWdcOpenPayment.FindFirst() then begin
                                lOpenPaymentCard.SetTableView(lWdcOpenPayment);
                                lOpenPaymentCard.Run();
                            end;
                        end else if rec."Line Type" = rec."Line Type"::Payment then begin
                            lWdcticketPayment.Reset;
                            lWdcticketPayment.SetRange("Cust. Payment entry No.", rec."Entry No.");
                            if lWdcticketPayment.FindFirst() then begin
                                lTicketPayments.SetTableView(lWdcticketPayment);
                                lTicketPayments.Run();
                            end;

                        end;
                    end;
                }
                field("Piece No."; Rec."Piece No.")
                {
                    ApplicationArea = all;
                }

                field("Posting Date"; Rec."Posting Date")
                {
                    ApplicationArea = all;
                }
                field("Line Type"; Rec."Line Type")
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
                field(Cumul; Rec.Cumul)
                {
                    ApplicationArea = all;
                    Style = Strong;
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = all;
                    Editable = true;
                }
                field("Customer No."; Rec."Customer No.")
                {
                    ApplicationArea = all;
                }
                field("Customer Name"; Rec."Customer Name")
                {
                    ApplicationArea = all;
                }
                field("Source Table"; Rec."Source Table")
                {
                    ApplicationArea = all;
                }
                field(Cashier; Rec.Cashier)
                {
                    ApplicationArea = all;
                }
                field("Location Code"; Rec."Location Code")
                {
                    ApplicationArea = all;
                }
                field("SalesPerson Code"; Rec."SalesPerson Code")
                {
                    ApplicationArea = all;
                }
                field("Due Date"; Rec."Due Date")
                {
                    ApplicationArea = all;
                }
                field("Bank code"; Rec."Bank code")
                {
                    ApplicationArea = all;
                }
                field("Bank Name"; Rec."Bank Name")
                {
                    ApplicationArea = all;
                }
            }
        }
    }


    var
        CustomerNoFilter: code[20];
        DateFilter: Date;

}
