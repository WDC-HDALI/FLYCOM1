pageextension 50005 "WDC Customer List" extends "Customer List"
{
    Editable = true;
    layout
    {
        addfirst(content)
        {
            group(searchgroup)
            {

                CaptionML = ENU = 'Filters', FRA = 'Filtres';
                field(CustomerNameFilter; CustomerNameFilter)
                {
                    CaptionML = ENU = 'Customer Name', FRA = 'Nom client';
                    ApplicationArea = all;
                    trigger OnValidate()
                    begin
                        Window.Open('Filtre en cours..');
                        CurrentPageFilter();
                        Window.Close();
                    end;
                }
            }
        }
        modify("Balance (LCY)")
        {
            Visible = false;
        }
        modify("Balance Due (LCY)")
        {
            Visible = false;
        }
        modify("Sales (LCY)")
        {
            Visible = false;
        }
        modify("Payments (LCY)")
        {
            Visible = false;
        }
        modify(Contact)
        {
            Visible = false;
        }
        addbefore("Phone No.")
        {
            // field("Customer Category"; Rec."Customer Category")
            // {
            //     ApplicationArea = all;
            // }
            field("Customer Amount"; Rec."Customer Amount")
            {
                ApplicationArea = all;
            }
            field("Open Payments"; Rec."Open Payments")
            {
                ApplicationArea = all;
            }
            field(CustomerBalance; CustomerBalance)
            {
                CaptionML = ENU = 'Customer Balance', FRA = 'Solde total';
                ApplicationArea = all;
                Editable = false;
                Style = Strong;
            }
            field("Last Cumul"; Rec."Last Cumul Amount")
            {
                ApplicationArea = all;
                Visible = IsVisibleForManager;
            }
            field(Address; Rec.Address)
            {
                ApplicationArea = all;
            }
            field(City; Rec.City)
            {
                ApplicationArea = all;
            }
            field("Post Code_"; Rec."Post Code")
            {
                ApplicationArea = all;
            }

        }
    }
    actions
    {
        addafter("&Customer")
        {
            action(ImportBalance)
            {
                CaptionML = ENG = 'Import Ticket Balance', FRA = 'Import Solde Tickets clients';
                Ellipsis = true;
                Image = Import;
                RunObject = xmlport "WDC Import Cust. Sales Balance";
                ApplicationArea = All;

            }
        }

        modify(Quotes)
        {
            Visible = false;
        }
        modify(Orders)
        {
            Visible = false;
        }
        modify("Return Orders")
        {
            Visible = false;
        }
        modify("Issued &Reminders")
        {
            Visible = false;
        }
        modify("Issued &Finance Charge Memos")
        {
            Visible = false;
        }
        modify(Sales_InvoiceDiscounts)
        {
            Visible = false;
        }
        modify(NewServiceInvoice)
        {
            Visible = false;
        }
        modify(NewServiceOrder)
        {
            Visible = false;
        }
        modify(NewServiceQuote)
        {
            Visible = false;
        }
        modify(NewSalesReturnOrder)
        {
            Visible = false;
        }
        modify(NewSalesCrMemo)
        {
            Visible = false;
        }
        modify(CustomerLedgerEntries)
        {
            Visible = false;
        }
        modify(Category_Category5)
        {
            Visible = false;
        }
        modify(Reports)
        {
            Visible = false;
        }

    }
    trigger OnOpenPage()
    var
        lUserSetup: Record "User Setup";
    begin
        IsVisibleForManager := false;
        lUserSetup.Get(UserId);
        if CompanyName <> 'DOC-TECH2' then
            if (lUserSetup."Is Manager" = false) and (lUserSetup."Is Accounter" = false) then
                rec.SetFilter("Responsibility Center", '%1|%2', lUserSetup."Sales Resp. Ctr. Filter", '')
            else if (lUserSetup."Is Manager" = false) and (lUserSetup."Is Accounter") then
                rec.SetFilter("No.", 'CL*');
        if lUserSetup."Is Manager" then
            IsVisibleForManager := true;
    end;

    trigger OnAfterGetRecord()
    var
        lUserSetup: Record "User Setup";
    begin
        CustomerBalance := 0;
        lUserSetup.Get(UserId);
        if CompanyName <> 'DOC-TECH2' then
            if (lUserSetup."Is Manager" = false) and (lUserSetup."Is Accounter" = false) then
                rec.SetFilter("Responsibility Center", '%1|%2', lUserSetup."Sales Resp. Ctr. Filter", '')
            else if (lUserSetup."Is Manager" = false) and (lUserSetup."Is Accounter") then
                rec.SetFilter("No.", 'CL*');


        CustomerBalance := Rec."Customer Amount" - Rec."Open Payments";
    end;

    local procedure CurrentPageFilter()
    begin
        Rec.SetFilter(Name, CustomerNameFilter);
        CurrPage.Update(false);
    end;

    var
        CustomerNameFilter: text[100];
        Window: Dialog;
        CustomerBalance: Decimal;
        IsVisibleForManager: Boolean;
}
