pageextension 50015 "WDC Posted TransShpt Sub" extends "Posted Transfer Shpt. Subform"
{
    layout
    {
        addbefore("Item No.")
        {
            field(BarCode; Rec.BarCode)
            {
                ApplicationArea = all;
            }
        }
    }

}
