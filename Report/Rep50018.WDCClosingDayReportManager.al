report 50018 "WDC Closing Day Report Manager"
{
    ApplicationArea = All;
    CaptionML = ENG = 'Closing Day Report', FRA = 'Clôture fin de journnée admin';
    RDLCLayout = './.vscode/src/Report/RDLC/ClotureAdmin.rdl';
    UsageCategory = Documents;
    dataset
    {
        // dataitem("WDC Cash Journal"; "WDC Cash Journal")
        // {
        //     DataItemTableView = sorting("Posting Date", Cashier);
        dataitem(SalesCue; "Sales Cue")
        {

            column(CashPayment; "All Cash Payment")
            {
            }
            column(ChequePayment; "All Cheque Payment")
            {
            }
            column(DraftPayment; "All Draft Payment")
            {
            }

            column(TRANSFERPayment; "All TRANSFER Payment")
            {
            }
            column(TicketNumberforToday; "Ticket Number for Today")
            {
            }

            column(TotalTTCtoday; "Total TTC today")
            {
            }
            column(DateImp; DateImp)
            {
            }
            column(TotalCheckopenPayment; "Total Check open Payment")
            {
            }
            column(TotalCashOpenPayment; "Total Cash Open Payment")
            {
            }

            column(TotalDraftopenPayment; "Total Draft open Payment")
            {
            }

            column(Current_Date_Filter; "Current Date Filter")
            {

            }
            column(Cashier; CashierFilter)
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
                //  SalesCue.SetFilter("Current Date Filter", '%1', WorkDate);
                SalesCue.CalcFields("All Cash Payment", "All Cheque Payment", "All Credit Ticket", "Draft payment", "All Draft Payment",
                 "All TRANSFER Payment", "Cash Payment", "Cheque Payment",
                "Ticket Number for Today", "Total Number of Tickets", "Total TTC", "Total TTC today", "TRANSFER Payment",
                "Total Cash Open Payment", "Total Check open Payment", "Total Check open Payment", "All Cash Payment", "All Cheque Payment",
                "All Draft Payment", "All TRANSFER Payment");

                lSalesPerson.Reset();
                lSalesPerson.SetRange("Current Connected User", UserId);
                if lSalesPerson.FindFirst() then begin
                end;
                WDCCashJournal.Reset();
                WDCCashJournal.SetRange(Cashier, CashierFilter);
                WDCCashJournal.SetRange("Posting Date", DateComptabilisation);
                if WDCCashJournal.FindSet() then;
            end;

            trigger OnPreDataItem()
            begin
                SalesCue.SetRange("Current Date Filter", DateComptabilisation);
                // SalesCue.SetFilter("Location Filter", LocationCode);
                SalesCue.SetFilter("Cashier Filter", CashierFilter);
            end;

        }
        //}
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                group(FilterGroup)
                {
                    CaptionML = ENG = 'Filter', FRA = 'Filtrer par';
                    field(cashier; CashierFilter)
                    {
                        CaptionML = ENG = 'Cashier Filter', FRA = 'Filtre caissier';
                        TableRelation = "Salesperson/Purchaser";
                    }
                    field(DateComptabilisation; DateComptabilisation)
                    {
                        CaptionML = ENG = 'Filter Date', FRA = 'Filtrer par date';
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
    begin
        CompanyInfo.Get();
        CompanyInfo.CalcFields(Picture);
    end;

    var
        companyinfo: record "Company Information";
        DateImp: Date;
        CashierFilter: code[20];
        WDCCashJournal: Record "WDC Cash Journal";
        CashFundamount: Decimal;
        DateComptabilisation: Date;
    //  LocationCode: code[10];

}
