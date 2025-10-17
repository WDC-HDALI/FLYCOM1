
//***********Documentation ********************
//WDC01  CHG  17/05/2024  Create This Current Object
//WDC02  HD   01/07/2024  Add Action
//WDC03  CHG  11/10/2024  Add Actions 
//WDC04  CHG  15/10/2024  Add Actions
page 50067 "WDC Treasurer Rolcenter"
{
    CaptionML = ENG = 'Treasurer Rolcenter', FRA = 'Tableau de bord Trésorie';
    PageType = RoleCenter;
    refreshonactivate = true;

    layout
    {
        area(rolecenter)
        {
            part(Control1901851508; "WDC Ticket Manager Recap")
            {
                AccessByPermission = TableData "Sales Shipment Header" = R;
                ApplicationArea = Basic, Suite;
                UpdatePropagation = Both;
            }
        }
    }
    actions
    {
        area(creation)
        {
            action("Payment Application")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Ticket Payment Application', FRA = 'Lettrage réglement client';
                Image = List;
                RunObject = Page "WDC Customer Filter";
                RunPageMode = Create;
            }

        }

        area(Processing)
        {
            action("Cashier Receips")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Cashier Receips', FRA = 'Recette des caisses';
                Image = Document;
                RunObject = report "WDC Cashiers Receips";
                RunPageMode = View;
            }
            action(PaymentList)
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Payment List', FRA = 'Liste des paiements';
                Image = Document;
                RunObject = Page "WDC Payments";
                RunPageMode = View;
                ToolTip = 'Liste des paiements';

            }
            action("Customers")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Customer List', FRA = 'Clients';
                Image = List;
                RunObject = Page "Customer List";
                RunPageMode = View;
                ToolTip = 'Customer List';
            }
            action("Cash journal")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Cash Journal List', FRA = 'Journal de caisse';
                Image = Document;
                RunObject = Page "WDC Cash journal list";
                RunPageMode = View;
            }
            action("Ticket List")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Tickets List', FRA = 'Liste des tickets';
                Image = Document;
                RunObject = Page "WDC Sales Ticket List";
                RunPageMode = View;
                ToolTip = 'Ticket List';
            }
            action("Recovery Ticket List")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Recovery Tickets List', FRA = 'Liste des tickets recouvrement';
                Image = Document;
                RunObject = Page "WDC Recovery Ticket List";
                RunPageMode = View;
                ToolTip = 'Recovery Ticket List';
            }
            action("Archive Sales Ticket")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Archive Sales', FRA = 'Historique ventes Caisse';
                Image = List;
                RunObject = Page "WDC Archive Sales Ticket";
                RunPageMode = View;
            }

            action("Ticket ReturnList")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Ticket returns List', FRA = 'Liste retours caisse';
                Image = Document;
                RunObject = Page "WDC return Ticket List";
                RunPageMode = View;
            }
            action("Open Payment")
            {
                ApplicationArea = all;
                CaptionML = ENG = 'Open Payments', FRA = 'Avances et paiements ouverts';
                Image = List;
                RunObject = Page "WDC Open Payment List";
                RunPageMode = View;
            }
            action("Closed Payment")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Closed Payments', FRA = 'Avances et paiements Clôturés';
                Image = List;
                RunObject = Page "WDC Closed Payment List";
                RunPageMode = View;
            }
            action("Vendor Detail Trial Balance FR ")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Vendor Detail Trial Balance FR', FRA = 'Grand livre fournisseur';
                Image = List;
                RunObject = Report "Vendor Detail Trial Balance FR";
                RunPageMode = View;
            }
            action("Purchase Order")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Purchase Order', FRA = 'Commande achat';
                Image = List;
                RunObject = page "Purchase Order";
                RunPageMode = View;
            }
            action("Purchase Invoice")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Purchase Invoice', FRA = 'Facture achat';
                Image = List;
                RunObject = page "Purchase Invoice";
                RunPageMode = View;
            }
            action("Posted Purchase Invoice")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Posted Purchase Invoice', FRA = 'Facture achat enregistrée';
                Image = List;
                RunObject = page "Posted Purchase Invoice";
                RunPageMode = View;
            }
            action("Satistics Receipt")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = '"WDC Satistics Receipt"', FRA = 'Statistique des recettes';
                Image = List;
                RunObject = report "WDC Satistics Receipt";
                RunPageMode = View;
            }
        }
    }
}


