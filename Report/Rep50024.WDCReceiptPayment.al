report 50024 "WDC Receipt Payment"
{
    ApplicationArea = All;
    CaptionML = ENG = 'Receipt Payment', FRA = 'Réçu paiements';
    RDLCLayout = './.vscode/src/Report/RDLC/ReceiptPayment.rdl';
    UsageCategory = ReportsAndAnalysis;

    dataset
    {
        dataitem(OpenPayments; "WDC Open Payments")
        {
            RequestFilterFields = "No.";
            column(No_; "No.")
            {
            }
            column(CustomerNo; "Customer No.")
            {
            }
            column(CustomerName; "Customer Name")
            {
            }
            column(PaymentType; "Payment Type")
            {
            }
            column(PieceNo; "Piece No.")
            {
            }
            column(BankName; "Bank Name")
            {
            }
            column(Amount; "Amount")
            {
            }
            column(DueDate; "Due Date")
            {
            }
            column(PostingDate; "Posting Date")
            {

            }
            column(Cashier; Cashier)
            {
            }
            column(RemainingAmount; RemainingAmount)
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
            column(CompanyPhoneNo; CompanyInfo."Phone No.")
            {
            }
            column(CompanyCity; companyinfo.City)
            {
            }
            column(CompanyAddress; companyinfo.Address)
            {
            }
            column(CompanyPostCod; companyinfo."Post Code")
            {
            }
            column(CustomerAmount; customer."Customer Amount")
            {
            }
            column(tel; Customer."Phone No.")
            {

            }
            column(MF; customer."VAT Registration No.")
            {
            }
            trigger OnAfterGetRecord()
            begin
                RemainingAmount := 0;
                Customer.Reset();
                Customer.SetRange("No.", "Customer No.");
                if Customer.FindSet() then begin
                    customer.CalcFields("Customer Amount");
                    RemainingAmount := Customer."Customer Amount" - OpenPayments.Amount;
                end;
            end;
        }
    }


    trigger OnPreReport()
    begin
        CompanyInfo.get;
        CompanyInfo.CalcFields(Picture);

    end;

    var
        CompanyInfo: Record "Company Information";
        Customer: record Customer;
        RemainingAmount: Decimal;
}