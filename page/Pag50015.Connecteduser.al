page 50015 "WDC Connected user"
{
    ApplicationArea = All;
    CaptionML = ENG = 'Connected Cashier', FRA = 'Caissier connecté';
    PageType = HeadlinePart;


    layout
    {
        area(content)
        {
            group(Control1)
            {
                ShowCaption = false;
                // field(GreetingText; RCHeadlinesPageCommon.GetGreetingText())
                // {
                //     ApplicationArea = Basic, Suite;
                //     Caption = 'Greeting headline';
                //     Editable = false;
                // }
                field(Cashier; Cashier)
                {
                    ApplicationArea = Basic, Suite;
                    // Caption = 'Greeting headline';
                    Editable = false;

                }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        lSalesPerson: Record 13;
    begin
        lSalesPerson.Reset();
        lSalesPerson.SetRange("Current Connected User", UserId);
        if Not lSalesPerson.FindFirst() then
            Page.RunModal(50007);
        CurrPage.Update();
        lSalesPerson.Reset();
        lSalesPerson.SetRange("Current Connected User", UserId);
        if lSalesPerson.FindFirst() then
            Cashier := lSalesPerson.Name;
        //  CurrPage.Update();y
    end;


    var
        RCHeadlinesPageCommon: Codeunit "RC Headlines Page Common";
        Cashier: text[100];
}
