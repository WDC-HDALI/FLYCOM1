report 50020 "WDC Item Stock by Location"
{
    ApplicationArea = All;
    CaptionML = ENG = 'Item Stock by Location', FRA = 'Stock articles par magasin';
    UsageCategory = ReportsAndAnalysis;
    RDLCLayout = './.vscode/src/Report/RDLC/ItemStock.rdlc';

    dataset
    {
        dataitem(Location; Location)
        {
            DataItemTableView = sorting(Code);
            column(LocationCode; Location.Code)
            {
            }
            column(UserSetup_IsManager; UserSetup."Is Manager")
            {
            }
            dataitem(Item; Item)
            {
                RequestFilterFields = "No.", BarCode;
                column(No_; "No.")
                {
                }
                column(BarCode; BarCode)
                {
                }
                column(Description; Description)
                {
                }
                column(Item_Category_Code; "Item Category Code")
                {
                }
                column(Inventory; Item.Inventory)
                {
                }
                trigger OnAfterGetRecord()
                var
                    lSalespersonPurch: record "Salesperson/Purchaser";
                begin
                    Item.SetFilter("Location Filter", Location.Code);
                    Item.CalcFields(Inventory);
                end;
            }
            trigger OnPreDataItem()
            var
                lSalespersonPurch: record "Salesperson/Purchaser";
                lUserSetup: record "User Setup";
            begin
                Location.SetFilter(Code, CodeFilter);
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(content)
            {
                group(Filters)
                {
                    CaptionML = ENG = 'Filters', FRA = 'filtres';
                    field(CodeFilter; CodeFilter)
                    {
                        CaptionML = ENG = 'Location Code', FRA = 'Code magasin';
                        TableRelation = Location where("Enable to Caisse" = filter(true));
                        ApplicationArea = all;
                        trigger OnValidate()
                        Var
                            lSalespersonPurch: record "Salesperson/Purchaser";
                            lUserSetup: record "User Setup";
                            lText001: TextConst ENU = 'You are not authorized to select this location.',
                                                FRA = 'Vous n''êtes pas autorisé à sélectionner ce magasin.';
                        begin
                            lUserSetup.get(UserId);
                            if lUserSetup.Cashier then begin
                                lSalespersonPurch.RESET;
                                lSalespersonPurch.SetRange("Current Connected User", UserId);
                                If lSalespersonPurch.FindSet() Then begin
                                    If CodeFilter <> lSalespersonPurch."Default Location Code" then
                                        Error(lText001);
                                    CodeFilter := lSalespersonPurch."Default Location Code";
                                end;
                            end;
                        end;
                    }
                }
            }
        }
        trigger OnInit()
        var
            lSalespersonPurch: record "Salesperson/Purchaser";

        begin
            UserSetup.get(UserId);
            if UserSetup.Cashier then begin
                lSalespersonPurch.RESET;
                lSalespersonPurch.SetRange("Current Connected User", UserId);
                If lSalespersonPurch.FindSet() Then begin
                    If lSalespersonPurch."Default Location Code" <> '' then
                        CodeFilter := lSalespersonPurch."Default Location Code";
                end;
            end;

        end;
    }
    var
        CodeFilter: Code[100];
        UserSetup: record "User Setup";
}