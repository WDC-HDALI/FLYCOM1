pageextension 50003 "WDC Sales & Receivables Setup" extends "Sales & Receivables Setup"
{
    layout
    {
        addafter(General)
        {
            group(RS)
            {
                Caption = 'Retenu à la source';
                field("Taux RS"; Rec."Taux RS")
                {
                    ApplicationArea = All;
                }
                field("Base Amount Min RS"; Rec."Base Amount Min RS")
                {
                    ApplicationArea = All;
                }
                field("Max cash amount"; Rec."Max cash amount")
                {
                    ApplicationArea = All;
                }
                field("Adjust need return qty"; Rec."Adjust need return qty")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnOpenPage()
    var
        UserPermissions: Codeunit "User Permissions";
        Err001: TextConst FRA = 'Seul le super administrateur peut ouvrir les paramètres avancés !', ENG = 'Only super user can open Advanced Settings!';
    begin
        if not UserPermissions.IsSuper(UserSecurityId()) then
            Error(err001);
    end;
}