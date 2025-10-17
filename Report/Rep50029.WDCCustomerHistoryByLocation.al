report 50029 "WDC Customer HistoryByLocation"
{
    ApplicationArea = All;
    CaptionML = ENU = 'Customer History By Location', FRA = 'Historique client par magasin';
    UsageCategory = ReportsAndAnalysis;
    RDLCLayout = './.vscode/src/Report/RDLC/CustomerHistoryByLocation.rdl';
    dataset
    {
        dataitem(Customer; Customer)
        {
            DataItemTableView = where(Name = filter(<> ''));
            column(No_; "No.")
            {

            }
            column(Name; Name)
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
            column(CompanyCity; companyinfo.City)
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
            column(LocationcodeFilter; Locationcode)
            { }
            column(EndingDateFilter; EndingDate)
            { }
            column(StartDateFilter; StartDate)
            { }
            column(SalesHeaderExiste; SalesHeaderExiste)
            { }
            dataitem("Sales Header"; "Sales Header")
            {
                DataItemLink = "Sell-to Customer No." = field("No.");
                CalcFields = "Ticket Amount";
                DataItemTableView = where(Status = filter(Released),
                                            "document Type" = filter(<> 5),
                                            "Ticket Amount" = filter(<> 0));
                column(Sell_to_Customer_No_; "Sell-to Customer No.")
                {
                }
                column(SoldeClient; "Customer Casch Amount")
                {
                }
                column(Ticket_Amount; "Ticket Amount")
                {
                }
                column(AvanceClient; "Open Amount")
                { }
                column(PlafondClient; "Customer Credit Limit")
                { }
                column(Posting_Date; "Posting Date")
                {
                }
                column(Locationcode; "Location Code")
                {
                }
                trigger OnPreDataItem()
                begin

                    if (StartDate <> 0D) and (EndingDate <> 0D) then
                        "Sales Header".SetRange("Posting Date", StartDate, EndingDate)
                    else begin
                        if StartDate <> 0D then
                            "Sales Header".SetFilter("Posting Date", '%1..', StartDate);
                        if EndingDate <> 0D then
                            "Sales Header".SetFilter("Posting Date", '..%1', EndingDate);
                    end;
                    if Locationcode <> '' then
                        "Sales Header".SetFilter("Location Code", '%1', Locationcode);

                end;

                trigger OnAfterGetRecord()
                var
                    lSalesHeader: Record "Sales Header";
                begin
                    SalesHeaderExiste := true;
                    CalcFields("Customer Credit Limit", "Open Amount", "Customer Casch Amount");
                    "Sales Header".CalcFields("Ticket Amount");

                end;
            }
            trigger OnPreDataItem()
            begin
                if CustomerNo <> '' then
                    Customer.SetFilter("No.", '%1', CustomerNo);
            end;

            trigger OnAfterGetRecord()
            begin
                SalesHeaderExiste := false;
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
                    field(CustomerNo; CustomerNo)
                    {
                        CaptionML = ENG = 'Customer No', FRA = 'N° client';
                        TableRelation = Customer;
                    }
                    field(Locationcode; Locationcode)
                    {
                        CaptionML = ENG = 'Location Code', FRA = 'Code magasin';
                        TableRelation = Location;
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

    var
        StartDate: Date;
        EndingDate: Date;

        companyinfo: record "Company Information";
        CustomerBalance: Decimal;
        CustomerNo: Code[20];
        Locationcode: code[10];
        SalesHeaderExiste: Boolean;
}
