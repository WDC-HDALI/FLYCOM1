pageextension 50024 "WDC Roles" extends "Roles"
{
    trigger OnOpenPage()
    var
        UserPermissions: Codeunit "User Permissions";
        lUsersettings: record "User Settings";
        lUserSetup: Record "User Setup";
        Err001: TextConst ENG = 'Only super user can open Advanced Settings!', FRA = 'Seul le super administrateur peut ouvrir les paramètres avancés !';
    begin
        lUserSetup.get(UserId);
        if not UserPermissions.IsSuper(UserSecurityId()) then
            Error(Err001);
    end;
}