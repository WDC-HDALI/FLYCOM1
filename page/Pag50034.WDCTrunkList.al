page 50034 "WDC Trunk List"
{
    ApplicationArea = All;
    CaptionML = ENG = 'Trunk List', FRA = 'Liste des camions';
    PageType = List;
    SourceTable = "WDC truck";
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Trunk No."; Rec."Trunk No.")
                {
                    ToolTip = 'Specifies the value of the Trunk No. field.', Comment = '%';
                }
                field("Trunk Type"; Rec."Trunk Type")
                {
                    ToolTip = 'Specifies the value of the Trunk Type field.', Comment = '%';
                }
                field(Registration; Rec.Registration)
                {
                    ToolTip = 'Specifies the value of the Registration field.', Comment = '%';
                }
                field("Registration No."; Rec."Registration No.")
                {
                    ToolTip = 'Specifies the value of the Registration No. field.', Comment = '%';
                }
                field("Serial No."; Rec."Serial No.")
                {
                    ToolTip = 'Specifies the value of the Serial No. field.', Comment = '%';
                }
                field("Assigned Conveyor"; Rec."Assigned Conveyor")
                {
                    ToolTip = 'Specifies the value of the Assigned Conveyor field.', Comment = '%';
                }
                field("Assigned Driver "; Rec."Assigned Driver ")
                {
                    ToolTip = 'Specifies the value of the Assigned Driver  field.', Comment = '%';
                }
                field(Availability; Rec.Availability)
                {
                    ToolTip = 'Specifies the value of the Availability field.', Comment = '%';
                }
                field("Real Weight"; Rec."Real Weight")
                {
                    ToolTip = 'Specifies the value of the Real Weight field.', Comment = '%';
                }
                field("Truck Payload"; Rec."Truck Payload")
                {
                    ToolTip = 'Specifies the value of the Truck Payload field.', Comment = '%';
                }
                field(SystemCreatedAt; Rec.SystemCreatedAt)
                {
                    ToolTip = 'Specifies the value of the SystemCreatedAt field.', Comment = '%';
                }
                field(SystemCreatedBy; Rec.SystemCreatedBy)
                {
                    ToolTip = 'Specifies the value of the SystemCreatedBy field.', Comment = '%';
                }
                field(SystemId; Rec.SystemId)
                {
                    ToolTip = 'Specifies the value of the SystemId field.', Comment = '%';
                }
                field(SystemModifiedAt; Rec.SystemModifiedAt)
                {
                    ToolTip = 'Specifies the value of the SystemModifiedAt field.', Comment = '%';
                }
                field(SystemModifiedBy; Rec.SystemModifiedBy)
                {
                    ToolTip = 'Specifies the value of the SystemModifiedBy field.', Comment = '%';
                }


            }
        }
    }
}
