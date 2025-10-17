
//***********Documentation ********************
//WDC01  CHG  17/05/2024  Create This Current Object
//WDC02  HD   01/07/2024  Add Action
//WDC03  CHG  11/10/2024  Add Actions 
//WDC04  CHG  15/10/2024  Add Actions
page 50006 "WDC Cashier Rolcenter"
{
    Caption = 'Tableau de bord caissier';
    PageType = RoleCenter;
    refreshonactivate = true;
    //DataCaptionExpression = 'Test';

    layout
    {
        area(rolecenter)
        {
            part(Control1901851508; "WDC Ticket Recap")
            {
                AccessByPermission = TableData "Sales Shipment Header" = R;
                ApplicationArea = Basic, Suite;
                UpdatePropagation = Both;


            }
            group(ConnectedUser)
            {
                CaptionML = ENG = 'Connected Cashier', FRA = 'Caissier connecté';
                part(Control76; "WDC Connected user")
                {
                    ApplicationArea = Basic, Suite;
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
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
            action("Payment")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Ticket Payments List', FRA = 'Liste paiements ticket';
                Image = List;
                RunObject = Page "WDC View Payment Dash";
                RunPageMode = View;
                ToolTip = 'Payment List';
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

            action("Items")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Items List', FRA = 'Articles';
                Image = List;
                RunObject = Page "Item List";
                RunPageMode = View;
                ToolTip = 'Item List';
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
            action("Transfer Order")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Transfer Orders', FRA = 'Ordres de transfert';
                Image = Document;
                RunObject = Page "Transfer Orders";
                RunPageMode = View;
            }

            action("Inventory mouvement")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Inventory Mouvement', FRA = 'Mouvement stock';
                Image = Document;
                RunObject = Page "WDC Movement Stock";
                RunPageMode = View;
            }

        }
        area(creation)
        {

            //<<WDC02
            action("Ticket")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Add Ticket', FRA = 'Ticket';
                Image = Document;
                RunObject = Page "WDC Sales Ticket Card";
                RunPageMode = Create;
            }
            action("Ticket return")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Cash Register Return', FRA = 'Retour caisse';
                Image = Document;
                RunObject = Page "WDC Return Ticket Card";
                RunPageMode = Create;
            }
            action("Payment Application")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Ticket Payment Application', FRA = 'Lettrage réglement client';
                Image = List;
                RunObject = Page "WDC Customer Filter";
                RunPageMode = Create;
            }
            //<<WDC02

        }
        area(Embedding)
        {
            action(LogOut)
            {
                ApplicationArea = basic, suite;
                CaptionML = ENU = 'LOG OUT', FRA = 'Déconnexion';
                Image = Log;
                RunObject = Page "WDC LogOut Cashier";
                InFooterBar = true;
            }

            action("Exit Voutcher")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Exit Voutcher', FRA = 'Bon de sortie';
                Image = List;
                RunObject = page "Posted Transfer Shipments";
                InFooterBar = true;
            }
            action("Reception report")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = FRA = 'Rapport ordre de transfert', ENG = 'Transfer Order Report';
                Image = List;
                RunObject = page "Posted Transfer Receipts";
                InFooterBar = true;
            }
            action("Inventory")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = FRA = 'Stock', ENG = 'Inventory';
                Image = Inventory;
                RunObject = report "WDC Item Stock by Location";
                InFooterBar = true;
            }
            action("Customer Amount")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = FRA = 'Solde client', ENG = 'Customer Amount';
                Image = Inventory;
                RunObject = report "WDC Customers Tickets Balance";
                InFooterBar = true;

            }
            action("Customer Archive")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Customer Archive', FRA = 'Historique client';
                Image = Archive;
                RunObject = report "WDC Customers Archive";
                InFooterBar = true;

            }
            action("Exit voucher vehicule")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Exit voutcher Vehicle', FRA = 'Bon de sortie voiture';
                Image = Document;
                RunObject = report "WDC Exit Voutcher vehicle";
                RunPageMode = View;
            }
            action("Customer History By Location")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENU = 'Customer History By Location', FRA = 'Historique client par magasin';
                Image = History;
                RunObject = report "WDC Customer HistoryByLocation";
                RunPageMode = View;
            }
        }
    }
}


