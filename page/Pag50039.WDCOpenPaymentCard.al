page 50039 "WDC Open Payment Card"
{
    ApplicationArea = All;
    CaptionML = ENG = 'Open Payment Card', FRA = 'Fiche paiement ouvert';
    PageType = Card;
    RefreshOnActivate = true;
    SourceTable = "WDC Open Payments";
    layout
    {
        area(content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = all;
                    Editable = false;

                }
                field("Customer No."; Rec."Customer No.")
                {
                    ApplicationArea = all;
                    Editable = (Rec.Status = Rec.Status::Open);

                }
                field("Customer Name"; Rec."Customer Name")
                {
                    ApplicationArea = all;
                }
                field("Payment Type"; Rec."Payment Type")
                {
                    ApplicationArea = all;
                    Editable = (Rec.Status = Rec.Status::Open);
                    trigger OnValidate()
                    var
                        lLocation: record Location;
                        Err001: TextConst ENG = 'You are not allowed to insert discount',
                                          FRA = 'Vous n''êtes pas autoriser d''insérer réduction';
                    begin
                        lLocation.get(rec."Location Code");
                        if lLocation."Car Store" then
                            if rec."Payment Type" = rec."Payment Type"::Discount then
                                error(Err001);
                    end;
                }
                field(Amount; Rec.Amount)
                {
                    ApplicationArea = all;
                    Editable = (Rec.Status = Rec.Status::Open);
                }

                field("Linked Amount"; Rec."Linked Amount")
                {
                    ApplicationArea = all;

                }
                field("Remaining Amount"; Rec."Remaining Amount")
                {
                    ApplicationArea = all;
                    Editable = false;

                }
                field("Piece No."; Rec."Piece No.")
                {
                    ShowMandatory = true;
                    ApplicationArea = all;
                    Editable = ((Rec."Payment Type" = Rec."Payment Type"::CHEQUE) or
                     (Rec."Payment Type" = Rec."Payment Type"::Draft) or
                     (Rec."Payment Type" = Rec."Payment Type"::"Credit Memo") or
                     (Rec."Payment Type" = Rec."Payment Type"::Transfer) or
                     (Rec."Payment Type" = Rec."Payment Type"::TPE)) And
                     (Rec.Status = Rec.Status::Open);
                }

                field("Bank code"; Rec."Bank code")
                {
                    ApplicationArea = all;
                    Editable = ((Rec."Payment Type" = Rec."Payment Type"::CHEQUE) or
                     (Rec."Payment Type" = Rec."Payment Type"::Draft) or
                     (Rec."Payment Type" = Rec."Payment Type"::TPE)) and
                    (Rec.Status = Rec.Status::Open);
                }

                field("Bank Name"; Rec."Bank Name")
                {
                    ApplicationArea = all;
                    Editable = false;

                }
                field("Posting Date"; Rec."Posting Date")
                {
                    ApplicationArea = all;
                    Editable = (Rec.Status = Rec.Status::Open);
                }
                field("Due Date"; Rec."Due Date")
                {
                    ShowMandatory = true;
                    ApplicationArea = all;
                    Editable = ((Rec."Payment Type" = Rec."Payment Type"::CHEQUE) or
                     (Rec."Payment Type" = Rec."Payment Type"::Draft) or
                     (Rec."Payment Type" = Rec."Payment Type"::TPE)) and
                    (Rec.Status = Rec.Status::Open);
                }

                field("Starting balance"; Rec."Starting balance")
                {
                    ApplicationArea = all;
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = all;
                    Editable = false;
                }
                field(Cashier; Rec.Cashier)
                {
                    ApplicationArea = all;
                }

                field("Created By User ID"; Rec."Created By User ID")
                {
                    ApplicationArea = all;
                }
                field(Comments; Rec.Comments)
                {
                    ApplicationArea = all;
                    MultiLine = true;
                }

            }
        }
    }
    actions
    {
        area(Processing)
        {
            action("Release Payment")
            {
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                CaptionML = ENG = 'Release', FRA = 'Lancer';
                Image = ReleaseDoc;
                ApplicationArea = All;
                Enabled = (Rec.Status = Rec.Status::Open);
                trigger OnAction()
                var
                    lText001: TextConst FRA = 'Voulez-vous vraiment lancer le paiement',
                                       ENG = 'Are you sure you want to initiate payment';
                    lText002: TextConst ENG = 'Please set the payment Type',
                                        FRA = 'Veillez saisir le type de paiement';

                begin
                    rec.TestField(amount);
                    rec.TestField("Customer No.");
                    if Rec."Payment Type" = Rec."Payment Type"::" " then
                        Error(lText002);
                    if (rec."Payment Type" = rec."Payment Type"::CHEQUE) OR (rec."Payment Type" = rec."Payment Type"::Draft) then begin
                        rec.TestField("Piece No.");
                        Rec.TestField("Bank code");
                        rec.TestField("Bank Name");
                        rec.TestField(amount);
                    end;
                    if (rec."Payment Type" = rec."Payment Type"::"Credit Memo") then
                        rec.TestField("Piece No.");
                    if Confirm(lText001) then begin
                        rec.TestField(Status, Rec.Status::Open);
                        rec.Status := Rec.Status::Released;
                        rec.Modify(true); //HD08092025
                    end;
                end;
            }
            //14/01/2024
            action("Advanced Ticket")
            {
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                CaptionML = ENG = 'Print', FRA = 'Imprimer';
                Image = Print;
                ApplicationArea = All;
                Enabled = (Rec.Status = Rec.Status::Released);
                trigger OnAction()
                var
                    AdvancedPayment: Report "WDC Advanced Ticket";
                    lOpenPayment: record "WDC Open Payments";
                begin
                    Clear(lOpenPayment);
                    lOpenPayment.SetRange("No.", Rec."No.");
                    if lOpenPayment.FindFirst() then begin
                        AdvancedPayment.SetTableView(lOpenPayment);
                        AdvancedPayment.Run;
                    end;
                end;
            }
            action(ReceipPayment)
            {
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                CaptionML = ENG = 'Receipt Payment', FRA = 'Réçu de paiement ';
                Image = Print;
                ApplicationArea = All;
                Enabled = (Rec.Status = Rec.Status::Released);
                trigger OnAction()
                var
                    lReceipPayment: Report "WDC Receipt Payment";
                    lOpenPayment: record "WDC Open Payments";
                begin
                    Clear(lOpenPayment);
                    lOpenPayment.SetRange("No.", Rec."No.");
                    if lOpenPayment.FindFirst() then begin
                        lReceipPayment.SetTableView(lOpenPayment);
                        lReceipPayment.Run;
                    end;
                end;
            }


            action("Cancel Payment")
            {
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                CaptionML = ENG = 'Cancel', FRA = 'Annuler';
                Image = Cancel;
                ApplicationArea = All;
                Enabled = (Rec.Status <> Rec.Status::Canceled);
                trigger OnAction()
                var
                    lText001: TextConst FRA = 'Voulez-vous vraiment annuler le paiement',
                                        ENG = 'Are you sure you want to cancel payment';
                    lText002: TextConst ENG = 'You cannot cancel a payment linked by some ticket',
                                        FRA = 'Vous ne pouvez pas annuler un payment lettré par des tickets';
                    lText003: TextConst ENG = 'You have to contact your administrator to cancel this payment',
                                        FRA = 'Vous devez contacter l''administrateur ou le gérant magasin pour annuler ce paiement.';
                    lcashier: Record 13;
                    Window: Dialog;// HD09092025

                begin
                    lcashier.Reset();
                    lcashier.SetRange("Current Connected User", USERID);
                    if lcashier.FindFirst() then begin
                        if (Not lcashier."Super Admin") and (Not lcashier."Store Manager") then
                            Error(lText003);
                    end;
                    if Confirm(lText001) then begin
                        if rec."Linked Amount" <> 0 then begin
                            if rec."Posting Date" <> WorkDate() then
                                Error(lText002)
                            else begin
                                CancelTicketPayment(rec."No.");
                                rec.Status := Rec.Status::canceled;
                                if rec.Modify() then
                                    CancelAndUpdateCumulEntries(rec."Cust. Payment entry No.", rec."Customer No.");//HD09092025
                            end;
                        end else begin
                            Window.open('Annulation..'); //HD09092025
                            rec.TestField(Status, Rec.Status::Released);
                            rec.Status := Rec.Status::canceled;
                            if rec.Modify() then
                                CancelAndUpdateCumulEntries(rec."Cust. Payment entry No.", rec."Customer No.");//HD09092025
                            Window.Close();
                        end;
                    end;
                end;
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        rec."Posting Date" := WorkDate();
        Rec."Payment Type" := "WDC Payment Type"::" ";
        CurrPage.Update(false); //HD09092025
    end;

    procedure CancelTicketPayment(pOpenPaiementNo: code[20])
    var
        WDCPaymentsTicket: Record "WDC Payments Ticket";
    begin
        WDCPaymentsTicket.Reset();
        WDCPaymentsTicket.SetCurrentKey(Cashier, "Posting Date");
        WDCPaymentsTicket.SetRange("Link Open Payment No.", pOpenPaiementNo);
        if WDCPaymentsTicket.FindFirst() then
            repeat
                WDCPaymentsTicket.Delete();
            until WDCPaymentsTicket.Next() = 0;
    end;
    //<<HD09092025
    procedure CancelAndUpdateCumulEntries(pEntryNo: Integer; pCustomerNo: Code[20])
    var
        lCustomerPaymentEntries: Record "WDC Customer Payment Entries";
        lCustPayEntriesMgmt: Codeunit "WDC Cust. Pay. Entries Mgmt.";
        lEntryCumul: Decimal;
        lOldCumul: Decimal;
    begin

        lCustomerPaymentEntries.Reset();
        lCustomerPaymentEntries.SetCurrentKey("Customer No.", "Entry No.");
        lCustomerPaymentEntries.SetRange("Customer No.", pCustomerNo);
        lCustomerPaymentEntries.SetFilter("Entry No.", '%1..', pEntryNo);
        if lCustomerPaymentEntries.FindFirst() then begin
            repeat
                if lCustomerPaymentEntries."Entry No." = pEntryNo then begin
                    lCustomerPaymentEntries.Cumul := lCustomerPaymentEntries.Cumul - lCustomerPaymentEntries.Amount;
                    lOldCumul := lCustomerPaymentEntries.Cumul;
                end Else begin
                    if lCustomerPaymentEntries.Status <> lCustomerPaymentEntries.Status::Canceled then begin
                        lCustomerPaymentEntries.Cumul := lOldCumul + lCustomerPaymentEntries.Amount; // lCustPayEntriesMgmt.CalcCustomerCumul(pCustomerNo, lCustomerPaymentEntries."Entry No.");
                    end else
                        lCustomerPaymentEntries.Cumul := lOldCumul;
                end;
                lOldCumul := lCustomerPaymentEntries.Cumul;

                lCustomerPaymentEntries.Modify();
            until lCustomerPaymentEntries.Next() = 0;
        end;
    end;

    //>>//<<HD09092025
}
