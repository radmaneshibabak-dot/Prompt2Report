# Prompt2Report

Eine Fachabteilung stellt eine Frage in normaler Sprache und erhält eine geprüfte Statistik, ohne SQL- oder API-Kenntnisse.

**[Demo ausprobieren](https://radmaneshibabak-dot.github.io/Prompt2Report/)** (geführt, mit vorab erzeugten Ergebnissen)

**Alle Daten sind fiktiv.** Stand: 29.12.2026, in Arbeit.

## Ablauf

1. Frage in normaler Sprache
2. Agent 1 (Steuerung): prüft die Frage und plant die Daten
3. Agent 2 (SQL): fragt Azure SQL ab
4. Agent 3 (API): bestimmt die Temperaturdaten (Postman-Mock-API)
5. Power Query: laden, bereinigen, nach Stadt und Monat zusammenführen
6. Power BI: Datenmodell und DAX
7. Agent 4 (Prüfung): prüft das Ergebnis und wählt die Darstellung
8. Bericht und Dashboard in Power BI

## Was funktioniert

- Azure SQL mit 50 fiktiven Kunden und 600 Monatswerten
- Nur-Lese-Benutzer für die Abfragen
- Power-BI-Modell, Bericht und Dashboard
- Vier Agenten, einzeln getestet
- Die Kette einmal Schritt für Schritt von Hand durchgespielt

## Was noch offen ist

- Automatische Verkettung der Agenten
- Eigene Fragen live auf der Webseite, mit begrenztem Zugang

## Beispiel

Frage: Wie haben sich Stromverbrauch und Temperatur in Köln im 1. Halbjahr 2026 entwickelt?

| Monat | Verbrauch | Temperatur |
|---|---|---|
| Januar | 4.822 kWh | 3,1 °C |
| Februar | 4.501 kWh | 4,0 °C |
| März | 4.179 kWh | 7,9 °C |
| April | 3.821 kWh | 11,2 °C |
| Mai | 3.539 kWh | 15,0 °C |
| Juni | 3.378 kWh | 18,6 °C |

Die Verbrauchswerte stimmen in Azure SQL und Power BI überein. Die Temperaturen stammen aus dem Power-BI-Modell, geladen aus der Mock-API.

## DAX-Measures

~~~text
Verbrauch gesamt kWh = SUM(Analyse[Verbrauch_kWh])
Kosten EUR = SUMX(Analyse, Analyse[Verbrauch_kWh] * Analyse[Preis_Cent_kWh]) / 100
Durchschnittstemperatur C = AVERAGE(Analyse[Temperatur_C])
Anzahl Kunden = DISTINCTCOUNT(Analyse[Kunden_ID])
~~~

## Dateien

- [SQL-Skript](sql/Prompt2Report_Datenbank.sql)
- [Agent 2: SQL](agenten/Agent2_SQL.md)
- [Agenten 1, 3 und 4](agenten/Agenten_1_3_4.md)

## Mein Anteil

Projektidee, Konten und Freigaben sowie den SQL-Agenten habe ich selbst erarbeitet. Bei den übrigen Agenten, der Einrichtung und der Dokumentation hat mich Claude (Anthropic) unterstützt.
