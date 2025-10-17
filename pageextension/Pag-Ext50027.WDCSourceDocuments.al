pageextension 50027 "WDC Source Documents" extends "Source Documents"
{
    layout
    {
        addafter("Destination No.")
        {
            field("Vendor Name"; Rec."Vendor Name")
            {
                ApplicationArea = all;
            }
        }
    }
    trigger OnOpenPage()
    var
    begin
        rec.setFilter("Source Document", '<>%1', Rec."Source Document"::"Sales Return Order");

    end;

    trigger OnAfterGetRecord()
    var
        lVendor: record Vendor;
    begin
        if Rec."Source Document" = Rec."Source Document"::"Purchase Order" then
            if lvendor.Get(rec."Destination No.") then
                rec."Vendor Name" := lVendor.Name;

    end;


}
