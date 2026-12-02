PRAGMA foreign_keys = ON;
CREATE TABLE Sahip (
    SahipNo   INTEGER PRIMARY KEY AUTOINCREMENT,
    Ad        TEXT NOT NULL,
    Soyad     TEXT NOT NULL,
    Email     TEXT UNIQUE,
    Telefon   TEXT NOT NULL UNIQUE,
    Adres     TEXT
);
CREATE TABLE Tur (
    TurNo     INTEGER PRIMARY KEY AUTOINCREMENT,
    TurAdi    TEXT NOT NULL UNIQUE
);
CREATE TABLE Veteriner (
    VeterinerNo   INTEGER PRIMARY KEY AUTOINCREMENT,
    Ad            TEXT NOT NULL,
    Soyad         TEXT NOT NULL,
    UzmanlikAlani TEXT,
    Telefon       TEXT UNIQUE
);
CREATE TABLE Asi (
    AsiNo         INTEGER PRIMARY KEY AUTOINCREMENT,
    AsiAdi        TEXT NOT NULL UNIQUE,
    TekrarGunu    INTEGER NOT NULL CHECK (TekrarGunu > 0),
    Ucret         REAL NOT NULL DEFAULT 0 CHECK (Ucret >= 0)
);
CREATE TABLE Ilac (
    IlacNo        INTEGER PRIMARY KEY AUTOINCREMENT,
    IlacAdi       TEXT NOT NULL UNIQUE,
    Form          TEXT,
    BirimFiyat    DECIMAL(8,2) NOT NULL DEFAULT 0 CHECK (BirimFiyat >= 0),
    StokAdedi     INTEGER NOT NULL DEFAULT 0 CHECK (StokAdedi >= 0)
);
CREATE TABLE Hayvan (
    HayvanNo      INTEGER PRIMARY KEY AUTOINCREMENT,
    Ad            TEXT NOT NULL,
    Irk           TEXT,
    Cinsiyet      TEXT NOT NULL CHECK (Cinsiyet IN ('Erkek','Dişi')),
    DogumTarihi   DATE,
    MikroCipNo    TEXT UNIQUE,
    SahipNo       INTEGER NOT NULL,
    TurNo         INTEGER NOT NULL,
    FOREIGN KEY (SahipNo) REFERENCES Sahip(SahipNo),
    FOREIGN KEY (TurNo)   REFERENCES Tur(TurNo)
);
CREATE TABLE Muayene (
    MuayeneNo       INTEGER PRIMARY KEY AUTOINCREMENT,
    MuayeneTarihi   DATETIME NOT NULL,
    Sikayet         TEXT NOT NULL,
    Tani            TEXT,
    Ucret           DECIMAL(8,2) NOT NULL DEFAULT 0 CHECK (Ucret >= 0),
    HayvanNo        INTEGER NOT NULL,
    VeterinerNo     INTEGER NOT NULL,
    FOREIGN KEY (HayvanNo)    REFERENCES Hayvan(HayvanNo),
    FOREIGN KEY (VeterinerNo) REFERENCES Veteriner(VeterinerNo)
);
CREATE TABLE Odeme (
    OdemeNo       INTEGER PRIMARY KEY AUTOINCREMENT,
    Tarih         DATE NOT NULL,
    Tutar         DECIMAL(8,2) NOT NULL CHECK (Tutar > 0),
    OdemeYontemi  TEXT NOT NULL CHECK (OdemeYontemi IN ('Nakit','Kredi Kartı','Havale/EFT')),
    MuayeneNo     INTEGER NOT NULL,
    FOREIGN KEY (MuayeneNo) REFERENCES Muayene(MuayeneNo)
);
CREATE TABLE AsiKaydi (
    AsiKayitNo      INTEGER PRIMARY KEY AUTOINCREMENT,
    UygulamaTarihi  DATE NOT NULL,
    PartiNo         TEXT,
    HayvanNo        INTEGER NOT NULL,
    AsiNo           INTEGER NOT NULL,
    FOREIGN KEY (HayvanNo) REFERENCES Hayvan(HayvanNo),
    FOREIGN KEY (AsiNo)    REFERENCES Asi(AsiNo)
);
CREATE TABLE Recete (
    ReceteNo    INTEGER PRIMARY KEY AUTOINCREMENT,
    Doz         TEXT NOT NULL,
    SureGun     INTEGER CHECK (SureGun IS NULL OR SureGun > 0),
    Adet        INTEGER NOT NULL DEFAULT 1 CHECK (Adet > 0),
    MuayeneNo   INTEGER NOT NULL,
    IlacNo      INTEGER NOT NULL,
    FOREIGN KEY (MuayeneNo) REFERENCES Muayene(MuayeneNo),
    FOREIGN KEY (IlacNo)    REFERENCES Ilac(IlacNo)
);
CREATE VIEW v_FaturaOzeti AS
SELECT m.MuayeneNo, h.Ad AS Hayvan, m.Ucret,
       COALESCE(SUM(o.Tutar), 0)           AS Odenen,
       m.Ucret - COALESCE(SUM(o.Tutar), 0) AS Kalan
FROM Muayene m
JOIN Hayvan h ON h.HayvanNo = m.HayvanNo
LEFT JOIN Odeme o ON o.MuayeneNo = m.MuayeneNo
GROUP BY m.MuayeneNo;
INSERT INTO Sahip (Ad, Soyad, Email, Telefon, Adres) VALUES
 ('Ayşe','Yılmaz','ayse@example.com','0532 111 22 33','Kadıköy, İstanbul'),
 ('Mehmet','Demir','mehmet@example.com','0533 222 33 44','Çankaya, Ankara'),
 ('Zeynep','Kaya','zeynep@example.com','0534 333 44 55','Bornova, İzmir'),
 ('Can','Öztürk','can@example.com','0535 444 55 66','Beşiktaş, İstanbul');
INSERT INTO Tur (TurAdi) VALUES ('Kedi'), ('Köpek'), ('Kuş');
INSERT INTO Veteriner (Ad, Soyad, UzmanlikAlani, Telefon) VALUES
 ('Elif','Arslan','Küçük Hayvan Dahiliye','0536 100 10 10'),
 ('Burak','Şahin','Cerrahi','0537 200 20 20'),
 ('Deniz','Aksoy','Egzotik Hayvanlar','0538 300 30 30');
INSERT INTO Asi (AsiAdi, TekrarGunu, Ucret) VALUES
 ('Karma Aşı (Kedi)',365,700),
 ('Kuduz Aşısı',365,400),
 ('Karma Aşı (Köpek)',365,800),
 ('İç-Dış Parazit',90,350);
INSERT INTO Hayvan (Ad, Irk, Cinsiyet, DogumTarihi, MikroCipNo, SahipNo, TurNo) VALUES
 ('Pamuk','Van Kedisi','Dişi','2021-04-10','900100000000001',1,1),
 ('Karabaş','Kangal','Erkek','2019-09-01','900100000000002',1,2),
 ('Mırmır','Tekir','Erkek','2023-02-15','900100000000003',2,1),
 ('Çimen','Muhabbet Kuşu','Dişi','2024-06-20',NULL,3,3),
 ('Max','Golden Retriever','Erkek','2022-12-05','900100000000004',4,2);
INSERT INTO Muayene (MuayeneTarihi, Sikayet, Tani, Ucret, HayvanNo, VeterinerNo) VALUES
 ('2026-10-05 10:00','Yıllık kontrol','Sağlıklı',500,1,1),
 ('2026-10-12 14:30','İştahsızlık, kusma','Gastroenterit',1300,3,1),
 ('2026-10-20 11:15','Topallama','Ön bacak burkulması',1700,5,2),
 ('2026-11-03 09:45','Kanat tüylerini yolma','Stres kaynaklı davranış',600,4,3),
 ('2026-11-10 16:00','Kulak kaşıntısı','Kulak enfeksiyonu',750,2,1),
 ('2026-11-18 10:30','Kontrol muayenesi','İyileşme tamam',250,3,1);
INSERT INTO Odeme (Tarih, Tutar, OdemeYontemi, MuayeneNo) VALUES
 ('2026-10-05',500,'Nakit',1),
 ('2026-10-12',1300,'Kredi Kartı',2),
 ('2026-10-20',1000,'Kredi Kartı',3),
 ('2026-11-03',600,'Havale/EFT',4),
 ('2026-11-10',750,'Nakit',5);
INSERT INTO AsiKaydi (UygulamaTarihi, PartiNo, HayvanNo, AsiNo) VALUES
 ('2026-10-05','KA-2026-118',1,1),
 ('2026-10-05','KU-2026-044',1,2),
 ('2025-12-01','KP-2025-310',2,3),
 ('2025-12-01','KU-2025-201',2,2),
 ('2026-10-12','PR-2026-077',3,4),
 ('2026-09-15','KP-2026-090',5,3);
INSERT INTO Ilac (IlacAdi, Form, BirimFiyat, StokAdedi) VALUES
 ('Amoksisilin 250mg','Tablet',120,200),
 ('Meloksikam Şurup','Şurup',180,50),
 ('Parazit Damlası','Damla',350,80),
 ('Kulak Damlası','Damla',150,40),
 ('Probiyotik Macun','Macun',220,60);
INSERT INTO Recete (Doz, SureGun, Adet, MuayeneNo, IlacNo) VALUES
 ('Tek doz, ense derisine',1,1,1,3),
 ('1 tablet, günde 2 kez',7,14,2,1),
 ('Günde 1 kez 2 ml',5,1,2,5),
 ('Günde 1 kez 0,2 ml',5,1,3,2),
 ('Her kulağa günde 2 kez 3 damla',10,1,5,4);
-- Ek örnek veriler

INSERT INTO Sahip (Ad, Soyad, Email, Telefon, Adres) VALUES
 ('Elif','Aydın','elif@example.com','0500 000 00 01','Nilüfer, Bursa'),
 ('Burak','Çelik','burak@example.com','0500 000 00 02','Muratpaşa, Antalya');

INSERT INTO Tur (TurAdi) VALUES ('Tavşan');

INSERT INTO Hayvan (Ad, Irk, Cinsiyet, DogumTarihi, MikroCipNo, SahipNo, TurNo) VALUES
 ('Boncuk','British Shorthair','Dişi','2023-05-14','900100000000005',
   (SELECT SahipNo FROM Sahip WHERE Email='elif@example.com'),
   (SELECT TurNo FROM Tur WHERE TurAdi='Kedi')),
 ('Tarçın','Hollanda Lop','Erkek','2025-03-08',NULL,
   (SELECT SahipNo FROM Sahip WHERE Email='elif@example.com'),
   (SELECT TurNo FROM Tur WHERE TurAdi='Tavşan')),
 ('Zeus','Alman Kurdu','Erkek','2020-11-21','900100000000006',
   (SELECT SahipNo FROM Sahip WHERE Email='burak@example.com'),
   (SELECT TurNo FROM Tur WHERE TurAdi='Köpek'));

INSERT INTO AsiKaydi (UygulamaTarihi, PartiNo, HayvanNo, AsiNo) VALUES
 ('2026-11-25','KA-2026-131',
   (SELECT HayvanNo FROM Hayvan WHERE MikroCipNo='900100000000005'),
   (SELECT AsiNo FROM Asi WHERE AsiAdi='Karma Aşı (Kedi)')),
 ('2026-11-27','KU-2026-052',
   (SELECT HayvanNo FROM Hayvan WHERE MikroCipNo='900100000000006'),
   (SELECT AsiNo FROM Asi WHERE AsiAdi='Kuduz Aşısı'));

INSERT INTO Ilac (IlacAdi, Form, BirimFiyat, StokAdedi) VALUES
 ('Göz Damlası','Damla',130,45);

-- Max'in 700 TL borcuna 300 TL taksit
INSERT INTO Odeme (Tarih, Tutar, OdemeYontemi, MuayeneNo) VALUES
 ('2026-12-01',300,'Havale/EFT',3);

