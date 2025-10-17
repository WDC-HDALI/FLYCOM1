
page 50004 "WDC Item List"
{
    CaptionML = ENG = 'Items', FRA = 'Articles';
    ApplicationArea = all;
    PageType = StandardDialog;
    SourceTable = Item;
    RefreshOnActivate = true;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    layout
    {

        area(content)
        {
            grid(Filters)

            {

                CaptionML = ENU = 'Filters', FRA = 'Filtres';
                field(DescriptionFilter; DescriptionFilter)
                {
                    CaptionML = ENU = 'Description', FRA = 'Description';
                    ApplicationArea = all;
                    trigger OnValidate()
                    begin
                        Window.Open('Filtre en cours..');
                        CurrentPageFilter();
                        Window.Close();
                    end;
                }
            }
            repeater(Control1)
            {
                Caption = 'Item';
                //<<WDC.IM
                field(BarCode; Rec.BarCode)
                {
                    ApplicationArea = all;
                }
                //>>WDC.IM
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                    TableRelation = Item;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                }
                field("Item Category Code"; Rec."Item Category Code")
                {
                    ApplicationArea = Basic, Suite;
                }
                field("Location Inventory"; Rec."Location Inventory")
                {
                    ApplicationArea = Invoicing, Basic, Suite;
                }
                field("Unit Price"; Rec."Unit Price")
                {
                    ApplicationArea = Invoicing, Basic, Suite;
                }

            }
        }
    }
    trigger OnAfterGetCurrRecord()
    var
        FilteredItem: Record Item;
        CRMCouplingManagement: Codeunit "CRM Coupling Management";
        WorkflowWebhookManagement: Codeunit "Workflow Webhook Management";
    begin
        if CRMIntegrationEnabled then
            CRMIsCoupledToRecord := CRMCouplingManagement.IsRecordCoupledToCRM(Rec.RecordId);

        OpenApprovalEntriesExist := ApprovalsMgmt.HasOpenApprovalEntries(Rec.RecordId);

        CanCancelApprovalForRecord := ApprovalsMgmt.CanCancelApprovalForRecord(Rec.RecordId);

        WorkflowWebhookManagement.GetCanRequestAndCanCancel(Rec.RecordId, CanRequestApprovalForFlow, CanCancelApprovalForFlow);

        SetWorkflowManagementEnabledState();

        CurrPage.SetSelectionFilter(FilteredItem);
    end;

    trigger OnAfterGetRecord()
    var
        lSalespersonPurch: Record "Salesperson/Purchaser";
        lUserSetup: Record "User Setup";
    begin
        // lSalespersonPurch.RESET;
        // lSalespersonPurch.SetRange("Current Connected User", UserId);
        // If lSalespersonPurch.FindSet() Then
        //     lUserSetup.get(UserId);
        // if (lUserSetup."Qty to invoice Visible" = false) then
        //     rec.SetFilter("Location Filter", lSalespersonPurch."Default Location Code");//WDC.SH

        lUserSetup.Get(UserId);
        lSalespersonPurch.RESET;
        lSalespersonPurch.SetRange("Current Connected User", UserId);
        If lSalespersonPurch.FindSet() Then begin
            if (lUserSetup."Not Allow Sales Location") and (lUserSetup."Location Agent" = false) then begin
                rec.SetFilter("Location Filter1", lSalespersonPurch."Default Location Code");
            end
        end Else
            rec.SetFilter("Location Filter1", lUserSetup."Sales Resp. Ctr. Filter");

        rec.CalcFields("Inventory Flycom", "Location Inventory");
        EnableControls();
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        if RunOnTempRec then begin
            TempItemFilteredFromAttributes.Copy(Rec);
            Found := TempItemFilteredFromAttributes.Find(Which);
            if Found then
                Rec := TempItemFilteredFromAttributes;
            exit(Found);
        end;
        exit(Rec.Find(Which));
    end;



    trigger OnNextRecord(Steps: Integer): Integer
    var
        ResultSteps: Integer;
    begin
        if RunOnTempRec then begin
            TempItemFilteredFromAttributes.Copy(Rec);
            ResultSteps := TempItemFilteredFromAttributes.Next(Steps);
            if ResultSteps <> 0 then
                Rec := TempItemFilteredFromAttributes;
            exit(ResultSteps);
        end;
        exit(Rec.Next(Steps));
    end;

    trigger OnOpenPage()
    var
        IntegrationTableMapping: Record "Integration Table Mapping";

        CRMIntegrationManagement: Codeunit "CRM Integration Management";
    begin
        CRMIntegrationEnabled := CRMIntegrationManagement.IsCRMIntegrationEnabled();
        if CRMIntegrationEnabled then
            if IntegrationTableMapping.Get('ITEM-PRODUCT') then
                BlockedFilterApplied := IntegrationTableMapping.GetTableFilter().Contains('Field54=1(0)');
        ExtendedPriceEnabled := PriceCalculationMgt.IsExtendedPriceCalculationEnabled();
        IsFoundationEnabled := ApplicationAreaMgmtFacade.IsFoundationEnabled();
        SetWorkflowManagementEnabledState();
        IsOnPhone := ClientTypeManagement.GetCurrentClientType() = CLIENTTYPE::Phone;

    end;

    var
        TempItemFilteredFromAttributes: Record Item temporary;
        ApplicationAreaMgmtFacade: Codeunit "Application Area Mgmt. Facade";
        PowerBIServiceMgt: Codeunit "Power BI Service Mgt.";
        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
        ClientTypeManagement: Codeunit "Client Type Management";
        PriceCalculationMgt: Codeunit "Price Calculation Mgt.";

    protected var
        IsFoundationEnabled: Boolean;
        CRMIntegrationEnabled: Boolean;
        CRMIsCoupledToRecord: Boolean;
        BlockedFilterApplied: Boolean;
        ExtendedPriceEnabled: Boolean;
        OpenApprovalEntriesExist: Boolean;
        EnabledApprovalWorkflowsExist: Boolean;
        CanCancelApprovalForRecord: Boolean;
        IsOnPhone: Boolean;
        RunOnTempRec: Boolean;
        EventFilter: Text;
        CanRequestApprovalForFlow: Boolean;
        CanCancelApprovalForFlow: Boolean;
        RunOnPickItem: Boolean;
        IsNonInventoriable: Boolean;
        IsInventoriable: Boolean;
        PowerBIVisible: Boolean;



    local procedure EnableControls()
    begin
        IsNonInventoriable := Rec.IsNonInventoriableType();
        IsInventoriable := Rec.IsInventoriableType();
    end;

    local procedure SetWorkflowManagementEnabledState()
    var
        WorkflowManagement: Codeunit "Workflow Management";
        WorkflowEventHandling: Codeunit "Workflow Event Handling";
    begin
        EventFilter := WorkflowEventHandling.RunWorkflowOnSendItemForApprovalCode() + '|' +
          WorkflowEventHandling.RunWorkflowOnItemChangedCode();

        EnabledApprovalWorkflowsExist := WorkflowManagement.EnabledWorkflowExist(DATABASE::Item, EventFilter);
    end;


    local procedure CurrentPageFilter()
    begin
        Rec.SetFilter(Description, DescriptionFilter);
        CurrPage.Update();
    end;

    var
        ItemNoFilter: code[150];
        descriptionFilter: text[150];
        Window: Dialog;


}

