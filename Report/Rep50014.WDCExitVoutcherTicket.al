report 50014 "WDC Exit Voutcher Ticket"
{
    //WDC01 SH  11/07/2024 add Custmer Amount
    RDLCLayout = './.vscode/src/Report/RDLC/exitVoutcherTicket.rdlc';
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
            column(Cashier; Cashier)
            {
            }
            column(Sell_to_Customer_Name; "Sell-to Customer Name")
            {
            }
            column(Total_Amount_TTC; "Total Amount TTC")
            {

            }
            column(Net_Total_Discount; "Net Total Discount")
            {

            }
            column(NbPaiement; NbPaiement)
            {

            }
            column(DriverName; DriverName)
            {

            }
            column(DriverCIN; DriverCIN)
            {

            }
            column(CarNumber; CarNumber)
            {

            }

            column(CarSerialNumber; CarSerialNumber)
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
            column(CompanyTVAINTRA; companyinfo."VAT Registration No.")
            {
            }
            column(DiscountAmount; DiscountAmount)
            {

            }
            column(CustomerAmount; "Customer Casch Amount")
            {

            }
            column(OpenAmount; "Open Amount")
            {

            }

            column(TicketAmount; "Ticket Amount")
            {

            }
            column(Ticket_Type; "Ticket Type")
            {

            }


            dataitem(SalesLine; "Sales Line")
            {
                DataItemTableView = sorting("Document Type", "Document No.", "Line No.");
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
                column(Quantity; Quantity)
                {
                }
                column(TotalLinePrice; Quantity * "Unit Price Including VAT")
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
                var
                    lSalesLine: record "Sales Line";

                begin

                    DiscountLine := DiscountLine + Salesline."Discount Amount Including VAT";
                    DiscountAmount := DiscountLine + SalesHeader."Net Total Discount";
                end;

            }
            dataitem(PaiementTicket; "WDC Payments Ticket")
            {
                DataItemLink = "Order No." = field("No.");
                DataItemLinkReference = SalesHeader;
                DataItemTableView = sorting("Order No.") where("Payment Type" = filter(<> 5));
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
                SalesHeader.CalcFields("Customer Casch Amount", "Open Amount");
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
    requestpage
    {
        layout
        {
            area(Content)
            {
                group(StretInformations)
                {
                    CaptionML = ENU = 'Street Informations', FRA = 'Route';

                    field(DriverName; DriverName)
                    {
                        CaptionML = ENU = 'Driver Name', FRA = 'Nom chauffeur';
                    }
                    field(DriverCIN; DriverCIN)
                    {
                        CaptionML = ENU = 'Driver CIN', FRA = 'CIN Chauffeur';
                    }
                    field(CarNumber; CarNumber)
                    {
                        CaptionML = ENU = 'Car Number', FRA = 'N° camion';
                    }

                    field(CarSerialNumber; CarSerialNumber)
                    {
                        CaptionML = ENU = 'Car Seria lNumber', FRA = 'Immatriculation';
                    }
                }
            }
        }

    }
    trigger OnPreReport()
    begin
        CompanyInfo.get;
        CompanyInfo.CalcFields(Picture);
        DiscountAmount := 0;
        DiscountLine := 0;
    end;

    trigger OnInitReport()
    begin
        CompanyInfo.Get();
        CompanyInfo.CalcFields(Picture);


    end;


    var
        CompanyInfo: Record 79;
        DiscountAmount: Decimal;
        DiscountLine: Decimal;
        NbPaiement: Integer;
        TicketCredit: Text[100];
        paiement: Text[100];
        ReturnTicket: Boolean;
        DriverName: Text[50];
        DriverCIN: Code[8];
        CarNumber: code[30];
        CarSerialNumber: Code[20];

}
