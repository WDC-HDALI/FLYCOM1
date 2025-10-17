pageextension 50017 "WDC Sales Invoice " extends "Sales Invoice"
{
    //<<WDC.IM
    layout
    {
        addafter(Status)
        {
            field("Payment Type"; Rec."Payment Type")
            {
                ApplicationArea = ALL;
            }
            field("Payment Amount"; Rec."Payment Amount")
            {
                ApplicationArea = All;
            }
            //<<WDC.IM 06/08/2025
            field("Starting Date Filter"; Rec."Starting Date Filter")
            {
                ApplicationArea = All;
                trigger OnValidate()
                var
                    Err001: TextConst ENG = 'Starting date must be less then ending date', FRA = 'Date début doit etre inférieur à date fin ';
                begin
                    if (rec."Starting Date Filter" > rec."Ending Date Filter") and
                    (rec."Starting Date Filter" <> 0D) and
                    (rec."Ending Date Filter" <> 0D) then
                        Error(Err001);
                end;

            }
            field("Ending Date Filter"; Rec."Ending Date Filter")
            {
                ApplicationArea = All;
                trigger OnValidate()
                var
                    Err001: TextConst ENG = 'Starting date must be less then ending date', FRA = 'Date début doit etre inférieur à date fin ';
                begin
                    if (rec."Starting Date Filter" > rec."Ending Date Filter") and
                    (rec."Starting Date Filter" <> 0D) and
                    (rec."Ending Date Filter" <> 0D) then
                        Error(Err001);
                end;
            }
            field(TicketNoFilter; TicketNoFilter)
            {
                CaptionML = ENU = 'Ticket No. Filter', FRA = 'Filtre N° ticket';
                ApplicationArea = All;
                TableRelation = "Sales Header"."No." where("Ticket Type" = const("Cash ticket"));
            }
            field(CustomerNoFilter; CustomerNoFilter)
            {
                CaptionML = ENU = 'Customer No. Filter', FRA = 'Filtre N° Client';
                ApplicationArea = All;
                TableRelation = Customer;
            }
            //>>WDC.IM 06/08/2025

        }
        modify("Sell-to Customer Name")
        {
            trigger OnLookup(var Text: Text): Boolean
            var
                lUserSetup: record "User Setup";
                lCustomer: Record Customer;
                lCustomerList: Page "WDC Customer List";
            begin
                lCustomer.Reset();
                lUserSetup.Get(UserId);
                if lUserSetup."Is Accounter" then
                    lCustomer.SetFilter("No.", 'CL*');
                lCustomerList.SetTableView(lCustomer);
                lCustomerList.LookupMode(true);
                if lCustomerList.RunModal() = Action::LookupOK then begin
                    lCustomerList.GetRecord(lCustomer);
                    rec.validate("Sell-to Customer No.", lCustomer."No.");
                    If not Rec.modify() then
                        rec.Insert();
                    CurrPage.Update();
                end;
            end;

        }
        modify("Sell-to Customer No.")
        {
            trigger OnLookup(var Text: Text): Boolean
            var
                lUserSetup: record "User Setup";
                lCustomer: Record Customer;
                lCustomerList: Page "WDC Customer List";
            begin
                lCustomer.Reset();
                lUserSetup.Get(UserId);
                if lUserSetup."Is Accounter" then
                    lCustomer.SetFilter("No.", 'CL*');
                lCustomerList.SetTableView(lCustomer);
                lCustomerList.LookupMode(true);
                if lCustomerList.RunModal() = Action::LookupOK then begin
                    lCustomerList.GetRecord(lCustomer);
                    rec.validate("Sell-to Customer No.", lCustomer."No.");
                    If not Rec.modify() then
                        rec.Insert();
                    CurrPage.Update();
                end;
            end;
        }

    }
    //>>WDC.IM
    actions
    {

        addafter("P&osting")
        {

            //<<HD200625
            action(DeleteReturendLinesFromInvoice)
            {
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                ApplicationArea = Suite;
                CaptionML = ENG = 'Delete Returend Lines', FRA = 'Suppimer lignes retournées';
                Ellipsis = true;
                Image = Delete;
                Enabled = Rec.Status <> Rec.Status::Released;
                trigger OnAction()
                var
                    lText001: TextConst ENU = 'Do you want to delete the returned lines?',
                                        FRA = 'Voulez-vous supprimer les lignes retournées?';
                    lText002: TextConst ENU = 'You cannot delete the returned lines for this customer %1 ?',
                                        FRA = 'Vous ne pouvez pas supprimer les lignes retournée pour le client %1?';
                    lText003: TextConst ENU = 'Operation completed',
                                        FRA = 'Opération terminée';
                begin
                    if Confirm(ltext001) then begin
                        if rec."Bill-to Customer No." <> 'CL0223' then
                            Error(ltext002, Rec."Bill-to Customer No.");
                        DeletereturnedLines();
                        Message(lText003);
                    end;

                end;
            }
            //>>HD200625
            action(PrintSalesStatement)

            {
                ApplicationArea = Basic, Suite;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                CaptionML = ENU = 'Print Sales Statement', FRA = 'Imprimer état de vente';
                Ellipsis = true;
                Image = Print;
                trigger OnAction()
                var
                    lSalesHeader: Record "Sales Header";
                begin
                    lSalesHeader.Reset();
                    lSalesHeader.SetRange("Document Type", lSalesHeader."Document Type"::Invoice);
                    lSalesHeader.SetRange("No.", rec."No.");
                    if lSalesHeader.FindSet() then
                        Report.Run(50039, true, true, lSalesHeader);
                end;
            }

            action(GetPostedDocumentLinesLineInvoicedCust)
            {
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                ApplicationArea = Suite;
                CaptionML = ENG = 'Get tickets Lines not passengers', FRA = 'Extraire tickets non passager';
                Ellipsis = true;
                Image = ReverseLines;
                Enabled = Rec.Status <> Rec.Status::Released;
                trigger OnAction()
                begin
                    ExtractTicketLineInvoicedCust();
                end;
            }

        }

        addafter(ProformaInvoice)
        {
            action(GetTicketsLinesCustomer)
            {
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                ApplicationArea = Suite;
                CaptionML = ENG = 'Get passengers tickets Lines', FRA = 'Extraire lignes tickets passager';
                Ellipsis = true;
                Image = ReverseLines;
                Enabled = Rec.Status <> Rec.Status::Released;
                trigger OnAction()
                begin
                    ExtractPassengersTicketLine();
                end;
            }
            action(PrintFodecInvoice)
            {
                ApplicationArea = Basic, Suite;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                CaptionML = ENU = 'Pro Forma Invoice', FRA = 'Facture Fodec';
                Ellipsis = true;
                Image = ViewPostedOrder;
                Visible = IsVisibleforRNEX;
                trigger OnAction()
                var
                    lSalesHeader: Record "Sales Header";
                    ProFormInvFodec: Report "WDC Pro Forma Inv Fodec";
                begin
                    lSalesHeader.Reset();
                    lSalesHeader.SetRange("Document Type", lSalesHeader."Document Type"::Invoice);
                    lSalesHeader.SetRange("No.", Rec."No.");
                    if lSalesHeader.FindSet() then
                        Report.Run(50033, true, true, lSalesHeader);
                end;
            }
        }
    }
    //<<HD200625
    procedure DeletereturnedLines()
    var
        lSalesLine: Record "Sales Line";
        lSalesLineOrder: record "Sales Line";
        lCustomer: Record Customer;
        StartDate: Date;
        EndDate: date;
    begin

        lSalesLineOrder.Reset();
        lSalesLineOrder.SetCurrentKey("Document Type", "Document No.", "Line No.");
        lSalesLineOrder.SetRange("Document Type", lSalesLine."Document Type"::Order);
        lSalesLineOrder.SetRange("Document No. Invoiced", rec."No.");
        lSalesLineOrder.SetFilter("Return Document No.", '<>%1', '');
        lSalesLineOrder.SetFilter("Qty open to Invoice", '<%1', 0);
        if lSalesLineOrder.FindFirst() then
            repeat
                lSalesLine.Reset();
                lSalesLine.SetCurrentKey("Document Type", "Document No.", "Line No.");
                lSalesLine.SetRange("Document Type", lSalesLine."Document Type"::Invoice);
                lSalesLine.SetRange("Document No.", rec."No.");
                lSalesLine.SetRange("Document No. Invoiced", lSalesLineOrder."Document No.");
                lSalesLine.SetRange("Order Line No.", lSalesLineOrder."Line No.");
                lSalesLine.SetRange("No.", lSalesLineOrder."No.");
                if lSalesLine.FindFirst() then
                    repeat
                        if lSalesLineOrder."Document No. Invoiced" <> '' then begin
                            lSalesLineOrder."Document No. Invoiced" := '';
                            lSalesLineOrder.Modify();
                            lSalesLine.Delete();
                        end;
                    until lSalesLine.Next() = 0;
            until lSalesLineOrder.Next() = 0;

        CurrPage.Update();
    end;
    //>>HD200625
    procedure ExtractPassengersTicketLine()
    var
        lSalesLine: Record "Sales Line";
        lCustomer: Record Customer;
        ltext001: TextConst ENU = 'Please enter a Ticket No. or a Customer No.',
                            FRA = 'Veuillez saisir un N° ticket ou un N° client';
    begin
        Clear(TicketList);
        lSalesLine.Reset();
        lSalesLine.SetCurrentKey("Document Type", "Sell-to Customer No.", "Shipment No.", "Document No.");
        lSalesLine.SetRange("Document Type", rec."Document Type"::"Order");
        lSalesLine.SetRange("Ticket Line Type", lSalesLine."Ticket Line Type"::"Cash Ticket");
        lSalesLine.setrange("status", lSalesLine.status::Released);
        lSalesLine.SetRange("Affected to Bill Customer2", false);
        lSalesLine.SetRange("Affected to Bill Customer3", false);
        if (rec."Starting Date Filter" <> 0D) and (Rec."Ending Date Filter" <> 0D) then
            lSalesLine.SetFilter("Posting Date", '%1..%2', rec."Starting Date Filter", rec."Ending Date Filter");//chg01
        lSalesLine.SetRange("DocTeck Item Line", false);
        if TicketNoFilter <> '' then
            lSalesLine.SetFilter("Document No.", TicketNoFilter);
        if CustomerNoFilter <> '' then
            lSalesLine.SetFilter("Sell-to Customer No.", CustomerNoFilter);
        lSalesLine.SetFilter(BarCode, '<>%1', '');
        lSalesLine.SetFilter("No.", '<>%1', '');
        lSalesLine.SetRange("Type", lSalesLine.type::Item);
        if lSalesLine.FindSet() then begin
            TicketList.SetTableView(lSalesLine);
            TicketList.SetDocumentNO(Rec."No.");
            TicketList.RUN;
        end;
    end;


    procedure ExtractTicketLineInvoicedCust()
    var
        lSalesLine: Record "Sales Line";
        lCustomer: Record Customer;
    begin
        Clear(TicketList);
        if lCustomer.Get(Rec."Sell-to Customer No.") then begin
            lSalesLine.Reset();
            lSalesLine.SetCurrentKey("Document Type", "Sell-to Customer No.", "Shipment No.", "Document No.");
            lSalesLine.SetRange("Document Type", rec."Document Type"::"Order");
            //lSalesLine.SetFilter("Sell-to Customer No.", '%1|%2|%3', lCustomer."Bill-to Customer No. 2", lCustomer."Bill-to Customer No. 3", lCustomer."Bill-to Customer No. 4");//WDC.CHG
            lSalesLine.Setrange("Sell-to Customer No.", rec."Sell-to Customer No.");
            lSalesLine.SetRange("Ticket Line Type", lSalesLine."Ticket Line Type"::"Cash Ticket");
            lSalesLine.setrange("status", lSalesLine.status::Released);
            lSalesLine.SetRange("DocTeck Item Line", false);
            if lSalesLine.FindSet() then begin
                // repeat
                //     lSalesLine.CalcFields("Qty to invoice");
                //     lSalesLine.CalcFields("Posted Invoiced Qty");
                //     lSalesLine.CalcFields("Returned Qty");//04/12/2024
                //     lSalesLine."Qty open to Invoice" := lSalesLine.Quantity - (lSalesLine."Returned Qty" + lSalesLine."Posted Invoiced Qty" + lSalesLine."Qty to invoice");
                //     lSalesLine.Modify(true);
                // until lSalesLine.Next() = 0;
                TicketList.SetTableView(lSalesLine);
                TicketList.SetDocumentNO(Rec."No.");
                TicketList.RUN;
            end;
        end;
    end;

    trigger OnOpenPage()
    begin
        IsVisible;
    end;

    procedure IsVisible()
    var
        lCompany: record Company;
    begin
        if CompanyName = 'RNEX1' then
            IsVisibleforRNEX := true
        else
            IsVisibleforRNEX := false;
    end;




    var
        TicketList: page "WDC Ticket Extract Lines";
        IsVisibleforRNEX: Boolean;
        CustomerNoFilter: Code[20];
        TicketNoFilter: Code[20];
}