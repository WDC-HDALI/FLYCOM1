pageextension 50014 "WDC Shipping Agents" extends "Shipping Agents"
{

    layout
    {
        addafter(Name)
        {
            field(CIN; Rec.CIN)
            {
                ApplicationArea = all;
            }
        }
    }
}
