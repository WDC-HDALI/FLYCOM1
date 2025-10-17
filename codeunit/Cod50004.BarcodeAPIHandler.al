codeunit 50004 "BarcodeAPIHandler"
{
    procedure GetCode128Barcode(ImageText: Text): Text
    var
        Client: HttpClient;
        RequestMessage: HttpRequestMessage;
        ResponseMessage: HttpResponseMessage;
        JsonResponse: Text;
        JsonObject: JsonObject;
        JsonToken: JsonToken;
        JsonValue: JsonValue;
        ImageBase64: Text;
        ApiUrl: Text;
    begin
        // URL de l'API pour générer un Code 128 (modifie si nécessaire)
        ApiUrl := 'https://barcode.tec-it.com/barcode.ashx?data=' + ImageText + '&code=Code128&multiplebarcodes=false&translate-esc=false&unit=Fit';

        // Création de la requête HTTP
        RequestMessage.Method := 'GET';
        RequestMessage.SetRequestUri(ApiUrl);

        // Exécuter la requête HTTP
        if Client.Send(RequestMessage, ResponseMessage) then begin
            if ResponseMessage.IsSuccessStatusCode then begin
                ResponseMessage.Content.ReadAs(JsonResponse);

                // Lire la réponse JSON
                if JsonObject.ReadFrom(JsonResponse) then begin
                    // Vérifier si la clé 'imageBase64' existe
                    if JsonObject.Get('imageBase64', JsonToken) then begin
                        // Convertir JsonToken en JsonValue avant de récupérer le texte
                        if JsonToken.IsValue then begin
                            JsonValue := JsonToken.AsValue();
                            ImageBase64 := JsonValue.AsText();
                            exit(ImageBase64);
                        end;
                    end;
                end;
            end;
        end;

        // Retourner une image vide en cas d'erreur
        exit('');
    end;

    procedure GetASCII(Ptext: Text[20]) mini: Integer
    var
        li: Integer;
        lchar: char;
        lAscii: integer;
    begin
        FOR li := 1 TO STRLEN(Ptext) DO BEGIN //STRLEN(Ptext)
            lChar := Ptext[li];
            lAscii := lChar;
            EXIT(lAscii);
        END;
    end;

    procedure Testnum(minix: Integer; i: Integer; chaine: Text[250]): Integer
    Begin
        minix := minix - 1;
        IF (i + minix) <= (STRLEN(chaine)) THEN BEGIN
            WHILE minix >= 0 DO BEGIN
                IF (GetASCII(COPYSTR(chaine, i + minix, 1)) < 48) OR (GetASCII(COPYSTR(chaine, i + minix, 1)) > 57) THEN EXIT(minix);
                minix := minix - 1;
            END;
        END;
        EXIT(minix);
    End;

    procedure GetText(char: Char) RetText: Text[20]
    begin
        RetText := FORMAT(char);
        EXIT(RetText);
    end;

    procedure Coding128(Chaine: Text[250]) Code128: Text[250]
    Begin
        //0501
        ind := 1;
        checksum := 0;
        Code128 := '';
        Charcum := '';
        i := 1;//0701 AVANT 1
        TableB := TRUE;
        longueur := STRLEN(Chaine);
        IF STRLEN(Chaine) > 0 THEN BEGIN
            FOR ind := 1 TO longueur DO BEGIN
                IF (GetASCII(COPYSTR(Chaine, ind, 1)) < 32) OR (GetASCII(COPYSTR(Chaine, ind, 1)) > 126) THEN //Ajouter +1
                    MESSAGE('chaine invalide');
            END;
        END;
        IF i > 0 THEN i := 1;//0701 AVANT 1
        WHILE i <= STRLEN(Chaine) DO BEGIN
            IF TableB THEN BEGIN
                IF (i = 1) OR (i + 3 = STRLEN(Chaine)) THEN mini := 4 ELSE mini := 6;
                mini := Testnum(mini, i, Chaine);
                IF mini < 0 THEN BEGIN
                    IF i = 1 THEN
                        Code128 := GetText(210) ELSE BEGIN
                        Code128 := Code128 + GetText(204);
                        TableB := FALSE;
                    END;
                END
                ELSE
                    IF i = 1 THEN Code128 := GetText(209);
            END;
            //
            IF NOT TableB THEN BEGIN //HATEM NEW
                mini := 2;
                mini := Testnum(mini, i, Chaine);
                IF mini < 0 THEN BEGIN
                    EVALUATE(dummy, COPYSTR(Chaine, i, 2));
                    IF dummy < 95 THEN dummy := dummy + 32 ELSE dummy := dummy + 105;
                    Code128 := Code128 + GetText(dummy);
                    i := i + 2;
                END
                ELSE BEGIN
                    Code128 := Code128 + GetText(205);
                    TableB := TRUE;
                END;
            END;
            IF TableB THEN BEGIN
                Code128 := Code128 + COPYSTR(Chaine, i, 1);
                i := i + 1;
            END;

        END;

        FOR i := 1 TO STRLEN(Code128) DO BEGIN
            dummy := GetASCII(COPYSTR(Code128, i, 1));
            IF dummy < 127 THEN dummy := dummy - 32 ELSE dummy := dummy - 105;
            IF i = 1 THEN checksum := dummy;
            checksum := (checksum + (i - 1) * dummy) MOD 103;
        END;

        IF checksum < 95 THEN checksum := checksum + 32 ELSE checksum := checksum + 105;


        Code128 := Code128 + Charcum + GetText(checksum) + GetText(211);


        EXIT(Code128);
    End;

    procedure Coding128V01(Chaine: Text[250]) Code128: Text[250]
    begin
        ind := 1;
        checksum := 0;
        Code128 := '';
        Charcum := '';
        i := 1;
        TableB := TRUE;
        longueur := STRLEN(Chaine);

        IF longueur > 0 THEN BEGIN
            FOR ind := 1 TO longueur DO BEGIN
                IF (GetASCII(COPYSTR(Chaine, ind, 1)) < 32) OR (GetASCII(COPYSTR(Chaine, ind, 1)) > 126) THEN
                    MESSAGE('chaine invalide');
            END;
        END;

        WHILE i <= STRLEN(Chaine) DO BEGIN
            IF TableB THEN BEGIN
                // Détermine si une séquence numérique permet de passer en Code C
                IF (i = 1) OR (i + 3 = STRLEN(Chaine)) THEN
                    mini := 4
                ELSE
                    mini := 6;
                mini := Testnum(mini, i, Chaine);
                IF mini < 0 THEN BEGIN
                    IF i = 1 THEN BEGIN
                        Code128 := GetText(210); // Démarrage en Code C
                        TableB := FALSE;           // Passage immédiat en mode Code C
                    END ELSE BEGIN
                        Code128 := Code128 + GetText(204); // Passage de Code B vers Code C en cours de chaîne
                        TableB := FALSE;
                    END;
                END ELSE BEGIN
                    IF i = 1 THEN
                        Code128 := GetText(209); // Démarrage en Code B
                END;
            END;

            IF NOT TableB THEN BEGIN
                // Mode Code C : lecture de 2 caractères à la fois
                mini := 2;
                mini := Testnum(mini, i, Chaine);
                IF mini < 0 THEN BEGIN
                    EVALUATE(dummy, COPYSTR(Chaine, i, 2));
                    IF dummy < 95 THEN
                        dummy := dummy + 32
                    ELSE
                        dummy := dummy + 105;
                    Code128 := Code128 + GetText(dummy);
                    i := i + 2;
                END ELSE BEGIN
                    Code128 := Code128 + GetText(205); // Passage de Code C vers Code B
                    TableB := TRUE;
                END;
            END;

            IF TableB THEN BEGIN
                // Mode Code B : lecture caractère par caractère
                Code128 := Code128 + COPYSTR(Chaine, i, 1);
                i := i + 1;
            END;
        END;

        // Calcul du checksum
        FOR i := 1 TO STRLEN(Code128) DO BEGIN
            dummy := GetASCII(COPYSTR(Code128, i, 1));
            IF dummy < 127 THEN
                dummy := dummy - 32
            ELSE
                dummy := dummy - 105;
            IF i = 1 THEN
                checksum := dummy;
            checksum := (checksum + (i - 1) * dummy) MOD 103;
        END;

        IF checksum < 95 THEN
            checksum := checksum + 32
        ELSE
            checksum := checksum + 105;

        Code128 := Code128 + Charcum + GetText(checksum) + GetText(211);

        EXIT(Code128);

    end;

    var

        ind: Integer;
        int: Integer;
        mini: Integer;
        dummy: Integer;
        TableB: Boolean;
        longueur: Integer;
        checksum: Integer;
        char205: Char;
        char199: Char;
        char204: Char;
        char200: Char;
        charDummy: Char;
        charCheckSum: Char;
        char206: Char;
        CharChaine: Char;
        INTChaine: Integer;
        lni: Integer;
        TextMessage: Text;
        i: Integer;
        Charcum: Text[80];
}
