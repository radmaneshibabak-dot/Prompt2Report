/* Prompt2Report - Tabellen und fiktive Testdaten (Azure SQL)
   50 Kunden, 12 Monate 2026. Einmal in einer leeren Datenbank ausführen. */

CREATE TABLE dbo.Kunden (
    Kunden_ID      char(4)      NOT NULL PRIMARY KEY,
    Kundenname     nvarchar(50) NOT NULL,
    Stadt          nvarchar(50) NOT NULL,
    Tarif          nvarchar(20) NOT NULL,
    Preis_Cent_kWh decimal(5,2) NOT NULL
);

CREATE TABLE dbo.Stromverbrauch (
    Kunden_ID     char(4) NOT NULL REFERENCES dbo.Kunden(Kunden_ID),
    Monat         date    NOT NULL,
    Verbrauch_kWh int     NOT NULL CHECK (Verbrauch_kWh >= 0),
    PRIMARY KEY (Kunden_ID, Monat)
);

/* Drei Kunden aus der Power-BI-Fallstudie */
INSERT INTO dbo.Kunden VALUES
('K001', N'Müller',  N'Köln',       N'Standard', 35),
('K002', N'Schmidt', N'Bonn',       N'Ökostrom', 38),
('K003', N'Weber',   N'Düsseldorf', N'Basis',    32);

/* 47 weitere fiktive Kunden */
WITH Nr AS (
    SELECT 4 AS n
    UNION ALL
    SELECT n + 1 FROM Nr WHERE n < 50
)
INSERT INTO dbo.Kunden
SELECT CONCAT('K', RIGHT(CONCAT('00', n), 3)),
       CONCAT(N'Kunde ', n),
       CHOOSE(n % 3 + 1, N'Köln', N'Bonn', N'Düsseldorf'),
       CHOOSE((n / 3) % 3 + 1, N'Standard', N'Ökostrom', N'Basis'),
       CHOOSE((n / 3) % 3 + 1, 35, 38, 32)
FROM Nr;

/* Monatswerte mit Jahresverlauf */
INSERT INTO dbo.Stromverbrauch (Kunden_ID, Monat, Verbrauch_kWh)
SELECT k.Kunden_ID,
       DATEFROMPARTS(2026, m.Monat, 1),
       CAST(ROUND((150 + (CAST(SUBSTRING(k.Kunden_ID, 2, 3) AS int) * 37) % 200)
                  * m.Faktor, 0) AS int)
FROM dbo.Kunden AS k
CROSS JOIN (VALUES
    (1,1.20),(2,1.12),(3,1.04),(4,0.95),(5,0.88),(6,0.84),
    (7,0.83),(8,0.85),(9,0.92),(10,1.02),(11,1.11),(12,1.22)
) AS m(Monat, Faktor);

/* Q1 der drei Fallstudien-Kunden auf die Originalwerte setzen */
UPDATE s
SET s.Verbrauch_kWh = q.kWh
FROM dbo.Stromverbrauch AS s
JOIN (VALUES
    ('K001',1,220),('K001',2,205),('K001',3,190),
    ('K002',1,310),('K002',2,285),('K002',3,260),
    ('K003',1,175),('K003',2,160),('K003',3,150)
) AS q(Kunden_ID, Monat, kWh)
  ON s.Kunden_ID = q.Kunden_ID AND MONTH(s.Monat) = q.Monat;

/* Kontrolle: erwartet 50 und 600 */
SELECT (SELECT COUNT(*) FROM dbo.Kunden)         AS Kunden,
       (SELECT COUNT(*) FROM dbo.Stromverbrauch) AS Monatswerte;

/* Nur-Lese-Benutzer für den Agenten: eigenes Passwort einsetzen,
   dann die drei Zeilen markieren und separat ausführen.
   Das Passwort nicht auf GitHub hochladen.

CREATE USER ki_leser WITH PASSWORD = '<EIGENES_PASSWORT>';
GRANT SELECT ON dbo.Kunden TO ki_leser;
GRANT SELECT ON dbo.Stromverbrauch TO ki_leser;
*/
