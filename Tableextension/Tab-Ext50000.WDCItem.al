tableextension 50000 "WDC Item" extends Item
{
    //WDC01 CHG 05/09/2024  add new fields 
    fields
    {
        field(50000; "BarCode"; Code[20])
        {
            CaptionML = ENU = 'BarCode', FRA = 'Code à barre';
        }
        modify("Item Category Code")
        {
            CaptionML = FRA = 'Code Famille', ENG = 'Item Category Code';
        }
        field(50001; "SubCategorie"; Code[50])
        {
            CaptionML = FRA = 'Code sous-Famile', ENU = 'SubCategorie Code';
            DataClassification = ToBeClassified;
            trigger OnLookup()
            var
                SubCatgList: page 50014;
                SubCategories: Record 50001;
            begin
                CLEAR(SubCatgList);
                SubCategories.RESET;
                SubCategories.SETRANGE("Item Category Code", rec."Item Category Code");
                SubCatgList.SETTABLEVIEW(SubCategories);
                SubCatgList.SETRECORD(SubCategories);
                IF SubCatgList.RUNMODAL = ACTION::OK THEN BEGIN
                    SubCatgList.GETRECORD(SubCategories);
                    SubCategorie := SubCategories.Code;
                END;
            end;
        }
        field(50002; "Start Period Date"; Date)
        {
            CaptionML = FRA = 'Start Period Date', ENU = 'Date début période';
            DataClassification = ToBeClassified;
        }
        field(50003; "End Period Date"; Date)
        {
            CaptionML = FRA = 'End Period Date', ENU = 'Date fin période';
            DataClassification = ToBeClassified;
        }
        field(50004; "Dos"; Integer)
        {
            DataClassification = ToBeClassified;
        }
        field(50005; "Qté à commander"; Decimal)
        {
            DataClassification = ToBeClassified;
            DecimalPlaces = 0 : 3;
        }
        field(50007; "Inventory Flycom"; Decimal)
        {
            CaptionML = ENG = 'Inventory Flycom', FRA = 'Stock Flycom';
            CalcFormula = sum("Item Ledger Entry".Quantity where("Item No." = field("No."),
                                                                  "Global Dimension 1 Code" = field("Global Dimension 1 Filter"),
                                                                  "Global Dimension 2 Code" = field("Global Dimension 2 Filter"),
                                                                  //"Location Code" = field("Location Filter"),
                                                                  "Drop Shipment" = field("Drop Shipment Filter"),
                                                                  "Variant Code" = field("Variant Filter"),
                                                                  "Lot No." = field("Lot No. Filter"),
                                                                  "Serial No." = field("Serial No. Filter"),
                                                                  "Unit of Measure Code" = field("Unit of Measure Filter"),
                                                                  "Package No." = field("Package No. Filter"),
                                                                  "Posting Date" = field("Date Filter"),
                                                                  "Sales Not Incl. in Inventory" = filter(false),
                                                                  "Return Not Incl. in Inventory" = filter(false)));
            DecimalPlaces = 0 : 5;
            Editable = false;
            FieldClass = FlowField;
        }
        //<<WDC01
        field(50008; SalesPrice; Enum "WDC Sales Price")
        {
            DataClassification = ToBeClassified;
            CaptionML = ENG = 'Sales Price', FRA = 'Prix vente';
        }
        field(50010; "Margin Coefficient"; Decimal)
        {
            DataClassification = ToBeClassified;
            CaptionML = ENG = 'Margin Coefficient %', FRA = 'Coefficient de marge %';
        }
        field(50011; "Margin Amount"; Decimal)
        {
            DataClassification = ToBeClassified;
            CaptionML = ENG = 'Margin Amount', FRA = 'Marge par montant';
        }
        //>>WDC01
        //09/01/2025
        field(50012; "Marque"; Text[250])
        {
            DataClassification = ToBeClassified;
            CaptionML = ENG = 'Mark', FRA = 'Marque';
        }

        field(50013; "Rayon"; Text[250])
        {
            DataClassification = ToBeClassified;
            CaptionML = ENG = 'Rayon', FRA = 'Rayon';
        }
        //09/01/2025
        //15/01/2025
        field(50014; "Location Filter1"; Code[10])
        {
            Caption = 'Location Filter1';
            FieldClass = FlowFilter;
            TableRelation = Location;
        }
        field(50015; "Location Inventory"; Decimal)
        {
            CalcFormula = sum("Item Ledger Entry".Quantity where("Item No." = field("No."),
                                                                  "Global Dimension 1 Code" = field("Global Dimension 1 Filter"),
                                                                  "Global Dimension 2 Code" = field("Global Dimension 2 Filter"),
                                                                  "Location Code" = field("Location Filter1"),
                                                                  "Unit of Measure Code" = field("Unit of Measure Filter"),
                                                                  "Package No." = field("Package No. Filter")));
            //    "Sales Not Incl. in Inventory" = filter(false),
            //   "Return Not Incl. in Inventory" = filter(false)));
            CaptionML = ENG = 'Location Inventory', FRA = 'Stock de magasin';
            DecimalPlaces = 0 : 5;
            Editable = false;
            FieldClass = FlowField;

        }
        field(50016; "Unit Cost of Sales"; Decimal)
        {
            CaptionML = ENG = 'Unit Cost of Sales', FRA = 'Cout unitaire vente';
        }
        field(50017; "Ticket Unit Price Editable"; Boolean)
        {
            CaptionML = ENG = 'Ticket Unit Price Editable', FRA = 'Prix ticket Editable';
        }
        field(50018; "DocTech Item"; Boolean)
        {
            CaptionML = ENG = 'DocTech Item', FRA = 'Article DocTeck';
        }
    }

}