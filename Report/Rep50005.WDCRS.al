report 50005 "WDC RS"
{
    ApplicationArea = Basic, Suite;
    CaptionML = ENU = 'Holding Tax', FRA = 'Retenue à la source';
    DefaultLayout = RDLC;
    RDLCLayout = './.vscode/src/Report/RDLC/RS.rdlc';
    UsageCategory = ReportsAndAnalysis;
    dataset
    {
        dataitem("Sales Header"; "Sales Header")
        {
            DataItemTableView = where("Ticket Type" = filter("WDC Ticket Type"::"Cash Ticket"));

            column(No_; "No.")
            {
            }
            column(Ticket_Amount; "Ticket Amount")
            {
            }
            column(Total_Amount_TTC; "Total Amount TTC")
            {
            }
            column(MontantRetenu; MontantRetenu)
            {
            }
            column(MontantNet; MontantNet)
            {
            }
            column(Sell_to_Customer_Name; "Sell-to Customer Name")
            {
            }
            column(Sell_to_Address; "Sell-to Address")
            {
            }
            column(MatriculeFiscalClient; COPYSTR("VAT Registration No.", 1, 8))
            {
            }
            column(CodeTVAClient; COPYSTR("VAT Registration No.", 10, 1))
            {
            }
            column("CodeCatégorieClient"; COPYSTR("VAT Registration No.", 12, 1))
            {
            }
            column("NuméroétablissementClient"; COPYSTR("VAT Registration No.", 14, 3))
            {
            }
            column("NomSociété"; CompanyInfo.Name)
            {
            }
            column(MatriculeFiscalsociete; COPYSTR(CompanyInfo."VAT Registration No.", 1, 7) + COPYSTR(CompanyInfo."VAT Registration No.", 8, 1))
            {
            }
            column(CodeTVAsociete; COPYSTR(CompanyInfo."VAT Registration No.", 10, 1))
            {
            }
            column("CodeCatégoriesociete"; COPYSTR(CompanyInfo."VAT Registration No.", 12, 1))
            {
            }
            column("Numéroétablissementsociete"; COPYSTR(CompanyInfo."VAT Registration No.", 14, 3))
            {
            }
            column(Adresse; CompanyInfo.Address)
            {
            }
            column(TauxRS; SalesReceivablesSetup."Taux RS")
            {
            }
            column(CustomerCIN; Customer.CIN)
            {

            }
            dataitem("PaymentLine"; "WDC Payments Ticket")
            {
                DataItemTableView = where("Payment Type" = filter("Payment Type"::RS));
                RequestFilterFields = "Order No.";
                DataItemLinkReference = "Sales Header";
                DataItemLink = "Order No." = field("No.");
                column(Amount; Amount)
                {
                }
                column(Payment_Type; "Payment Type")
                {
                }
                column(RS_Amount; "RS Amount")
                {

                }
                column(MontantRS; MontantRS)
                {

                }


            }
            trigger OnAfterGetRecord()
            begin
                MontantRS := 0;
                "Sales Header".CalcFields("Ticket Amount", "Total Amount TTC");
                MontantRetenu := ("Sales Header"."Total Amount TTC" * SalesReceivablesSetup."Taux RS") / 100;
                MontantNet := "Sales Header"."Total Amount TTC" - MontantRetenu;
                Customer.get("Sell-to Customer No.");
                PaymentLine.Reset();
                paymentline.SetRange("Line Type", paymentline."Line Type"::Payment);
                paymentline.SetRange("Payment Type", paymentline."Payment Type"::RS);
                if paymentline.FindSet() then
                    MontantRS := paymentline.Amount;
            end;

        }

    }
    trigger OnPreReport()
    begin
        MontantRetenu := 0;
        MontantNet := 0;
        SalesReceivablesSetup.Get();
        CompanyInfo.get;
        CompanyInfo.CalcFields(Picture);

    end;

    var
        SalesReceivablesSetup: Record "Sales & Receivables Setup";
        CompanyInfo: record 79;
        MontantRetenu: Decimal;

        MontantRS: Decimal;
        MontantNet: Decimal;
        Customer: record 18;
}