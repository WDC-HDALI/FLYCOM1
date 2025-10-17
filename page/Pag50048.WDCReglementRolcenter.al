
//***********Documentation ********************
//WDC01  CHG  13/10/2024   Create this current object
page 50048 "WDC Reglement Rolcenter"
{
    Caption = 'Tableau de bord réglement';
    PageType = RoleCenter;
    refreshonactivate = true;

    actions
    {
        area(Processing)
        {
            action("Open Payment")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Open Payments', FRA = 'Avances et paiements ouvert';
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
            action("Ticket List")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Ticket List', FRA = 'Liste des tickets';
                Image = List;
                RunObject = Page "WDC Sales Ticket List Rec";
                RunPageMode = View;
            }
            action("Recovery Tickets")
            {
                ApplicationArea = Basic, Suite;
                CaptionML = ENG = 'Recovery Tickets', FRA = 'Tickets recouvement';
                Image = List;
                RunObject = Page "WDC Recovery Ticket List";
                RunPageMode = View;
            }
        }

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
    }
}


