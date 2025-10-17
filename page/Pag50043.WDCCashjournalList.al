page 50043 "WDC Cash journal List"
{
    //***********Documentation***************
    //WDC01  CHG 10/10/2024  Create this current Objects

    ApplicationArea = All;
    CaptionML = ENG = 'Cash journal List', FRA = 'Journal de caisse';
    PageType = List;
    SourceTable = "WDC Cash journal";
    UsageCategory = Lists;
    CardPageId = 50044;
    DeleteAllowed = false;
    ModifyAllowed = false;


    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(Cashier; Rec.Cashier)
                {
                    ApplicationArea = all;
                }
                field(NameCashier; Rec.Name)
                {
                    ApplicationArea = all;
                }
                field("Posting Date"; Rec."Posting Date")
                {
                    ApplicationArea = all;
                }
                field("Cash Fund Time"; Rec."Cash Fund Time")
                {
                    ApplicationArea = all;
                }
                field("Cash Fund amount"; Rec."Cash Fund amount")
                {
                    ApplicationArea = all;
                }

                field("Cash Closing Amount"; Rec."Cash Closing Amount")
                {
                    ApplicationArea = all;
                }
                field("Cash Closing Time"; Rec."Cash Closing Time")
                {
                    ApplicationArea = all;
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = all;
                }
            }
        }
    }

    trigger OnOpenPage()
    var
        lSalespersonPurch: Record "Salesperson/Purchaser";
    begin
        lSalespersonPurch.RESET;
        lSalespersonPurch.SetRange("Current Connected User", UserId);
        If lSalespersonPurch.FindSet() Then
            if (lSalespersonPurch."Store Manager" = false) and (lSalespersonPurch."Super Admin" = false) then
                rec.SetFilter(cashier, lSalespersonPurch.Code);
    end;

    // trigger OnAfterGetRecord()
    // var
    //     lSalespersonPurch: Record "Salesperson/Purchaser";
    // begin
    //     lSalespersonPurch.RESET;
    //     lSalespersonPurch.SetRange("Current Connected User", UserId);
    //     If lSalespersonPurch.FindSet() Then
    //         if (lSalespersonPurch.Admin = false) and (lSalespersonPurch."Super Admin" = false) then
    //             rec.SetFilter(cashier, lSalespersonPurch.Code);
    // end;
}
