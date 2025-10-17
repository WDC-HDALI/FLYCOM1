page 50020 "WDC Ticket StoreManager Recap"
{
    //*******************Documentation**************************
    //WDC01 CHG  17/07/2024  Create this current Object
    //WDC02 CHG  27/09/2024  Add filter 


    CaptionML = ENG = 'Exit Status of the Day', FRA = 'Etat de sortie de la journée';
    PageType = CardPart;
    RefreshOnActivate = true;
    SourceTable = "Sales Cue";
    Permissions = tabledata "Sales Cue" = rm;

    layout
    {
        area(content)
        {
            cuegroup("For Release")
            {
                Caption = 'Récap des tickets';

                field("Total Number of Tickets"; Rec."Total Number of Tickets")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "WDC Sales Ticket List Dash";

                }
                field("Total TTC"; rec."Total TTC")
                {
                    ApplicationArea = all;
                    DrillDownPageID = "WDC ttc Ticket Dash";
                }
                field("Count Total TTC"; Rec."Ticket Number for Today")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "WDC Sales Ticket List Dash";
                }

                field("Total TTC Today"; rec."Total TTC Today")
                {
                    ApplicationArea = all;
                    DrillDownPageID = "WDC ttc Ticket Dash";
                }
                field("Return Ticket Total"; rec."Return Ticket Total")
                {
                    ApplicationArea = all;
                    DrillDownPageID = "WDC ttc Ticket Dash";
                }
                field("Return Ticket Today"; rec."Return Ticket Today")
                {
                    ApplicationArea = all;
                    DrillDownPageID = "WDC ttc Ticket Dash";
                }
                field("Return Ticket Number for Today"; rec."Return Ticket Number for Today")
                {
                    ApplicationArea = all;
                    DrillDownPageID = "WDC Sales Ticket List Dash";
                }
                field("Total Number of Ticket"; rec."Total Number of Ticket")
                {
                    ApplicationArea = all;
                    DrillDownPageID = "WDC Sales Ticket List Dash";
                }
            }
            cuegroup("Sammary for Store Manager")
            {

                CaptionML = FRA = 'Récap de Paiement', ENG = 'payment summary';
                field("All Cash Payment"; Rec."All Cash Payment")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "WDC Payments Ticket Dash";
                }
                field("All Check Payment"; Rec."All Cheque Payment")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "WDC Payments Ticket Dash";
                }
                field("All Processed Payment"; Rec."All Draft Payment")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "WDC Payments Ticket Dash";
                }
                field("All Transfer Payment"; Rec."All Transfer Payment")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "WDC Payments Ticket Dash";
                }

                field("All Credit Ticket"; Rec."All Credit Ticket")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "WDC Sales Ticket List Dash";

                }
            }
            cuegroup("Sales Orders Released Not Shipped")
            {
                CaptionML = FRA = 'Récap de Paiement d''aujourd''hui', ENG = 'payment summary for Today';
                field("Cash Payment"; Rec."Cash Payment")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "WDC Payments Ticket Dash";
                }
                field("Check Payment"; Rec."Cheque Payment")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "WDC Payments Ticket Dash";
                }
                field("Processed Payment"; Rec."Draft Payment")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "WDC Payments Ticket Dash";
                }
                field("Transfer Payment"; Rec."Transfer Payment")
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
                        rec.SetFilter("Location Filter", lSalesPerson."Default Location Code");//WDC02
                    end;

                    Rec.SetFilter("Current Date Filter", '%1', WorkDate);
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
    begin

        ShowDocumentsPendingDodExchService := false;
        if DocExchServiceSetup.Get() then
            ShowDocumentsPendingDodExchService := DocExchServiceSetup.Enabled;
        CurrPage.Update();
        lSalesPerson.Reset();
        lSalesPerson.SetRange("Current Connected User", UserId);
        if lSalesPerson.FindFirst() then
            rec.SetFilter("Location Filter", lSalesPerson."Default Location Code");//WDC02
        Rec.SetFilter("Current Date Filter", '%1', WorkDate);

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
        PartiallyShippedStyle: Text;
        DelayedOrdersStyle: Text;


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

