
codeunit 50003 "WDC Subscribers TransferOrder"

{

    //*****************Documentation ***************
    //WDC01  CHG  03/11/2024  create this curr object  

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"TransferOrder-Post Receipt", 'OnBeforeTransferOrderPostReceipt', '', false, false)]
    local procedure OnBeforeTransferOrderPostReceipt(var TransferHeader: Record "Transfer Header"; var CommitIsSuppressed: Boolean; var ItemJnlPostLine: Codeunit "Item Jnl.-Post Line")
    var
        lSalespersonPurch: record "Salesperson/Purchaser";
        Err001: TextConst FRA = 'Pour valider ce transfert, il est nécessaire de contacter le responsable du magasin %1.',
                          ENU = 'To validate this transfer, it is necessary to contact the store manager %1.';
        lUserSetup: Record "User Setup";
        lWaregouseEmployee: Record 7301;
    begin
        lUserSetup.Get(UserId);
        if lUserSetup."Allow to Receive Transfer" then begin
            lSalespersonPurch.RESET;
            lSalespersonPurch.SetRange("Current Connected User", UserId);
            If lSalespersonPurch.FindSet() Then begin
                if (TransferHeader."Transfer-to Code" <> lSalespersonPurch."Default Location Code")
                    and (TransferHeader."Transfer-to Code" <> lSalespersonPurch."Spare Parts Store")
                    and (TransferHeader."Transfer-to Code" <> lSalespersonPurch."Sales Depot") then
                    error(Err001, TransferHeader."Transfer-to Code")

            end;
        end;
        //<<HD26082025 Problème Réception par tout pour le central
        if (not lUserSetup.Cashier) and (lUserSetup."Allow to Receive Transfer") then
            if Not lWaregouseEmployee.Get(UserId, TransferHeader."Transfer-to Code") then
                Error(Err001, TransferHeader."Transfer-to Code");
        //>>HD26082025

    end;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::"TransferOrder-Post Shipment", 'OnBeforeTransferOrderPostShipment', '', false, false)]
    local procedure OnBeforeTransferOrderPostShipment(var TransferHeader: Record "Transfer Header"; var CommitIsSuppressed: Boolean)
    var
        lSalespersonPurch: record "Salesperson/Purchaser";
        Err001: TextConst FRA = 'Pour valider ce transfert, il est nécessaire de contacter le responsable du magasin %1.',
                          ENU = 'To validate this transfer, it is necessary to contact the store manager %1.';
        lUserSetup: Record "User Setup";
    begin
        lUserSetup.Get(UserId);
        if lUserSetup."Allow to Ship Transfer" then begin
            lSalespersonPurch.RESET;
            lSalespersonPurch.SetRange("Current Connected User", UserId);
            If lSalespersonPurch.FindSet() Then begin
                if (TransferHeader."Transfer-from Code" <> lSalespersonPurch."Default Location Code")
                    and (TransferHeader."Transfer-from Code" <> lSalespersonPurch."Spare Parts Store")
                    and (TransferHeader."Transfer-from Code" <> lSalespersonPurch."Sales Depot") then
                    error(Err001, TransferHeader."Transfer-from Code")
            end;
        end;
    end;


    [EventSubscriber(ObjectType::Table, dataBase::"Transfer Line", 'OnCheckWarehouseOnBeforeShowDialog', '', false, false)]

    local procedure OnCheckWarehouseOnBeforeShowDialog(TransferLine: Record "Transfer Line"; Location: Record Location; var ShowDialog: Option " ",Message,Error; var DialogText: Text[50])
    begin
        ShowDialog := ShowDialog::" ";
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"TransferOrder-Post Shipment", 'OnAfterCopyTransLine', '', false, false)]
    local procedure OnAfterCopyTransLine(var NewTransferLine: Record "Transfer Line"; TransferLine: Record "Transfer Line")
    begin
        NewTransferLine."Qty. to Receive" := NewTransferLine.Quantity;
        NewTransferLine."Qty. to Receive (Base)" := NewTransferLine."Qty. to Receive";
    end;

    //     [EventSubscriber(ObjectType::Codeunit, Codeunit::"TransferOrder-Post Shipment", 'OnBeforeCopyTransLine', '', false, false)]
    // local procedure OnBeforeCopyTransLine(var NewTransferLine: Record "Transfer Line"; TransferLine: Record "Transfer Line")
    // begin
    //     NewTransferLine."Qty. to Receive" := NewTransferLine.Quantity;
    //     NewTransferLine."Qty. to Receive (Base)" := NewTransferLine."Qty. to Receive";
    // end;
}