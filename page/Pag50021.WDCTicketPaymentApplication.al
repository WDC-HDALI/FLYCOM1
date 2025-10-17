page 50021 "WDC Ticket Payment Application"
{
    //**************Documentation**************
    //WDC01 CHG  19/07/2024  Create this currentObject

    ApplicationArea = All;
    CaptionML = ENG = 'Ticket Payments Application', FRA = 'Lettrage réglements client';
    PageType = List;
    RefreshOnActivate = true;
    SourceTable = "Sales Header";
    SourceTableView = where("Document Type" = filter(Order),
                             "Ticket Type" = filter("WDC Ticket Type"::"Cash Ticket"),
                             Status = filter(Released)
                             );
    Editable = false;
    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Ticket No."; rec."No.")
                {
                    CaptionML = ENU = 'Ticket No.', FRA = 'N° Ticket';
                    ApplicationArea = All;
                }
                field("Cutomer No."; rec."Sell-to Customer No.")
                {
                    CaptionML = ENU = 'Customer No.', FRA = 'N° Client';
                    ApplicationArea = All;

                }
                field("Cashier"; rec."Cashier")
                {
                    ApplicationArea = All;
                }
                field("Customer Casch Amount"; rec."Customer Casch Amount")
                {
                    ApplicationArea = All;
                }
                field("Ticket Amount"; Rec."Ticket Amount")
                {
                    ApplicationArea = All;
                    StyleExpr = StyleTxt;
                }
                field("Location Code"; Rec."Location Code")
                {
                    ApplicationArea = All;
                }
                field("Ticket Date "; rec."Order Date")
                {
                    CaptionML = ENU = 'Ticket Date', FRA = 'Date ticket';
                    ApplicationArea = All;
                }
                field("Total Amount TTC"; rec."Total Amount TTC")
                {
                    CaptionML = ENU = 'Total Ticket amount', FRA = 'Montant total ticket';
                    ApplicationArea = All;
                }
                field("Cutomer Name"; rec."Sell-to Customer Name")
                {
                    CaptionML = ENU = 'Customer Name', FRA = 'Nom client';
                    ApplicationArea = All;
                }

            }
        }

    }
    actions
    {

        area(Processing)
        {
            action("Select Payment")
            {
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                CaptionML = ENG = 'Select Payment', FRA = 'Sélectionner paiment';
                Image = PaymentJournal;
                ApplicationArea = All;
                trigger OnAction()
                var
                    lpaymentList: page "WDC Select Customer Payment";
                    lOpenPayment: record "WDC Open Payments";
                begin

                    MarkTicketToPay;

                    Clear(lpaymentList);
                    lOpenPayment.Reset();
                    lOpenPayment.SetRange("Customer No.", Rec."Sell-to Customer No.");
                    lOpenPayment.SetRange(Status, lOpenPayment.Status::Released);
                    if lOpenPayment.FindFirst() Then;
                    lpaymentList.SetTableView(lOpenPayment);
                    lpaymentList.SetData(CalculateTotalToPay, Rec."Sell-to Customer No.");
                    lpaymentList.run;
                end;
            }
        }
    }
    trigger OnOpenPage()
    var
        lCustomer: Record Customer;
    begin
        Rec.CalcFields(rec."Ticket Amount");
        Rec.SetFilter("Ticket Amount", '>%1', 0);
    end;

    trigger OnAfterGetRecord()
    Begin
        StyleTxt := Color();
        Rec.CalcFields(rec."Ticket Amount");
        rec.SetFilter("Ticket Amount", '>%1', 0);
    end;

    procedure Color(): text[30]
    begin
        if rec."Ticket Amount" > 0 then
            exit('unfavorable');
    end;

    procedure MarkTicketToPay()
    begin
        SalesHeader.Reset();
        SalesHeader.SetRange(PayUser, UserId);
        SalesHeader.ModifyAll(PayUser, '');

        SalesHeader.Reset();
        CurrPage.SetSelectionFilter(SalesHeader);
        if SalesHeader.FindFirst() then
            repeat
                SalesHeader.PayUser := UserId;
                if SalesHeader.Modify() then;
            until SalesHeader.Next() = 0;
    end;

    procedure CalculateTotalToPay(): Decimal
    var
        lTotalToPay: decimal;
        lSalesHeader: record "Sales Header";
    begin
        lTotalToPay := 0;
        lSalesHeader.Reset();
        lSalesHeader.SetFilter(PayUser, UserId);
        if lSalesHeader.FindFirst() then
            repeat
                lSalesHeader.CalcFields("Ticket Amount");
                lTotalToPay += lSalesHeader."Ticket Amount";
            until lSalesHeader.Next() = 0;
        exit(lTotalToPay);
    end;

    var
        StyleTxt: Text;
        SalesHeader: record "Sales Header";
}
