report 50032 "WDC Satistics Receipt"
{
    ApplicationArea = All;
    CaptionML = ENG = 'Cashiers Receips', FRA = 'Liste de recettes';
    RDLCLayout = './.vscode/src/Report/RDLC/Satistics Receipt.rdl';
    UsageCategory = ReportsAndAnalysis;
    dataset
    {
        dataitem(SalesPersonPurch; "Salesperson/Purchaser")
        {
            DataItemTableView = where(Cashier = filter(true));
            column(code; code)
            {
            }
            column(Name; Name)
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
            column(CustomerNo; CustomerNo)
            {
            }
            column(StartDate; StartDate)
            {
            }
            column(EndingDate; EndingDate)
            {
            }
            column(Locationcode; Locationcode)
            {
            }
            column(TotalCash; TotalCash)
            {
            }
            column(TotalDraft; TotalDraft)
            {
            }
            column(TotalCheck; TotalCheck)
            {
            }
            column(TotalVir; TotalVir)
            {
            }
            column(TotalDiscount; TotalDiscount)
            {
            }
            column(SalesDiscountPayment; SalesDiscountPayment)
            { }
            column(EcartCashier; EcartCashier)
            { }
            column(CashClosingAmount; CashClosingAmount)
            { }
            dataitem(PaymentsTicket; "WDC Payments Ticket")
            {
                DataItemLink = "cashier" = field(code);
                // DataItemLinkReference = Customer;
                DataItemTableView = sorting(Cashier, "Posting Date") where("Line Type" = filter(<> "return line" & <> sales),
                                                                            "Payment Type" = filter(<> "Return Amount"), Prepayment = filter(false));
                column(CashierPayment; Cashier)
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
                column(Sign_Amount; Sign_Amount)
                {
                }
                column(Location_Code; "Location Code")
                {
                }
                column(CustomerNo1; "Customer No.")
                {
                }
                // column(TotalCash; TotalCash)
                // {
                // }
                // column(TotalDraft; TotalDraft)
                // {
                // }
                // column(TotalCheck; TotalCheck)
                // {
                // }
                // column(TotalVir; TotalVir)
                // {
                // }
                // column(TotalDiscount; TotalDiscount)
                // {
                // }
                // column(SalesDiscountPayment; SalesDiscountPayment)
                // { }
                // column(EcartCashier; EcartCashier)
                // { }
                // column(CashClosingAmount; CashClosingAmount)
                // { }
                trigger OnPreDataItem()
                begin
                    if (StartDate <> 0D) and (EndingDate <> 0D) then
                        PaymentsTicket.SetFilter("Posting Date", '%1..%2', StartDate, EndingDate)
                    Else begin
                        if StartDate <> 0D then
                            PaymentsTicket.SetFilter("Posting Date", '%1..', StartDate);
                        if EndingDate <> 0D then
                            PaymentsTicket.SetFilter("Posting Date", '..%1', EndingDate);
                    end;
                    if Locationcode <> '' then
                        PaymentsTicket.SetRange("Location Code", Locationcode);
                end;

                trigger OnAfterGetRecord()
                begin
                    Sign_Amount := 0;
                    if "Payment Type" In ["Payment Type"::Discount, "Payment Type"::"Return Cash"] then
                        Sign_Amount := "Sign Amount"
                    else
                        Sign_Amount := "Sign Amount" * (-1);
                end;

            }
            dataitem("WDC Open Payments"; "WDC Open Payments")
            {
                DataItemLink = "cashier" = field(code);
                DataItemTableView = sorting("Customer No.", "Posting Date") where(status = filter(Released | closed),
                                                                                  "Payment Type" = filter(<> "Return Amount"));
                column(No; "No.")
                {

                }
                column(CashierAdvance; Cashier)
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
                        "WDC Open Payments".SetFilter("Posting Date", '%1..%2', StartDate, EndingDate)
                    Else begin
                        if StartDate <> 0D then
                            "WDC Open Payments".SetFilter("Posting Date", '%1..', StartDate);
                        if EndingDate <> 0D then
                            "WDC Open Payments".SetFilter("Posting Date", '..%1', EndingDate);
                    end;
                    if Locationcode <> '' then
                        "WDC Open Payments".SetRange("Location Code", Locationcode);
                end;
            }
            trigger OnAfterGetRecord()
            var
                lPaymentTicket: Record "WDC Payments Ticket";
                lOpenPayment: Record "WDC Open Payments";
                lPaymentTicket1: Record "WDC Payments Ticket";
                lWDCCashJournal: Record "WDC Cash Journal";
                lTotalCashPay: decimal;
                lTotalCashOpenPay: decimal;
                lTotalCheckPay: decimal;
                lTotalCheckOpenPay: decimal;
                lTotalDraftPay: decimal;
                lTotalDraftOpenPay: decimal;
                lTotalTransferPay: decimal;
                lTotalTransferOpenPay: decimal;
                lTotalDiscountPay: Decimal;
                lTotalDiscountOpenPay: Decimal;
            begin
                TotalCash := 0;
                lTotalCashOpenPay := 0;
                lTotalCashPay := 0;
                lTotalCheckPay := 0;
                lTotalCheckOpenPay := 0;
                lTotalDraftPay := 0;
                lTotalDraftOpenPay := 0;
                lTotalTransferPay := 0;
                lTotalTransferOpenPay := 0;
                TotalCheck := 0;
                TotalDraft := 0;
                TotalVir := 0;
                TotalDiscount := 0;
                EcartCashier := 0;//WDC.IM
                CashClosingAmount := 0;//WDC.IM
                lTotalDiscountPay := 0;
                lTotalDiscountOpenPay := 0;
                lPaymentTicket.Reset();
                lPaymentTicket.SetRange(Prepayment, false);
                lPaymentTicket.SetRange(Cashier, SalesPersonPurch.Code);
                //<<WDC.IM
                if (StartDate <> 0D) and (EndingDate <> 0D) then
                    lPaymentTicket.SetFilter("Posting Date", '%1..%2', StartDate, EndingDate)
                Else begin
                    if StartDate <> 0D then
                        lPaymentTicket.SetFilter("Posting Date", '%1..', StartDate);
                    if EndingDate <> 0D then
                        lPaymentTicket.SetFilter("Posting Date", '..%1', EndingDate);
                end;
                //>>WDC.IM
                if lPaymentTicket.FindSet() then begin
                    repeat
                        case lPaymentTicket."Payment Type" of
                            lPaymentTicket."Payment Type"::CASH:
                                lTotalCashPay := lTotalCashPay + lPaymentTicket."Sign Amount" * (-1);
                            lPaymentTicket."Payment Type"::CHEQUE:
                                lTotalCheckPay := lTotalCheckPay + lPaymentTicket."Sign Amount" * (-1);
                            lPaymentTicket."Payment Type"::Draft:
                                lTotalDraftPay := lTotalDraftPay + lPaymentTicket."Sign Amount" * (-1);
                            lPaymentTicket."Payment Type"::TRANSFER:
                                lTotalTransferPay := lTotalTransferPay + lPaymentTicket."Sign Amount" * (-1);
                            lPaymentTicket."Payment Type"::Discount://WDC.IM
                                lTotalDiscountPay := lTotalDiscountPay + lPaymentTicket."Sign Amount" * (-1);//WDC.IM
                            lPaymentTicket."Payment Type"::"Return Cash":
                                lTotalCashPay := lTotalCashPay - lPaymentTicket."Sign Amount" * (-1);
                        end;
                    until lPaymentTicket.Next() = 0;
                end;
                lOpenPayment.Reset();
                lOpenPayment.SetRange(Cashier, SalesPersonPurch.Code);
                lOpenPayment.SetFilter(Status, '%1|%2', lOpenPayment.Status::Released, lOpenPayment.Status::Closed);
                //<<WDC.IM
                if (StartDate <> 0D) and (EndingDate <> 0D) then
                    lOpenPayment.SetFilter("Posting Date", '%1..%2', StartDate, EndingDate)
                Else begin
                    if StartDate <> 0D then
                        lOpenPayment.SetFilter("Posting Date", '%1..', StartDate);
                    if EndingDate <> 0D then
                        lOpenPayment.SetFilter("Posting Date", '..%1', EndingDate);
                end;
                //>>WDC.IM
                if lOpenPayment.FindSet() then begin
                    repeat
                        case lOpenPayment."Payment Type" of
                            lOpenPayment."Payment Type"::CASH:
                                lTotalCashOpenPay := lTotalCashOpenPay + lOpenPayment.Amount;
                            lPaymentTicket."Payment Type"::CHEQUE:
                                lTotalCheckOpenPay := lTotalCheckOpenPay + lOpenPayment.Amount;
                            lPaymentTicket."Payment Type"::Draft:
                                lTotalDraftOpenPay := lTotalDraftOpenPay + lOpenPayment.Amount;
                            lPaymentTicket."Payment Type"::TRANSFER:
                                lTotalTransferOpenPay := lTotalTransferOpenPay + lOpenPayment.Amount;
                            lPaymentTicket."Payment Type"::Discount://WDC.IM
                                lTotalDiscountOpenPay := lTotalDiscountOpenPay + lOpenPayment.Amount;//WDC.IM
                            lPaymentTicket."Payment Type"::"Return Cash":
                                lTotalCashOpenPay := lTotalCashOpenPay - lOpenPayment.Amount;
                        end;
                    until lOpenPayment.Next() = 0;
                end;
                TotalCash := lTotalCashPay + lTotalCashOpenPay;
                TotalCheck := lTotalCheckPay + lTotalCheckOpenPay;
                TotalDraft := lTotalDraftPay + lTotalDraftOpenPay;
                TotalVir := lTotalTransferPay + lTotalTransferOpenPay;
                TotalDiscount := lTotalDiscountPay + lTotalDiscountOpenPay;
                //<<WDC.IM
                lWDCCashJournal.Reset();
                lWDCCashJournal.SetRange(Cashier, SalesPersonPurch.Code);
                if (StartDate <> 0D) and (EndingDate <> 0D) then
                    lWDCCashJournal.SetFilter("Posting Date", '%1..%2', StartDate, EndingDate)
                Else begin
                    if StartDate <> 0D then
                        lWDCCashJournal.SetFilter("Posting Date", '%1..', StartDate);
                    if EndingDate <> 0D then
                        lWDCCashJournal.SetFilter("Posting Date", '..%1', EndingDate);
                end;
                if lWDCCashJournal.FindSet() then begin
                    CashClosingAmount := lWDCCashJournal."Cash Closing Amount";
                    EcartCashier := lWDCCashJournal."Cash Closing Amount" - TotalCash;
                end;
                SalesDiscountPayment := 0;
                lPaymentTicket1.Reset();
                lPaymentTicket1.SetRange(Cashier, SalesPersonPurch.Code);
                lPaymentTicket1.SetRange("Line Type", lPaymentTicket1."Line Type"::"Sales Discount");
                if (StartDate <> 0D) and (EndingDate <> 0D) then
                    lPaymentTicket1.SetFilter("Posting Date", '%1..%2', StartDate, EndingDate)
                Else begin
                    if StartDate <> 0D then
                        lPaymentTicket1.SetFilter("Posting Date", '%1..', StartDate);
                    if EndingDate <> 0D then
                        lPaymentTicket1.SetFilter("Posting Date", '..%1', EndingDate);
                end;
                if lPaymentTicket1.FindSet() then begin
                    repeat
                        SalesDiscountPayment := SalesDiscountPayment + lPaymentTicket1."Sign Amount" * (-1);
                    until (lPaymentTicket1.Next() = 0);
                end;
                //>>WDC.IM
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
                    // field(CustomerNo; CustomerNo)
                    // {
                    //     CaptionML = ENG = 'Customer No', FRA = 'N° client';
                    //     TableRelation = Customer;
                    // }
                    // field(Locationcode; Locationcode)
                    // {
                    //     CaptionML = ENG = 'Location Code', FRA = 'Code magasin';
                    //     TableRelation = Location;
                    // }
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
        CustomerNo: Code[20];
        Locationcode: code[10];
        companyinfo: record "Company Information";
        TotalCash: Decimal;
        TotalCheck: Decimal;
        TotalDraft: Decimal;
        TotalVir: Decimal;
        TotalDiscount: Decimal;
        EcartCashier: Decimal;
        CashClosingAmount: Decimal;
        SalesDiscountPayment: Decimal;
        Sign_Amount: Decimal;
}
