report 50004 "WDC Day of Sales"
{
    Caption = 'Day of Sales';
    ProcessingOnly = true;

    dataset
    {
        dataitem(Item; Item)
        {
            RequestFilterFields = "No.";
            trigger OnAfterGetRecord()
            var
                myInt: Integer;
                lItemLedgerEntry: Record "Item Ledger Entry";
                lStartInventory: Decimal;
                lEndInventory: Decimal;
                lSartDate: Date;
                lEndDate: date;
                lSalesQty: Decimal;
                MVJ: Decimal;
                NbOfDays: Integer;
                lDOS: Integer;
                lQtyToOrder: Decimal;
                lItem2: Record Item;
                p: page 157;
                v: page 6530;
            begin
                lSartDate := SartDate;
                lStartInventory := 0;
                lItemLedgerEntry.Reset();
                lItemLedgerEntry.SetRange("Item No.", Item."No.");
                lItemLedgerEntry.SetFilter("Posting Date", '<%1', lSartDate);
                if lItemLedgerEntry.CalcSums(Quantity) then
                    lStartInventory := lItemLedgerEntry.Quantity;
                if lStartInventory = 0 then begin
                    lItemLedgerEntry.Reset();
                    lItemLedgerEntry.SetRange("Item No.", Item."No.");
                    lItemLedgerEntry.SetRange(lItemLedgerEntry."Entry Type", lItemLedgerEntry."Entry Type"::Purchase);
                    if lItemLedgerEntry.FindFirst() then begin
                        lSartDate := lItemLedgerEntry."Posting Date";
                        lStartInventory := lItemLedgerEntry.Quantity;
                    end;
                end;
                lEndDate := EndDate;
                lEndInventory := 0;
                lItemLedgerEntry.Reset();
                lItemLedgerEntry.SetRange("Item No.", Item."No.");
                lItemLedgerEntry.SetFilter("Posting Date", '<=%1', lEndDate);
                if lItemLedgerEntry.CalcSums(Quantity) then
                    lEndInventory := lItemLedgerEntry.Quantity;
                if lEndInventory = 0 then begin
                    lItemLedgerEntry.Reset();
                    lItemLedgerEntry.SetRange("Item No.", Item."No.");
                    lItemLedgerEntry.SetRange(lItemLedgerEntry."Entry Type", lItemLedgerEntry."Entry Type"::Sale);
                    if lItemLedgerEntry.FindLast() then begin
                        lEndDate := CalcDate('-1D', lItemLedgerEntry."Posting Date");
                        lItemLedgerEntry.Reset();
                        lItemLedgerEntry.SetRange("Item No.", Item."No.");
                        lItemLedgerEntry.SetFilter("Posting Date", '<=%1', lEndDate);
                        if lItemLedgerEntry.CalcSums(Quantity) then
                            lEndInventory := lItemLedgerEntry.Quantity;
                    end;
                end;
                lItemLedgerEntry.Reset();
                lItemLedgerEntry.SetRange("Item No.", Item."No.");
                lItemLedgerEntry.SetRange(lItemLedgerEntry."Entry Type", lItemLedgerEntry."Entry Type"::Sale);
                if lItemLedgerEntry.CalcSums(Quantity) then
                    lSalesQty := lItemLedgerEntry.Quantity;
                NbOfDays := lEndDate - lSartDate;
                MVJ := lSalesQty / NbOfDays;
                lDOS := Round((lEndInventory / MVJ), 1, '=');
                lQtyToOrder := 0;
                Item."Start Period Date" := lSartDate;
                Item."End Period Date" := lEndDate;
                Item.Dos := lDOS;
                item."Qté à commander" := lQtyToOrder;
                Item.Modify();
            end;

            trigger OnPostDataItem()
            begin
                Message('Le calcule du DOS est terminé')
            end;

        }


    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group("Période")
                {
                    field(SartDate; SartDate)
                    {
                        Caption = 'Date début';
                    }
                    field(EndDate; EndDate)
                    {
                        Caption = 'Date fin';
                    }
                }
            }
        }
        actions
        {
            area(Processing)
            {
            }
        }

    }
    var
        SartDate: Date;
        EndDate: Date;

}
