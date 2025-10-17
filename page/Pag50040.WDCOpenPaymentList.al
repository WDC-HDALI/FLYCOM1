page 50040 "WDC Open Payment List"
{
    ApplicationArea = All;
    CaptionML = ENG = 'Open Payment List', FRA = 'Avance et paiement ouverts';
    PageType = list;
    CardPageId = 50039;
    RefreshOnActivate = true;
    SourceTable = "WDC Open Payments";
    SourceTableView = sorting("No.") where(Status = filter("WDC Open Payment Status"::Open | "WDC Open Payment Status"::Released));
    UsageCategory = Lists;
    //Editable = false;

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
                field("No."; Rec."No.")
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
                field(Amount; Rec.Amount)
                {
                    ApplicationArea = all;
                }

                field("Linked Amount"; Rec."Linked Amount")
                {
                    ApplicationArea = all;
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

                field("Starting balance"; Rec."Starting balance")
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

    trigger OnAfterGetRecord()
    Var
        lSalespersonPurch: record "Salesperson/Purchaser";
        lUserSetup: Record "User Setup";
    Begin
        lUserSetup.Get(UserId);
        lSalespersonPurch.RESET;
        lSalespersonPurch.SetRange("Current Connected User", UserId);
        If lSalespersonPurch.FindSet() Then begin
            if (lSalespersonPurch."Store Manager" = false) and (lSalespersonPurch."Super Admin" = false) then begin
                Rec.SetFilter("Location Code", lSalespersonPurch."Default Location Code");
            end else if (lSalespersonPurch."Store Manager") and (lSalespersonPurch."Super Admin" = false) then
                    Rec.SetFilter("Location Code", lSalespersonPurch."Default Location Code");
            if lSalespersonPurch."Current Connected User" = '' then
                Page.RunModal(50007);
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
            if (lSalespersonPurch."Store Manager" = false) and (lSalespersonPurch."Super Admin" = false) then begin
                Rec.SetFilter("Location Code", lSalespersonPurch."Default Location Code");
            end else if (lSalespersonPurch."Store Manager") and (lSalespersonPurch."Super Admin" = false) then
                    Rec.SetFilter("Location Code", lSalespersonPurch."Default Location Code");
        end else if (lUserSetup."Is Accounter" = false) then begin
            if lSalespersonPurch."Current Connected User" = '' then
                Page.RunModal(50007);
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
