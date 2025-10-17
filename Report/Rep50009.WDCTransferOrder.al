report 50009 "WDC Transfer Order"
{
    ApplicationArea = All;
    Caption = 'Ordre de transfert';
    RDLCLayout = './.vscode/src/Report/RDLC/Transfer Order.rdl';
    dataset
    {
        dataitem("TransferReceiptHeader"; "Transfer Receipt Header")
        {
            column(No_; "No.")
            {
            }
            column(Transfer_from_Code; "Transfer-from Code")
            {
            }
            column(Transfer_to_Code; "Transfer-to Code")
            {
            }
            column(Shipment_Date; "Shipment Date")
            {

            }
            column(Receipt_Date; "Receipt Date")
            {

            }
            column(Trunk_Code; "Trunk Code")
            {
            }
            column(CarrierCode; "Carrier Code")
            {
            }
            column(CompanyCity; companyinfo.City)
            {
            }
            column(LegalForm; companyinfo."Legal Form")
            {
            }
            column(CompanyName; CompanyInfo."Name")
            {
            }
            column(CompanyPostCod; companyinfo."Post Code")
            {
            }
            column(CompanyAdress; companyinfo.Address)
            {
            }
            column(CompanyAdress2; companyinfo."Address 2")
            {
            }

            column(CompanyTVAINTRA; companyinfo."VAT Registration No.")
            {
            }
            column(CompanySIRET; companyinfo."Registration No.")
            {
            }
            column(CompanyRegister; companyinfo."Trade Register")
            {
            }
            column(companyinfo_Capital; companyinfo."Stock Capital")
            {
            }
            column(CompanyHomePage; CompanyInfo."Home Page")
            {
            }
            column(CompanyEMail; CompanyInfo."E-Mail")
            {
            }
            column(CompanyPicture; CompanyInfo.Picture)
            {
            }
            column(CompanyPhoneNo; CompanyInfo."Phone No.")
            {
            }
            column(CompanyGiroNo; CompanyInfo."Giro No.")
            {
            }
            column(CompanyBankName; CompanyInfo."Bank Name")
            {
            }
            column(CompanyBankBranchNo; CompanyInfo."Bank Branch No.")
            {
            }
            column(CompanyBankBranchNo_Lbl; CompanyInfo.FieldCaption("Bank Branch No."))
            {
            }
            column(CompanyBankAccountNo; CompanyInfo."Bank Account No.")
            {
            }
            column(CompanyIBAN; CompanyInfo.IBAN)
            {
            }
            column(CompanyIBAN_Lbl; CompanyInfo.FieldCaption(IBAN))
            {
            }
            column(CompanySWIFT; CompanyInfo."SWIFT Code")
            {
            }
            column(CompanySWIFT_Lbl; CompanyInfo.FieldCaption("SWIFT Code"))
            {
            }
            column(DriverName; ShippingAgent.Name)
            {

            }
            column(DriverCIN; ShippingAgent.CIN)
            {

            }
            column(Immatriculation; Truck.Registration)
            {

            }
            column(DateImp; DateImp)
            {

            }

            dataitem("Transfer Receipt Line"; "Transfer Receipt Line")
            {
                DataItemLink = "document No." = field("No.");

                column(BarCode; BarCode)
                {

                }
                column(Description; Description)
                {
                }
                column(InTransitCodeLine; "In-Transit Code")
                {
                }
                column(ItemCategoryCode; "Item Category Code")
                {
                }
                column(ItemNo; "Item No.")
                {
                }
                column(Quantity; Quantity)
                {
                }
                column(ShippingAgentCodeLine; "Shipping Agent Code")
                {
                }
                column(ShippingAgentServiceCode; "Shipping Agent Service Code")
                {
                }
                column(TransferOrderNoLine; "Transfer Order No.")
                {
                }
                trigger OnAfterGetRecord()
                var

                begin
                    if Truck.Get(TransferReceiptHeader."Trunk Code") then;
                    ShippingAgent.Get(TransferReceiptHeader."Carrier Code");
                    DateImp := WorkDate();
                end;
            }

        }

    }

    trigger OnInitReport()
    begin
        CompanyInfo.Get();
        CompanyInfo.CalcFields(Picture);


    end;

    var
        companyinfo: record "Company Information";
        ShippingAgent: Record "Shipping Agent";
        Truck: Record "WDC Truck";
        DateImp: Date;
}