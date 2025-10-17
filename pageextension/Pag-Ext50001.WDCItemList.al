pageextension 50001 "WDC Item List" extends "Item List"
{
    Editable = true;
    layout
    {
        addfirst(content)
        {
            group(searchgroup)
            {
                CaptionML = ENU = 'Filters', FRA = 'Filtres';
                field(DescriptionFilter; DescriptionFilter)
                {
                    CaptionML = ENU = 'Description', FRA = 'Description';
                    ApplicationArea = all;
                    trigger OnValidate()
                    begin
                        Window.Open('Filtre en cours..');
                        CurrentPageFilter();
                        Window.Close();
                    end;
                }
            }
        }

        addafter("No.")
        {
            field("BarCode"; Rec.BarCode)
            {
                ApplicationArea = All;
            }

        }

        addafter(Description)
        {
            field("Inventory Flycom"; Rec."Inventory Flycom")
            {
                ApplicationArea = all;
                Visible = IsVisibleForCashier;
                // DrillDown = false;
            }
            field("Location Inventory"; Rec."Location Inventory")
            {
                ApplicationArea = all;
                Visible = IsVisibleForManager;
                // DrillDown = false;
            }

        }
        //WDC.IM
        modify(InventoryField)
        {
            Visible = false;
        }
        modify("Production BOM No.")
        {
            Visible = false;
        }
        modify("Assembly BOM")
        {
            Visible = false;
        }
        modify("Routing No.")
        {
            Visible = false;
        }
        modify("Substitutes Exist")
        {
            Visible = false;
        }
        modify("Cost is Adjusted")
        {
            Visible = false;
        }
        modify("Unit Cost")
        {
            Visible = false;
        }
        modify("Vendor No.")
        {
            Visible = false;
        }
        modify("Replenishment System")
        {
            Visible = false;
        }
        //WDC.IM
    }
    actions
    {
        addbefore(CopyItem)
        {
            action("import att")
            {
                Promoted = true;
                PromotedIsBig = true;
                PromotedCategory = Process;
                ApplicationArea = all;
            }

            action("Calculer DOS")
            {
                Promoted = true;
                PromotedIsBig = true;
                PromotedCategory = Process;
                ApplicationArea = all;
                RunObject = Report 50004;
                image = Calculate;
            }
            action("TTC")
            {
                Promoted = true;
                PromotedIsBig = true;
                PromotedCategory = Process;
                ApplicationArea = all;
                image = Calculate;
                Visible = false;
                trigger OnAction()
                var
                    lItem: record Item;
                begin
                    lItem.get(rec."No.");
                    repeat
                        if (lItem."VAT Prod. Posting Group" = 'TVA19') OR (lItem."VAT Prod. Posting Group" = 'TVA07') then begin
                            lItem."Price Includes VAT" := true;
                            lItem.modify();
                        end;

                    until litem.Next() = 0;
                end;
            }
        }
    }
    trigger OnAfterGetRecord()
    var
        lSalespersonPurch: record "Salesperson/Purchaser";//14/01/2024
        lUserSetup: record "User Setup";
        lWarehouseEmployee: Record "Warehouse Employee";
    begin
        // lUserSetup.Get(UserId);
        // lSalespersonPurch.RESET;
        // lSalespersonPurch.SetRange("Current Connected User", UserId);
        // If lSalespersonPurch.FindSet() Then begin
        //     if (lUserSetup."Not Allow Sales Location") and (lUserSetup."Location Agent" = false) then begin
        //         rec.SetFilter("Location Filter1", '%1&<>%2&<>%3', lSalespersonPurch."Default Location Code", '*V*', 'OUMA');//WDC03
        //         rec.SetFilter("Location Filter", '<>%1&<>%2', '*V*', 'OUMA');
        //         rec.CalcFields(Inventory, "Location Inventory");
        //     end
        // end;
        // if (lUserSetup."Not Allow Sales Location") and (lUserSetup."Location Agent") then begin
        //     rec.SetFilter("Location Filter1", '<>%1&%2&<>%3', '*V*', lUserSetup."Sales Resp. Ctr. Filter", 'OUMA');//WDC03
        //     rec.SetFilter("Location Filter", '<>%1&%2', '*V*', 'OUMA');
        //     rec.CalcFields(Inventory, "Location Inventory");
        // end;
        //end;
        lUserSetup.Get(UserId);
        lSalespersonPurch.RESET;
        lSalespersonPurch.SetRange("Current Connected User", UserId);
        If lSalespersonPurch.FindSet() Then begin
            if (lUserSetup."Not Allow Sales Location") and (lUserSetup."Location Agent" = false) then begin
                rec.SetFilter("Location Filter1", lSalespersonPurch."Default Location Code");
            end
        end Else
            rec.SetFilter("Location Filter1", lUserSetup."Sales Resp. Ctr. Filter");

        rec.CalcFields("Inventory Flycom", "Location Inventory");
    end;
    //<<WDC.IM
    trigger OnOpenPage()
    var
        lUserSetup: Record "User Setup";
    begin
        IsVisibleForCashier := true;
        IsVisibleForManager := true;
        if lUserSetup.Get(UserId) then begin
            if lUserSetup.Cashier then
                IsVisibleForCashier := false;
            if lUserSetup."Is Manager" then
                IsVisibleForManager := false;
        end;

    end;

    local procedure CurrentPageFilter()
    begin
        Rec.SetFilter(Description, DescriptionFilter);
        CurrPage.Update();

    end;

    var
        descriptionFilter: text[150];
        Window: Dialog;
        IsVisibleForCashier: Boolean;
        IsVisibleForManager: Boolean;
}