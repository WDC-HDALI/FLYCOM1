pageextension 50010 "WDC Transfer Order" extends "Transfer Order"
{
    layout
    {
        addlast(General)
        {
            field("Carrier Code"; Rec."Carrier Code")
            {
                ApplicationArea = all;
                ShowMandatory = true;
            }
            field("Registration Code"; Rec."Trunk Code")
            {
                ApplicationArea = all;
                ShowMandatory = true;
            }
            field("Transfer Code"; Rec."Transfer Code")
            {
                Visible = false;
                ApplicationArea = all;
            }
        }
        modify("Assigned User ID")
        {
            Editable = false;
        }
        modify("Transfer-from Code")
        {

            trigger OnAfterValidate()
            var
                lText001: TextConst ENU = 'You are not allowed to select this Location. Please select %1',
                FRA = 'Vous n''êtes pas autorisé à sélectionner ce magasin. Veuillez sélectionner %1';
            begin
                if UserLocation <> '' then begin
                    if rec."Transfer-from Code" <> UserLocation then
                        Error(lText001, UserLocation);
                end;
            end;
        }

    }
    actions
    {
        addfirst(processing)
        {
            action("Import Transfert Lines")
            {
                ApplicationArea = All;
                Promoted = true;
                PromotedIsBig = true;
                PromotedCategory = Process;
                Image = ImportExcel;
                CaptionML = ENU = 'Import Transfert Lines', FRA = 'Importer linges de transfert';
                trigger OnAction()
                var
                    TransfertLinesImport: XmlPort "WDC Import Transfer Order";
                begin
                    Clear(TransfertLinesImport);
                    TransfertLinesImport.GetTransferHeaderNo(Rec."No.");
                    TransfertLinesImport.Run();
                end;
            }
        }

    }
    trigger OnOpenPage()
    var
        SalespersonPurchaser: Record "Salesperson/Purchaser";
        TransfertHeader: Record "Transfer Header";
        TempTransferHeader: Record "Transfer Header";
    begin
        SalespersonPurchaser.Reset();
        SalespersonPurchaser.SetRange("Super Admin", false);
        SalespersonPurchaser.SetRange("Current Connected User", UserId);
        if SalespersonPurchaser.FindSet() then begin
            // TransfertHeader.Reset();
            // if TransfertHeader.FindSet() then begin
            //     repeat
            //         if StrPos(TransfertHeader."Transfer Code", SalespersonPurchaser."Default Location Code") <> 0 then begin
            //             TransfertHeader.Mark(true);
            //         end;
            //     until (TransfertHeader.Next() = 0);
            // end;
            // TransfertHeader.MarkedOnly(true);
            // CurrPage.SetTableView(TransfertHeader);
            // CurrPage.Update();
            if SalespersonPurchaser."Default Location Code" <> '' then begin
                UserLocation := SalespersonPurchaser."Default Location Code";
                if UserLocation <> '' then
                    Rec.SetFilter("Transfer Code", '*' + SalespersonPurchaser."Default Location Code" + '*');
            end;
        end;

    end;

    trigger OnAfterGetRecord()
    var
        SalespersonPurchaser: Record "Salesperson/Purchaser";
    begin
        SalespersonPurchaser.Reset();
        SalespersonPurchaser.SetRange("Super Admin", false);
        SalespersonPurchaser.SetRange("Current Connected User", UserId);
        if SalespersonPurchaser.FindSet() then begin
            if SalespersonPurchaser."Default Location Code" <> '' then begin
                if SalespersonPurchaser."Default Location Code" <> '' then
                    Rec.SetFilter("Transfer Code", '*' + SalespersonPurchaser."Default Location Code" + '*');
            end;
        end;

    end;
    // //<<WDC.IM
    // trigger OnOpenPage()
    // var
    //     SalespersonPurchaser: Record "Salesperson/Purchaser";
    //     TransfertHeader: Record "Transfer Header";
    //     TempTransferHeader: Record "Transfer Header";
    // begin
    //     SalespersonPurchaser.Reset();
    //     SalespersonPurchaser.SetRange("Super Admin", false);
    //     SalespersonPurchaser.SetRange("Current Connected User", UserId);
    //     if SalespersonPurchaser.FindSet() then begin
    //         TransfertHeader.Reset();
    //         if TransfertHeader.FindSet() then begin
    //             repeat
    //                 if StrPos(TransfertHeader."Transfer Code", SalespersonPurchaser."Default Location Code") <> 0 then begin
    //                     TransfertHeader.Mark(true);
    //                 end;
    //             until (TransfertHeader.Next() = 0);
    //         end;
    //         TransfertHeader.MarkedOnly(true);
    //         CurrPage.SetTableView(TransfertHeader);
    //         CurrPage.Update();
    //     end;

    // end;
    // //>>WDC.IM
    var
        UserLocation: text;
}
