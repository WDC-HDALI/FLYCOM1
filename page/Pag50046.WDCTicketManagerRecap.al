page 50046 "WDC Ticket Manager Recap"
{
    //*******************Documentation**************************
    //WDC01 CHG  11/10/2024  Create this current Object

    CaptionML = ENG = 'Exit Status ', FRA = 'Etat de sortie ';
    PageType = CardPart;
    RefreshOnActivate = true;
    SourceTable = "Sales Cue";
    Permissions = tabledata "Sales Cue" = rm;

    layout
    {
        area(content)
        {

            group(Sousse) //'**************Sousse************'
            {
                CaptionMl = ENG = '************************************************************************************   SOUSSE   ********************************************************************************',
                            FRA = '************************************************************************************   SOUSSE   ********************************************************************************';

                grid(GridSousse)
                {
                    cuegroup("Summary of Today tickets Sousse")
                    {
                        CaptionML = ENG = 'Summary of Today''s  Tickets Sousse', FRA = 'Tickets Sousse du jour';

                        field("Total Number of Tickets sousse"; Rec."Total Number of Tickets sousse")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Sales Ticket List Dash";

                        }
                        field("Total TTC today sousse"; rec."Total TTC today Sousse")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";
                        }
                        field("Return Ticket Total sousse"; rec."Return Ticket Total sousse")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";
                        }
                        field("Return Ticket Today"; rec."Return Ticket No. Today Sousse")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";
                        }
                    }
                    cuegroup("Payment Summary Sousse For Today")
                    {

                        CaptionML = ENG = 'Payment Summary Sousse for Today', FRA = 'Paiements Sousse du jour';
                        field("Cash Payment sousse Today"; Rec."Cash Payment sousse Today")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";
                        }
                        field("Check Payment sousse Today"; Rec."Cheque Payment sousse Today")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";
                        }
                        field("Processed Payment sousse Today"; Rec."Draft Payment sousse Today")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";
                        }
                        field("Transfer Payment sousse Today"; Rec."TRANSFER Payment sousse Today")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";
                        }

                    }
                    cuegroup("Summary of Today Ticket Advances Sousse")
                    {
                        CaptionMl = ENG = 'Summary of Today''s Advance and open paiements Sousse', FRA = 'Avances ouverts Sousse du jour';

                        field("Cash Open Payment today Sousse"; Rec."Cash Open Payment today Sousse")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Sales Ticket List Dash";

                        }
                        field("Check openPayment today Sousse"; rec."Check openPayment today Sousse")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";
                        }
                        field("Draft openPayment today Sousse"; rec."Draft openPayment today Sousse")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";
                        }
                    }
                    cuegroup("Summary of Today Ticket Closed Advances Sousse")
                    {
                        CaptionMl = ENG = 'Summary of Today''s Closed Advance Sousse', FRA = 'Avances Clôturé Sousse du jour';
                        field("Cash Closed Payment today Sousse"; Rec."Cash ClosedPayment todaySousse")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Closed Payment List";

                        }
                        field("CheckClosedPayment todaySousse"; rec."CheckClosedPayment todaySousse")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Closed Payment List";
                        }
                        field("DraftClosedPayment todaySousse"; rec."DraftClosedPayment todaySousse")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Closed Payment List";
                        }
                        field("Discount Payment Sousse Today"; rec."Discount Payment Sousse Today")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Closed Payment List";
                        }
                    }
                    cuegroup("Summary of Sousse Tickets")
                    {
                        CaptionML = ENG = 'Summary of Sousse Tickets Month', FRA = 'Tickets Sousse mois';

                        field("Total Tickets sousse"; Rec."Total of Tickets sousse")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Sales Ticket List Dash";


                        }
                        field("Total TTC sousse"; rec."Total TTC Sousse")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";

                        }
                        field("Return Ticket Sousse"; rec."Return Ticket sousse")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";

                        }
                        field("Return Ticket No. Sousse"; rec."Return Ticket No. Sousse")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";

                        }
                    }
                    cuegroup("Payment Summary Sousse")
                    {

                        CaptionML = ENG = 'Payments Summary Sousse Month', FRA = 'Paiements Sousse mois';
                        field("Cash Payment sousse "; Rec."Cash Payment sousse")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";

                        }
                        field("Check Payment sousse"; Rec."Cheque Payment sousse")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";

                        }
                        field("Processed Payment sousse"; Rec."Draft Payment sousse")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";

                        }
                        field("Transfer Payment sousse"; Rec."TRANSFER Payment sousse")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";

                        }

                    }
                    cuegroup("Sousse Ticket Advance Summary")
                    {
                        CaptionML = ENG = 'Sousse Advance and open paiements Summary Month', FRA = 'Avances ouverts Sousse mois';
                        field("Cash Open Payment Sousse"; Rec."Cash Open Payment Sousse")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Open Payment List";


                        }
                        field("Check openPayment Sousse"; rec."Check open Payment Sousse")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Open Payment List";

                        }
                        field("Draft openPayment  Sousse"; rec."Draft open Payment Sousse")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Open Payment List";

                        }
                    }
                    cuegroup("Summary of Ticket Closed Advances Sousse")
                    {
                        CaptionMl = ENG = 'Summary of Closed Advance Sousse', FRA = 'Avances Clôturé Sousse mois';

                        field("Cash Closed Payment Sousse"; Rec."Cash Closed Payment Sousse")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Closed Payment List";

                        }
                        field("Check Closed Payment Sousse"; rec."Check Closed Payment Sousse")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Closed Payment List";

                        }
                        field("Draft Closed Payment Sousse"; rec."Draft Closed Payment Sousse")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Closed Payment List";

                        }
                        field("Discount Closed Payment Sousse"; rec."Discount Payment Sousse")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Closed Payment List";

                        }
                    }
                }
            }


            group(Sfax) //'**************Sfax************'
            {
                CaptionMl = ENG = '************************************************************************************   SFAX   ********************************************************************************',
                            FRA = '************************************************************************************   SFAX   ********************************************************************************';

                grid(GridSfax)
                {
                    cuegroup("Summary of Today tickets Sfax")
                    {
                        CaptionML = ENG = 'Summary of Today''s  Tickets Sfax', FRA = 'Tickets Sfax du jour';

                        field("Total Number of Tickets Sfax"; Rec."Total Number of Tickets Sfax")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Sales Ticket List Dash";

                        }
                        field("Total TTC today Sfax"; rec."Total TTC today Sfax")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";
                        }
                        field("Return Ticket Total Sfax"; rec."Return Ticket Total Sfax")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";
                        }
                        field("Return Ticket Today Sfax"; rec."Return Ticket No. Today Sfax")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";
                        }
                    }
                    cuegroup("Payment Summary Sfax For Today")
                    {

                        CaptionML = ENG = 'Payment Summary Sfax for Today', FRA = 'Paiements Sfax du jour';
                        field("Cash Payment Sfax Today"; Rec."Cash Payment Sfax Today")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";
                        }
                        field("Check Payment Sfax Today"; Rec."Cheque Payment Sfax Today")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";
                        }
                        field("Processed Payment Sfax Today"; Rec."Draft Payment Sfax Today")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";
                        }
                        field("Transfer Payment Sfax Today"; Rec."TRANSFER Payment Sfax Today")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";
                        }

                    }
                    cuegroup("Summary of Today Ticket Advances Sfax")
                    {
                        CaptionMl = ENG = 'Summary of Today''s Advance and open paiements Sfax', FRA = 'Avances ouverts Sfax du jour';

                        field("Cash Open Payment today Sfax"; Rec."Cash Open Payment today Sfax")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Sales Ticket List Dash";

                        }
                        field("Check openPayment today Sfax"; rec."Check openPayment today Sfax")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";
                        }
                        field("Draft openPayment today Sfax"; rec."Draft openPayment today Sfax")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";
                        }
                    }
                    cuegroup("Summary of Today Ticket Closed Advances Sfax")
                    {
                        CaptionMl = ENG = 'Summary of Today''s Closed Advance Sfax', FRA = 'Avances Clôturé Sfax du jour';
                        field("Cash Closed Payment today Sfax"; Rec."Draft ClosedPayment today Sfax")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Closed Payment List";

                        }
                        field("CheckClosedPayment todaySfax"; rec."Check Closed Payment todaySfax")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Closed Payment List";
                        }
                        // field("DraftClosedPayment todaySfax"; rec."Draft Closed Payment)
                        // {
                        //     ApplicationArea = all;
                        //     DrillDownPageID = "WDC Closed Payment List";
                        // }
                        field("Discount Payment Sfax Today"; rec."Discount Payment Sfax Today")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Closed Payment List";
                        }
                    }


                    cuegroup("Payment Summary Sfax")
                    {

                        CaptionML = ENG = 'Payments Summary Sfax Month', FRA = 'Paiements Sfax mois';
                        field("Cash Payment Sfax "; Rec."Cash Payment Sfax")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";

                        }
                        field("Check Payment Sfax"; Rec."Cheque Payment Sfax")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";

                        }
                        field("Processed Payment Sfax"; Rec."Draft Payment Sfax")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";

                        }
                        field("Transfer Payment Sfax"; Rec."TRANSFER Payment Sfax")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";

                        }

                    }
                    cuegroup("Sfax Ticket Advance Summary")
                    {
                        CaptionML = ENG = 'Sfax Advance and open paiements Summary Month', FRA = 'Avances ouverts Sfax mois';
                        field("Cash Open Payment Sfax"; Rec."Cash Open Payment Sfax")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Open Payment List";


                        }
                        field("Check openPayment Sfax"; rec."Check open Payment Sfax")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Open Payment List";

                        }
                        field("Draft openPayment  Sfax"; rec."Draft open Payment Sfax")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Open Payment List";

                        }
                    }
                    cuegroup("Summary of Ticket Closed Advances Sfax")
                    {
                        CaptionMl = ENG = 'Summary of Closed Advance Sfax', FRA = 'Avances Clôturé Sfax mois';

                        field("Cash Closed Payment Sfax"; Rec."Cash Closed Payment Sfax")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Closed Payment List";

                        }
                        field("Check Closed Payment Sfax"; rec."Check Closed Payment Sfax")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Closed Payment List";

                        }
                        field("Draft Closed Payment Sfax"; rec."Draft Closed Payment Sfax")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Closed Payment List";

                        }
                        field("Discount Closed Payment Sfax"; rec."Discount Payment Sfax")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Closed Payment List";

                        }
                    }
                    cuegroup("Summary of Sfax Tickets")
                    {
                        CaptionML = ENG = 'Summary of Sfax Tickets Month', FRA = 'Tickets Sfax mois';

                        field("Total Tickets Sfax"; Rec."Total of Tickets Sfax")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Sales Ticket List Dash";


                        }
                        field("Total TTC Sfax"; rec."Total TTC Sfax")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";

                        }
                        field("Return Ticket Sfax"; rec."Return Ticket Sfax")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";

                        }
                        field("Return Ticket No. Sfax"; rec."Return Ticket No. Sfax")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";

                        }
                    }
                }
            }

            group(TUNIS) //'**************TUNIS************'
            {
                CaptionMl = ENG = '************************************************************************************   TUNIS   ********************************************************************************',
                            FRA = '************************************************************************************   TUNIS   ********************************************************************************';

                grid(GridTUNIS)
                {
                    cuegroup("Summary of Today tickets TUNIS")
                    {
                        CaptionML = ENG = 'Summary of Today''s  Tickets TUNIS', FRA = 'Tickets TUNIS du jour';

                        field("Total Number of Tickets TUNIS"; Rec."Total Number of Tickets TUNIS")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Sales Ticket List Dash";

                        }
                        field("Total TTC today TUNIS"; rec."Total TTC today TUNIS")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";
                        }
                        field("Return Ticket Total TUNIS"; rec."Return Ticket Total TUNIS")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";
                        }
                        field("Return Ticket Today TUNIS"; rec."Return Ticket No. Today TUNIS")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";
                        }
                    }
                    cuegroup("Payment Summary TUNIS For Today")
                    {

                        CaptionML = ENG = 'Payment Summary TUNIS for Today', FRA = 'Paiements TUNIS du jour';
                        field("Cash Payment TUNIS Today"; Rec."Cash Payment TUNIS Today")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";
                        }
                        field("Check Payment TUNIS Today"; Rec."Cheque Payment TUNIS Today")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";
                        }
                        field("Processed Payment TUNIS Today"; Rec."Draft Payment TUNIS Today")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";
                        }
                        field("Transfer Payment TUNIS Today"; Rec."TRANSFER Payment TUNIS Today")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";
                        }

                    }
                    cuegroup("Summary of Today Ticket Advances TUNIS")
                    {
                        CaptionMl = ENG = 'Summary of Today''s Advance and open paiements TUNIS', FRA = 'Avances ouverts TUNIS du jour';

                        field("Cash Open Payment today TUNIS"; Rec."Cash Open Payment today TUNIS")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Sales Ticket List Dash";

                        }
                        field("Check openPayment today TUNIS"; rec."Check Open Payment today Tunis")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";
                        }
                        field("Draft openPayment today TUNIS"; rec."Draft Open Payment today Tunis")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";
                        }
                    }
                    cuegroup("Summary of Today Ticket Closed Advances TUNIS")
                    {
                        CaptionMl = ENG = 'Summary of Today''s Closed Advance TUNIS', FRA = 'Avances Clôturé TUNIS du jour';
                        field("Cash Closed Payment today TUNIS"; Rec."Cash Closed Payment todayTunis")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Closed Payment List";

                        }
                        field("CheckClosedPayment todayTUNIS"; rec."Check Open Payment today Tunis")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Closed Payment List";
                        }
                        // field("DraftClosedPayment todayTUNIS"; rec."DraftClosedPayment todayTUNIS")
                        // {
                        //     ApplicationArea = all;
                        //     DrillDownPageID = "WDC Closed Payment List";
                        // }
                        field("Discount Payment TUNIS Today"; rec."Discount Payment TUNIS Today")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Closed Payment List";
                        }
                    }
                    cuegroup("Summary of TUNIS Tickets")
                    {
                        CaptionML = ENG = 'Summary of TUNIS Tickets Month', FRA = 'Tickets TUNIS mois';

                        field("Total Tickets TUNIS"; Rec."Total of Tickets TUNIS")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Sales Ticket List Dash";


                        }
                        field("Total TTC TUNIS"; rec."Total TTC Tunis")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";

                        }
                        field("Return Ticket TUNIS"; rec."Return Ticket TUNIS")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";

                        }
                        field("Return Ticket No. TUNIS"; rec."Return Ticket No. TUNIS")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";

                        }
                    }
                    cuegroup("Payment Summary TUNIS")
                    {

                        CaptionML = ENG = 'Payments Summary TUNIS Month', FRA = 'Paiements TUNIS mois';
                        field("Cash Payment TUNIS "; Rec."Cash Payment TUNIS")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";

                        }
                        field("Check Payment TUNIS"; Rec."Cheque Payment TUNIS")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";

                        }
                        field("Processed Payment TUNIS"; Rec."Draft Payment TUNIS")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";

                        }
                        field("Transfer Payment TUNIS"; Rec."TRANSFER Payment TUNIS")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";

                        }

                    }
                    cuegroup("TUNIS Ticket Advance Summary")
                    {
                        CaptionML = ENG = 'TUNIS Advance and open paiements Summary Month', FRA = 'Avances ouverts TUNIS mois';
                        field("Cash Open Payment TUNIS"; Rec."Cash Open Payment TUNIS")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Open Payment List";


                        }
                        field("Check openPayment TUNIS"; rec."Check open Payment TUNIS")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Open Payment List";

                        }
                        field("Draft openPayment  TUNIS"; rec."Draft open Payment TUNIS")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Open Payment List";

                        }
                    }
                    cuegroup("Summary of Ticket Closed Advances TUNIS")
                    {
                        CaptionMl = ENG = 'Summary of Closed Advance TUNIS', FRA = 'Avances Clôturé TUNIS mois';

                        field("Cash Closed Payment TUNIS"; Rec."Cash Closed Payment TUNIS")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Closed Payment List";

                        }
                        field("Check Closed Payment TUNIS"; rec."Check Closed Payment TUNIS")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Closed Payment List";

                        }
                        field("Draft Closed Payment TUNIS"; rec."Draft Closed Payment TUNIS")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Closed Payment List";

                        }
                        field("Discount Closed Payment TUNIS"; rec."Discount Payment TUNIS")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Closed Payment List";

                        }
                    }
                }
            }

            group(GABES) //'**************GABES************'
            {
                CaptionMl = ENG = '************************************************************************************   GABES   ********************************************************************************',
                            FRA = '************************************************************************************   GABES   ********************************************************************************';

                grid(GridGABES)
                {
                    cuegroup("Summary of Today tickets GABES")
                    {
                        CaptionML = ENG = 'Summary of Today''s  Tickets GABES', FRA = 'Tickets GABES du jour';

                        field("Total Number of Tickets GABES"; Rec."Total Number of Tickets GABES")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Sales Ticket List Dash";

                        }
                        field("Total TTC today GABES"; rec."Total TTC today GABES")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";
                        }
                        field("Return Ticket Total GABES"; rec."Return Ticket Total GABES")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";
                        }
                        field("Return Ticket Today Gabes"; rec."Return Ticket No. Today GABES")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";
                        }
                    }
                    cuegroup("Payment Summary GABES For Today")
                    {

                        CaptionML = ENG = 'Payment Summary GABES for Today', FRA = 'Paiements GABES du jour';
                        field("Cash Payment GABES Today"; Rec."Cash Payment GABES Today")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";
                        }
                        field("Check Payment GABES Today"; Rec."Cheque Payment GABES Today")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";
                        }
                        field("Processed Payment GABES Today"; Rec."Draft Payment GABES Today")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";
                        }
                        field("Transfer Payment GABES Today"; Rec."TRANSFER Payment GABES Today")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";
                        }

                    }
                    cuegroup("Summary of Today Ticket Advances GABES")
                    {
                        CaptionMl = ENG = 'Summary of Today''s Advance and open paiements GABES', FRA = 'Avances ouverts GABES du jour';

                        field("Cash Open Payment today GABES"; Rec."Cash Open Payment today GABES")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Sales Ticket List Dash";

                        }
                        field("Check openPayment today GABES"; rec."Check openPayment today GABES")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";
                        }
                        field("Draft openPayment today GABES"; rec."Draft openPayment today GABES")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";
                        }
                    }
                    cuegroup("Summary of Today Ticket Closed Advances GABES")
                    {
                        CaptionMl = ENG = 'Summary of Today''s Closed Advance GABES', FRA = 'Avances Clôturé GABES du jour';
                        field("Cash Closed Payment today GABES"; Rec."Cash ClosedPayment todayGABES")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Closed Payment List";

                        }
                        field("CheckClosedPayment todayGABES"; rec."CheckClosedPayment todayGABES")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Closed Payment List";
                        }
                        field("DraftClosedPayment todayGABES"; rec."DraftClosedPayment todayGABES")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Closed Payment List";
                        }
                        field("Discount Payment GABES Today"; rec."Discount Payment GABES Today")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Closed Payment List";
                        }
                    }
                    cuegroup("Summary of GABES Tickets")
                    {
                        CaptionML = ENG = 'Summary of GABES Tickets Month', FRA = 'Tickets GABES mois';

                        field("Total Tickets GABES"; Rec."Total of Tickets GABES")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Sales Ticket List Dash";


                        }
                        field("Total TTC GABES"; rec."Total TTC GABES")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";

                        }
                        field("Return Ticket GABES"; rec."Return Ticket GABES")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";

                        }
                        field("Return Ticket No. GABES"; rec."Return Ticket No. GABES")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";

                        }
                    }
                    cuegroup("Payment Summary GABES")
                    {

                        CaptionML = ENG = 'Payments Summary GABES Month', FRA = 'Paiements GABES mois';
                        field("Cash Payment GABES "; Rec."Cash Payment GABES")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";

                        }
                        field("Check Payment GABES"; Rec."Cheque Payment GABES")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";

                        }
                        field("Processed Payment GABES"; Rec."Draft Payment GABES")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";

                        }
                        field("Transfer Payment GABES"; Rec."TRANSFER Payment GABES")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";

                        }

                    }
                    cuegroup("GABES Ticket Advance Summary")
                    {
                        CaptionML = ENG = 'GABES Advance and open paiements Summary Month', FRA = 'Avances ouverts GABES mois';
                        field("Cash Open Payment GABES"; Rec."Cash Open Payment GABES")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Open Payment List";


                        }
                        field("Check openPayment GABES"; rec."Check open Payment GABES")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Open Payment List";

                        }
                        field("Draft openPayment  GABES"; rec."Draft open Payment GABES")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Open Payment List";

                        }
                    }
                    cuegroup("Summary of Ticket Closed Advances GABES")
                    {
                        CaptionMl = ENG = 'Summary of Closed Advance GABES', FRA = 'Avances Clôturé GABES mois';

                        field("Cash Closed Payment GABES"; Rec."Cash Closed Payment GABES")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Closed Payment List";

                        }
                        field("Check Closed Payment GABES"; rec."Check Closed Payment GABES")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Closed Payment List";

                        }
                        field("Draft Closed Payment GABES"; rec."Draft Closed Payment GABES")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Closed Payment List";

                        }
                        field("Discount Closed Payment GABES"; rec."Discount Payment GABES")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Closed Payment List";

                        }
                    }
                }
            }


            group(NABEUL) //'**************NABEUL************'
            {
                CaptionMl = ENG = '************************************************************************************   NABEUL   ********************************************************************************',
                            FRA = '************************************************************************************   NABEUL   ********************************************************************************';

                grid(GridNABEUL)
                {
                    cuegroup("Summary of Today tickets NABEUL")
                    {
                        CaptionML = ENG = 'Summary of Today''s  Tickets NABEUL', FRA = 'Tickets NABEUL du jour';

                        field("Total Number of Tickets NABEUL"; Rec."Total Number of Tickets NABEUL")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Sales Ticket List Dash";

                        }
                        field("Total TTC today NABEUL"; rec."Total TTC today NABEUL")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";
                        }
                        field("Return Ticket Total NABEUL"; rec."Return Ticket Total NABEUL")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";
                        }
                        field("Return Ticket Today Nabeul"; rec."Return Ticket No. Today NABEUL")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";
                        }
                    }
                    cuegroup("Payment Summary NABEUL For Today")
                    {

                        CaptionML = ENG = 'Payment Summary NABEUL for Today', FRA = 'Paiements NABEUL du jour';
                        field("Cash Payment NABEUL Today"; Rec."Cash Payment NABEUL Today")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";
                        }
                        field("Check Payment NABEUL Today"; Rec."Cheque Payment NABEUL Today")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";
                        }
                        field("Processed Payment NABEUL Today"; Rec."Draft Payment NABEUL Today")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";
                        }
                        field("Transfer Payment NABEUL Today"; Rec."TRANSFER Payment NABEUL Today")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";
                        }

                    }
                    cuegroup("Summary of Today Ticket Advances NABEUL")
                    {
                        CaptionMl = ENG = 'Summary of Today''s Advance and open paiements NABEUL', FRA = 'Avances ouverts NABEUL du jour';

                        field("Cash Open Payment today NABEUL"; Rec."Cash Open Payment today NABEUL")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Sales Ticket List Dash";

                        }
                        field("Check openPayment today NABEUL"; rec."Check openPayment today NABEUL")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";
                        }
                        field("Draft openPayment today NABEUL"; rec."Draft openPayment today NABEUL")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";
                        }
                    }
                    cuegroup("Summary of Today Ticket Closed Advances NABEUL")
                    {
                        CaptionMl = ENG = 'Summary of Today''s Closed Advance NABEUL', FRA = 'Avances Clôturé NABEUL du jour';
                        field("Cash Closed Payment today NABEUL"; Rec."Cash ClosedPayment todayNABEUL")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Closed Payment List";

                        }
                        field("CheckClosedPayment todayNABEUL"; rec."CheckClosedPayment todayNABEUL")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Closed Payment List";
                        }
                        field("DraftClosedPayment todayNABEUL"; rec."DraftClosedPayment todayNABEUL")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Closed Payment List";
                        }
                        field("Discount Payment NABEUL Today"; rec."Discount Payment NABEUL Today")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Closed Payment List";
                        }
                    }
                    cuegroup("Summary of NABEUL Tickets")
                    {
                        CaptionML = ENG = 'Summary of NABEUL Tickets Month', FRA = 'Tickets NABEUL mois';

                        field("Total Tickets NABEUL"; Rec."Total of Tickets NABEUL")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Sales Ticket List Dash";


                        }
                        field("Total TTC NABEUL"; rec."Total TTC NABEUL")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";

                        }
                        field("Return Ticket NABEUL"; rec."Return Ticket NABEUL")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";

                        }
                        field("Return Ticket No. NABEUL"; rec."Return Ticket No. NABEUL")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC ttc Ticket Dash";

                        }
                    }
                    cuegroup("Payment Summary NABEUL")
                    {

                        CaptionML = ENG = 'Payments Summary NABEUL Month', FRA = 'Paiements NABEUL mois';
                        field("Cash Payment NABEUL "; Rec."Cash Payment NABEUL")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";

                        }
                        field("Check Payment NABEUL"; Rec."Cheque Payment NABEUL")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";

                        }
                        field("Processed Payment NABEUL"; Rec."Draft Payment NABEUL")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";

                        }
                        field("Transfer Payment NABEUL"; Rec."TRANSFER Payment NABEUL")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Payments Ticket Dash";

                        }

                    }
                    cuegroup("NABEUL Ticket Advance Summary")
                    {
                        CaptionML = ENG = 'NABEUL Advance and open paiements Summary Month', FRA = 'Avances ouverts NABEUL mois';
                        field("Cash Open Payment NABEUL"; Rec."Cash Open Payment NABEUL")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Open Payment List";


                        }
                        field("Check openPayment NABEUL"; rec."Check open Payment NABEUL")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Open Payment List";

                        }
                        field("Draft openPayment  NABEUL"; rec."Draft open Payment NABEUL")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Open Payment List";

                        }
                    }
                    cuegroup("Summary of Ticket Closed Advances NABEUL")
                    {
                        CaptionMl = ENG = 'Summary of Closed Advance NABEUL', FRA = 'Avances Clôturé NABEUL mois';

                        field("Cash Closed Payment NABEUL"; Rec."Cash Closed Payment NABEUL")
                        {
                            ApplicationArea = Basic, Suite;
                            DrillDownPageID = "WDC Closed Payment List";

                        }
                        field("Check Closed Payment NABEUL"; rec."Check Closed Payment NABEUL")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Closed Payment List";

                        }
                        field("Draft Closed Payment NABEUL"; rec."Draft Closed Payment NABEUL")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Closed Payment List";

                        }
                        field("Discount Closed Payment NABEUL"; rec."Discount Payment NABEUL")
                        {
                            ApplicationArea = all;
                            DrillDownPageID = "WDC Closed Payment List";

                        }
                    }
                }
            }
            cuegroup("Summary of All Tickets")
            {
                CaptionML = ENG = 'Sales Cash Summary Month', FRA = 'Récap caisse du mois';

                field("Total Number of Tickets admin"; Rec."Total Number of Tickets admin")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "WDC Sales Ticket List Dash";

                }
                field("Total TTC  admin"; rec."Total TTC admin")
                {
                    ApplicationArea = all;
                    DrillDownPageID = "WDC ttc Ticket Dash";
                }
                field("Return Ticket Total admin"; rec."Return Ticket Total admin")
                {
                    ApplicationArea = all;
                    DrillDownPageID = "WDC ttc Ticket Dash";
                }
            }
            cuegroup("Payment Summary")
            {

                CaptionML = ENG = 'Payments Summary Month', FRA = 'Récap paiements du mois';
                field("Cash Payment admin "; Rec."Cash Payment admin")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "WDC Payments Ticket Dash";
                }
                field("Check Payment admin"; Rec."Cheque Payment admin")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "WDC Payments Ticket Dash";
                }
                field("Processed Payment admin"; Rec."Draft Payment admin")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "WDC Payments Ticket Dash";
                }
                field("Transfer Payment admin"; Rec."TRANSFER Payment admin")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "WDC Payments Ticket Dash";
                }

            }
            usercontrol(SATAsyncLoader; SatisfactionSurveyAsync)
            {
                ApplicationArea = Basic, Suite;
                trigger ResponseReceived(Status: Integer; Response: Text)
                var
                    SatisfactionSurveyMgt: Codeunit "Satisfaction Survey Mgt.";
                begin
                end;

                trigger ControlAddInReady();
                var
                    lSalesPerson: Record 13;
                begin
                    IsAddInReady := true;
                    CheckIfSurveyEnabled();

                    lSalesPerson.Reset();
                    lSalesPerson.SetRange("Current Connected User", UserId);
                    if Not lSalesPerson.FindFirst() then
                        Page.RunModal(50007);
                    CurrPage.Update();

                    lSalesPerson.Reset();
                    lSalesPerson.SetRange("Current Connected User", UserId);
                    if lSalesPerson.FindFirst() then begin
                        rec.SetFilter("Location Filter", lSalesPerson."Default Location Code");
                    end;

                    Rec.SetFilter("Current Date Filter", '%1', WorkDate);

                    Rec.SetFilter("Current Month Filter", '%1..%2', CALCDATE('<-CM>', WORKDATE), WorkDate);

                    Rec.CalcFields("Total Number of Tickets", "Ticket Number for Today");
                    CurrPage.Update();

                end;
            }
        }
    }
    trigger OnAfterGetCurrRecord()
    var
        TaskParameters: Dictionary of [Text, Text];
    begin
        TaskParameters.Add('View', Rec.GetView());
        if CalcTaskId <> 0 then
            if CurrPage.CancelBackgroundTask(CalcTaskId) then;
        CurrPage.EnqueueBackgroundTask(CalcTaskId, Codeunit::"SO Activities Calculate", TaskParameters, 120000, PageBackgroundTaskErrorLevel::Warning);
    end;

    trigger OnAfterGetRecord()
    var
        DocExchServiceSetup: Record "Doc. Exch. Service Setup";
        lSalesPerson: Record 13;
        lUserSetup: Record "User Setup";
    begin
        ShowDocumentsPendingDodExchService := false;
        if DocExchServiceSetup.Get() then
            ShowDocumentsPendingDodExchService := DocExchServiceSetup.Enabled;
        CurrPage.Update();

        lSalesPerson.Reset();
        lSalesPerson.SetRange("Current Connected User", UserId);
        if lSalesPerson.FindFirst() then
            if (lSalesPerson."Store Manager" = false) and (lSalesPerson."Super Admin" = false) then
                rec.SetFilter("Location Filter", lSalesPerson."Default Location Code");

        Rec.SetFilter("Current Date Filter", '%1', WorkDate);
        Rec.SetFilter("Current Month Filter", '%1..%2', CALCDATE('<-CM>', WORKDATE), WorkDate);

        Rec.CalcFields("Total Number of Tickets", "Ticket Number for Today");
        CurrPage.Update();
    end;

    trigger OnOpenPage()
    var
        RoleCenterNotificationMgt: Codeunit "Role Center Notification Mgt.";
        ConfPersonalizationMgt: Codeunit "Conf./Personalization Mgt.";
        SOActivitiesCalculate: Codeunit "SO Activities Calculate";

    begin
        Rec.Reset();
        if not Rec.Get() then begin
            Rec.Init();
            Rec.Insert();
        end;
        Rec.SetRespCenterFilter();
        Rec.SetRange("Date Filter", 0D, WorkDate());
        Rec.SetFilter("Date Filter2", '>=%1', WorkDate());
        Rec.SetFilter("Current Date Filter", '=%1', WorkDate());
        Rec.SetFilter("Current Month Filter", '%1..%2', CALCDATE('<-CM>', WORKDATE), WorkDate);

        Rec.SetRange("User ID Filter", UserId());
        RoleCenterNotificationMgt.ShowNotifications();
        ConfPersonalizationMgt.RaiseOnOpenRoleCenterEvent();
    end;

    trigger OnPageBackgroundTaskCompleted(TaskId: Integer; Results: Dictionary of [Text, Text])
    var
        SOActivitiesCalculate: Codeunit "SO Activities Calculate";
        UIHelperTriggers: Codeunit "UI Helper Triggers";
        PrevUpdatedOn: DateTime;
    begin
        if TaskId <> CalcTaskId then
            exit;

        CalcTaskId := 0;

        if Rec.Get() then;
        PrevUpdatedOn := Rec."Avg. Days Delayed Updated On";
        AverageDaysDelayed := Rec."Average Days Delayed";
        DelayedOrders := Rec.Delayed;
        PartiallyShipped := Rec."Partially Shipped";

        UIHelperTriggers.GetCueStyle(Database::"Sales Cue", Rec.FieldNo("Average Days Delayed"), AverageDaysDelayed, AverageDaysDelayedStyle);
        UIHelperTriggers.GetCueStyle(Database::"Sales Cue", Rec.FieldNo(Delayed), DelayedOrders, DelayedOrdersStyle);
        UIHelperTriggers.GetCueStyle(Database::"Sales Cue", Rec.FieldNo("Partially Shipped"), PartiallyShipped, PartiallyShippedStyle);

        if Rec.WritePermission and (Rec."Avg. Days Delayed Updated On" > PrevUpdatedOn) then begin
            PrevUpdatedOn := Rec."Avg. Days Delayed Updated On";
            Rec.LockTable();
            Rec.Get();
            Rec."Avg. Days Delayed Updated On" := PrevUpdatedOn;
            Rec."Average Days Delayed" := AverageDaysDelayed;
            if Rec.Modify() then;
            Commit();
        end;

        CurrPage.Update();
    end;

    var
        AverageDaysDelayed: Decimal;
        PartiallyShipped: Integer;
        DelayedOrders: Integer;
        CalcTaskId: Integer;
        ShowDocumentsPendingDodExchService: Boolean;
        IsAddInReady: Boolean;
        IsPageReady: Boolean;
        AverageDaysDelayedStyle: Text;
        ReadyToShipStyle: Text;
        PartiallyShippedStyle: Text;
        DelayedOrdersStyle: Text;
        StartMonth: date;

    local procedure CheckIfSurveyEnabled()
    var
        SatisfactionSurveyMgt: Codeunit "Satisfaction Survey Mgt.";
        CheckUrl: Text;
    begin
        if not IsAddInReady then
            exit;
        if not IsPageReady then
            exit;
    end;
}

