page 50070 "WDC Total to Link"
{

    //******************Documentation ***************************
    //WDC01 CHG  28/10/2024  Add function to calculate RS 


    CaptionML = ENU = 'Total to Link', FRA = 'Total à lettrer';

    ApplicationArea = All;
    PageType = CardPart;
    RefreshOnActivate = true;
    Editable = false;
    ShowFilter = false;
    layout
    {
        area(content)
        {

            group(Control)
            {
                CaptionML = ENU = 'General', FRA = 'Général';

                field(TotalToPay; TotalToPay)
                {
                    CaptionML = ENU = 'Total Amount to apply', FRA = 'Montant total à letter';
                    ApplicationArea = all;

                }

                field(TotalSelectedPayment; TotalSelectedPayment)
                {
                    CaptionML = ENU = 'Total Selected Payment', FRA = 'Total paiements sélectionnés';
                    ApplicationArea = all;
                }

            }
        }
    }

    procedure SetData(pTotalToPay: Decimal; pCustomerNo: Code[20])
    begin
        TotalToPay := pTotalToPay;
        CustomerNo := pCustomerNo;
    end;

    procedure SetSelectedPayment(pTotalSelected: Decimal)
    begin
        TotalSelectedPayment := pTotalSelected;
    end;

    Var
        TotalToPay: decimal;
        CustomerNo: Code[20];
        TotalSelectedPayment: decimal;
}

