report 50007 "WDC Exit Voutcher vehicle"
{
    ApplicationArea = All;
    CaptionML = ENG = 'Exit Voutcher vehicle', FRA = 'Bon de sortie voiture';
    UsageCategory = ReportsAndAnalysis;
    RDLCLayout = './.vscode/src/Report/RDLC/ExitVoutchervehicle.rdlc';

    dataset
    {
        dataitem(Location; Location)
        {
            DataItemTableView = where("Car Store" = const(true));
            RequestFilterFields = code;
            column(ExitVoutcherNo; ExitVoutcherNo)
            {

            }
            column(LocationCode; Location.Code)
            {
            }
            column(CodeFilter; CodeFilter)
            {
            }
            column(CashierCode; CashierCode)
            {
            }
            column(Name; Name)
            {
            }
            column(StartingDate; StartingDate)
            {
            }
            column(Endingdate; Endingdate)
            {
            }
            column(CompanyName; CompanyInfo.Name)
            {
            }
            column(CompanyAdr; CompanyInfo.Address)
            {

            }
            column(CompanyCity; CompanyInfo.City)
            {

            }
            column(CompanyPostCode; CompanyInfo."Post Code")
            {

            }
            column(Companytel; CompanyInfo."Phone No.")
            {

            }
            column(CompanyPicture; CompanyInfo.Picture)
            {

            }
            column(CompanyTVAINTRA; companyinfo."VAT Registration No.")
            {
            }
            column(CIN; CIN)
            {

            }
            column(Immatriculation; Immatriculation)
            {

            }
            column(Vehicule_Type; "Vehicule Type")
            {

            }
            column(Vehicule_No_; "Vehicule No.")
            {

            }
            column(Driver_Name; "Driver Name")
            {

            }
            dataitem(Item; Item)
            {
                DataItemTableView = sorting("No.");
                column(No_; "No.")
                {
                }
                column(BarCode; BarCode)
                {
                }
                column(Description; Description)
                {
                }
                column(Item_Category_Code; "Item Category Code")
                {
                }
                //15/01/2025
                column(Inventory; Item2.Inventory)
                {
                }
                trigger OnAfterGetRecord()
                var
                    lSalespersonPurch: record "Salesperson/Purchaser";
                begin
                    Item2.Reset();
                    Item2.SetRange("No.", Item."No.");
                    Item2.SetFilter("Location Filter", Location.Code);
                    if Item2.FindSet() then begin
                        Item2.CalcFields(Inventory);
                    end;
                end;
            }
            trigger OnAfterGetRecord()
            begin
                ExitVoutcherNo := '';
                StartingDate := WorkDate();
                endingdate := CALCDATE('+5J', WorkDate);
                InventorySetup.GET;
                ExitVoutcherNo := NoSeriesManagement.GetNextNo(InventorySetup."Vehicule Exit Voutcher Nos.", 0D, TRUE);
                CompanyInfo.get;
                CompanyInfo.CalcFields(Picture);
            end;

        }
    }

    var
        ExitVoutcherNo: code[20];
        InventorySetup: Record "Inventory Setup";
        NoSeriesManagement: Codeunit 396;
        Item2: Record item;
        CodeFilter: Code[100];
        CompanyInfo: Record 79;
        CashierCode: code[50];
        StartingDate: date;
        Endingdate: Date;
}