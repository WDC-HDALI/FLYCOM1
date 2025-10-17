page 50053 "WDC Inventory Comptable"
{
    //WDC01  CHG 03/11/2024 Create this current object 
    CaptionML = ENG = 'Inventory', FRA = 'Stock';
    PageType = List;
    RefreshOnActivate = true;
    SourceTable = "Sales Line";
    SourceTableView = where("Qty open to Invoice" = filter(> 0));
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Editable = false;
    ShowFilter = false;

    layout
    {
        area(content)
        {
            repeater(Control1)

            {
                ShowCaption = false;
                field(BarCode; Rec.BarCode)
                {
                    ApplicationArea = all;
                    DrillDown = false;
                }
                field(customer; Rec."Sell-to Customer No.")
                {
                    ApplicationArea = all;
                    DrillDown = false;
                }
                field("Document No."; Rec."Document No.")
                {
                    ApplicationArea = all;

                    DrillDown = false;
                    Enabled = false;
                }

                field("No."; Rec."No.")
                {
                    ApplicationArea = Basic, Suite;

                    QuickEntry = false;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = Basic, Suite;
                    QuickEntry = false;

                }
                field(locationCode; Rec."Location Code")
                {
                    ApplicationArea = Basic, Suite;
                    QuickEntry = false;

                }
                field(Quantity; Rec.Quantity)
                {
                    ApplicationArea = Basic, Suite;
                    BlankZero = true;
                    QuickEntry = false;
                }
                field(QuantityToInv; Rec."Qty open to Invoice")
                {
                    ApplicationArea = Basic, Suite;
                    //BlankZero = true;
                }


                field("Unit of Measure Code"; Rec."Unit of Measure Code")
                {
                    ApplicationArea = Basic, Suite;
                    QuickEntry = false;

                }
                field("Unit Price"; Rec."Unit Price")
                {
                    ApplicationArea = Basic, Suite;
                    BlankZero = true;
                    QuickEntry = false;

                }
                field("Line Discount %"; Rec."Line Discount %")
                {
                    ApplicationArea = Basic, Suite;
                    BlankZero = true;
                    QuickEntry = false;

                }
                field("Line Amount"; Rec."Line Amount")
                {
                    ApplicationArea = Basic, Suite;
                    BlankZero = true;
                    QuickEntry = false;
                }


            }
        }
    }



    trigger OnOpenPage()
    var
        lSalesLine: Record "Sales Line";
    begin
        lSalesLine.Reset();
        lSalesLine.SetRange("Document No.", rec."Document No.");
        lSalesLine.setrange("Document Type", rec."Document Type"::Order);
        lSalesLine.SetRange("Ticket Line Type", rec."Ticket Line Type"::"Cash Ticket");
        if lSalesLine.FindSet() then
            repeat
                lSalesLine.CalcFields("Posted Invoiced Qty", "Qty to invoice", "Returned Qty");
                lSalesLine."Qty open to invoice" := lSalesLine.Quantity - (lSalesLine."Returned Qty" + lSalesLine."Qty to invoice" + lSalesLine."Posted Invoiced Qty");
                lSalesLine.Modify();
            until lSalesLine.Next() = 0;
    end;




    procedure SetDocumentNO(pDocNo: code[20])
    var
    begin
        DocumentNo := pDocNo;
    end;

    var
        DocumentNo: Code[20];
}