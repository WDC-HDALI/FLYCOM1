report 50011 "WDC Closing Day Report"
{
    ApplicationArea = All;
    CaptionML = ENG = 'Closing Day Report', FRA = 'Clôture fin de journnée';
    RDLCLayout = './.vscode/src/Report/RDLC/Cloture.rdl';
    UsageCategory = Documents;
    dataset
    {
        dataitem(SalesCue; "Sales Cue")
        {

            column(CashPayment; "Cash Payment")
            {
            }
            column(ChequePayment; "Cheque Payment")
            {
            }
            // column(CreditAmountToday; "Credit Amount Today")
            // {
            // }
            // column(CreditTicket; "Credit Ticket Number")
            // {
            // }
            column(DraftPayment; "Draft Payment")
            {
            }

            column(TRANSFERPayment; "TRANSFER Payment")
            {
            }
            column(TicketNumberforToday; "Ticket Number for Today")
            {
            }
            // column(TotalCredit; "Total Credit")
            // {
            // }

            column(TotalTTCtoday; "Total TTC today")
            {
            }
            column(TotalCashOpenPayment; "Total Cash Open Payment")
            {
            }
            column(TotalCheckopenPayment; "Total Check open Payment")
            {
            }
            column(TotalDraftopenPayment; "Total Draft open Payment")
            {
            }
            column(DateImp; DateImp)
            {

            }
            column(Current_Date_Filter; "Current Date Filter")
            {

            }
            column(Cashier; CashierFilter)
            {

            }
            column(FilterDate; PostingDateFilter)
            {

            }
            column(CompanyCity; companyinfo.City)
            {
            }
            column(LegalForm; companyinfo."Legal Form")
            {
            }
            column(CompanyName; CompanyInfo."Name")
            {
            }
            column(CompanyPostCod; companyinfo."Post Code")
            {
            }
            column(CompanyAdress; companyinfo.Address)
            {
            }
            column(CompanyAdress2; companyinfo."Address 2")
            {
            }

            column(CompanyTVAINTRA; companyinfo."VAT Registration No.")
            {
            }
            column(CompanySIRET; companyinfo."Registration No.")
            {
            }
            column(CompanyRegister; companyinfo."Trade Register")
            {
            }
            column(companyinfo_Capital; companyinfo."Stock Capital")
            {
            }
            column(CompanyHomePage; CompanyInfo."Home Page")
            {
            }
            column(CompanyEMail; CompanyInfo."E-Mail")
            {
            }
            column(CompanyPicture; CompanyInfo.Picture)
            {
            }
            column(CompanyPhoneNo; CompanyInfo."Phone No.")
            {
            }
            column(CompanyGiroNo; CompanyInfo."Giro No.")
            {
            }
            column(CompanyBankName; CompanyInfo."Bank Name")
            {
            }
            column(CompanyBankBranchNo; CompanyInfo."Bank Branch No.")
            {
            }
            column(CompanyBankBranchNo_Lbl; CompanyInfo.FieldCaption("Bank Branch No."))
            {
            }
            column(CompanyBankAccountNo; CompanyInfo."Bank Account No.")
            {
            }
            column(CompanyIBAN; CompanyInfo.IBAN)
            {
            }
            column(CompanyIBAN_Lbl; CompanyInfo.FieldCaption(IBAN))
            {
            }
            column(CompanySWIFT; CompanyInfo."SWIFT Code")
            {
            }
            column(CompanySWIFT_Lbl; CompanyInfo.FieldCaption("SWIFT Code"))
            {
            }

            column(CashFundamount; WDCCashJournal."Cash Fund amount")
            {

            }
            column(CashClosingAmount; WDCCashJournal."Cash Closing Amount")
            {
            }
            column(CashFundTime; WDCCashJournal."Cash Fund Time")
            {
            }
            column(CashClosingTime; WDCCashJournal."Cash Closing Time")
            {
            }
            column(postingdate; WDCCashJournal."Posting Date")
            {
            }
            trigger OnAfterGetRecord()
            var
                lSalesPerson: record "Salesperson/Purchaser";
            begin
                SalesCue.SetFilter("Current Date Filter", '%1', PostingDateFilter);
                lSalesPerson.Reset();
                lSalesPerson.SetRange("Current Connected User", UserId);
                if lSalesPerson.FindFirst() then begin
                    CashierFilter := lSalesPerson.Code;
                    LocationFilter := lSalesPerson."Default Location Code";
                    SalesCue.setfilter("Cashier Filter", CashierFilter);
                    SalesCue.setfilter("Location Filter", LocationFilter);
                end;
                SalesCue.CalcFields("Draft payment", "All Draft Payment", "Cash Payment", "Cheque Payment", "Total Draft open Payment",
                "Total Cash open Payment", "Total Check open Payment",
                 "Ticket Number for Today", "Total Number of Tickets", "Total TTC", "Total TTC today", "TRANSFER Payment");
                WDCCashJournal.Reset();
                WDCCashJournal.SetFilter(Cashier, CashierFilter);
                WDCCashJournal.SetFilter("Posting Date", '%1', PostingDateFilter);
                if WDCCashJournal.FindSet() then;
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                group(GroupName)
                {
                    CaptionML = ENG = 'Filter', FRA = 'Filtrer par';
                    field(CodeFilter; LocationFilter)
                    {
                        TableRelation = Location where(Code = filter('<>*V*&<>*C*'));
                        ApplicationArea = all;
                    }
                    field(CashierFilter; CashierFilter)
                    {
                        ApplicationArea = all;
                    }
                    field(FilterDate; PostingDateFilter)
                    {
                        ApplicationArea = all;
                    }
                }
            }
        }
        actions
        {
            area(Processing)
            {
            }
        }
    }
    trigger OnInitReport()
    var
        lSalespersonPurch: record "Salesperson/Purchaser";
    begin
        lSalespersonPurch.RESET;
        lSalespersonPurch.SetRange("Current Connected User", UserId);
        If lSalespersonPurch.FindSet() Then begin
            LocationFilter := lSalespersonPurch."Default Location Code";
            PostingDateFilter := WorkDate();
        end;
        CompanyInfo.Get();
        CompanyInfo.CalcFields(Picture);
    end;


    var
        companyinfo: record "Company Information";
        DateImp: Date;
        CashierFilter: code[20];
        WDCCashJournal: Record "WDC Cash Journal";
        CashFundamount: Decimal;
        LocationFilter: code[10];
        PostingDateFilter: Date;

}
