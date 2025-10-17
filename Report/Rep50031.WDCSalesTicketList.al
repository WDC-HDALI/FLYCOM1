report 50031 WDCSalesTicketList
{
    CaptionML = ENU = 'Ticket List By Vendor', FRA = 'Liste tickets par vendeur';
    RDLCLayout = './.vscode/src/Report/RDLC/SalesTicket.rdlc';
    ApplicationArea = Basic, Suite;
    UsageCategory = ReportsAndAnalysis;
    dataset
    {
        dataitem(SalesHeader; "Sales Header")
        {
            DataItemTableView = where("Document Type" = const(Order), Status = const(Released), Salesperson = filter(<> ''));
            //RequestFilterFields = Salesperson, "Order Date";
            column(No; "No.")
            {
            }
            column(OrderDate; "Order Date")
            {
            }
            column(TicketTime; "Ticket Time")
            {
            }
            column(SelltoCustomerNo; "Sell-to Customer No.")
            {
            }
            column(SelltoCustomerName; "Sell-to Customer Name")
            {
            }
            column(Cashier; Cashier)
            {
            }
            column(SalespersonFilter; SalespersonFilter)
            {
            }
            column(CustomerCaschAmount; "Customer Casch Amount")
            {
            }
            column(SoldeTicket; "Total Amount TTC")
            {
            }
            column(VendorCode; Salesperson)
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
            column(VendorCodeFilter; SalespersonFilter)
            { }
            column(OrderDateFilter; OrderDateFilter)
            { }
            trigger OnPreDataItem()
            begin
                if (StartDate <> 0D) and (EndingDate <> 0D) then begin
                    SalesHeader.SetRange("Posting Date", StartDate, EndingDate);
                    OrderDateFilter := Format(StartDate) + '..' + Format(EndingDate);
                end
                else begin
                    if StartDate <> 0D then begin
                        SalesHeader.SetFilter("Posting Date", '%1..', StartDate);
                        OrderDateFilter := Format(StartDate) + '..';
                    end;
                    if EndingDate <> 0D then begin
                        SalesHeader.SetFilter("Posting Date", '..%1', EndingDate);
                        OrderDateFilter := '..' + Format(EndingDate);
                    end;
                end;

                // if SalespersonFilter <> '' then
                //     SalesHeader.SetFilter(" Code", '%1', SalespersonFilter);
            end;

            trigger OnAfterGetRecord()
            var
                SalesPersonPurchase: Record "Salesperson/Purchaser";
            begin
                SalesPersonPurchase.Reset();
                SalesPersonPurchase.Get(Salesperson);
                if SalesPersonPurchase.Cashier then
                    CurrReport.Skip();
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
                    field(Salesperson; SalespersonFilter)
                    {
                        CaptionML = ENU = 'Salesperson No.', FRA = 'N° Vendeur';
                        TableRelation = "Salesperson/Purchaser" where(Blocked = const(false), "Staff Type" = filter(1));
                    }
                }
            }
        }
    }
    trigger OnPreReport()
    begin
        CompanyInfo.get;
        CompanyInfo.CalcFields(Picture);
    end;

    var
        CompanyInfo: Record "Company Information";
        OrderDateFilter: Text;
        StartDate: Date;
        EndingDate: Date;
        SalespersonFilter: Code[20];
}
