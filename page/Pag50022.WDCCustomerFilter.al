page 50022 "WDC Customer Filter"
{
    //**************Documentation**************
    //WDC01 CHG  19/07/2024  Create this currentObject

    PageType = StandardDialog;
    DeleteAllowed = false;
    CaptionML = ENG = 'Enter Customer Code', FRA = 'Entrer le code client';

    layout
    {
        area(Content)
        {
            field(CustomerCode; CustomerCode)
            {
                ApplicationArea = All;
                CaptionML = ENG = 'Customer No.', FRA = 'N° client';
                TableRelation = Customer;
            }
        }
    }
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        lSalesHeader: Record "Sales Header";
        lpaymentApplication: Page "WDC Ticket Payment Application";
        Err01: TextConst FRA = 'Veuillez remplir N° De client!!!',
                         ENU = 'Please Fill in Customer No!!!';
        Err02: TextConst FRA = 'Aucun ticket ouvert pour ce client.',
                         ENU = 'No open ticket for this client.';
    begin
        if CloseAction in [Action::OK] then begin
            if CustomerCode <> '' then begin
                lSalesHeader.Reset();
                lSalesHeader.SetCurrentKey("No.", "Sell-to Customer No.");
                lSalesHeader.SetRange("Sell-to Customer No.", CustomerCode);
                lSalesHeader.SetRange("Document Type", lSalesHeader."Document Type"::Order);
                lSalesHeader.SetRange("Ticket Type", lSalesHeader."Ticket Type"::"Cash Ticket");
                lSalesHeader.CalcFields("Ticket Amount");
                lSalesHeader.SetFilter("Ticket Amount", '>%1', 0);
                if lSalesHeader.FindSet() then begin
                    lpaymentApplication.SetTableView(lSalesHeader);
                    lpaymentApplication.RunModal();
                end else
                    Error(Err02);
            end else
                Error(Err01);
        end;
    end;

    var
        CustomerCode: Code[20];

}

