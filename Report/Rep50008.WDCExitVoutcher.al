report 50008 "WDC Exit Voutcher"
{
    ApplicationArea = All;
    CaptionML = ENG = 'Exit Voutcher', FRA = 'Bon de sortie';
    RDLCLayout = './.vscode/src/Report/RDLC/ExitVoutcher.rdl';
    dataset
    {
        dataitem(TransferShipmentHeader; "Transfer Shipment Header")
        {
            column(CarrierCode; "Carrier Code")
            {
            }
            column(No; "No.")
            {
            }
            column(ReceiptDate; "Receipt Date")
            {
            }
            column(ShipmentDate; "Shipment Date")
            {
            }
            column(PostingDate; "Posting Date")
            {
            }
            column(ShipmentMethodCode; "Shipment Method Code")
            {
            }
            column(ShippingAgentCode; "Shipping Agent Code")
            {
            }
            column(TransferfromCode; "Transfer-from Code")
            {
            }
            column(TransfertoCode; "Transfer-to Code")
            {
            }
            column(TransferfromName; "Transfer-from Name")
            {
            }
            column(TrunkCode; "Truck code")
            {
            }
            column(InTransitCode; "In-Transit Code")
            {
            }
            column(TransferOrderNo; "Transfer Order No.")
            {
            }
            column(TransferOrderDate; "Transfer Order Date")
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


            dataitem(TransferShipmentLine; "Transfer Shipment Line")
            {
                DataItemLink = "document No." = field("No.");

                column(BarCode; BarCode)
                {

                }
                column(Description; Description)
                {
                }
                column(Description2; "Description 2")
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
                column(ShipmentDateLine; "Shipment Date")
                {
                }
                column(ShippingAgentCodeLine; "Shipping Agent Code")
                {
                }
                column(ShippingAgentServiceCode; "Shipping Agent Service Code")
                {
                }
                column(ShippingTime; "Shipping Time")
                {
                }
                column(TransOrderLineNo; "Trans. Order Line No.")
                {
                }
                column(TransferOrderNoLine; "Transfer Order No.")
                {
                }

                trigger OnAfterGetRecord()
                var

                begin
                    if Truck.Get(TransferShipmentHeader."Truck Code") then;
                    ShippingAgent.Get(TransferShipmentHeader."Carrier Code");
                    DateImp := WorkDate();
                end;

            }
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                group(GroupName)
                {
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
