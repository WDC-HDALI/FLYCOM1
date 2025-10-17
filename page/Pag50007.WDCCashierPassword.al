


page 50007 "WDC Cashier Password"
{
    //******************Documentation****************

    //WDC01 CHG 20/05/2024  Create This Current Object
    //WDC02 HD01 26/06/2024 Add Cashier Code authentification
    //WDC03 CHG  05/07/2024 Add Condition for cashier authentification with different user and add ppt cashier=true


    PageType = StandardDialog;
    DeleteAllowed = false;
    CaptionML = ENG = 'Enter Password', FRA = 'Entrer votre mot de passe';

    layout
    {
        area(Content)
        {
            field(CashierCode; CashierCode)  //WDC02
            {
                ApplicationArea = All;
                CaptionML = ENG = 'Cashier Code', FRA = 'Code caissier';
                TableRelation = "Salesperson/Purchaser" where(Cashier = const(true));//WDC03
                trigger OnValidate()
                begin
                    Clear(EnterPassword);
                end;
            }
            field(EnterPassword; EnterPassword)
            {
                ToolTip = 'Enter Password';
                ApplicationArea = All;
                CaptionML = ENG = 'Enter Password', FRA = 'Entrer votre mot de passe';
                ExtendedDatatype = Masked;
            }
        }
    }
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        SalesPurchaser: Record "Salesperson/Purchaser";
        SalesPurchaser2: Record "Salesperson/Purchaser";
        SalesPurchaser3: Record "Salesperson/Purchaser";
        lSalesHeader: Record "Sales Header";
        lTicketList: page 50001;
        lpage: page 46;
        Err01: TextConst FRA = '%1 faut  se déconnecter pour que tu puisses te connecter',
                         ENU = '%1 must log out so you can log in';
        Err02: TextConst FRA = 'Remplir votre mot de passe!!!',
                         ENU = 'Fill in your password!!!';
        Err03: TextConst FRA = 'Mot de passe invalide',
                         ENU = 'Invalid Password';
        Err04: TextConst FRA = 'Vous ne pouvez pas accéder au caisse sans connexion',
                         ENU = 'You cannot access the cash register without connection';
        Err05: TextConst FRA = 'La connexion à cette caisse est impossible : elle est déjà utilisée par un autre utilisateur.',
                         ENU = 'Connecting to this cashier is impossible: it is already being used by another user.';
        TicketRecap: page "WDC Ticket Recap";
    begin
        if CloseAction in [Action::OK] then begin

            SalesPurchaser.Reset();
            SalesPurchaser.SetRange(Code, CashierCode); //WDC02
            SalesPurchaser.SetRange(Password, EnterPassword);
            If SalesPurchaser.FindSet() THEN begin
                if (SalesPurchaser.Password <> '') then begin
                    SalesPurchaser2.Reset();
                    SalesPurchaser2.SetRange("Current Connected User", USERID);
                    SalesPurchaser2.SetFilter(Code, '<>%1', SalesPurchaser.Code);
                    if SalesPurchaser2.FindSet() then
                        Error(Err01, SalesPurchaser2.code);
                    //<<WDC03
                    SalesPurchaser3.Reset();
                    SalesPurchaser3.setRange(Code, SalesPurchaser.Code);
                    if SalesPurchaser3.FindSet() then
                        if (SalesPurchaser3."Current Connected User" <> '') OR (SalesPurchaser3."Current Connected User" = USERID) then
                            Error(Err05, SalesPurchaser3.code);
                    //>>WDC03
                    SalesPurchaser."Current Connected User" := UserId;
                    SalesPurchaser.Modify();
                    CurrPage.Update();
                end else
                    error(Err02);
            end else
                error(Err03);
        end else
            Error(Err04);

    end;

    var
        CashierCode: Code[20];
        EnterPassword: Text[30];
        SalesHeader: Record "Sales Header";
        MyPassword: Text[30];
}

