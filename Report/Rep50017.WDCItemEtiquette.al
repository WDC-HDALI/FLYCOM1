report 50017 "WDC Item Etiquette"
{
    Caption = 'Étiquettes Article';
    ApplicationArea = All;
    UsageCategory = ReportsAndAnalysis;
    //DefaultLayout = RDLC; // Peut être Word aussi
    DefaultLayout = Word;
    WordLayout = './.vscode/src/Report/RDLC/Etiquette.docx';

    dataset
    {
        dataitem(Item; Item)
        {
            RequestFilterFields = "No.";
            column(No_; "No.")
            {
            }
            column(Description; Description)
            {

            }
            column(Barcode; format(Code128.Coding128V01(BarCode))) // Appelle la fonction d'encodage

            {

            }
        }
    }
    VAR
        Code128: Codeunit "BarcodeAPIHandler";
}
