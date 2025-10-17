page 50041 "WDC Closed Payment List"
{
    ApplicationArea = All;
    CaptionML = ENG = 'Closed Payment List', FRA = 'Liste paiements clôturés';
    PageType = list;
    CardPageId = 50042;
    RefreshOnActivate = true;
    SourceTable = "WDC Open Payments";
    SourceTableView = sorting("No.") where(Status = filter(2 | 3));
    UsageCategory = Lists;

    layout
    {
        area(content)
        {
            group(searchgroup)
            {
                CaptionML = ENU = 'Filters', FRA = 'Filtres';

                field(CustomerNameFilter; CustomerNameFilter)
                {
                    CaptionML = ENU = 'Customer Name', FRA = 'Nom client';
                    Editable = true;
                    ApplicationArea = all;
                    trigger OnValidate()
                    begin
                        Window.Open('Filtre en cours..');
                        CurrentPageFilter();
                        Window.Close();
                    end;
                }

            }
            repeater(General)
            {
                Editable = false;
                field("No.";
                Rec."No.")
                {
                    ApplicationArea = all;
                    Editable = false;

                }
                field("Customer No."; Rec."Customer No.")
                {
                    ApplicationArea = all;

                }
                field("Customer Name"; Rec."Customer Name")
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
                    AssistEdit = true;
                }
                field(LocationCode; Rec."Location Code")
                {
                    ApplicationArea = all;
                }
                field("Linked Amount"; Rec."Linked Amount")
                {
                    ApplicationArea = all;
                    AssistEdit = true;
                }

                field("Remaining Amount"; Rec."Remaining Amount")
                {
                    ApplicationArea = all;

                }
                field("Piece No."; Rec."Piece No.")
                {
                    ShowMandatory = true;
                    ApplicationArea = all;
                }

                field(DueDate; rec."Due Date")
                {
                    ApplicationArea = all;
                }
                field("Posting Date"; Rec."Posting Date")
                {
                    ApplicationArea = all;

                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = all;
                }
                field(Cashier; Rec.Cashier)
                {
                    ApplicationArea = all;
                }

                field("Created By User ID"; Rec."Created By User ID")
                {
                    ApplicationArea = all;
                }

            }

        }

    }
    actions
    {
        area(Processing)
        {
            action(ReceipPayment)
            {
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                CaptionML = ENG = 'Receipt Payment', FRA = 'Réçu de paiement ';
                Image = Print;
                ApplicationArea = All;
                //  Enabled = (Rec.Status = Rec.Status::Released);
                trigger OnAction()
                var
                    lReceipPayment: Report "WDC Receipt Payment";
                    lOpenPayment: record "WDC Open Payments";
                begin
                    Clear(lOpenPayment);
                    lOpenPayment.SetRange("No.", Rec."No.");
                    if lOpenPayment.FindFirst() then begin
                        lReceipPayment.SetTableView(lOpenPayment);
                        lReceipPayment.Run;
                    end;
                end;
            }
        }
    }
    trigger OnAfterGetRecord()
    Var
        lSalespersonPurch: record "Salesperson/Purchaser";
        lUserSetup: Record "User Setup";
    Begin
        lUserSetup.Get(UserId);
        lSalespersonPurch.RESET;
        lSalespersonPurch.SetRange("Current Connected User", UserId);
        If lSalespersonPurch.FindSet() Then begin
            if (lSalespersonPurch."Store Manager" = false) and (lSalespersonPurch."Super Admin" = false) then begin//WDC04
                Rec.SetFilter("Location Code", lSalespersonPurch."Default Location Code"); //WDC03
            end else if (lSalespersonPurch."Store Manager") and (lSalespersonPurch."Super Admin" = false) then
                    Rec.SetFilter("Location Code", lSalespersonPurch."Default Location Code");//WDC04
        end else if (lUserSetup."Is Accounter" = false) then begin
            if lSalespersonPurch."Current Connected User" = '' then
                Page.RunModal(50007);//WDC02
        end;
    end;

    trigger OnOpenPage()
    var
        lSalespersonPurch: record "Salesperson/Purchaser";
        lUserSetup: Record "User Setup";
    Begin
        lUserSetup.Get(UserId);
        lSalespersonPurch.RESET;
        lSalespersonPurch.SetRange("Current Connected User", UserId);
        If lSalespersonPurch.FindSet() Then begin
            if (lSalespersonPurch."Store Manager" = false) and (lSalespersonPurch."Super Admin" = false) then begin//WDC04
                Rec.SetFilter("Location Code", lSalespersonPurch."Default Location Code"); //WDC03
            end else if (lSalespersonPurch."Store Manager") and (lSalespersonPurch."Super Admin" = false) then
                    Rec.SetFilter("Location Code", lSalespersonPurch."Default Location Code");//WDC04
        end else if (lUserSetup."Is Accounter" = false) then begin
            if lSalespersonPurch."Current Connected User" = '' then
                Page.RunModal(50007);//WDC02
        end;
    end;

    local procedure CurrentPageFilter()
    begin
        Rec.SetFilter(Rec."Customer Name", CustomerNameFilter);
        CurrPage.Update(false);
    end;

    var
        CustomerNameFilter: text[100];
        Window: Dialog;
}
