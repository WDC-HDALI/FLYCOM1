pageextension 50022 "WDC User Setup" extends "User Setup"
{
    //**************Documentation*****************
    //WDC01  CHG  02/10/2024  Create this current Object 

    layout
    {
        addlast(Control1)
        {
            field("Qty to invoice Visible"; Rec."Qty to invoice Visible")
            {
                ApplicationArea = all;
            }
            field("Allow to Receive Transfer"; Rec."Allow to receive Transfer")
            {
                ApplicationArea = all;
            }
            field("Allow to Ship Transfer"; Rec."Allow to Ship Transfer")
            {
                ApplicationArea = all;
            }
            field("Not Allow Sales Location"; Rec."Not Allow Sales Location")
            {
                ApplicationArea = all;
            }
            field("Location Agent"; Rec."Location Agent")
            {
                ApplicationArea = all;
            }
            field(Cashier; Rec.Cashier)
            {
                ApplicationArea = all;
            }
            field("Allow Item Inventory Qty"; Rec."Allow Item Inventory Qty")
            {
                ApplicationArea = all;
            }
            field("See Sales Locations Inventory"; Rec."See Sales Locations Inventory")
            {
                ApplicationArea = all;
            }
            //<<WDC.IM
            field("Is Accounter"; Rec."Is Accounter")
            {
                ApplicationArea = All;
            }
            //>>WDC.IM
            field("Is Manager"; Rec."Is Manager")
            {
                ApplicationArea = All;
            }
        }
    }
    trigger OnOpenPage()
    var
        UserPermissions: Codeunit "User Permissions";
        Err001: TextConst FRA = 'Seul le super administrateur peut ouvrir les paramètres avancés !', ENG = 'Only super user can open Advanced Settings!';
    begin
        if not UserPermissions.IsSuper(UserSecurityId()) then
            Error(Err001);
    end;




}
