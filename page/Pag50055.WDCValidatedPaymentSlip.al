page 50055 "WDC Validated Payment Slip"
{
    ApplicationArea = All;
    Captionml = ENG = 'Validated Payment Slip', FRA = 'Bordereau de paiement validé';
    PageType = List;
    SourceTable = "WDC Payment Slip Header";
    UsageCategory = Lists;
    CardPageId = 50031;
    SourceTableView = where(Status = filter(Validated));
    ModifyAllowed = false;
    DeleteAllowed = false;
    InsertAllowed = false;
    Editable = false;
    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("No."; Rec."No.")
                {
                    ToolTip = 'Specifies the value of the No. field.', Comment = '%';
                }
                field("Payment Slip Date"; Rec."Payment Slip Date")
                {
                    ToolTip = 'Specifies the value of the Payment Slip Date field.', Comment = '%';
                }
                field("Total Amount"; Rec."Total Amount")
                {
                    ToolTip = 'Specifies the value of the Total Amount field.', Comment = '%';
                }
                field(Status; Rec.Status)
                {
                    ToolTip = 'Specifies the value of the Total Amount field.', Comment = '%';
                    Editable = false;
                    StyleExpr = StyleTxt;
                }
            }
        }
    }
    procedure Color(): text[30]
    begin
        if rec.Status = Rec.Status::Validated then
            exit('favorable');
    end;

    trigger OnAfterGetRecord()
    begin
        StyleTxt := Color();
    end;

    trigger OnDeleteRecord(): Boolean
    var
        lPaiementTicket: record "WDC Payments Ticket";
        Err001: TextConst FRA = 'Vous ne pouvez pas supprimer un bordereau de paiement lancé',
                          ENG = 'You cannot delete a Validated payment slip';
    begin
        if rec.Status = rec.status::Validated then
            Error(Err001)
        else begin
            lPaiementTicket.Reset();
            lPaiementTicket.SetRange("Payment Slip No.", rec."No.");
            if lPaiementTicket.FindSet() then
                repeat
                    lPaiementTicket."Payment Slip No." := '';
                    lPaiementTicket.Modify();
                until lPaiementTicket.Next() = 0;
        end;

    end;

    var
        StyleTxt: Text;
}

