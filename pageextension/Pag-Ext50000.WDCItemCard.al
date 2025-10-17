pageextension 50000 "WDC Item Card" extends "Item Card"
{
    //WDC01  CHG  05/09/2024 Add new Fields

    layout
    {
        addafter("No.")
        {
            field("BarCode"; Rec.BarCode)
            {
                ApplicationArea = All;
            }
        }
        addafter(Description)
        {
            field("Description2"; Rec."Description 2")
            {
                ApplicationArea = all;
            }
        }
        addafter("Item Category Code")
        {
            field(SubCategorie; Rec.SubCategorie)
            {
                ApplicationArea = all;
            }
            //09/01/2024
            field(Marque; Rec.Marque)
            {
                ApplicationArea = all;
            }
            field(Rayon; Rec.Rayon)
            {
                ApplicationArea = all;
            }
            field("DocTech Item"; Rec."DocTech Item")
            {
                ApplicationArea = all;
            }

        }
        modify("Item Category Code")
        {
            CaptionML = FRA = 'Code Famille';
        }
        addafter(Replenishment)
        {
            group("Day of Sales")
            {
                Editable = false;
                field("Start Period Date"; Rec."Start Period Date")
                {
                    ApplicationArea = all;
                }
                field("End Period Date"; Rec."End Period Date")
                {
                    ApplicationArea = all;
                }
                field(DOS; Rec."Dos")
                {
                    ApplicationArea = all;
                }
                field(QtyToOrder; Rec."Qté à commander")
                {
                    ApplicationArea = all;
                }
            }
        }
        addafter("Unit Cost")
        {
            field("Unit Cost of Sales"; rec."Unit Cost of Sales")
            {
                ApplicationArea = all;
            }
        }
        //<<WDC01
        addfirst("Prices & Sales")
        {
            field(SalesPrice; Rec.SalesPrice)
            {
                ApplicationArea = all;
            }
            field(MarginCoefficient; Rec."Margin Coefficient")
            {
                Editable = rec.SalesPrice = rec.SalesPrice::"Margin Coefficient";
                ApplicationArea = all;

            }
            field(MarginAmount; Rec."Margin Amount")
            {
                Editable = rec.SalesPrice = rec.SalesPrice::"Margin Amount";
                ApplicationArea = all;
            }
            field("Ticket Unit Price Editable"; Rec."Ticket Unit Price Editable")
            {
                ApplicationArea = all;
            }
        }
        //>>WDC01


    }
    actions
    {
        modify(ItemsByLocation)
        {
            Visible = false;
        }
    }
    trigger OnOpenPage()
    var
        lUserSetup: Record "User Setup";
        ltext001: TextConst ENU = 'You are not authorized to view this page',
                            FRA = 'Vous n''êtes pas autorisé à voir cette page';
    begin
        if lUserSetup.Get(UserId) then
            if (lUserSetup.Cashier) and (Not lUserSetup."Is Manager") then
                Error(ltext001);
    end;
}