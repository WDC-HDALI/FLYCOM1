page 50052 "WDC Calcul RS Reglement"
{
    ApplicationArea = All;
    CaptionML = ENU = 'Select Customer Payment', FRA = 'Sélectionner paiement';
    PageType = List;
    SourceTable = "WDC Open Payments";
    RefreshOnActivate = true;
    CardPageId = 50039;
    Editable = false;
    ShowFilter = false;
    UsageCategory = Lists;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("No."; Rec."No.")
                {
                    ToolTip = 'Spescifies the value of the Paiement field.';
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
        }
    }
    trigger OnOpenPage()
    var
        lSalesHeader: Record "Sales Header";
        lSalespersonPurch: record "Salesperson/Purchaser";
        lOpenPayment: record "WDC Open Payments";
        lPaymentTotal: Decimal;
        lPayment: Record "WDC Payments Ticket";
    begin
        rec.SetFilter("Payment Type", '<>%1', rec."Payment Type"::" ");

        lSalespersonPurch.RESET;
        lSalespersonPurch.SetRange("Current Connected User", UserId);
        If lSalespersonPurch.FindFirst() Then begin
            Rec.SetRange("Location Code", lSalespersonPurch."Default Location Code");
        end;
        rec.CalcFields("Linked Amount");
        rec.SetFilter("Amount", '>%1', 1000);
    end;



}

