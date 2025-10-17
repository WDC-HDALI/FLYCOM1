page 50037 "WDC Archive Sales Ticket"
{
    //WDC01  HD 04/10/2024 Create the current object 

    CaptionML = ENG = 'Archive Sales', FRA = 'Historique ventes Caisse';
    PageType = list;
    RefreshOnActivate = true;
    SourceTable = "Sales Line";
    SourceTableView = where("Document Type" = filter(1 | 5),
                           "No." = filter(<> ''),
                            "Ticket Line Type" = filter(1 | 2));
    UsageCategory = Lists;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    //Editable = false;
    ShowFilter = true;

    layout
    {
        area(content)
        {
            group(searchgroup)
            {
                CaptionML = ENU = 'Filters', FRA = 'Filtres';

                field(ItemDescriptionFilter; ItemDescriptionFilter)
                {
                    CaptionML = ENU = 'Item Description', FRA = 'Description article';
                    Editable = true;
                    ApplicationArea = all;
                    trigger OnValidate()
                    begin
                        Window.Open('Filtre en cours..');
                        CurrentPageFilter();
                        Window.Close();
                    end;
                }

            }
            repeater(Control1)

            {
                ShowCaption = false;
                Editable = false;
                field("Document No."; Rec."Document No.")
                {
                    ApplicationArea = all;
                    CaptionML = FRA = 'N° Ticket', ENG = 'Ticket No.';

                    DrillDown = false;
                    Enabled = false;
                }
                field("Posting Date"; Rec."Posting Date")
                {
                    ApplicationArea = all;
                }

                field(BarCode; Rec.BarCode)
                {
                    ApplicationArea = all;
                    DrillDown = false;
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
                field("Item Category Code"; Rec."Item Category Code")
                {
                    ApplicationArea = Basic, Suite;
                    QuickEntry = false;

                }
                field("Sell-to Customer No."; Rec."Sell-to Customer No.")
                {
                    ApplicationArea = all;
                    CaptionML = FRA = 'N° Client', ENG = 'Customer No.';

                    DrillDown = false;
                    Enabled = false;
                }
                field(CustomerName; Customer.Name)
                {
                    ApplicationArea = all;
                    CaptionML = FRA = 'Nom Client', ENG = 'Customer Name';

                    DrillDown = false;
                    Enabled = false;
                }

                field(Quantity; Rec.Quantity)
                {
                    ApplicationArea = Basic, Suite;
                    BlankZero = true;
                    QuickEntry = false;
                }

                field("Unit Price"; Rec."Unit Price Including VAT")//WDC.IM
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
                field("Line Amount"; Rec."Line Amount Inc. VAT")//WDC.IM
                {
                    ApplicationArea = Basic, Suite;
                    BlankZero = true;
                    QuickEntry = false;
                }



                field("Unit of Measure Code"; Rec."Unit of Measure Code")
                {
                    ApplicationArea = Basic, Suite;
                    QuickEntry = false;

                }
                field("Location Code"; Rec."Location Code")
                {
                    ApplicationArea = Basic, Suite;

                }
                field(Salesperson; Rec.Salesperson)
                {
                    ApplicationArea = Basic, Suite;

                }
                field(Cashier; Rec.Cashier)
                {
                    ApplicationArea = Basic, Suite;

                }


            }

        }


    }
    // trigger OnAfterGetRecord()
    // var


    // begin
    //     if Customer.get(rec."Sell-to Customer No.") then;

    // end;
    trigger OnAfterGetRecord()
    var
        lSalespersonPurch: record "Salesperson/Purchaser";
        lUserSetup: Record "User Setup";
    Begin
        if Customer.get(rec."Sell-to Customer No.") then;
        lSalespersonPurch.RESET;
        lSalespersonPurch.SetRange("Current Connected User", UserId);
        If lSalespersonPurch.FindSet() Then begin
            // if (lSalespersonPurch."Store Manager" = false) and (lSalespersonPurch."Super Admin" = false) then begin//WDC04
            //     Rec.SetFilter("Location Code", '%1|%2|%3', lSalespersonPurch."Default Location Code", lSalespersonPurch."Sales Store", lSalespersonPurch."Spare Parts Store"); //WDC03
            //                                                                                                                                                                    //  rec.SetFilter("posting date", '%1', WorkDate());//WDC03
            // end else if (lSalespersonPurch."Store Manager") and (lSalespersonPurch."Super Admin" = false) then
            //         Rec.SetFilter("Location Code", '%1|%2|%3', lSalespersonPurch."Default Location Code", lSalespersonPurch."Sales Store", lSalespersonPurch."Spare Parts Store");//WDC04
            if (lSalespersonPurch."Store Manager" = false) and (lSalespersonPurch."Super Admin" = false) then begin//WDC04
                Rec.SetFilter("Location Code", '%1|%2', lSalespersonPurch."Default Location Code", lSalespersonPurch."Sales Store"); //WDC03

            end else begin
                lUserSetup.get(userID);
                if lUserSetup.Cashier then
                    if lSalespersonPurch."Current Connected User" = '' then
                        Page.RunModal(50007);//WDC02
            end;
        end;
    end;

    trigger OnOpenPage()
    var
        lSalespersonPurch: record "Salesperson/Purchaser";
        lUserSetup: Record "User Setup";
    Begin

        lSalespersonPurch.RESET;
        lSalespersonPurch.SetRange("Current Connected User", UserId);
        If lSalespersonPurch.FindSet() Then begin
            // if (lSalespersonPurch."Store Manager" = false) and (lSalespersonPurch."Super Admin" = false) then begin//WDC04
            //     Rec.SetFilter("Location Code", lSalespersonPurch."Default Location Code"); //WDC03
            // end else if (lSalespersonPurch."Store Manager") and (lSalespersonPurch."Super Admin" = false) then
            //         Rec.SetFilter("Location Code", lSalespersonPurch."Default Location Code");//WDC04

            if (lSalespersonPurch."Store Manager" = false) and (lSalespersonPurch."Super Admin" = false) then begin//WDC04
                Rec.SetFilter("Location Code", '%1|%2', lSalespersonPurch."Default Location Code", lSalespersonPurch."Sales Store"); //WDC03

            end else begin
                lUserSetup.get(userID);
                if lUserSetup.Cashier then
                    if lSalespersonPurch."Current Connected User" = '' then
                        Page.RunModal(50007);//WDC02
            end;
        end;
    end;

    local procedure CurrentPageFilter()
    begin
        Rec.SetFilter(rec.Description, ItemDescriptionFilter);
        CurrPage.Update(false);
    end;

    var
        ItemDescriptionFilter: text[100];
        Window: Dialog;
        Customer: Record customer;

}
