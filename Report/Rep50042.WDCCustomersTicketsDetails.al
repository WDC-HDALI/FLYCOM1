report 50042 "WDC Customers Tickets Details"
{
    ApplicationArea = All;
    CaptionML = ENG = 'Customer Tickets Details', FRA = 'Solde détaillé tickets client';
    RDLCLayout = './.vscode/src/Report/RDLC/CustomersTicketsDetails.rdl';
    UsageCategory = ReportsAndAnalysis;
    dataset
    {
        dataitem(Customer; "Customer")
        {
            DataItemTableView = sorting("No.");
            column(No_; "No.")
            {
            }
            column(Name; Name)
            {
            }
            column(Phone_No_; "Phone No.")
            {

            }
            column(Matricule_Fiscale; "VAT Registration No.")
            {

            }
            column(Open_Payments; "Open Payments")
            {

            }
            column(Customer_Amount; "Customer Amount")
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
            column(StartingDate; "StartingDate")
            {

            }
            column(EndingDate; EndingDate)
            {

            }
            column(customerNo; customerNo)
            {

            }

            dataitem(CustomerPayments; "WDC Customer Payment Entries")
            {
                DataItemLink = "Customer No." = field("No.");
                DataItemLinkReference = Customer;
                DataItemTableView = sorting("Entry No.") order(ascending);


                column(PaymentNo; "Document No.")
                {
                }
                column(Payment_Type; "Payment Type")
                {
                }
                column(Posting_Datepayment; "Posting Date")
                {
                }

                column(Due_Date; "Due Date")
                {
                }
                column(Line_Type; "Line Type")
                {
                }
                column(Amountpayment; Amount)
                {
                }
                column(CumulatedAmount; Cumul)
                {

                }
                trigger OnPreDataItem()
                begin
                    if (StartingDate <> 0D) and (EndingDate <> 0D) then
                        CustomerPayments.SetRange("Posting Date", StartingDate, EndingDate);
                end;

                trigger OnAfterGetRecord()
                begin
                    // CumulatedAmount += CustomerPayments.Amount;
                end;

            }
            trigger OnPreDataItem()
            begin
                // if customerNo = '' then
                //     Error('Le Numéro du client ne doit pas être vide!');
                if (StartingDate = 0D) or (EndingDate = 0D) then
                    Error('Les dates début et fin ne doivent pas être vide!');
                if EndingDate < StartingDate then
                    Error('Date fin ne doit pas être antérieur à la date début !');
                // if customerNo <> '' then
                //     Customer.setrange("No.", customerNo);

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
                    field(StartingDate; StartingDate)
                    {
                        CaptionML = ENG = 'Starting Date', FRA = 'Date début';
                    }
                    field(EndingDate; EndingDate)
                    {
                        CaptionML = ENG = 'Ending Date', FRA = 'Date fin';
                    }
                    // field(CustomerNo; customerNo)
                    // {
                    //     CaptionML = ENG = 'Customer No.', FRA = 'N° Client';
                    //     TableRelation = customer;

                    // }


                }
            }
        }
    }

    trigger OnInitReport()
    begin
        CompanyInfo.Get();
        CompanyInfo.CalcFields(Picture);
        StartingDate := 20250501D;
        EndingDate := WorkDate();
    end;

    var
        StartingDate: Date;
        EndingDate: Date;
        companyinfo: record "Company Information";
        customerNo: code[20];

}
