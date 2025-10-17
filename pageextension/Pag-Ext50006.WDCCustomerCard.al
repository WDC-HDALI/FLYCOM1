pageextension 50006 "WDC Customer Card" extends "Customer Card"
{
    //******************Documentation******************
    //WDC01 CHG 13/08/2024  Add new Filed 

    layout
    {

        modify("Salesperson Code")
        {
            trigger OnLookup(var Text: Text): Boolean
            var
                SalesPurchaser: Record "Salesperson/Purchaser";
                SalespersonsPurchasers: Page "Salespersons/Purchasers";

            begin
                SalesPurchaser.Reset();
                SalesPurchaser.SetFilter("Staff Type", '=%1', SalesPurchaser."Staff Type"::salesperson);
                SalespersonsPurchasers.SetTableView(SalesPurchaser);
                SalespersonsPurchasers.RunModal();

            end;
        }
        modify("VAT Registration No.")
        {
            Editable = rec.CIN = '';
        }
        modify("Payment Terms Code")
        {
            ShowMandatory = false;
        }
        addbefore("Salesperson Code")
        {
            field("Customer Category"; Rec."Customer Category")
            {
                ApplicationArea = all;
            }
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
            field("Customer Credit Limit"; rec."Customer Credit Limit")
            {
                ApplicationArea = all;
            }
        }
        //<<WDC01
        addafter(Name)
        {
            field(CIN; Rec.CIN)
            {
                Editable = rec."VAT Registration No." = '';
                ApplicationArea = all;
            }
        }
        //>>WDC01
        modify("Bill-to Customer No.")
        {
            Editable = false;
        }
        modify("Phone No.")
        {
            ShowMandatory = true;
        }

        modify("IC Partner Code")
        {
            Visible = false;
        }
        modify("Balance (LCY)")
        {
            Visible = false;
        }
        modify(BalanceAsVendor)
        {
            Visible = false;
        }
        modify("Balance Due")
        {
            Visible = false;
        }
        modify("Credit Limit (LCY)")
        {
            Visible = false;
        }
        modify("Privacy Blocked")
        {
            Visible = false;
        }
        modify("Service Zone Code")
        {
            Visible = false;
        }
        modify("Document Sending Profile")
        {
            Visible = false;
        }
        modify(TotalSales2)
        {
            Visible = false;
        }
        modify("CustSalesLCY - CustProfit - AdjmtCostLCY")
        {
            Visible = false;
        }
        modify(AdjCustProfit)
        {
            Visible = false;
        }
        modify(AdjProfitPct)
        {
            Visible = false;
        }
        modify("EORI Number")
        {
            Visible = false;
        }
        modify(GLN)
        {
            Visible = false;
        }
        modify("Use GLN in Electronic Document")
        {
            Visible = false;
        }
        modify("Copy Sell-to Addr. to Qte From")
        {
            Visible = false;
        }
        modify("Tax Liable")
        {
            Visible = false;
        }
        modify("Tax Area Code")
        {
            Visible = false;
        }
        modify("Registration Number")
        {
            Visible = false;
        }
        modify("SIREN No.")
        {
            Visible = false;
        }
        modify(Payments)
        {
            Visible = false;
        }
        modify(Shipping)
        {
            Visible = false;
        }
        modify(Statistics)
        {
            Visible = false;
        }
        modify("Balance Due (LCY)")
        {
            Visible = false;
        }
        modify("Payments (LCY)")
        {
            Visible = false;
        }
        addafter("Bill-to Customer No.")
        {
            field("Bill-to Customer No. 2"; rec."Bill-to Customer No. 2")
            {
                ApplicationArea = all;
            }
            field("Bill-to Customer No. 3"; rec."Bill-to Customer No. 3")
            {
                ApplicationArea = all;
            }
            field("Bill-to Customer No. 4"; rec."Bill-to Customer No. 4")
            {
                ApplicationArea = all;
            }
        }

    }
    actions
    {
        addafter("&Customer")
        {
            action(Customeramount)
            {
                CaptionML = ENG = 'Update ExtractCustomer', FRA = 'Corriger Extrait client';
                Ellipsis = true;
                Image = CustomerCode;
                ApplicationArea = All;
                trigger OnAction()
                var
                    UpdateCustomerExtract: Codeunit "WDC Cust. Pay. Entries Mgmt.";
                    lUsersetup: Record "User Setup";
                begin
                    lUsersetup.Get(UserId);
                    if Not lUsersetup."Is Manager" then
                        Error('You are not authorized to update the Customer Extract. Please contact your system administrator.');
                    if Confirm('This action will update the Customer Extract. Do you want to continue?', false) then
                        UpdateCustomerExtract.CreateCustomerPaymentEntries(Rec."No.");
                end;

            }
            action(UpdateWrongCustomers)
            {
                CaptionML = ENG = 'Update Wrong Customers', FRA = 'Corriger clients en erreurs';
                Ellipsis = true;
                Image = CustomerCode;
                ApplicationArea = All;
                RunObject = codeunit "WDC Cust. Pay. Entries Mgmt.";
            }
            action("Customer Extract")
            {
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                CaptionML = ENG = 'Customer Extract', FRA = 'Extrait client';
                Ellipsis = true;
                Image = EntriesList;
                ApplicationArea = All;
                RunPageView = sorting("Entry No.") order(descending);
                RunObject = page "WDC Customer Payment Entries";
                RunPageLink = "Customer No." = field("No.");
            }
            action("Print Customer Extract")
            {
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                CaptionML = ENG = 'Print Customer Extract', FRA = 'Imprimer Extrait';
                Ellipsis = true;
                Image = PeriodEntries;
                ApplicationArea = All;
                trigger OnAction()
                var
                    lCustExtract: Report "WDC Customers Tickets Details";
                    lCustomer: record Customer;
                begin
                    lCustomer.Reset();
                    lCustomer.SetRange("No.", rec."No.");
                    if lCustomer.FindFirst() then begin
                        lCustExtract.SetTableView(lCustomer);
                        lCustExtract.Run();
                    end;
                end;

            }
        }
    }
    trigger OnAfterGetRecord()
    begin
        CustomerBalance := 0;
        CustomerBalance := Rec."Customer Amount" - Rec."Open Payments";
    end;

    var
        CustomerBalance: Decimal;

}