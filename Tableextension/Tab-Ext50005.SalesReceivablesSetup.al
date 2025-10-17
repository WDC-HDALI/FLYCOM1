tableextension 50005 SalesReceivablesSetup extends "Sales & Receivables Setup"
{
    //********************Documentation********************
    //WDC01  CHG 12/11/2024  add new field 
    fields
    {


        field(50002; "Taux RS"; Decimal)
        {
            CaptionML = ENU = 'Taux RS', FRA = 'Taux RS';
            DecimalPlaces = 0 : 3;
            trigger OnValidate()
            var
                myInt: Integer;
                Err001: TextConst FRA = 'Le taux RS doit etre inferieur à 100',
                                 ENG = 'The RS rate must be less than 100';
            begin
                if "Taux RS" >= 100 then
                    Error(Err001);

            end;

        }
        field(50003; "Base Amount Min RS"; Decimal)
        {
            CaptionML = ENU = 'Base Amount Min RS', FRA = 'Montant de base Min RS';
            DecimalPlaces = 0 : 3;

        }
        //<<WDC01
        field(50004; "Max cash amount"; Decimal)
        {
            CaptionML = ENU = 'Max cash amount', FRA = 'Montant espéce maximal';
            DecimalPlaces = 0 : 3;
        }
        //>>WDC01
        field(50005; "Adjust need return qty"; Boolean)
        {
            CaptionML = ENU = 'Adjust need return qty', FRA = 'Ajuster le besoin stock retour';
        }
    }
}