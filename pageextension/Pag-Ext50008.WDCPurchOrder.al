pageextension 50008 WDCPurchOrder extends "Purchase Order"
{
    layout
    {
        modify("Buy-from Vendor No.")
        {
            Editable = false;
        }
    }
    actions
    {
        addfirst(processing)
        {
            action("Import Purch. Lines")
            {
                ApplicationArea = All;
                Promoted = true;
                PromotedIsBig = true;
                PromotedCategory = Process;
                Image = ImportExcel;
                CaptionML = ENU = 'Import Purch. Lines', FRA = 'Importer linges achat';
                trigger OnAction()
                var
                    PurchaseLinesImport: XmlPort "WDC Purchase Lines Import";
                begin
                    Clear(PurchaseLinesImport);
                    PurchaseLinesImport.GetPurchHeaderNo(Rec."No.");
                    PurchaseLinesImport.Run();
                end;
            }

        }



    }


}
