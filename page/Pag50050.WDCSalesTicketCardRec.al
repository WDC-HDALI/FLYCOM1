page 50050 "WDC Sales Ticket Card Rec"
{
    //*****************Documentation ***************
    //WDC CHG   16/10/2024  create this current object 
    PageType = Card;
    SourceTable = "Sales Header";
    RefreshOnActivate = true;
    SourceTableView = where("Document Type" = filter(Order));
    ApplicationArea = All;
    CaptionML = ENU = 'Sales Cash Register', FRA = 'Caisse vente';
    editable = false;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Ticket No."; rec."No.")
                {
                    CaptionML = ENU = 'Ticket No.', FRA = 'N° Ticket';
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Cutomer No."; rec."Sell-to Customer No.")
                {
                    ShowMandatory = true; //WDC04
                    ApplicationArea = all;
                    CaptionML = ENU = 'Customer No.', FRA = 'N° Client';

                    trigger OnValidate()


                    begin
                        CurrPage.Update();



                    end;
                }
                field("Cutomer Name"; rec."Sell-to Customer Name")
                {
                    CaptionML = ENU = 'Customer Name', FRA = 'Nom client';
                    ApplicationArea = All;
                    Editable = false;
                }
                field("SalesPerson"; rec."Salesperson")
                {
                    ApplicationArea = All;
                    ShowMandatory = true; //WDC04
                    QuickEntry = false;//WDC.SH

                }
                field("Cashier"; rec."Cashier")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Ticket Date "; rec."Order Date")
                {
                    CaptionML = ENU = 'Ticket Date', FRA = 'Date ticket';
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Ticket Time "; rec."Ticket Time")
                {
                    CaptionML = ENU = 'Ticket Time', FRA = 'Heure ticket';
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Customer Casch Amount"; rec."Customer Casch Amount")
                {
                    ApplicationArea = All;
                    Editable = false;
                }

                field("Ticket Amount"; Rec."Ticket Amount")
                {
                    ApplicationArea = All;
                    Editable = false;
                    StyleExpr = StyleTxt; //WDC

                }

                field("Open Amount"; Rec."Open Amount")
                {
                    ApplicationArea = All;

                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = Suite;
                    Importance = Promoted;
                    StyleExpr = StatusStyleTxt;
                    QuickEntry = false;
                }
            }
            part(Ligne; "WDC Sales Ticket Subform")
            {
                ApplicationArea = All;
                SubPageLink = "Document No." = FIELD("No."),
                "Document Type" = field("Document Type");
                UpdatePropagation = Both;
            }
            group("")
            {
                group(Control28)
                {
                    ShowCaption = false;
                    field("Net Total Discount"; rec."Net Total Discount")
                    {
                        ApplicationArea = Basic, Suite;
                        AutoFormatType = 1;
                    }
                    field("Net Total Discount %"; rec."Net Total Discount %")
                    {
                        ApplicationArea = Basic, Suite;
                        AutoFormatType = 1;
                        trigger OnValidate()
                        var
                            lPayment: Record "WDC Payments Ticket";
                        begin
                        end;
                    }
                    field("Total Amount TTC"; Rec."Total Amount TTC")
                    {
                        ApplicationArea = all;
                    }
                }

            }
            group("GroupName")
            {
                ShowCaption = false;
                field("Payment Rest"; Rec."Ticket Amount")
                {
                    ApplicationArea = All;
                    Editable = false;
                    StyleExpr = StyleTxt; //WDC
                    CaptionML = FRA = 'Reste à payer', ENU = 'Payment Rest';

                }
            }
            part(Paiement; "WDC Tickets Payments")
            {
                ApplicationArea = All;
                SubPageLink = "Order No." = FIELD("No."),
                "Line Type" = filter(Payment);
                UpdatePropagation = Both;
            }
        }
    }
    actions
    {
        area(Processing)
        {
            //<<WDC07
            action("Print RS")
            {
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                CaptionML = ENG = 'RS print', FRA = 'Imprimer RS';
                Ellipsis = true;
                Image = TaxPayment;
                ApplicationArea = All;
                Enabled = Rec.Status = Rec.Status::Released;
                trigger OnAction()
                var
                    lSalesHeader: Record "Sales Header";
                    lPaymentsTicket: Record "WDC Payments Ticket";
                    WDCRS: Report "WDC RS";
                    Err001: TextConst FRA = 'Le RS n''est pas calculé', ENG = 'RS is not calculated';
                begin
                    Clear(WDCRS);
                    lSalesHeader.Reset();
                    lSalesHeader.SetRange("Document type", rec."Document Type");
                    lSalesHeader.SetRange("No.", rec."No.");
                    if lSalesHeader.findset then begin
                        lPaymentsTicket.Reset();
                        lPaymentsTicket.SetRange("Order No.", lSalesHeader."No.");
                        lPaymentsTicket.SetRange("Payment Type", lPaymentsTicket."Payment Type"::RS);
                        if lPaymentsTicket.FindSet() then begin
                            WDCRS.SetTableView(lSalesHeader);
                            WDCRS.RunModal();
                        end else
                            Error(Err001);
                    end;

                end;
            }

        }

    }
    trigger OnAfterGetRecord()
    begin
        StyleTxt := Color();
    end;


    procedure Color(): text[30]
    begin
        if rec."Ticket Amount" > 0 then
            exit('unfavorable');
    end;



    var

        StatusStyleTxt: Text;
        StyleTxt: Text;

}