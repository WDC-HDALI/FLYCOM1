report 50001 "WDC Cashier Ticket"
{
    //WDC01 SH  11/07/2024 add Custmer Amount
    RDLCLayout = './.vscode/src/Report/RDLC/CashierTicket.rdlc';
    ApplicationArea = Basic, Suite;
    CaptionML = ENU = 'Ticket', FRA = 'Ticket ';
    UsageCategory = ReportsAndAnalysis;

    dataset
    {
        dataitem(SalesHeader; "Sales Header")
        {
            column(TicketNum; "No.")
            {
            }
            column(TicketCredit; TicketCredit)
            {

            }
            column(ReturnTicket; ReturnTicket)
            {

            }
            column(paiement; paiement)
            {

            }
            column(TicketDate; "Order Date")
            {
            }
            column(Ticket_Time; "Ticket Time")
            {

            }
            column(Cashier; Cashier)
            {
            }
            column(Sell_to_Customer_Name; "Sell-to Customer Name")
            {
            }
            column(Total_Amount_TTC; "Total Amount TTC")
            {
                DecimalPlaces = 0 : 3;
            }
            column(Net_Total_Discount; "Net Total Discount")
            {

            }
            column(NbPaiement; NbPaiement)
            {

            }

            column(CompanyName; CompanyInfo.Name)
            {
            }
            column(CompanyAdr; CompanyInfo.Address)
            {

            }
            column(CompanyCity; CompanyInfo.City)
            {

            }
            column(CompanyPostCode; CompanyInfo."Post Code")
            {

            }
            column(Companytel; CompanyInfo."Phone No.")
            {

            }
            column(CompanyPicture; CompanyInfo.Picture)
            {

            }
            column(DiscountAmount; DiscountAmount)
            {

            }
            column(CustomerAmount; "Customer Casch Amount")
            //WDC01
            {

            }
            column(OpenAmount; "Open Amount")
            //WDC01
            {

            }

            column(TicketAmount; "Ticket Amount")
            //WDC01
            {

            }
            column(Ticket_Type; "Ticket Type")
            {

            }


            dataitem(SalesLine; "Sales Line")
            {
                DataItemLink = "Document Type" = field("Document Type"), "Document No." = field("No.");
                DataItemLinkReference = SalesHeader;


                column(TicketNum1; "Document No.")
                {
                }
                column(ItemNo; "No.")
                {
                }
                column(Description; Description)
                {
                }

                column(Price; "Unit Price")
                {
                }
                column(Unit_Price_Including_VAT; "Unit Price Including VAT")
                {
                    DecimalPlaces = 0 : 3;
                }
                column(Line_Amount_Inc__VAT; "Line Amount Inc. VAT")
                {
                    DecimalPlaces = 0 : 3;
                }
                column(Quantity; Quantity)
                {
                }
                column(TotalLinePrice; TotalLinePrice)
                {
                }

                column(LineDiscount; "Line Discount Amount")
                {

                }

                column(Amount_Including_VAT; "Amount Including VAT")
                {
                }

                column(TVA; "VAT Base Amount")
                {
                }
                trigger OnAfterGetRecord()

                begin
                    TotalLinePrice := 0;
                    DiscountLine := DiscountLine + Salesline."Discount Amount Including VAT";
                    DiscountAmount := DiscountLine + SalesHeader."Net Total Discount";
                    if Salesline."Ticket line Type" = SalesHeader."Ticket Type"::"Cash Ticket" then
                        TotalLinePrice := Quantity * "Unit Price Including VAT"
                    else if SalesLine."Ticket line Type" = SalesHeader."Ticket Type"::"Cash Return" then
                        TotalLinePrice := Quantity * "Unit Price";
                end;

            }
            dataitem(PaiementTicket; "WDC Payments Ticket")
            {
                DataItemLink = "Order No." = field("No.");
                DataItemLinkReference = SalesHeader;
                DataItemTableView = where("Payment Type" = filter(<> 5));
                column(Order_No_; "Order No.")
                {

                }

                column(PaymentType; "Payment Type")
                {

                }
                column(PieceNo; "Piece No.")
                {

                }
                column(Banque; "bank code")
                {
                }
                column(Amountreceived; "Amount received")
                {

                }
                column(Amount; Amount)
                {

                }

            }
            trigger OnAfterGetRecord()
            var
                lPaiement: record "WDC Payments Ticket";

            begin
                NbPaiement := 0;
                ReturnTicket := false;
                TicketCredit := '';
                paiement := '';
                lPaiement.Reset();
                lPaiement.setrange("Order No.", SalesHeader."No.");
                lPaiement.SetFilter("Payment Type", '<>%1', lPaiement."Payment Type"::" ");
                NbPaiement := lPaiement.Count();
                SalesHeader.SetFilter("Date Filter", '..%1', SalesHeader."Posting Date");
                SalesHeader.SetFilter("Document No. Filter", '..%1', "No.");
                SalesHeader.CalcFields("Customer Casch Amount");
                SalesHeader.CalcFields("Open Amount");
                SalesHeader.CalcFields("Ticket Amount");
                if (SalesHeader."Ticket Type" = SalesHeader."Ticket Type"::"Cash ticket") and (SalesHeader."Ticket Amount" <> 0) then begin
                    TicketCredit := 'Ticket à Credit';
                    paiement := 'Paiement';
                end
                else if
                SalesHeader."Ticket Type" = SalesHeader."Ticket Type"::"Cash Return" then begin
                    ReturnTicket := true;
                    TicketCredit := '';
                    paiement := '';
                end;
            end;
        }

    }
    trigger OnPreReport()
    begin
        CompanyInfo.get;
        CompanyInfo.CalcFields(Picture);
        DiscountAmount := 0;
        DiscountLine := 0;
    end;


    var
        CompanyInfo: Record 79;
        DiscountAmount: Decimal;
        DiscountLine: Decimal;
        NbPaiement: Integer;
        TicketCredit: Text[100];
        paiement: Text[100];
        ReturnTicket: Boolean;
        TotalLinePrice: Decimal;
}