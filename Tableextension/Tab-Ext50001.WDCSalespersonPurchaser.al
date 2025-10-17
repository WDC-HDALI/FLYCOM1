tableextension 50001 "WDC SalespersonPurchaser" extends "Salesperson/Purchaser"
{

    //***************Documentation************************
    //WDC01  CHG  05/07/2024  Add new field
    //WDC02  CHG  07/10/2024  Add new Field 
    //WDC03  CHG  11/10/2024  Add new field 
    //WDC04  CHG  27/12/2024  Add new field

    fields
    {
        field(50000; "Staff Type"; Option)
        {
            CaptionML = ENU = 'Staff Type', FRA = 'type de personnel';
            OptionMembers = ,salesperson,Purchaser;
            OptionCaptionML = ENU = ' ,SalesPerson,Purchaser,Cashier', FRA = ',Vendeur,Acheteur,Caissier';
        }
        field(50001; "Default Location Code"; code[10])
        {
            CaptionML = ENU = 'Default Location Code', FRA = 'Code magasin par défaut';
            TableRelation = Location;
            NotBlank = true; //SH
        }
        field(50002; Password; Text[30])
        {
            CaptionML = ENU = 'Password', FRA = 'Mot de passe';
            DataClassification = CustomerContent;
            trigger OnValidate()
            var
                lSalesPersonPursh: record "Salesperson/Purchaser";
                ltext1: label 'Mot de passe invalide';
            begin
                if rec.Password <> '' Then begin
                    lSalesPersonPursh.Reset();
                    lSalesPersonPursh.Setrange(Password, rec.Password);
                    lSalesPersonPursh.SetFilter(Code, '<>%1', Rec.Code);
                    If lSalesPersonPursh.FindFirst() then
                        if lSalesPersonPursh.Password = rec.Password then
                            Error(ltext1);
                end;
            end;
        }
        field(50003; "Store Manager"; Boolean)
        {
            CaptionML = ENG = 'Store Manager', FRA = 'Gérant du magasin';
        }
        field(50004; "Current Connected User"; Text[50])
        {
            CaptionML = ENU = 'Current Connected User', FRA = 'Utilisateur actuellement connecté';
            TableRelation = "User Setup";
        }
        //<<WDC01
        field(50005; "Cashier"; Boolean)
        {
            CaptionML = ENU = 'Cashier', FRA = 'Caissier';
        }
        field(50006; "Sales Store"; Code[20])
        {
            CaptionML = ENU = 'Sales Store ', FRA = 'Magasin vente';
            TableRelation = Location;
        }
        //>>WDC01
        field(50007; "Max Discount %"; Decimal)
        {
            CaptionML = ENU = 'Max Discount %', FRA = 'Max % Remise';
            DecimalPlaces = 0 : 3;
        }
        //WDC02
        field(50008; "Spare Parts Store"; Code[20])
        {
            CaptionML = ENU = 'Spare Parts Store', FRA = 'Magasin pièces détachées';
            TableRelation = Location;
        }
        //WDC02
        //<<WDC03
        field(50009; "Super Admin"; Boolean)
        {
            CaptionML = ENU = 'Super Admin', FRA = 'Super admin';
        }
        //>>WDC03
        //<<WDC04
        field(50010; "Ticket Batch Name"; Text[20])
        {
            CaptionML = ENU = 'Ticket Batch Name', FRA = 'Nom feuille';
        }
        field(50011; "Return Batch Name"; Text[20])
        {
            CaptionML = ENU = 'Return Batch Name', FRA = 'Nom feuille retour';
        }
        field(50012; "Credit Memo Batch Name"; Text[20])
        {
            CaptionML = ENU = 'Credit Memo Batch Name', FRA = 'Nom feuille avoir';
        }
        field(50013; "Sales Depot"; Text[20])
        {
            CaptionML = ENU = 'Sales Depot', FRA = 'Dépot vente';
            TableRelation = location;
        }
        //>>WDC04
    }
    keys
    {
        key(key5; "Default Location Code")
        {
        }
    }
}