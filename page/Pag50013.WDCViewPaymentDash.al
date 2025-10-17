page 50013 "WDC View Payment Dash"
{
    //*************** Documentation *******************
    //WDC01  CHG 17/07/2024 Add filter to this page to show cashier only payment of the day 

    ApplicationArea = All;
    CaptionML = ENU = 'Payment Dash', FRA = 'Paiements';
    PageType = ListPart;
    SourceTable = "WDC Payments Ticket";
    RefreshOnActivate = true;
    Editable = false;
    ShowFilter = false;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Payment Type"; Rec."Payment Type")
                {
                    ToolTip = 'Specifies the value of the Payment Type field.';
                }
                field("Order No."; Rec."Order No.")
                {
                    ToolTip = 'Specifies the value of the Banque field.';
                    Editable = false;
                    CaptionML = ENG = 'Ticket No.', FRA = 'N° ticket';
                }
                field(Cashier; Rec.Cashier)
                {
                    ToolTip = 'Specifies the value of the Banque field.';
                    Editable = false;
                    CaptionML = ENG = 'Cashier', FRA = 'Caissier';
                }
                field("Sell-to Customer No."; Rec."Sell-to Customer No.")
                {
                    ApplicationArea = all;
                    CaptionML = ENG = 'Customer No.', FRA = 'N° Client';
                }

                field("Paiement Amount"; Rec.Amount)
                {
                    ToolTip = 'Spescifies the value of the Paiement field.';
                    trigger OnValidate()
                    var
                        lSalesHeader: Record "Sales Header";
                        lSalesLine: record "Sales Line";
                    begin
                        lSalesHeader.Reset();
                        lSalesHeader.SetRange(lSalesHeader."No.", rec."Order No.");
                        lSalesHeader.SetRange("Document Type", lSalesHeader."Document Type"::Order);
                        If lSalesHeader.FindSet() then begin
                            lSalesHeader.CalcFields("Ticket Amount", "Customer Casch Amount");
                            CurrPage.Update();
                        end;

                    end;

                }
                field("Amount received"; Rec."Amount received")
                {
                    Visible = false;
                }
                field("Piece No."; Rec."Piece No.")
                {
                }
                field("Due Date"; Rec."Due Date")
                {
                    ToolTip = 'Specifies the value of the Piece No. field.';
                }
                field("sell-to customerNo."; Rec."Sell-to Customer No.")
                {
                    ToolTip = 'Specifies the value of the Paiement field.';
                }
                field("bank code"; Rec."Bank code")
                {
                    ToolTip = 'Specifies the value of the Banque field.';
                }
                field("bank Name"; Rec."Bank Name")
                {
                    ToolTip = 'Specifies the value of the Banque field.';
                    Editable = false;
                }
            }
        }
    }

    //<<WDC01
    trigger OnOpenPage()
    var
        lSalesHeader: Record "Sales Header";
        lSalespersonPurch: record "Salesperson/Purchaser";
    begin
        rec.SetFilter("Payment Type", '<>%1', rec."Payment Type"::" ");

        lSalespersonPurch.RESET;
        lSalespersonPurch.SetRange("Current Connected User", UserId);
        If lSalespersonPurch.FindFirst() Then begin
            if lSalespersonPurch."Store Manager" = false then begin
                Rec.SetRange("Location Code", lSalespersonPurch."Default Location Code");
                rec.SetRange("Posting Date", WorkDate());
            end
            else
                Rec.SetRange("Location Code", lSalespersonPurch."Default Location Code");

        end;
    end;
    //>>WDC01
}

