report 50006 "WDC Payment Slip"
{
    ApplicationArea = All;
    CaptionML = ENG = 'Payment Slip Report', FRA = 'Etat bordereau de paiement';
    UsageCategory = ReportsAndAnalysis;
    RDLCLayout = './.vscode/src/Report/RDLC/PaymentSlip.rdlc';
    dataset
    {
        dataitem("WDC Payment Slip Header"; "WDC Payment Slip Header")
        {
            RequestFilterFields = "No.";
            column(No_; "No.")
            {
            }
            column(Payment_Slip_Date; "Payment Slip Date")
            {
            }
            column(Total_Amount; "Total Amount")
            {
            }
            column(Bank_Account; "Bank Account")
            {
            }
            column(RIB; RIB)
            {
            }
            column(CompanyName; CompanyInfo."Name")
            {
            }
            column(LetterAmount; LetterAmount)
            {

            }


            dataitem("WDC Payments Ticket"; "WDC Payments Ticket")
            {

                DataItemLink = "Payment Slip No." = field("No.");
                column(Amount; Amount)
                {
                }
                column(BankName; "Bank Name")
                {
                }
                column(Bankcode; "Bank code")
                {
                }
                column(CustomerNo; "Sell-to Customer No.")
                {
                }

                column(DueDate; "Due Date")
                {
                }
                column(PaymentType; "Payment Type")
                {
                }
                column(PieceNo; "Piece No.")
                {
                }
                column(PostingDate; "Posting Date")
                {
                }
                column(Customername; Customername)
                {
                }
                trigger OnAfterGetRecord()
                begin
                    if SaleshHeader.get(SaleshHeader."Document Type"::order, "WDC Payments Ticket"."Order No.") then
                        Customername := SaleshHeader."Sell-to Customer Name";


                end;
            }
            trigger OnAfterGetRecord()
            begin
                if BankAccount.get("WDC Payment Slip Header"."Bank Account") then
                    RIB := BankAccount."RIB Key";
                ConvertAmounttoLetter."Montant en texte sans millimes"(LetterAmount, "Total Amount");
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
                }
            }
        }
        actions
        {
            area(Processing)
            {
            }
        }
    }
    trigger OnPreReport()
    begin
        CompanyInfo.get;
        CompanyInfo.CalcFields(Picture);

    end;



    var
        SaleshHeader: Record "Sales Header";
        Customername: text[100];
        CompanyInfo: Record 79;
        BankAccount: record "Bank Account";
        RIB: Integer;
        ConvertAmounttoLetter: Codeunit "WDC Convert Amount to Letter";
        LetterAmount: text;
}
