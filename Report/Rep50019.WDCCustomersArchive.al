report 50019 "WDC Customers Archive"
{
    ApplicationArea = All;
    CaptionML = ENG = 'Customers Archive', FRA = 'Historique clients';
    RDLCLayout = './.vscode/src/Report/RDLC/CustomerArchive.rdl';
    UsageCategory = ReportsAndAnalysis;
    dataset
    {
        dataitem(Customer; Customer)
        {
            //DataItemTableView = SORTING("No.");
            RequestFilterFields = "No.";
            column(No_; "No.")
            {
            }
            column(Name; Name)
            {
            }
            column(totalTicketAmount; totalTicketAmount)
            {

            }
            column(TotalReturnTicketAmount; TotalReturnTicketAmount)
            {
            }
            column(TotalAmount; TotalAmount)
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
            column(StartDate; StartDate)
            {
            }
            column(EndingDate; EndingDate)
            {
            }


            trigger OnAfterGetRecord()
            begin
                TotalTicketAmount := 0;
                TotalReturnTicketAmount := 0;
                CalcAmountTicket;
                CalcTotalReturnTicket;


                TotalAmount := TotalTicketAmount + TotalReturnTicketAmount;

            end;

            trigger OnPreDataItem()
            begin
                if (StartDate <> 0D) and (EndingDate <> 0D) then
                    SalesHeader.SetRange("Posting Date", StartDate, EndingDate);
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(content)
            {
                group(Options)
                {
                    CaptionML = ENG = 'Filter', FRA = 'Filtrer par';
                    field(StartDate; StartDate)
                    {
                        CaptionML = ENG = 'Start Date', FRA = 'Date début';
                        trigger OnValidate()
                        var
                            Err001: TextConst ENG = 'Starting date must be less then ending date', FRA = 'Date début doit etre inférieur à date fin ';
                        begin
                            if (StartDate > EndingDate) and (EndingDate <> 0D) then
                                Error(Err001);

                        end;
                    }
                    field(EndingDate; EndingDate)
                    {
                        CaptionML = ENG = 'End Date', FRA = 'Date fin';
                        trigger OnValidate()
                        var
                            Err001: TextConst ENG = 'Ending date must be greater then starting date', FRA = 'Date Fin doit être supérieur à date début ';
                        begin
                            if (StartDate > EndingDate) and (StartDate <> 0D) then
                                Error(Err001);
                        end;
                    }
                }
            }
        }
    }
    trigger OnInitReport()
    begin
        CompanyInfo.Get();
        CompanyInfo.CalcFields(Picture);
    end;

    procedure CalcAmountTicket()
    var

    begin
        TotalTicketAmount := 0;
        SalesHeader.Reset();
        SalesHeader.setrange("Document Type", SalesHeader."Document Type"::order);
        if (StartDate <> 0D) and (EndingDate <> 0D) then
            SalesHeader.SetRange("Posting Date", StartDate, EndingDate);
        SalesHeader.SetRange("Sell-to Customer No.", Customer."No.");
        if SalesHeader.FindSet() then begin
            repeat
                SalesHeader.CalcFields("Total Amount TTC");
                TotalTicketAmount := TotalTicketAmount + SalesHeader."Total Amount TTC";
            until SalesHeader.next = 0;
        end;
    end;

    procedure CalcTotalReturnTicket()

    begin
        TotalReturnTicketAmount := 0;
        SalesHeader2.Reset();
        SalesHeader2.setrange("Document Type", SalesHeader."Document Type"::"Return Order");
        if (StartDate <> 0D) and (EndingDate <> 0D) then
            SalesHeader2.SetRange("Posting Date", StartDate, EndingDate);
        SalesHeader2.SetFilter("Sell-to Customer No.", Customer."No.");
        if SalesHeader2.FindSet() then begin
            repeat
                SalesHeader2.CalcFields("Ticket Amount");
                TotalReturnTicketAmount := TotalReturnTicketAmount + SalesHeader2."Ticket Amount";
            until SalesHeader2.next = 0;
        end;
    end;

    var
        StartDate: Date;
        EndingDate: Date;
        CustomerNo: Code[20];
        companyinfo: record "Company Information";
        TotalTicketAmount: Decimal;
        TotalReturnTicketAmount: Decimal;
        TotalAmount: Decimal;
        salesHeader: record "Sales Header";
        SalesHeader2: record "Sales Header";
}
