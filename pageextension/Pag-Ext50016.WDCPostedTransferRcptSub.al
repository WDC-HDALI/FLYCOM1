pageextension 50016 "WDC Posted Transfer Rcpt. Sub" extends "Posted Transfer Rcpt. Subform"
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
