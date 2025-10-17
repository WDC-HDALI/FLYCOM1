page 50008 "WDC Ticket Recap"
{
    //*******************Documentation**************************
    //WDC02  CHG  05/07/2024  Refresh the current page when we connect to another cashier
    //wdc03  CHG  19/07/2024  add Location code to this page 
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
                CaptionML = ENG = 'Tickets summary for Today', FRA = 'Récap tickets du jour';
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
                field("Credit Ticket"; Rec."Credit Ticket Number")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "WDC Sales Ticket List Dash";
                }
                field("Credit Amount"; Rec."Credit Amount Today")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "WDC Credit Amount Dash"; //WDC01

                }

            }
            cuegroup("Sales Orders Released Not Shipped")
            {
                CaptionML = ENG = 'Payments of Today', FRA = 'Paiements du jour';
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

                field("Reduction Payment"; Rec."Reduction Payment")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "WDC Payments Ticket Dash";
                }
                field("Return Ticket Today"; Rec."Return Ticket Today")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "WDC ttc Ticket Dash"; //WDC01

                }
                field("Return Ticket Number for Today"; Rec."Return Ticket Number for Today")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "WDC Sales Ticket List Dash"; //WDC01

                }
            }

            //14/01/2024
            cuegroup("Avance")
            {
                CaptionML = ENG = 'Advances and Open Payments for Today', FRA = 'Avances et paiements ouverts du jour';
                field("Cash Advance Payment forToday"; Rec."Cash Advance Payment forToday")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "WDC Open Payment List";
                }
                field("Check Advance Payment forToday"; Rec."Check Advance Payment forToday")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "WDC Open Payment List";
                }
                field("Transfer Adv. Payment forToday"; Rec."Transfer Adv. Payment forToday")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "WDC Open Payment List";
                }
                field("Draft Advance Payment forToday"; Rec."Draft Advance Payment forToday")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "WDC Open Payment List";
                }
                field("Discount Advance Payment forToday"; Rec."Discount Open Payment forToday")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "WDC Open Payment List";
                }
            }
            cuegroup("Closing Payment")
            {
                CaptionML = ENG = 'Closed Advances Payments for Today', FRA = 'Avances et paiements clôturé du jour';
                field("Cash closing Payment forToday"; Rec."Cash closing Payment forToday")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "WDC Closed Payment List";
                }
                field("Check closing Payment forToday"; Rec."Check closing Payment forToday")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "WDC Closed Payment List";
                }
                field("Draft closing Payment forToday"; Rec."Draft Closing Payment forToday")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "WDC Closed Payment List";
                }
                field("Transfer Closing Pymt forToday"; Rec."Transfer Closing Pymt forToday")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "WDC Closed Payment List";
                }
                field("Discount Closing Payment Today"; Rec."Discount Closing Payment Today")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "WDC Closed Payment List";
                }
            }
            cuegroup("Total Payment")
            {
                CaptionML = FRA = 'Total caisse du jour', ENG = 'Total Sales Cash  for Today';
                field(TotalCash; TotalCash)
                {
                    CaptionML = ENG = 'Total Cash', FRA = 'Total espèce';
                    ApplicationArea = All;
                }
                field(TotalCheck; TotalCheck)
                {
                    CaptionML = ENG = 'Total Checks', FRA = 'Total chèques';
                    ApplicationArea = All;
                }
                field(Totaldraft; TotalDraft)
                {
                    CaptionML = ENG = 'Total Drafts', FRA = 'Total traites';
                    ApplicationArea = All;
                }
                field(TotalTransfer; TotalTransfer)
                {
                    CaptionML = ENG = 'Total Transfer', FRA = 'Total virements';
                    ApplicationArea = All;
                }

                field(TotalReduction; TotalReduction)
                {
                    CaptionML = ENG = 'Total Reduction', FRA = 'Total réduction';
                    ApplicationArea = All;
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
                    //<<WDC02
                    lSalesPerson.Reset();
                    lSalesPerson.SetRange("Current Connected User", UserId);
                    if Not lSalesPerson.FindFirst() then
                        Page.RunModal(50007);
                    CurrPage.Update();
                    lSalesPerson.Reset();
                    lSalesPerson.SetRange("Current Connected User", UserId);
                    if lSalesPerson.FindFirst() then
                        rec.SetFilter("Cashier Filter", lSalesPerson.Code);
                    Rec.SetFilter("Current Date Filter", '%1', WorkDate);
                    Rec.CalcFields("Total Number of Tickets", "Ticket Number for Today");
                    CurrPage.Update();
                    //>>WDC02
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
        //CurrPage.Update();
        lSalesPerson.Reset();
        lSalesPerson.SetRange("Current Connected User", UserId);
        //<<WDC02
        if lSalesPerson.FindFirst() then begin
            rec.setFilter("Location Filter", lSalesPerson."Default Location Code");//WDC03 chg 
            rec.SetFilter("Cashier Filter", lSalesPerson.Code);
            Rec.SetFilter("Current Date Filter", '%1', WorkDate);

            Rec.CalcFields("Total Number of Tickets", "Ticket Number for Today", "Cash Advance Payment forToday", "Cash Payment",
           "Cash closing Payment forToday", "check Advance Payment forToday", "cheque Payment", "check closing Payment forToday",
           "Draft Advance Payment forToday", "draft Payment", "Draft closing Payment forToday", rec."Transfer Adv. Payment forToday");
            Rec.CalcFields(rec."Reduction Adv Payment forToday", rec."Reduction Payment", Rec."Reduction Clos. Paym. forToday");
            TotalCash := rec."Cash Advance Payment forToday" + rec."Cash Payment" + Rec."Cash closing Payment forToday";
            TotalCheck := rec."check Advance Payment forToday" + rec."cheque Payment" + Rec."check closing Payment forToday";
            TotalDraft := rec."Draft Advance Payment forToday" + rec."draft Payment" + Rec."Draft closing Payment forToday";
            TotalReduction := rec."Reduction Adv Payment forToday" + rec."Reduction Payment" + Rec."Reduction Clos. Paym. forToday";
            TotalTransfer := rec."Transfer Adv. Payment forToday" + rec."TRANSFER Payment" + rec."Transfer Closing Pymt forToday";
            //>>WDC02
            CurrPage.Update();
        end;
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
        CurrPage.Update();
        Rec.SetRespCenterFilter();
        Rec.SetRange("Date Filter", 0D, WorkDate());
        Rec.SetFilter("Date Filter2", '>=%1', WorkDate());
        Rec.SetFilter("Current Date Filter", '=%1', WorkDate());
        Rec.SetRange("User ID Filter", UserId());
        RoleCenterNotificationMgt.ShowNotifications();
        ConfPersonalizationMgt.RaiseOnOpenRoleCenterEvent();
        CurrPage.Update();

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
        TotalCash: Decimal;
        TotalCheck: Decimal;
        TotalDraft: Decimal;
        TotalReduction: Decimal;
        TotalTransfer: Decimal;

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

