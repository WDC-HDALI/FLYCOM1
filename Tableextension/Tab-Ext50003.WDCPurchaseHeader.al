Tableextension 50003 "WDC Purchase Header" extends "Purchase Header"
{
    fields
    {
        field(50000; "Purchaser"; Code[20])
        {
            CaptionML = ENU = 'Purchaser Code',
                        FRA = 'Code acheteur';
            TableRelation = "Salesperson/Purchaser" where(Blocked = const(false), "Staff Type" = const(2));
        }

    }
}