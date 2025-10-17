report 50010 "WDC Statistics"
{
    ApplicationArea = All;
    CaptionML = ENG = ' Summary of Tickets', FRA = 'Récap des tickets';
    RDLCLayout = './.vscode/src/Report/RDLC/TicketRecap.rdl';
    UsageCategory = Documents;
    dataset
    {
        dataitem(SalesCue; "Sales Cue")
        {
            column(AllCashPayment; "All Cash Payment")
            {
            }
            column(AllChequePayment; "All Cheque Payment")
            {
            }
            column(AllCreditTicket; "All Credit Ticket")
            {
            }
            column(AllDraftPayment; "All Draft Payment")
            {
            }

            column(AllTRANSFERPayment; "All TRANSFER Payment")
            {
            }
            // column(AllTotalCredit; "Total Credit")
            // {
            // }
            column(CashPayment; "Cash Payment")
            {
            }
            column(ChequePayment; "Cheque Payment")
            {
            }

            column(DraftPayment; "Draft Payment")
            {
            }

            column(TRANSFERPayment; "TRANSFER Payment")
            {
            }
            column(TicketNumberforToday; "Ticket Number for Today")
            {
            }

            column(TotalNumberofTickets; "Total Number of Tickets admin")
            {
            }
            column(TotalTTC; "Total TTC admin")
            {
            }
            column(TotalNumberofTicketsSousse; "Total Number of Tickets Sousse")
            {
            }
            column(TotalTTCtodaySousse; "Total TTC today Sousse")
            {
            }

            column(TotalTTCtoday; "Total TTC today")
            {
            }
            column(ReturnTicketTotalAdmin; "Return Ticket Total Admin")
            {
            }
            column(ReturnTickeTotalSousse; "Return Ticket Total Sousse")
            {
            }
            column(ReturnTicketNoTodaySousse; "Return Ticket No. Today Sousse")
            {
            }
            column(CashPaymentSousseToday; "Cash Payment Sousse Today")
            {
            }
            column(ChequePaymentSousseToday; "Cheque Payment Sousse Today")
            {
            }
            column(DraftPaymentSoussetoday; "Draft Payment Sousse today")
            {
            }
            column(TRANSFERPaymentSousseToday; "TRANSFER Payment Sousse Today")
            {
            }
            column(TotalNumberofTicketsSfax; "Total Number of Tickets Sfax")
            {
            }
            column(TotalTTCtodaySfax; "Total TTC today Sfax")
            {
            }
            column(ReturnTicketTotalSfax; "Return Ticket Total Sfax")
            {
            }
            column(ReturnTicketNoTodaySfax; "Return Ticket No. Today Sfax")
            {
            }
            column(CashPaymentSfaxToday; "Cash Payment Sfax Today")
            {
            }
            column(ChequePaymentSfaxToday; "Cheque Payment Sfax Today")
            {
            }
            column(DraftPaymentSfaxtoday; "Draft Payment Sfax today")
            {
            }
            column(TRANSFERPaymentSfaxToday; "TRANSFER Payment Sfax Today")
            {
            }

            column(TotalNumberofTicketsTunis; "Total Number of Tickets Tunis")
            {
            }
            column(TotalTTCtodayTunis; "Total TTC today Tunis")
            {
            }
            column(ReturnTicketTotalTunis; "Return Ticket Total Tunis")
            {
            }
            column(ReturnTicketNoTodayTunis; "Return Ticket No. Today Tunis")
            {
            }
            column(CashPaymentTunisToday; "Cash Payment Tunis Today")
            {
            }
            column(ChequePaymentTunisToday; "Cheque Payment Tunis Today")
            {
            }
            column(DraftPaymentTunistoday; "Draft Payment Tunis today")
            {
            }
            column(TRANSFERPaymentTunisToday; "TRANSFER Payment Tunis Today")
            {
            }
            column(CashAdvancePaymentforToday; "Cash Advance Payment forToday")
            {
            }
            column(CheckAdvancePaymentforToday; "Check Advance Payment forToday")
            {
            }
            column(DraftAdvancePaymentforToday; "Draft Advance Payment forToday")
            {
            }
            column(TotalofTicketsSousse; "Total of Tickets Sousse")
            {
            }
            column(TotalTTCSousse; "Total TTC Sousse")
            {
            }
            column(ReturnTicketSousse; "Return Ticket Sousse")
            {
            }
            column(ReturnTicketNoSousse; "Return Ticket No. Sousse")
            {
            }
            column(CashPaymentSousse; "Cash Payment Sousse")
            {
            }
            column(ChequePaymentSousse; "Cheque Payment Sousse")
            {
            }
            column(DraftPaymentSousse; "Draft Payment Sousse")
            {
            }
            column(TotalTicketsTunis; "Total of Tickets Tunis")
            {
            }
            column(TotalTTCTunis; "Total TTC Tunis")
            {
            }
            column(ReturnTicketTunis; "Return Ticket Tunis")
            {
            }
            column(ReturnTicketNoTunis; "Return Ticket No. Tunis")
            {
            }
            column(CashPaymentTunis; "Cash Payment Tunis")
            {
            }
            column(ChequePaymentTunis; "Cheque Payment Tunis")
            {
            }
            column(DraftPaymentTunis; "Draft Payment Tunis")
            {
            }
            column(TotalofTicketsSfax; "Total of Tickets Sfax")
            {
            }
            column(TotalTTCSfax; "Total TTC Sfax")
            {
            }
            column(ReturnTicketSfax; "Return Ticket Sfax")
            {
            }
            column(ReturnTicketNoSfax; "Return Ticket No. Sfax")
            {
            }
            column(CashPaymentSfax; "Cash Payment Sfax")
            {
            }
            column(ChequePaymentSfax; "Cheque Payment Sfax")
            {
            }
            column(DraftPaymentSfax; "Draft Payment Sfax")
            {
            }
            column(CashOpenPaymenttodaySousse; "Cash Open Payment today Sousse")
            {
            }
            column(CheckopenPaymenttodaySousse; "Check openPayment today Sousse")
            {
            }
            column(DraftopenPaymenttodaySousse; "Draft openPayment today Sousse")
            {
            }
            column(CashOpenPaymentSousse; "Cash Open Payment Sousse")
            {
            }
            column(CheckopenPaymentSousse; "Check open Payment Sousse")
            {
            }
            column(DraftopenPaymentSousse; "Draft open Payment Sousse")
            {
            }
            column(CashOpenPaymenttodayTunis; "Cash Open Payment today Tunis")
            {
            }
            column(CheckopenPaymenttodayTunis; "Check Open Payment today Tunis")
            {
            }
            column(DraftopenPaymenttodayTunis; "Draft Open Payment today Tunis")
            {
            }
            column(CashOpenPaymentTunis; "Cash Open Payment Tunis")
            {
            }
            column(CheckopenPaymentTunis; "Check open Payment Tunis")
            {
            }
            column(DraftopenPaymentTunis; "Draft open Payment Tunis")
            {
            }
            column(CashOpenPaymentsfax; "Cash Open Payment Sfax")
            {
            }
            column(CheckopenPaymentsfax; "Check open Payment sfax")
            {
            }
            column(DraftopenPaymentsfax; "Draft open Payment sfax")
            {
            }
            column(CashOpenPaymenttodaySfax; "Cash Open Payment today Sfax")
            {
            }
            column(CheckopenPaymenttodaySfax; "Check openPayment today Sfax")
            {
            }
            column(DraftopenPaymenttodaySfax; "Draft openPayment today Sfax")
            {
            }
            column(DateImp; DateImp)
            {

            }
            column(Current_Date_Filter; "Current Date Filter")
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

            trigger OnAfterGetRecord()
            begin
                SalesCue.SetFilter("Current Date Filter", '%1', WorkDate);
                SalesCue.CalcFields(
                  "All Cash Payment", "All Cheque Payment", "All Credit Ticket", "Draft payment", "All Draft Payment",
                   "All TRANSFER Payment", "Cash Payment", "Cheque Payment"
                   , "Total Number of Tickets", "Total TTC", "Total TTC today", "TRANSFER Payment", "Total Number of Tickets Sousse", "Ticket Number for Today",
                  "Total TTC today Sousse", "Total TTC today", "Return Ticket Total Sousse", "Return Ticket No. Today Sousse", "Cash Payment Sousse Today",
                  "Cheque Payment Sousse Today", "Draft Payment Sousse today", "TRANSFER Payment Sousse Today", "Total Number of Tickets Sfax", "Total TTC today Sfax",
                  "Return Ticket Total Sfax", "Return Ticket No. Today Sfax", "Cash Payment Sfax Today", "Cheque Payment Sfax Today", "Draft Payment Sfax today",
                  "TRANSFER Payment Sfax Today", "Total TTC today Tunis", "Return Ticket Total Tunis", "Return Ticket No. Today Tunis",
                  "Cash Payment Tunis Today", "Cheque Payment Tunis Today", "Draft Payment Tunis today", "TRANSFER Payment Tunis Today", "Cash Advance Payment forToday",
                  "Check Advance Payment forToday", "Draft Advance Payment forToday", "Total of Tickets Sousse", "Total TTC Sousse", "Return Ticket Sousse",
                  "Cash Payment Sousse", "Cheque Payment Sousse", "Draft Payment Sousse", "Total of Tickets Tunis", "Total TTC Tunis", "Return Ticket Tunis",
                  "Return Ticket No. Tunis", "Cash Payment Tunis", "Cheque Payment Tunis", "Draft Payment Tunis", "Total of Tickets Sfax", "Total TTC Sfax",
                  "Return Ticket Sfax", "Return Ticket No. Sfax", "Cash Payment Sfax", "Cheque Payment Sfax", "Draft Payment Sfax", "Cash Open Payment today Sousse",
                  "Check openPayment today Sousse", "Draft openPayment today Sousse", "Cash Open Payment today Tunis", "Check Open Payment today Tunis",
                  "Draft Open Payment today Tunis", "Cash Open Payment today Sfax", "Check openPayment today Sfax", "Return Ticket No. Sousse",
                  "Draft openPayment today Sfax", "Cash Open Payment Sousse", "Check open Payment Sousse", "Draft open Payment Sousse", "Cash Open Payment Sfax",
                  "Check open Payment Sfax", "Draft open Payment Sfax", "Cash Open Payment Tunis", "Check open Payment Tunis", "Draft open Payment Tunis", "Total Number of Tickets Tunis");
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
}
