report 50002 "WDC Posted Sales Invoice"
{
    RDLCLayout = './.vscode/src/Report/RDLC/SalesInvoice.rdl';

    CaptionML = ENU = 'Sales Invoice', FRA = 'Facture vente';
    Description = 'WDC01';
    DefaultLayout = RDLC;
    EnableHyperlinks = true;
    Permissions = TableData "Sales Shipment Buffer" = rimd;
    PreviewMode = PrintLayout;
    WordMergeDataItem = Header;

    dataset
    {
        dataitem(Header; "Sales Invoice Header")
        {
            DataItemTableView = SORTING("No.");
            RequestFilterFields = "No.", "Sell-to Customer No.", "No. Printed";
            RequestFilterHeading = 'Posted Sales Invoice';

            column(DocumentExt; Header."External Document No.")
            {
            }
            column(Stamp_Amount; "Stamp Amount")
            {
            }
            column(TotalRemiseFacture; Header."Invoice Discount Amount")
            {
            }

            column(CompanyCity; companyinfo.City)
            {
            }
            column(LegalForm; companyinfo."Legal Form")
            {
            }
            column(NoDevis; Header."Quote No.")
            {
            }

            column(Groupe; Groupe)
            {
            }
            column(CompanyName; CompanyInfo."Name")
            {
            }
            column(FaxNo; FaxNo)
            {
            }
            column(PhoneNo; PhoneNo)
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
            column(CompanyCountry; CompanyInfoCountry.Name)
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
            column(IDPrelevement; "Direct Debit Mandate ID")
            {
            }
            column(BDMRInvoiceNo; BDMRInvoiceNo)
            {
            }
            column(Posting_Date; "Posting Date")
            {
            }
            column(TVA_Intra; Cust."VAT Registration No.")
            {
            }
            column(CodeTaxes; CodeTaxes)
            {

            }
            column(CompanyAddress1; CompanyAddr[1])
            {
            }
            column(CompanyAddress2; CompanyAddr[2])
            {
            }
            column(CompanyAddress3; CompanyAddr[3])
            {
            }
            column(CompanyAddress4; CompanyAddr[4])
            {
            }
            column(CompanyAddress5; CompanyAddr[5])
            {
            }
            column(CompanyAddress6; CompanyAddr[6])
            {
            }
            column(CompanyAddress7; CompanyAddr[7])
            {
            }
            column(CompanyAddress8; CompanyAddr[8])
            {
            }
            column(CompanyHomePage; CompanyInfo."Home Page")
            {
            }
            column(CompanyEMail; CompanyInfo."E-Mail")
            {
            }
            column(BDMRCompanyPicture; CompanyInfo.Picture)
            {
            }
            column(CompanyPicture; CompanyInfo.Picture)
            {
            }
            column(CompanyPhoneNo; CompanyInfo."Phone No.")
            {
            }
            column(CompanyPhoneNo_Lbl; CompanyInfoPhoneNoLbl)
            {
            }
            column(CompanyGiroNo; CompanyInfo."Giro No.")
            {
            }
            column(CompanyGiroNo_Lbl; CompanyInfoGiroNoLbl)
            {
            }
            column(CompanyBankName; CompanyInfo."Bank Name")
            {
            }
            column(CompanyBankName_Lbl; CompanyInfoBankNameLbl)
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
            column(CompanyBankAccountNo_Lbl; CompanyInfoBankAccNoLbl)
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
            column(CompanyLogoPosition; CompanyLogoPosition)
            {
            }
            column(CompanyRegistrationNumber; CompanyInfo.GetRegistrationNumber)
            {
            }
            column(CompanyRegistrationNumber_Lbl; CompanyInfo.GetRegistrationNumberLbl)
            {
            }
            column(CompanyVATRegNo; CompanyInfo.GetVATRegistrationNumber)
            {
            }
            column(CompanyVATRegNo_Lbl; CompanyInfo.GetVATRegistrationNumberLbl)
            {
            }
            column(CompanyVATRegistrationNo; CompanyInfo.GetVATRegistrationNumber)
            {
            }
            column(CompanyVATRegistrationNo_Lbl; CompanyInfo.GetVATRegistrationNumberLbl)
            {
            }
            column(CompanyLegalStatement; GetLegalStatement)
            {
            }
            column(DisplayAdditionalFeeNote; DisplayAdditionalFeeNote)
            {
            }
            column(CustomerAddress1; Cust.Name)
            {
            }
            column(CustomerAddress2; Cust.Address)
            {
            }

            column(CustomerAddress3; Cust.Address)
            {
            }
            column(CustomerAddress4; Cust.Address)
            {
            }
            column(CustomerAddress5; header."Bill-to Post Code" + ' ' + header."Bill-to City")
            {
            }

            column(CustomerAddress6; BillTocountry.Name)
            {
            }
            column(CustomerAddress7; '')
            {
            }
            column(CustomerAddress8; '')
            {
            }
            column(ShiptoCountryRegion; "Ship-to Country/Region Code")
            {
            }

            column(CustomerPostalBarCode; FormatAddr.PostalBarCode(1))
            {
            }
            column(YourReference; "Your Reference")
            {
            }
            column(YourReference_Lbl; FieldCaption("Your Reference"))
            {
            }
            column(ShipmentMethodDescription; ShipmentMethod.Description)
            {
            }
            column(ShipmentMethodDescription_Lbl; ShptMethodDescLbl)
            {
            }
            column(ShipmentDate; Format("Shipment Date", 0, 4))
            {
            }
            column(ShipmentDate_Lbl; FieldCaption("Shipment Date"))
            {
            }
            column(Shipment_Lbl; ShipmentLbl)
            {
            }
            column(ShowShippingAddress; ShowShippingAddr)
            {
            }
            column(ShipToAddress_Lbl; ShiptoAddrLbl)
            {
            }
            column(ShipToAddress1; ShipToAddr[1])
            {
            }
            column(ShipToAddress2; ShipToAddr[2])
            {
            }
            column(ShipToAddress3; ShipToAddr[3])
            {
            }
            column(ShipToAddress4; ShipToAddr[4])
            {
            }
            column(ShipToAddress5; ShipToAddr[5])
            {
            }
            column(ShipToAddress6; ShipToAddr[6])
            {
            }
            column(ShipToAddress7; ShipToAddr[7])
            {
            }
            column(ShipToAddress8; ShipToAddr[8])
            {
            }
            column(SellToContactPhoneNoLbl; SellToContactPhoneNoLbl)
            {
            }
            column(SellToContactMobilePhoneNoLbl; SellToContactMobilePhoneNoLbl)
            {
            }
            column(SellToContactEmailLbl; SellToContactEmailLbl)
            {
            }
            column(BillToContactPhoneNoLbl; BillToContactPhoneNoLbl)
            {
            }
            column(BillToContactMobilePhoneNoLbl; BillToContactMobilePhoneNoLbl)
            {
            }
            column(BillToContactEmailLbl; BillToContactEmailLbl)
            {
            }
            column(SellToContactPhoneNo; SellToContact."Phone No.")
            {
            }
            column(SellToContactMobilePhoneNo; SellToContact."Mobile Phone No.")
            {
            }
            column(SellToContactEmail; SellToContact."E-Mail")
            {
            }
            column(BillToContactPhoneNo; BillToContact."Phone No.")
            {
            }
            column(BillToContactMobilePhoneNo; BillToContact."Mobile Phone No.")
            {
            }
            column(BillToContactEmail; BillToContact."E-Mail")
            {
            }
            column(BilltoCustumerNo; "Bill-to Customer No.")
            {
            }
            column(BilltoCustomerNo_Lbl; FieldCaption("Bill-to Customer No."))
            {
            }
            column(DocumentDate; Format("Document Date", 0, 4))
            {
            }
            column(DocumentDate_Lbl; FieldCaption("Document Date"))
            {
            }
            column(DueDate; Format("Due Date", 0, 4))
            {
            }
            column(DueDate_Lbl; FieldCaption("Due Date"))
            {
            }
            column(DocumentNo; "No.")
            {
            }
            column(DocumentNo_Lbl; InvNoLbl)
            {
            }

            column(PricesIncludingVAT; "Prices Including VAT")
            {
            }
            column(PricesIncludingVAT_Lbl; FieldCaption("Prices Including VAT"))
            {
            }
            column(PricesIncludingVATYesNo; Format("Prices Including VAT"))
            {
            }
            column(SalesPerson_Lbl; SalespersonLbl)
            {
            }
            column(SalesPersonBlank_Lbl; SalesPersonText)
            {
            }
            column(SalesPersonName; SalespersonPurchaser.Name)
            {
            }
            column(SelltoCustomerNo; "Sell-to Customer No.")
            {
            }
            column(SelltoCustomerNo_Lbl; FieldCaption("Sell-to Customer No."))
            {
            }
            column(VATRegistrationNo; GetCustomerVATRegistrationNumber)
            {
            }
            column(VATRegistrationNo_Lbl; GetCustomerVATRegistrationNumberLbl)
            {
            }
            column(GlobalLocationNumber; GetCustomerGlobalLocationNumber)
            {
            }
            column(GlobalLocationNumber_Lbl; GetCustomerGlobalLocationNumberLbl)
            {
            }
            column(SellToFaxNo; GetSellToCustomerFaxNo)
            {
            }
            column(SellToPhoneNo; "Sell-to Phone No.")
            {
            }
            column(From_Lbl; FromLbl)
            {
            }
            column(BilledTo_Lbl; BilledToLbl)
            {
            }
            column(ChecksPayable_Lbl; ChecksPayableText)
            {
            }

            column(LegalEntityType; Cust.GetLegalEntityType)
            {
            }
            column(LegalEntityType_Lbl; Cust.GetLegalEntityTypeLbl)
            {
            }
            column(Copy_Lbl; CopyLbl)
            {
            }
            column(EMail_Header_Lbl; EMailLbl)
            {
            }
            column(HomePage_Header_Lbl; HomePageLbl)
            {
            }
            column(InvoiceDiscountBaseAmount_Lbl; InvDiscBaseAmtLbl)
            {
            }
            column(InvoiceDiscountAmount_Lbl; InvDiscountAmtLbl)
            {
            }
            column(LineAmountAfterInvoiceDiscount_Lbl; LineAmtAfterInvDiscLbl)
            {
            }
            column(LocalCurrency_Lbl; LocalCurrencyLbl)
            {
            }
            column(ExchangeRateAsText; ExchangeRateText)
            {
            }
            column(Page_Lbl; PageLbl)
            {
            }
            column(SalesInvoiceLineDiscount_Lbl; SalesInvLineDiscLbl)
            {
            }
            column(Questions_Lbl; QuestionsLbl)
            {
            }
            column(Contact_Lbl; CompanyInfo.GetContactUsText)
            {
            }
            column(YourDocumentTitle_Lbl; YourSalesInvoiceLbl)
            {
            }
            column(Thanks_Lbl; ThanksLbl)
            {
            }
            column(ShowWorkDescription; ShowWorkDescription)
            {
            }
            column(RemainingAmount; RemainingAmount)
            {
            }
            column(RemainingAmountText; RemainingAmountTxt)
            {
            }
            column(Subtotal_Lbl; SubtotalLbl)
            {
            }
            column(Total_Lbl; TotalLbl)
            {
            }
            column(VATAmount_Lbl; VATAmtLbl)
            {
            }
            column(VATBase_Lbl; VATBaseLbl)
            {
            }
            column(VATAmountSpecification_Lbl; VATAmtSpecificationLbl)
            {
            }
            column(VATClauses_Lbl; VATClausesLbl)
            {
            }
            column(VATIdentifier_Lbl; VATIdentifierLbl)
            {
            }
            column(VATPercentage_Lbl; VATPercentageLbl)
            {
            }
            column(VATClause_Lbl; VATClause.TableCaption)
            {
            }
            column(PackageTrackingNo; "Package Tracking No.")
            {
            }
            column(PackageTrackingNo_Lbl; FieldCaption("Package Tracking No."))
            {
            }
            column(ShippingAgentCode; "Shipping Agent Code")
            {
            }
            column(ShippingAgentCode_Lbl; FieldCaption("Shipping Agent Code"))
            {
            }
            column(ExternalDocumentNo; "External Document No.")
            {
            }
            column(ExternalDocumentNo_Lbl; FieldCaption("External Document No."))
            {
            }
            Column(ShipToName; "Ship-to Name")
            {
            }
            column(ShipToAddress; "Ship-to Address")
            {

            }
            column(ShipToAddress_2; "Ship-to Address 2")
            {

            }
            column(ShipToCode; "Ship-to Post Code")
            {

            }
            column(ShipToCity; "Ship-to City")
            {

            }
            column(ShipToContact; "Ship-to Contact")
            {

            }
            column(ShipToCountry; ShipToCountry.Name)
            {

            }
            column(BillToCountry; BillToCountry.Name)
            {

            }

            column(BillToName; "Bill-to Name")
            {

            }
            column(BillToAddress; "Bill-to Address")
            {

            }
            column(BillToPostCode; "Bill-to Post Code")
            {

            }
            column(BillToCity; "Bill-to City")
            {

            }
            column(BillToContact; "Bill-to Contact")
            {
            }
            column(SelltoCustomerName; "Sell-to Customer Name")
            {
            }
            column(SelltoAddress; "Sell-to Address")
            {
            }
            column(SelltoContact; "Sell-to Contact")
            {
            }
            column(SelltoPostCode; "Sell-to Post Code")
            {
            }
            column(SelltoCity; "Sell-to City")
            {
            }
            column(SelltoCounty; "Sell-to County")
            { }



            column(ShipmentMethodCode; "Shipment Method Code")
            {
            }
            // column(PaymentTermsCode; "Payment Terms Code")
            // {
            // }
            column(Phonelbl; Phonelbl)
            {
            }
            column(Faxlbl; Faxlbl)
            {
            }
            column(Websitelbl; Websitelbl)
            {
            }
            column(Nolbl; Nolbl)
            {
            }
            column(Accountlbl; Accountlbl)
            {
            }
            column(Titlelbl; Titlelbl)
            {
            }
            column(Referencelbl; Referencelbl)
            {
            }
            column(Deliveredtolbl; Deliveredtolbl)
            {
            }
            column(Designationlbl; Designationlbl)
            {
            }
            column(Qty_lbl; Qty_lbl)
            {
            }
            column(Codelbl; Codelbl)
            {
            }
            column(UnitPricelbl; UnitPricelbl)
            {
            }
            column(TotalPricelbl; TotalPricelbl)
            {
            }
            column(Paylbl; Paylbl)
            {
            }
            column(DueDatelbl; DueDatelbl)
            {
            }
            column(VATNolbl; VATNolbl)
            {
            }
            column(Incotermlbl; Incotermlbl)
            {
            }
            column(DelivaryPlacelbl; DelivaryPlacelbl)
            {
            }
            column(VATBaselbl; VATBaselbl)
            {
            }
            column(VATRatelbl; VATRatelbl)
            {
            }
            column(VATAmountlbl; VATAmountlbl)
            {
            }
            column(TotalVATlbl; TotalVATlbl)
            {
            }
            column(HTamountlbl; HTamountlbl)
            {
            }
            column(Discountlbl; Discountlbl)
            {
            }
            column(Installmentlbl; Installmentlbl)
            {
            }
            column(RemaintopayEURlbl; RemaintopayEURlbl)
            {
            }
            column(SellToNo; SellToContact."No.")
            {
            }
            column(CustLang; CustLang)
            {
            }
            column(GeneralConditions; GeneralConditions)
            {
            }
            column(PaymentType; PaymentType)
            {
            }
            column(Amount; Amount)
            {
            }
            column(PieceNo; PieceNo)
            {
            }
            column(DueDatepayment; DueDate)
            {
            }
            column(CustomerName; CustomerName)
            {
            }
            column(Banque; Banque)
            {
            }

            dataitem(Line; "Sales Invoice Line")
            {
                DataItemLink = "Document No." = FIELD("No.");
                DataItemLinkReference = Header;
                DataItemTableView = SORTING("Document No.", "Line No.");
                column(BLDate; BLDate)
                {
                }
                column(LetterAmount; LetterAmount)
                {

                }
                column(LineOrderNo; "Order No.")
                {
                }
                column(PN; PN)
                {
                }
                column(NumeroLigne; NumeroDescription)
                {
                }
                column(HScode; HS)
                {
                }
                column(CountryOfOrigin; OriginCountry)
                {
                }
                column(TotalRemise; TotalRemise)
                {
                }
                column(TvaNotNull; TvaNotNull)
                {
                }
                column(LineNo_Line; "Line No.")
                {
                }
                column(LineAmount; Line."Line Amount")
                {
                }
                column(AmountExcludingVAT_Line; Amount)
                {
                    AutoFormatExpression = GetCurrencyCode();
                    AutoFormatType = 1;
                }
                column(AmountExcludingVAT_Line_Lbl; FieldCaption(Amount))
                {
                }
                column(AmountIncludingVAT_Line; "Amount Including VAT")
                {
                    AutoFormatExpression = GetCurrencyCode();
                    AutoFormatType = 1;
                }
                column(AmountIncludingVAT_Line_Lbl; FieldCaption("Amount Including VAT"))
                {
                    AutoFormatExpression = GetCurrencyCode();
                    AutoFormatType = 1;
                }
                column(Description_Line; Description)
                {
                }
                column(Description_Line2; "Description 2")
                {
                }
                column(DescriptionText; DescriptionText)
                {
                }
                column(Description_Line_Lbl; FieldCaption(Description))
                {
                }
                column(LineDiscountPercent_Line; "Line Discount %")
                {
                }
                column(LineDiscountPercentText_Line; LineDiscountPctText)
                {
                }
                column(LineAmount_Line; FormattedLineAmount)
                {
                    AutoFormatExpression = GetCurrencyCode();
                    AutoFormatType = 1;
                }
                column(LineAmount_Line_Lbl; FieldCaption("Line Amount"))
                {
                }
                column(ItemNo_Line; "No.")
                {
                }
                column(ItemNo_Line_Lbl; FieldCaption("No."))
                {
                }

                column(ItemReferenceNo_Line; "Item Reference No.")
                {
                }
                column(ItemReferenceNo_Line_Lbl; FieldCaption("Item Reference No."))
                {
                }
                column(ShipmentDate_Line; Format("Shipment Date"))
                {
                }
                column(ShipmentDate_Line_Lbl; PostedShipmentDateLbl)
                {
                }
                column(Quantity_Line; FormattedQuantity)
                {
                }
                column(Quantity_Line_Lbl; FieldCaption(Quantity))
                {
                }
                column(Type_Line; Format(Type))
                {
                }
                column(UnitPrice; FormattedUnitPrice)
                {
                    AutoFormatExpression = GetCurrencyCode();
                    AutoFormatType = 2;
                }
                column(UnitPrice_Lbl; FieldCaption("Unit Price"))
                {
                }
                column(UnitOfMeasure; "Unit of Measure")
                {
                }
                column(UnitOfMeasure_Lbl; FieldCaption("Unit of Measure"))
                {
                }
                column(VATIdentifier_Line; "VAT Identifier")
                {
                }
                column(VATIdentifier_Line_Lbl; FieldCaption("VAT Identifier"))
                {
                }
                column(VATPct_Line; FormattedVATPct)
                {
                }
                column(VATPct_Line_Lbl; FieldCaption("VAT %"))
                {
                }
                column(TransHeaderAmount; TransHeaderAmount)
                {
                    AutoFormatExpression = Header."Currency Code";
                    AutoFormatType = 1;
                }
                column(JobTaskNo_Lbl; JobTaskNoLbl)
                {
                }
                column(JobTaskNo; JobTaskNo)
                {
                }
                column(JobTaskDescription; JobTaskDescription)
                {
                }
                column(JobTaskDesc_Lbl; JobTaskDescLbl)
                {
                }
                column(JobNo_Lbl; JobNoLbl)
                {
                }
                column(JobNo; JobNo)
                {
                }
                column(Unit_Lbl; UnitLbl)
                {
                }
                column(Price_Lbl; PriceLbl)
                {
                }
                column(PricePer_Lbl; PricePerLbl)
                {
                }
                column(Quantity; Quantity)
                {
                }
                column(No_; "No.")
                {
                }
                column(VATAmountLCY; VATAmountLCY)
                {

                }
                column(Line_Discount__; "Line Discount %")
                {

                }
                column(Amount_Including_VAT; "Amount Including VAT")
                {

                }
                column(Unit_Price; "Unit Price")
                {

                }
                column(VAT__; "VAT %")
                {

                }

                trigger OnAfterGetRecord()
                var
                    lItem: record Item;
                    CrLf: Text[2];
                    Int: Decimal;
                    Int2: Decimal;
                begin
                    CrLf[1] := 13;
                    CrLf[2] := 10;
                    Clear(Int);
                    Clear(Int2);
                    Clear(PN);
                    Clear(HS);
                    Clear(OriginCountry);
                    // if (Line."Prepayment Line") and (Line.Type = Line.Type::"G/L Account") and (Quantity < 0) then begin
                    //     if (Header."Language Code" = 'FRA') or (Header."Language Code" = '') then
                    //         Description := 'Acompte'
                    //     else
                    //         Description := 'Prepayment';
                    // end;
                    if StrLen(Description) >= 80 then
                        Int += 1.6
                    else
                        Int += 0.8;

                    DescriptionText := Description; //+ "Description 2";

                    //if "Line Discount %" <> 0 then begin
                    //Int += 0.8;
                    // if (Header."Language Code" = 'FRA') or (Header."Language Code" = '') then
                    //     DescriptionText += CrLf + 'Remise de ' + format("Line Discount %") + '%'
                    // else
                    //     DescriptionText += CrLf + 'Discount of ' + format("Line Discount %") + '%';
                    // end;

                    Item.RESET;
                    IF Item.get("No.") THEN begin
                        // if Item."Tariff No." <> '' then begin
                        //     HS := Item."Tariff No.";
                        //     Int += 0.8;
                        //     DescriptionText += CrLf + 'HS Code : ' + HS;
                        // end;
                        // IF CountryOfOrigin.get(Item."Country/Region of Origin Code") THEN begin
                        //     if CountryOfOrigin.Name <> '' then begin
                        //         OriginCountry := CountryOfOrigin.Name;
                        //         Int += 0.8;
                        //         DescriptionText += CrLf + 'Country of origin : ' + OriginCountry;
                        //     end;
                        // end;
                    end;
                    if Int > Int2 then
                        NumeroDescription += ROUND(Int, 1, '=')
                    else
                        NumeroDescription += ROUND(Int2, 1, '=');
                    Groupe := ((NumeroDescription - 1) div 38) + 1;

                    NumeroDescription += 1;
                    Groupe := ((NumeroDescription - 1) div 38) + 1;

                    FormatDocument.SetSalesInvoiceLine(Line, FormattedQuantity, FormattedUnitPrice, FormattedVATPct, FormattedLineAmount);
                    if Type = Type::"G/L Account" then
                        "No." := '';
                    total := TotalAmountInclVAT + Header."Stamp Amount";
                    //WDC HATConvertAmounttoLetter."Montant en texte sans millimes"(LetterAmount, total);
                    if "Line Discount %" = 0 then
                        LineDiscountPctText := ''
                    else
                        LineDiscountPctText := StrSubstNo('%1%', -Round("Line Discount %", 0.1));

                    VATAmountLine.Init();
                    VATAmountLine."VAT Identifier" := "VAT Identifier";
                    VATAmountLine."VAT Calculation Type" := "VAT Calculation Type";
                    VATAmountLine."Tax Group Code" := "Tax Group Code";
                    VATAmountLine."VAT %" := "VAT %";
                    VATAmountLine."VAT Base" := Amount;
                    VATAmountLine."Amount Including VAT" := "Amount Including VAT";
                    VATAmountLine."Line Amount" := "Line Amount";
                    if "Allow Invoice Disc." then
                        VATAmountLine."Inv. Disc. Base Amount" := "Line Amount";
                    VATAmountLine."Invoice Discount Amount" := "Inv. Discount Amount";
                    VATAmountLine."VAT Clause Code" := "VAT Clause Code";
                    VATAmountLine.InsertLine();

                    TransHeaderAmount += PrevLineAmount;
                    PrevLineAmount := "Line Amount";
                    TotalSubTotal += "Line Amount";
                    TotalInvDiscAmount -= "Inv. Discount Amount";
                    TotalAmount += Amount;
                    TotalAmountVAT += "Amount Including VAT" - Amount;
                    TotalAmountInclVAT += "Amount Including VAT";
                    If TotalAmountVAT <> 0 then TvaNotNull := True;
                    if FirstLineHasBeenOutput then
                        Clear(DummyCompanyInfo.Picture);
                    FirstLineHasBeenOutput := true;

                    JobNo := "Job No.";
                    JobTaskNo := "Job Task No.";

                    if JobTaskNo <> '' then begin
                        JobTaskNoLbl := JobTaskNoLbl2;
                    end else begin
                        JobTaskDescription := '';
                        JobTaskNoLbl := '';
                    end;

                    if JobNo <> '' then
                        JobNoLbl := JobNoLbl2
                    else
                        JobNoLbl := '';


                end;

                trigger OnPreDataItem()
                begin
                    VATAmountLine.DeleteAll();
                    MoreLines := Find('+');
                    while MoreLines and (Description = '') and ("No." = '') and (Quantity = 0) and (Amount = 0) do
                        MoreLines := Next(-1) <> 0;
                    if not MoreLines then
                        CurrReport.Break();
                    SetRange("Line No.", 0, "Line No.");
                    TransHeaderAmount := 0;
                    PrevLineAmount := 0;
                    FirstLineHasBeenOutput := false;
                    DummyCompanyInfo.Picture := CompanyInfo.Picture;


                end;
            }
            dataitem(integer; integer)
            {
                DataItemTableView = SORTING(Number);

                Column(NumeroAjouter; NumeroDescription + Number)
                {

                }
                trigger OnAfterGetRecord()
                begin
                    Groupe := ((NumeroDescription - 1) div 38) + 1;
                end;

                trigger OnPreDataItem()

                begin
                    IF (NumeroDescription mod 38) < 26 THEN
                        SETRANGE(Number, 1, 26 - (NumeroDescription mod 38) mod 26)
                    ELSE
                        SETRANGE(Number, 1, 38 - NumeroDescription mod 38)

                end;
            }
            dataitem(VATAmountLine; "VAT Amount Line")
            {
                DataItemTableView = SORTING("VAT Identifier", "VAT Calculation Type", "Tax Group Code", "Use Tax", Positive);
                UseTemporary = true;
                column(InvoiceDiscountAmount_VATAmountLine; "Invoice Discount Amount")
                {
                    AutoFormatExpression = Header."Currency Code";
                    AutoFormatType = 1;
                }
                column(InvoiceDiscountAmount_VATAmountLine_Lbl; FieldCaption("Invoice Discount Amount"))
                {
                }
                column(InvoiceDiscountBaseAmount_VATAmountLine; "Inv. Disc. Base Amount")
                {
                    AutoFormatExpression = Header."Currency Code";
                    AutoFormatType = 1;
                }
                column(InvoiceDiscountBaseAmount_VATAmountLine_Lbl; FieldCaption("Inv. Disc. Base Amount"))
                {
                }
                column(LineAmount_VatAmountLine; "Line Amount")
                {
                    AutoFormatExpression = Header."Currency Code";
                    AutoFormatType = 1;
                }
                column(LineAmount_VatAmountLine_Lbl; FieldCaption("Line Amount"))
                {
                }
                column(VATAmount_VatAmountLine; "VAT Amount")
                {
                    AutoFormatExpression = Header."Currency Code";
                    AutoFormatType = 1;
                }
                column(VATAmount_VatAmountLine_Lbl; FieldCaption("VAT Amount"))
                {
                }
                column(VATAmountLCY_VATAmountLine; VATAmountLCY)
                {
                }
                column(VATAmountLCY_VATAmountLine_Lbl; VATAmountLCYLbl)
                {
                }
                column(VATBase_VatAmountLine; "VAT Base")
                {
                    AutoFormatExpression = Line.GetCurrencyCode();
                    AutoFormatType = 1;
                }
                column(VATBase_VatAmountLine_Lbl; FieldCaption("VAT Base"))
                {
                }
                column(VATBaseLCY_VATAmountLine; VATBaseLCY)
                {
                }
                column(VATBaseLCY_VATAmountLine_Lbl; VATBaseLCYLbl)
                {
                }
                column(VATIdentifier_VatAmountLine; "VAT Identifier")
                {
                }
                column(VATIdentifier_VatAmountLine_Lbl; FieldCaption("VAT Identifier"))
                {
                }
                column(VATPct_VatAmountLine; "VAT %")
                {
                    DecimalPlaces = 0 : 3;
                }
                column(VATPct_VatAmountLine_Lbl; FieldCaption("VAT %"))
                {
                }
                column(NoOfVATIdentifiers; Count)
                {
                }


                trigger OnAfterGetRecord()
                begin
                    VATBaseLCY :=
                      GetBaseLCY(
                        Header."Posting Date", Header."Currency Code",
                        Header."Currency Factor");
                    VATAmountLCY :=
                      GetAmountLCY(
                        Header."Posting Date", Header."Currency Code",
                        Header."Currency Factor");

                    TotalVATBaseLCY += VATBaseLCY;
                    TotalVATAmountLCY += VATAmountLCY;
                end;

                trigger OnPreDataItem()
                begin
                    Clear(VATBaseLCY);
                    Clear(VATAmountLCY);

                    TotalVATBaseLCY := 0;
                    TotalVATAmountLCY := 0;
                end;
            }
            dataitem(LineFee; "Integer")
            {
                DataItemTableView = SORTING(Number) ORDER(Ascending) WHERE(Number = FILTER(1 ..));
                column(LineFeeCaptionText; TempLineFeeNoteOnReportHist.ReportText)
                {
                }

                trigger OnAfterGetRecord()
                begin
                    if not DisplayAdditionalFeeNote then
                        CurrReport.Break();

                    if Number = 1 then begin
                        if not TempLineFeeNoteOnReportHist.FindSet then
                            CurrReport.Break
                    end else
                        if TempLineFeeNoteOnReportHist.Next() = 0 then
                            CurrReport.Break();
                end;
            }
            dataitem(LetterText; "Integer")
            {
                DataItemTableView = SORTING(Number) WHERE(Number = CONST(1));
                column(GreetingText; GreetingLbl)
                {
                }
                column(BodyText; BodyLbl)
                {
                }
                column(ClosingText; ClosingLbl)
                {
                }
                column(PmtDiscText; PmtDiscText)
                {
                }
            }
            dataitem(Totals; "Integer")
            {
                DataItemTableView = SORTING(Number) WHERE(Number = CONST(1));
                column(TotalNetAmount; Format(TotalAmount, 0, AutoFormat.ResolveAutoFormat("Auto Format"::AmountFormat, Header."Currency Code")))
                {
                }
                column(TotalVATBaseLCY; TotalVATBaseLCY)
                {
                }
                column(TotalAmountIncludingVAT; Format(TotalAmountInclVAT, 0, AutoFormat.ResolveAutoFormat("Auto Format"::AmountFormat, Header."Currency Code")))
                {
                }
                column(TotalVATAmount; Format(TotalAmountVAT, 0, AutoFormat.ResolveAutoFormat("Auto Format"::AmountFormat, Header."Currency Code")))
                {
                }
                column(TotalVATAmountLCY; TotalVATAmountLCY)
                {
                }
                column(TotalInvoiceDiscountAmount; Format(TotalInvDiscAmount, 0, AutoFormat.ResolveAutoFormat("Auto Format"::AmountFormat, Header."Currency Code")))
                {
                }
                column(TotalVATAmountText; VATAmountLine.VATAmountText)
                {
                }
                column(TotalExcludingVATText; TotalExclVATText)
                {
                }
                column(TotalIncludingVATText; TotalInclVATText)
                {
                }
                column(TotalSubTotal; Format(TotalSubTotal, 0, AutoFormat.ResolveAutoFormat("Auto Format"::AmountFormat, Header."Currency Code")))
                {
                }
                column(TotalSubTotalMinusInvoiceDiscount; Format(TotalSubTotal + TotalInvDiscAmount, 0, AutoFormat.ResolveAutoFormat("Auto Format"::AmountFormat, Header."Currency Code")))
                {
                }
                column(TotalText; TotalText)
                {
                }
                column(TotalAmountExclInclVAT; Format(TotalAmountExclInclVATValue, 0, AutoFormat.ResolveAutoFormat("Auto Format"::AmountFormat, Header."Currency Code")))
                {
                }
                column(TotalAmountExclInclVATText; TotalAmountExclInclVATTextValue)
                {
                }

                trigger OnPreDataItem()
                begin
                    if Header."Prices Including VAT" then begin
                        TotalAmountExclInclVATTextValue := TotalExclVATText;
                        TotalAmountExclInclVATValue := TotalAmount;
                    end else begin
                        TotalAmountExclInclVATTextValue := TotalInclVATText;
                        TotalAmountExclInclVATValue := TotalAmountInclVAT;
                    end;
                end;
            }
            trigger OnAfterGetRecord()
            var
                CurrencyExchangeRate: Record "Currency Exchange Rate";
            begin
                IF NOT CustSell.Get("Sell-to Customer No.") then
                    CustSell.Reset();
                CustLegerEntry.Reset();
                CustLegerEntry.SetRange("Customer No.", header."Sell-to Customer No.");
                CustLegerEntry.SetRange("Document Type", CustLegerEntry."Document Type"::Payment);
                if CustLegerEntry.FindSet() then
                    repeat
                        PaymentSlipHeader.Reset();
                        PaymentSlipHeader.SetRange("No.", CustLegerEntry."Document No.");
                        PaymentSlipHeader.SetFilter(Status, '<>%1', PaymentSlipHeader.Status::Open);
                        if PaymentSlipHeader.FindSet() then begin
                            PaymentTicket.Reset();
                            PaymentTicket.SetRange("Payment Slip No.", PaymentSlipHeader."No.");
                            //PaymentTicket.SetRange("Customer No.",);
                            if PaymentTicket.FindSet() then begin
                                PaymentType := PaymentTicket."Payment Type";
                                Amount := PaymentTicket.Amount;
                                PieceNo := PaymentTicket."Piece No.";
                                DueDate := PaymentTicket."Due Date";
                                CustomerName := PaymentTicket."Sell-to Customer No.";
                                Banque := PaymentTicket."Bank code";
                            end;
                        end;

                    until CustLegerEntry.next = 0;
                if ShipToCountry.Get(Header."Ship-to Country/Region Code") then;
                if BillToCountry2.Get(Header."Bill-to Country/Region Code") then;


                CurrReport.Language := Language.GetLanguageIdOrDefault("Language Code");
                if BillTocountry.Get(Header."Bill-to Country/Region Code") Then;
                CalcFields("Work Description");
                ShowWorkDescription := "Work Description".HasValue;
                CLEAR(TotalRemise);
                GsalesLine.SetRange("Document No.", "No.");
                if GsalesLine.FindSet then Begin
                    NbInvoiceLine := GsalesLine.Count;
                    TotPage := round(NbInvoiceLine / 23, 1, '>');
                    repeat
                        TotalRemise += GsalesLine."Line Discount Amount";
                    until GsalesLine.Next = 0;
                End;

                ChecksPayableText := StrSubstNo(ChecksPayableLbl, CompanyInfo.Name);

                if SellToContact.Get("Sell-to Contact No.") then;
                if BillToContact.Get("Bill-to Contact No.") then;
                // Cust.get("Bill-to Customer No.");
                Cust.get("sell-to Customer No.");
                // if not Cust.Get("Bill-to Customer No.") then
                //     Clear(Cust);
                if not Cust.Get("sell-to Customer No.") then
                    Clear(Cust);

                if "Currency Code" <> '' then begin
                    CurrencyExchangeRate.FindCurrency("Posting Date", "Currency Code", 1);
                    CalculatedExchRate :=
                      Round(1 / "Currency Factor" * CurrencyExchangeRate."Exchange Rate Amount", 0.000001);
                    ExchangeRateText := StrSubstNo(ExchangeRateTxt, CalculatedExchRate, CurrencyExchangeRate."Exchange Rate Amount");
                end;
                CalcFields("Amount Including VAT");

                if RemainingAmount = 0 then
                    RemainingAmountTxt := AlreadyPaidLbl
                else
                    if RemainingAmount <> "Amount Including VAT" then
                        RemainingAmountTxt := StrSubstNo(PartiallyPaidLbl, Format(RemainingAmount, 0, '<Precision,2><Standard Format,0>'))
                    else
                        RemainingAmountTxt := '';

                TotalSubTotal := 0;
                TotalInvDiscAmount := 0;
                TotalAmount := 0;
                TotalAmountVAT := 0;
                TotalAmountInclVAT := 0;

                MonthTxt := Format(DATE2DMY("Posting Date", 2));
                IF StrLen(MonthTxt) <> 2 then
                    MonthTxt := '0' + MonthTxt;
                BDMRInvoiceNo := Format(Header."Package Tracking No.") + CopyStr(Format(DATE2DMY("Posting Date", 3)), 3, 2) + MonthTxt + ' ' + "No.";

            end;

            trigger OnPreDataItem()
            begin
                FirstLineHasBeenOutput := false;
            end;
        }
    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(content)
            {
                group(Options)
                {
                    Visible = false;
                    Caption = 'Options';
                    field(LogInteraction; LogInteraction)
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Log Interaction';
                        Enabled = LogInteractionEnable;
                        ToolTip = 'Specifies that interactions with the contact are logged.';
                    }
                    field(DisplayAsmInformation; DisplayAssemblyInformation)
                    {
                        ApplicationArea = Assembly;
                        Caption = 'Show Assembly Components';
                        ToolTip = 'Specifies if you want the report to include information about components that were used in linked assembly orders that supplied the item(s) being sold. (Only possible for RDLC report layout.)';
                    }
                    field(DisplayShipmentInformation; DisplayShipmentInformation)
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Show Shipments';
                        ToolTip = 'Specifies that shipments are shown on the document.';
                    }
                    field(DisplayAdditionalFeeNote; DisplayAdditionalFeeNote)
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Show Additional Fee Note';
                        ToolTip = 'Specifies if you want notes about additional fees to be shown on the document.';
                    }
                }
            }
        }

        actions
        {
        }

        trigger OnInit()
        begin
            LogInteractionEnable := true;
        end;

        trigger OnOpenPage()
        begin
            LogInteractionEnable := LogInteraction;
        end;
    }

    labels
    {
    }

    trigger OnInitReport()
    begin
        GLSetup.Get();
        CompanyInfo.SetAutoCalcFields(Picture);
        Clear(PhoneNo);
        Clear(FaxNo);
        Clear(NumeroDescription);
        Clear(LineToAdd);
        Clear(NumeroWorkDescription);

        CompanyInfo.Get();
        PhoneNo := CompanyInfo."Phone No.";
        FaxNo := CompanyInfo."Fax No.";
        CompanyInfo.CalcFields(Picture);
        SalesSetup.Get();
        CompanyInfo.VerifyAndSetPaymentInfo;
        TvaNotNull := false;
        CompanyInfoCountry.get(CompanyInfo."Country/Region Code");
    end;


    trigger OnPreReport()
    begin
        if Header.GetFilters = '' then
            Error(NoFilterSetErr);
        CompanyLogoPosition := SalesSetup."Logo Position on Documents";
    end;

    var
        BillTocountry: Record "Country/Region";
        TvaNotNull: Boolean;
        NbInvoiceLine: Integer;
        TotPage: Integer;
        CustSell: Record Customer;//13/01/2025
        PaymentSlipHeader: record "WDC Payment Slip Header";//13/01/2025
        PaymentType: Enum "WDC Payment Type";//13/01/2025
        Amount: Decimal;//13/01/2025
        DueDate: Date;//13/01/2025
        PieceNo: Code[20];
        Banque: Text[50];//13/01/2025
        CustomerName: Code[20];//13/01/2025
        PaymentTicket: record "WDC Payments Ticket";//13/01/2025
        CustLegerEntry: Record "Cust. Ledger Entry";//13/01/2025
        MonthTxt: Text;
        BDMRInvoiceNo: Text;
        NumeroDescription: integer;
        LineToAdd: Integer;
        NumeroWorkDescription: integer;
        Groupe: Integer;
        TotalRemise: Decimal;
        GsalesLine: Record "Sales invoice line";
        PhoneNo: Text[30];
        FaxNo: Text[30];

        SalespersonLbl: Label 'Salesperson';
        CompanyInfoBankAccNoLbl: Label 'Account No.';
        CompanyInfoBankNameLbl: Label 'Bank';
        CompanyInfoGiroNoLbl: Label 'Giro No.';
        CompanyInfoPhoneNoLbl: Label 'Phone No.';
        CopyLbl: Label 'Copy';
        EMailLbl: Label 'Email';
        HomePageLbl: Label 'Home Page';
        InvDiscBaseAmtLbl: Label 'Invoice Discount Base Amount';
        InvDiscountAmtLbl: Label 'Invoice Discount';
        InvNoLbl: Label 'Invoice No.';
        LineAmtAfterInvDiscLbl: Label 'Payment Discount on VAT';
        LocalCurrencyLbl: Label 'Local Currency';
        PageLbl: Label 'Page';
        PostedShipmentDateLbl: Label 'Shipment Date';
        SalesInvLineDiscLbl: Label 'Discount %';
        YourSalesInvoiceLbl: Label 'Your Invoice';
        ShipmentLbl: Label 'Shipment';
        ShiptoAddrLbl: Label 'Ship-to Address';
        ShptMethodDescLbl: Label 'Shipment Method';
        SubtotalLbl: Label 'Subtotal';
        TotalLbl: Label 'Total';
        VATAmtSpecificationLbl: Label 'VAT Amount Specification';
        VATAmtLbl: Label 'VAT Amount';
        VATAmountLCYLbl: Label 'VAT Amount (LCY)';
        VATBaseLCYLbl: Label 'VAT Base (LCY)';
        VATClausesLbl: Label 'VAT Clause';
        VATIdentifierLbl: Label 'VAT Identifier';
        VATPercentageLbl: Label 'VAT %';
        SellToContactPhoneNoLbl: Label 'Sell-to Contact Phone No.';
        SellToContactMobilePhoneNoLbl: Label 'Sell-to Contact Mobile Phone No.';
        SellToContactEmailLbl: Label 'Sell-to Contact E-Mail';
        BillToContactPhoneNoLbl: Label 'Bill-to Contact Phone No.';
        BillToContactMobilePhoneNoLbl: Label 'Bill-to Contact Mobile Phone No.';
        BillToContactEmailLbl: Label 'Bill-to Contact E-Mail';
        GLSetup: Record "General Ledger Setup";
        ShipmentMethod: Record "Shipment Method";
        SalespersonPurchaser: Record "Salesperson/Purchaser";
        CompanyInfo: Record "Company Information";
        DummyCompanyInfo: Record "Company Information";
        SalesSetup: Record "Sales & Receivables Setup";
        Cust: Record Customer;
        VATClause: Record "VAT Clause";
        TempLineFeeNoteOnReportHist: Record "Line Fee Note on Report Hist." temporary;
        SellToContact: Record Contact;
        BillToContact: Record Contact;
        Language: Codeunit Language;
        FormatAddr: Codeunit "Format Address";
        FormatDocument: Codeunit "Format Document";
        AutoFormat: Codeunit "Auto Format";
        JobNo: Code[20];
        JobTaskNo: Code[20];
        ChecksPayableText: Text;
        ShipToAddr: array[8] of Text[100];
        CompanyAddr: array[8] of Text[100];
        SalesPersonText: Text[30];
        TotalText: Text[50];
        TotalExclVATText: Text[50];
        TotalInclVATText: Text[50];
        LineDiscountPctText: Text;
        PmtDiscText: Text;
        RemainingAmountTxt: Text;
        JobNoLbl: Text;
        JobTaskNoLbl: Text;
        FormattedVATPct: Text;
        FormattedUnitPrice: Text;
        FormattedQuantity: Text;
        FormattedLineAmount: Text;
        TotalAmountExclInclVATTextValue: Text;
        MoreLines: Boolean;
        ShowWorkDescription: Boolean;
        ShowShippingAddr: Boolean;
        LogInteraction: Boolean;
        TotalSubTotal: Decimal;
        TotalAmount: Decimal;
        TotalAmountInclVAT: Decimal;
        TotalAmountVAT: Decimal;
        TotalInvDiscAmount: Decimal;
        RemainingAmount: Decimal;
        TransHeaderAmount: Decimal;
        LogInteractionEnable: Boolean;
        DisplayAssemblyInformation: Boolean;
        DisplayShipmentInformation: Boolean;
        CompanyLogoPosition: Integer;
        FirstLineHasBeenOutput: Boolean;
        CalculatedExchRate: Decimal;
        ExchangeRateText: Text;
        ExchangeRateTxt: Label 'Exchange rate: %1/%2', Comment = '%1 and %2 are both amounts.';
        VATBaseLCY: Decimal;
        VATAmountLCY: Decimal;
        TotalVATBaseLCY: Decimal;
        TotalVATAmountLCY: Decimal;
        PrevLineAmount: Decimal;
        NoFilterSetErr: Label 'You must specify one or more filters to avoid accidently printing all documents.';
        TotalAmountExclInclVATValue: Decimal;
        DisplayAdditionalFeeNote: Boolean;
        GreetingLbl: Label 'Hello';
        ClosingLbl: Label 'Sincerely';
        PmtDiscTxt: Label 'If we receive the payment before %1, you are eligible for a %2% payment discount.', Comment = '%1 Discount Due Date %2 = value of Payment Discount % ';
        BodyLbl: Label 'Thank you for your business. Your invoice is attached to this message.';
        AlreadyPaidLbl: Label 'The invoice has been paid.';
        PartiallyPaidLbl: Label 'The invoice has been partially paid. The remaining amount is %1', Comment = '%1=an amount';
        FromLbl: Label 'From';
        BilledToLbl: Label 'Billed to';
        ChecksPayableLbl: Label 'Please make checks payable to %1', Comment = '%1 = company name';
        QuestionsLbl: Label 'Questions?';
        ThanksLbl: Label 'Thank You!';
        JobNoLbl2: Label 'Job No.';
        JobTaskNoLbl2: Label 'Job Task No.';
        JobTaskDescription: Text[100];
        JobTaskDescLbl: Label 'Job Task Description';
        UnitLbl: Label 'Unit';
        PriceLbl: Label 'Price';
        PricePerLbl: Label 'Price per';
        Phonelbl: text;
        Faxlbl: text;
        Websitelbl: text;
        Nolbl: text;
        Accountlbl: text;
        Titlelbl: text;
        Referencelbl: text;
        Deliveredtolbl: text;
        Designationlbl: text;
        Qty_lbl: text;
        UnitPricelbl: text;
        TotalPricelbl: text;
        Paylbl: text;
        DueDatelbl: text;
        VATNolbl: text;
        Incotermlbl: text;
        DelivaryPlacelbl: text;
        VATBaselbl: text;
        VATRatelbl: text;
        VATAmountlbl: text;
        TotalVATlbl: text;
        HTamountlbl: text;
        Discountlbl: text;
        ConvertAmounttoLetter: Codeunit "WDC Convert Amount to Letter";
        LetterAmount: text;
        total: Decimal;
        Installmentlbl: text;
        RemaintopayEURlbl: text;
        Codelbl: text;
        CodeTaxes: text;
        GeneralConditions: text;
        BLDate: Date;
        CustLang: Boolean;
        ShipToCountry: Record "Country/Region";
        BillToCountry2: Record "Country/Region";
        CompanyInfoCountry: Record "Country/Region";
        Item: Record Item;
        PN: text;
        HS: TEXT;
        DescriptionText: text;
        OriginCountry: text;
        CountryOfOrigin: Record "Country/Region";

}

