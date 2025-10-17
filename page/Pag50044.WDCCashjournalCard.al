page 50044 "WDC Cash journal Card"
{
    //**************Documentation*******************
    //WDC01  CHG   10/10/2024   Create this current object 

    ApplicationArea = All;
    CaptionML = ENG = 'Cash journal Card', FRA = 'Fiche journal de caisse';
    PageType = Card;
    SourceTable = "WDC Cash journal";
    //DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Cashier; Rec.Cashier)
                {
                    ToolTip = 'Specifies the value of the Cashier field.', Comment = '%';
                    ApplicationArea = all;

                    //editable = false;
                    Editable = IsEditableForAdmin;
                }
                field(Name; Rec.Name)
                {
                    ApplicationArea = all;
                }
                field("Cash Fund amount"; Rec."Cash Fund amount")
                {
                    ToolTip = 'Specifies the value of the Cash Fund amount field.', Comment = '%';
                    ApplicationArea = all;
                    Editable = Rec.Status <> Rec.Status::Released;

                }
                field("Cash Closing Amount"; Rec."Cash Closing Amount")
                {
                    ToolTip = 'Specifies the value of the Cash Closing Amount field.', Comment = '%';
                    ApplicationArea = all;
                    Editable = Rec.Status <> Rec.Status::Released;
                }
                field("Posting Date"; Rec."Posting Date")
                {
                    ToolTip = 'Specifies the value of the Posting Date field.', Comment = '%';
                    ApplicationArea = all;
                    //editable = false;
                    Editable = IsEditableForAdmin;
                }
                field("Cash Fund Time"; Rec."Cash Fund Time")
                {
                    ToolTip = 'Specifies the value of the Cash Fund Time field.', Comment = '%';
                    ApplicationArea = all;
                }

                field("Cash Closing Time"; Rec."Cash Closing Time")
                {
                    ToolTip = 'Specifies the value of the Cash Closing Time field.', Comment = '%';
                    ApplicationArea = all;


                }
                field("Comment"; Rec."Comment")
                {
                    CaptionML = ENG = 'Comment', FRA = 'Commentaire';
                    Editable = Rec.Status <> Rec.Status::Released;
                    ApplicationArea = all;

                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Release)
            {
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                ApplicationArea = Suite;
                CaptionML = ENG = 'Re&lease', FRA = 'Lancer';
                Image = ReleaseDoc;
                ShortCutKey = 'Ctrl+F9';
                ToolTip = 'Release the document to the next stage of processing. You must reopen the document before you can make changes to it.';
                Enabled = Rec.Status <> Rec.Status::Released;
                trigger OnAction()
                var
                    Text10801: TextConst FRA = 'Confirmez-vous le lancement du journal',
                                         ENG = 'You confirm the Journal release ';

                begin
                    if not Confirm(StrSubstNo(Text10801, Rec."cashier", Rec."Cash Fund amount", Rec."Cash closing amount")) then
                        exit;
                    ControlOpenTicket;
                    ControlOpenPayment;
                    Rec.TestField("Cash Closing Amount");
                    Rec.TestField("Cash Fund amount");
                    Rec.Status := rec.Status::Released;

                end;
            }
            action(Print)
            {
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                ApplicationArea = basic, suite;
                CaptionML = ENU = 'Print', FRA = 'Imprimer clôture';
                Image = Print;
                Enabled = ((rec.Status = Rec.status::Released));
                Visible = IsNotVisbleForAdmin;
                trigger OnAction()
                var
                    lClosingDay: report "WDC Closing Day Report";
                    lWDCCashJournal: Record "WDC Cash Journal";
                begin
                    lClosingDay.Run(); //Le filtrage est au niveau du rapport
                end;
            }

            // action("Print Admin Journal")
            // {
            //     Promoted = true;
            //     PromotedCategory = Process;
            //     PromotedIsBig = true;
            //     ApplicationArea = basic, suite;
            //     CaptionML = ENU = 'Print Cashier Closing', FRA = 'Imprimer clôture Caisser';
            //     Image = Print;
            //     Enabled = ((rec.Status = Rec.status::Released));

            //     Visible = IsVisbleForAdmin;
            //     trigger OnAction()
            //     var
            //         lClosingDayManager: report "WDC Closing Day Report Manager";
            //         lWDCCashJournal: Record "WDC Cash Journal";
            //     begin
            //         // lWDCCashJournal.Reset();
            //         // lWDCCashJournal.SetRange(Cashier, rec.Cashier);
            //         // lWDCCashJournal.SetRange("Posting Date");
            //         // if lWDCCashJournal.FindFirst() then begin
            //         //     lClosingDayManager.SetTableView(lWDCCashJournal);
            //         lClosingDayManager.Run();
            //         // end;
            //     end;
            // }
        }
    }
    trigger OnOpenPage()
    var
        lSalesPerson: Record "Salesperson/Purchaser";
    begin
        lSalesPerson.Reset();
        lSalesPerson.SetRange("Current Connected User", UserId);
        If lSalesPerson.FindFirst() then begin
            if ((lSalesPerson."Super Admin") and (lSalesPerson."Store Manager")) then begin
                IsVisbleForAdmin := True;
                IsNotVisbleForAdmin := False;
                IsEditableForAdmin := true;
            end else
                if ((lSalesPerson."Super Admin" = false) and (lSalesPerson."Store Manager" = false)) then begin
                    IsVisbleForAdmin := False;
                    IsEditableForAdmin := true;
                    IsNotVisbleForAdmin := True;
                end;
        end;
    end;

    procedure ControlOpenTicket()
    var
        lsalesHeader: Record "Sales Header";
        lCashier: record 13;
        ltext001: TextConst ENU = 'Please close the ticket %1 before closing payment',
                             FRA = 'Veuillez lancer le ticket %1 avant la clôture du caisse';
    begin
        lCashier.Get(rec.Cashier);
        if lCashier.Code <> 'RECOUVREMENT' then begin
            lCashier.TestField("Default Location Code");
            lsalesHeader.Reset();
            lsalesHeader.SetFilter("Document Type", '%1|%2', lsalesHeader."Document Type"::Order, lsalesHeader."Document Type"::"Return Order");
            lsalesHeader.setfilter("Ticket Type", '<>%1', lsalesHeader."Ticket Type"::" ");
            lsalesHeader.SetRange("Document Date", WorkDate());
            lsalesHeader.SetRange(Status, lsalesHeader.Status::Open);
            lsalesHeader.SetRange("Location Code", lCashier."Default Location Code");
            //lsalesHeader.SetRange(cashier, Rec.Cashier);//14/07/2025 à vérifier avec chayma HD26082025
            if lsalesHeader.FindFirst() then
                Error(ltext001, lsalesHeader."No.");
        end;
    end;


    procedure ControlOpenPayment()
    var
        LOpenPayments: Record "WDC Open Payments";
        lCashier: record 13;
        ltext001: TextConst ENU = 'Please close the payment %1 before closing payment',
                             FRA = 'Veuillez lancer le paiement ouvert %1 avant la clôture du caisse';
    begin
        lCashier.Get(rec.Cashier);
        lCashier.TestField("Default Location Code");
        LOpenPayments.Reset();
        LOpenPayments.SetRange("Location Code", lCashier."Default Location Code");
        LOpenPayments.SetRange(Status, LOpenPayments.Status::Open);
        LOpenPayments.SetRange("Posting Date", WorkDate());
        if LOpenPayments.FindFirst() then
            Error(ltext001, LOpenPayments."No.");
    end;

    var
        IsVisbleForAdmin: boolean;
        IsNotVisbleForAdmin: boolean;
        IsEditableForAdmin: Boolean;
}
