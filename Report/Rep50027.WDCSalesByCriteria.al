report 50027 "WDC Sales By Criteria"
{
    ApplicationArea = All;
    CaptionML = ENU = 'WDC Sales By Criteria', FRA = 'Ventes par Critères';
    UsageCategory = ReportsAndAnalysis;
    RDLCLayout = './.vscode/src/Report/RDLC/SalesByCriteria.rdl';
    dataset
    {

        dataitem(SalesLine; "Sales Line")
        {
            DataItemTableView = sorting("Document No.", "Document Type") where(status = filter(Released),
                                                                                "Ticket Line Type" = filter("Cash Ticket"),
                                                                                "Document Type" = filter(Order),
                                                       "Location Code" = filter('<>*C*'));

            column(LocationName; LocationName)
            {

            }
            column(BarCode; BarCode)
            {

            }
            column(No_; "No.")
            {

            }
            column(Description; Description)
            {

            }
            column(Item_Category_Code; "Item Category Code")
            {

            }
            column(Quantity; Quantity)
            {
            }
            column(CA; "Unit Price Including VAT")
            {
            }
            column(Location_Code; "Location Code")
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

            dataitem(Item; Item)
            {
                DataItemLink = "No." = field("No.");

                column(Rayon; Rayon)
                { }
                column(Marque; Marque)
                { }
                column(SubCategorie; SubCategorie)
                { }

                trigger OnPreDataItem()
                begin

                    if ItemRayon <> '' then
                        Item.SetFilter(Rayon, ItemRayon);
                    if SousFamille <> '' then
                        Item.SetFilter(SubCategorie, SousFamille);
                    if Marque <> '' then
                        Item.SetFilter(Marque, Marque);
                end;

                trigger OnAfterGetRecord()
                begin
                    LocationName := '';
                    case SalesLine."Location Code" of
                        'VENTE SOU':
                            LocationName := 'Sousse';
                        'VENTE SFAX':
                            LocationName := 'Sfax';
                        'VENTE TUN':
                            LocationName := 'Tunis';
                        'VENTEGABES':
                            LocationName := 'Gabes';
                        'VENTENABEU':
                            LocationName := 'Nabeul';
                    end;
                end;
            }
            trigger OnPreDataItem()
            begin
                if Locationfilter <> Locationfilter::" " then
                    case Locationfilter of
                        Locationfilter::Sousse:
                            RealLocationfilter := 'VENTE SOU';
                        Locationfilter::Sfax:
                            RealLocationfilter := 'VENTE SFAX';
                        Locationfilter::Tunis:
                            RealLocationfilter := 'VENTE TUN';
                        Locationfilter::Gabes:
                            RealLocationfilter := 'VENTEGABES';
                        Locationfilter::Nabeul:
                            RealLocationfilter := 'VENTENABEU';
                    end;
                SalesLine.setfilter("Location Code", RealLocationfilter);
                if (StartDate <> 0D) and (EndingDate <> 0D) then
                    SalesLine.SetRange("Posting Date", StartDate, EndingDate);
                if ItemNo <> '' then
                    SalesLine.SetFilter("No.", ItemNo);
                if Famille <> '' then
                    SalesLine.SetFilter("Item Category Code", Famille);
            end;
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
                    CaptionML = ENG = 'Filter', FRA = 'Filtrer par';
                    field(StartDate; StartDate)
                    {
                        ApplicationArea = all;
                        CaptionML = ENG = 'Start Date', FRA = 'Date début';
                        trigger OnValidate()
                        var
                            Err001: TextConst ENG = 'Starting date must be less then ending date', FRA = 'Date début doit etre inférieur à date fin ';
                        begin
                            if (StartDate > EndingDate) and (EndingDate <> 0D) then
                                Error(Err001);
                        end;
                    }
                    field(EndingDate; EndingDate)
                    {
                        ApplicationArea = ALL;
                        CaptionML = ENG = 'End Date', FRA = 'Date fin';
                        trigger OnValidate()
                        var
                            Err001: TextConst ENG = 'Ending date must be greater then starting date', FRA = 'Date Fin doit être supérieur à date début ';
                        begin
                            if (StartDate > EndingDate) and (StartDate <> 0D) then
                                Error(Err001);
                        end;
                    }
                    field(ItemNo; ItemNo)
                    {
                        ApplicationArea = ALL;
                        CaptionML = ENG = 'Item No.', FRA = 'N° article';
                        TableRelation = Item."No.";
                    }
                    field(ItemRayon; ItemRayon)
                    {
                        ApplicationArea = ALL;
                        CaptionML = ENG = 'Rayon', FRA = 'Rayon';
                    }
                    field(Famille; Famille)
                    {
                        ApplicationArea = ALL;
                        CaptionML = ENG = 'Famille', FRA = 'Famille';
                        TableRelation = "Item Category".code;
                    }
                    field(SousFamille; SousFamille)
                    {
                        ApplicationArea = ALL;
                        CaptionML = ENG = 'SubCategorie', FRA = 'Sous-Famille';
                        TableRelation = "WDC SubCategory".code;
                    }
                    field(Marque; Marque)
                    {
                        ApplicationArea = ALL;
                        CaptionML = ENG = 'Marque', FRA = 'Marque';
                    }
                    field(Locationfilter; Locationfilter)
                    {
                        ApplicationArea = ALL;
                        CaptionML = ENG = 'Location Filter', FRA = 'Filtré par magasin';
                    }
                }
            }
        }
    }
    trigger OnInitReport()
    begin
        CompanyInfo.Get();
        CompanyInfo.CalcFields(Picture);
    end;

    var
        ItemNo: Code[20];
        ItemRayon: Text[250];
        Famille: Code[20];
        SousFamille: Code[50];
        Marque: Text[250];
        StartDate: Date;
        EndingDate: Date;
        //SalesLine: Record "Sales Line";
        // Quantity: Decimal;
        companyinfo: record "Company Information";
        //CA: decimal;
        Locationfilter: Option " ",Sousse,Sfax,Nabeul,Gabes,Tunis;
        RealLocationfilter: Code[10];
        LocationName: Text;
}