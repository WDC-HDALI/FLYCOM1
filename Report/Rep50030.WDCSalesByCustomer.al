report 50030 "WDC Sales By Customer"
{
    ApplicationArea = All;
    CaptionML = ENU = 'WDC Sales By customer', FRA = 'Ventes par client';
    UsageCategory = ReportsAndAnalysis;
    RDLCLayout = './.vscode/src/Report/RDLC/SalesByCustomer.rdl';
    dataset
    {
        dataitem(customer; "customer")
        {
            column(No_; "No.")
            {
            }
            column(Name; Name)
            {

            }
            column(soldeclient; "Customer Amount")
            {
            }
            column(TotalAmount; TotalAmount)
            {
            }
            column(NbTicket; NbTicket)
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
            // trigger OnPreDataItem()
            // begin
            //     if ItemNo <> '' then
            //        // Item.SetFilter("No.", ItemNo);
            // end;

            trigger OnAfterGetRecord()
            var

            begin
                NbTicket := 0;
                TotalAmount := 0;
                SalesHeader.Reset();
                SalesHeader.SetRange("Document Type", SalesHeader."Document Type"::Order);
                SalesHeader.SetRange(Status, SalesHeader.Status::Released);
                SalesHeader.SetRange("Ticket Type", SalesHeader."Ticket Type"::"Cash Ticket");
                SalesHeader.SetRange("Sell-to Customer No.", customer."No.");
                // if LocationFilter <> '' then
                //     SalesHeader.SetFilter("Location Code", LocationFilter);
                if (StartDate <> 0D) and (EndingDate <> 0D) then
                    SalesHeader.SetRange("Posting Date", StartDate, EndingDate)
                else begin

                    if StartDate <> 0D then
                        SalesHeader.SetFilter("Posting Date", '%1..', StartDate);
                    if EndingDate <> 0D then
                        SalesHeader.SetFilter("Posting Date", '..%1', EndingDate);
                end;
                if SalesHeader.FindSet() then begin
                    repeat
                        SalesHeader.CalcFields("Customer Casch Amount", "Ticket Amount", "Total Amount TTC");
                        TotalAmount += SalesHeader."Total Amount TTC";
                        NbTicket := SalesHeader.Count();
                    until (SalesHeader.Next() = 0);
                end;
                TotalTicket += NbTicket;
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
                    field(StartDate; StartDate)
                    {
                        ApplicationArea = all;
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
                        ApplicationArea = ALL;
                        CaptionML = ENG = 'End Date', FRA = 'Date fin';
                        trigger OnValidate()
                        var
                            Err001: TextConst ENG = 'Ending date must be greater then starting date', FRA = 'Date Fin doit être supérieur à date début ';
                        begin
                            if (StartDate > EndingDate) and (StartDate <> 0D) then
                                Error(Err001);
                        end;
                    }
                    field(CodeFilter; LocationFilter)
                    {
                        TableRelation = Location where(Code = filter('<>*V*&<>*C*'));
                        CaptionML = ENG = 'Location filter', FRA = 'Filtre par magasin';
                        ApplicationArea = all;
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
        NbTicket: Integer;
        companyinfo: record "Company Information";
        SalesHeader: record "Sales Header";
        TotalAmount: decimal;
        TotalTicket: Integer;
        LocationFilter: code[10];
}
