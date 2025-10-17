pageextension 50028 "WDC Warehouse Employees" extends "Warehouse Employees"
{
    trigger OnOpenPage()
    var
        UserPermissions: Codeunit "User Permissions";
        Err001: TextConst FRA = 'Seul le super administrateur peut ouvrir les paramètres avancés !', ENG = 'Only super user can open Advanced Settings!';

    begin
        if not UserPermissions.IsSuper(UserSecurityId()) then
            Error(Err001);
    end;
}
