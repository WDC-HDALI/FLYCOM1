report 50028 "WDC Customer Balance History"
{
    ApplicationArea = All;
    CaptionML = ENU = 'WDC Customer Balance History', FRA = 'Historique solde client';
    UsageCategory = ReportsAndAnalysis;
    RDLCLayout = './.vscode/src/Report/RDLC/CustomerBalanceHistory.rdl';
    dataset
    {
        dataitem(Customer; Customer)
        {
            RequestFilterFields = "No.", "Responsibility Center";
            column(No; "No.")
            {
            }
            column(Name; Name)
            {
            }
            column(CustomerAmount; "Customer Amount")
            {
            }
            column(OpenPayments; "Open Payments")
            {
            }
            column(Customer_Credit_Limit; "Customer Credit Limit")
            { }
            column(Responsibility_Center; "Responsibility Center")
            { }
            column(CompanyPicture; CompanyInfo.Picture)
            {
            }
            column(CompanyPhoneNo; CompanyInfo."Phone No.")
            {
            }
            column(CompanyAdress; companyinfo.Address)
            {
            }
            column(CompanyCity; companyinfo.City)
            {
            }
            column(CompanyPostCod; companyinfo."Post Code")
            {
            }
            column(CompanyTVAINTRA; companyinfo."VAT Registration No.")
            {
            }
        }
    }
    trigger OnInitReport()
    begin
        CompanyInfo.Get();
        CompanyInfo.CalcFields(Picture);
    end;


    var
        companyinfo: record "Company Information";
}
