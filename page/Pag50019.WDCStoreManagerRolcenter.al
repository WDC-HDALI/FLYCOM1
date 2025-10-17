
//***********Documentation ********************
//WDC01  CHG  17/07/2024   Create this current object
//WDC02  CHG  11/10/2024  Add Action
page 50019 "WDC Store Manager Rolcenter"
{
    Caption = 'Tableau de bord administrateur';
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
            action(PaymentList)
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Payment List', FRA = 'Liste des paiements';
                Image = Document;
                RunObject = Page "WDC Payments";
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
            action("Payment")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Tickets Payments List', FRA = 'Liste des paiements tickets';
                Image = List;
                RunObject = Page "WDC View Payment Dash";
                RunPageMode = View;
                ToolTip = 'Payment List';
            }
            action("Open Payment")
            {
                ApplicationArea = Basic, Suite;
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
            action("Ticket ReturnList")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Ticket returns List', FRA = 'Liste des retours caisse';
                Image = Document;
                RunObject = Page "WDC return Ticket List";
                RunPageMode = View;
            }
            action("Archive Sales Ticket")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Archive Sales', FRA = 'Historique ventes Caisse';
                Image = List;
                RunObject = Page "WDC Archive Sales Ticket";
                RunPageMode = View;
                ToolTip = 'Archive Sales';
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
            // action("Bank Payment")
            // {
            //     ApplicationArea = Basic, Suite;
            //     CaptionML = ENG = 'Payments to be remitted to the Bank', FRA = 'Paiements à remis en banque';
            //     Image = List;
            //     RunObject = Page "WDC Payment List";
            //     RunPageMode = View;
            // }
            action("Cashier Receips")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Cashier Receips', FRA = 'Recette des caisses';
                Image = Document;
                RunObject = report "WDC Cashiers Receips";
                RunPageMode = View;
            }
            action("Opened  Payment Slip")
            {
                ApplicationArea = Basic, Suite;
                Captionml = ENG = 'Opened Payment Slip', FRA = 'Bordereau de paiement ouvert';
                Image = List;
                RunObject = Page "WDC Opened Payment Slip";
                RunPageMode = View;
            }
            action("Released  Payment Slip")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Payment on Collection', FRA = 'Paiement à l''encaissement';
                Image = List;
                RunObject = Page "WDC Released Payment Slip";
                RunPageMode = View;
            }
            action("Validated  Payment Slip")
            {
                ApplicationArea = Basic, Suite;
                Captionml = ENG = 'Validated Payment Slip', FRA = 'Bordereau de paiement Validé';
                Image = List;
                RunObject = Page "WDC validated Payment Slip";
                RunPageMode = View;
            }
        }

        area(creation)
        {
            action("Ticket")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Add Ticket', FRA = 'Ticket';
                Image = Document;
                RunObject = Page "WDC Sales Ticket Card";
                RunPageMode = Create;
                ToolTip = 'Create a new ticket';
            }
            action("Payment Application")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Ticket Payment Application', FRA = 'Lettrage réglement client';
                Image = List;
                RunObject = Page "WDC Customer Filter";
                RunPageMode = Create;
            }
        }
        area(Embedding)
        {
            action(LogOut)
            {
                ApplicationArea = basic, suite;
                CaptionML = ENU = 'LOG OUT', FRA = 'Déconnexion';
                Image = Log;
                RunObject = Page "WDC Logout Cashier";
                InFooterBar = true;
            }
            action("Solde client")
            {
                ApplicationArea = basic, suite;
                CaptionML = ENG = 'Customer Amount', FRA = 'Solde client';
                Image = UserSetup;
                RunObject = report "WDC Total Customer Amount";
                InFooterBar = true;
            }
            action("Tickets Summary")
            {
                ApplicationArea = basic, suite;
                CaptionML = ENG = 'Tickets Summary', FRA = 'Récap des tickets';
                Image = UserSetup;
                RunObject = report "WDC Statistics";
                InFooterBar = true;
            }
            action("Customer Balance History")
            {
                ApplicationArea = basic, suite;
                CaptionML = ENG = 'Customer Balance History', FRA = 'Historique solde client';
                Image = UserSetup;
                RunObject = report "WDC Customer Balance History";
                InFooterBar = true;
            }
            action("Customer History By Location Code")
            {
                ApplicationArea = basic, suite;
                CaptionML = ENG = 'Customer History By Location Code', FRA = 'Historique client par magasin';
                Image = UserSetup;
                RunObject = report "WDC Customer HistoryByLocation";
                InFooterBar = true;
            }
            action("Sales by Customer")
            {
                ApplicationArea = basic, suite;
                CaptionML = ENG = 'Sales by Customer', FRA = 'Vente par client';
                Image = UserSetup;
                RunObject = report "WDC Sales By Customer";
                InFooterBar = true;
            }
            action("Sales by Criteria")
            {
                ApplicationArea = basic, suite;
                CaptionML = ENG = 'Sales by Criteria', FRA = 'Vente par critére';
                Image = UserSetup;
                RunObject = report "WDC Sales By Criteria";
                InFooterBar = true;
            }
            action("Ticket List By Vendor")
            {
                ApplicationArea = basic, suite;
                CaptionML = ENG = 'Ticket List By Vendor', FRA = 'Liste tickets par vendeur';
                Image = UserSetup;
                RunObject = report WDCSalesTicketList;
                InFooterBar = true;
            }
        }
    }


}


