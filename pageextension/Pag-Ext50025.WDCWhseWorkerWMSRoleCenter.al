pageextension 50025 "WDCWhse Worker WMS Role Center" extends "Whse. Worker WMS Role Center"
{
    actions
    {
        addafter(Movements)
        {
            action("Archive Sales Ticket")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Archive Sales', FRA = 'Historique ventes Caisse';
                Image = List;
                RunObject = Page "WDC Archive Sales Ticket";
                RunPageMode = View;
            }

            action("Exit Voutcher")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Exit Voutcher', FRA = 'Bon de sortie';
                Image = List;
                RunObject = page "Posted Transfer Shipments";
                RunPageMode = View;
            }
            action("Reception report")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = FRA = 'Rapport de transfer order', ENG = 'Transfer Ordrer Report';
                Image = List;
                RunObject = page "Posted Transfer Receipts";
                RunPageMode = View;
            }
            action("Inventory")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = FRA = 'Stock', ENG = 'Inventory';
                Image = Inventory;
                RunObject = report "WDC Item Stock by Location";
                InFooterBar = true;
            }
            action("Etiquette")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Print Item Etiquette', FRA = 'Imprimer étiquette article';
                Image = Inventory;
                RunObject = report "WDC Item Etiquette";
                InFooterBar = true;
            }


        }
    }
}


