page 50042 "WDC Closed Payment Card"
{
    ApplicationArea = All;
    CaptionML = ENG = 'Closed Payment Card', FRA = 'Fiche paiement clôturé';
    PageType = Card;
    RefreshOnActivate = true;
    SourceTable = "WDC Open Payments";
    Editable = false;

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

                }
                field("Customer Name"; Rec."Customer Name")
                {
                    ApplicationArea = all;
                }

                field("Payment Type"; Rec."Payment Type")
                {
                    ApplicationArea = all;
                }
                field("Paiement Amount"; Rec.Amount)
                {
                    ApplicationArea = all;
                    AssistEdit = true;
                }
                field("Linked Amount"; Rec."Linked Amount")
                {
                    ApplicationArea = all;
                    AssistEdit = true;
                }
                field("Piece No."; Rec."Piece No.")
                {
                    ShowMandatory = true;
                    ApplicationArea = all;
                    Editable = (Rec."Payment Type" = Rec."Payment Type"::CHEQUE) or (Rec."Payment Type" = Rec."Payment Type"::Draft) or (Rec."Payment Type" = Rec."Payment Type"::TPE);
                }

                field("Bank code"; Rec."Bank code")
                {
                    ApplicationArea = all;
                }
                field("Bank Name"; Rec."Bank Name")
                {
                    ApplicationArea = all;
                }
                field("Posting Date"; Rec."Posting Date")
                {
                    ApplicationArea = all;
                }
                field("Due Date"; Rec."Due Date")
                {
                    ShowMandatory = true;
                    ApplicationArea = all;
                }
                field(Cashier; Rec.Cashier)
                {
                    ApplicationArea = all;
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = all;
                    Editable = false;
                }
                field("Created By User ID"; Rec."Created By User ID")
                {
                    ApplicationArea = all;
                }
                field(Comments; Rec.Comments)
                {
                    ApplicationArea = all;
                    MultiLine = True;
                }

            }

        }

    }
    actions
    {
        area(Processing)
        {
            action(ReceipPayment)
            {
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                CaptionML = ENG = 'Receipt Payment', FRA = 'Réçu de paiement ';
                Image = Print;
                ApplicationArea = All;
                //Enabled = (Rec.Status = Rec.Status::Released);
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
                                rec.Modify();
                            end;
                        end;
                    end;
                end;
            }
        }
    }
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
}
