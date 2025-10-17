report 50012 "WDC Total Customer Amount"
{
    ApplicationArea = All;
    CaptionML = ENG = 'Total Customer Amount', FRA = 'Balance total client';
    RDLCLayout = './.vscode/src/Report/RDLC/CustomerAmount.rdl';
    UsageCategory = ReportsAndAnalysis;
    dataset
    {
        dataitem(Customer; "Customer")
        {
            // RequestFilterFields = "No.";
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
            column(CustomerBalance; CustomerBalance)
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

            dataitem(CustomerLegerEntry1; "Cust. Ledger Entry")
            {
                DataItemLink = "Customer No." = field("No.");
                column(Document_Type; "Document Type")
                {
                }
                column(Document_No_; "Document No.")
                {
                }
                column(Posting_Date; "Posting Date")
                {
                }
                column(Customer_No_; "Customer No.")
                {
                }
                column(Amount; Amount)
                {
                }

            }

            dataitem(PaymentsTicket; "WDC Payments Ticket")
            {
                DataItemLink = "Customer No." = field("No.");
                DataItemLinkReference = Customer;
                DataItemTableView = sorting("Customer No.", "Posting Date") where("Payment Type" = filter(<> "Return Cash"),
                                                                                  "Line Type" = filter(<> "return line"));
                column(Order_No_; "Order No.")
                {
                }
                column(Payment_Type; "Payment Type")
                {
                }
                column(Posting_Datepayment; "Posting Date")
                {
                }
                column(Piece_No_; "Piece No.")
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
                column(Sign_Amount; "Sign Amount")
                {
                }
                column(Location_Code; "Location Code")
                {
                }
                column(CustomerNo1; "Customer No.")
                {
                }
                trigger OnPreDataItem()
                begin
                    if (StartDate <> 0D) and (EndingDate <> 0D) then
                        PaymentsTicket.SetRange("Posting Date", StartDate, EndingDate);
                    if Locationcode <> '' then
                        PaymentsTicket.SetRange("Location Code", Locationcode);
                end;
            }
            dataitem("WDC Open Payments"; "WDC Open Payments")
            {
                DataItemLink = "Customer No." = field("No.");
                DataItemTableView = sorting("Customer No.", "Posting Date") where(status = filter(Released));
                column(No; "No.")
                {

                }
                column(Payment_Typeopen; "Payment Type")
                {
                }
                column(Posting_Dateopenpayment; "Posting Date")
                {

                }
                column(Due_Dateopenpayment; "Due Date")
                {
                }
                column(Amountopenpayment; Amount)
                {
                }
                column(Status; Status)
                {
                }
                column(CustomerNo2; "Customer No.")
                {
                }
                column(LocationCode1; "Location Code")
                {
                }
                column(Linked_Amount; "Linked Amount")
                {

                }
                column(Remaining_Amount; "Remaining Amount")
                {

                }
                column(Piece_NoOpen; "Piece No.")
                {

                }

                trigger OnPreDataItem()
                begin
                    if (StartDate <> 0D) and (EndingDate <> 0D) then
                        "WDC Open Payments".SetRange("Posting Date", StartDate, EndingDate);
                    if Locationcode <> '' then
                        "WDC Open Payments".SetRange("Location Code", Locationcode);
                end;
            }
            trigger OnAfterGetRecord()
            begin
                CustomerBalance := 0;
                Customer.CalcFields("Customer Amount", "Open Payments");
                CustomerBalance := "Open Payments" - "Customer Amount";
            end;

            trigger OnPreDataItem()
            begin
                if CustomerNo <> '' then
                    Customer.SetRange("No.", CustomerNo);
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


}
