-- ============================================================================
-- MBLP103 - VERİTABANI TASARIMI VE YAPISAL SORGULAMA (FİNAL ÖDEVİ)
-- Veritabanı : PixelPazarDB (Oyun Mağazası Veritabanı)
-- Öğrenci    : Muhammed Çağrı İŞCEN (2610300013)
-- Öğr. Gör.  : Aynur KÖRÜKÇÜOĞLU
-- ============================================================================

-- 1. VERİTABANI OLUŞTURMA
IF DB_ID('PixelPazarDB') IS NULL
BEGIN
    CREATE DATABASE PixelPazarDB;
END
GO

USE PixelPazarDB;
GO

-- Tekrar çalıştırıldığında çakışma olmaması için mevcut tabloları sırayla temizle
DROP TABLE IF EXISTS Yorumlar;
DROP TABLE IF EXISTS SiparisDetay;
DROP TABLE IF EXISTS Siparisler;
DROP TABLE IF EXISTS Musteriler;
DROP TABLE IF EXISTS Oyunlar;
DROP TABLE IF EXISTS Yayincilar;
DROP TABLE IF EXISTS Kategoriler;
GO

-- 2. TABLOLARIN OLUŞTURULMASI (PK, FK, UNIQUE, CHECK, DEFAULT)
CREATE TABLE Kategoriler (
    KategoriID INT IDENTITY(1,1) PRIMARY KEY,
    KategoriAdi NVARCHAR(50) NOT NULL UNIQUE
);
GO

CREATE TABLE Yayincilar (
    YayinciID INT IDENTITY(1,1) PRIMARY KEY,
    YayinciAdi NVARCHAR(100) NOT NULL,
    Ulke NVARCHAR(50)
);
GO

CREATE TABLE Oyunlar (
    OyunID INT IDENTITY(1,1) PRIMARY KEY,
    OyunAdi NVARCHAR(150) NOT NULL,
    KategoriID INT NOT NULL,
    YayinciID INT NOT NULL,
    Fiyat DECIMAL(10,2) NOT NULL,
    Stok INT NOT NULL,
    CikisYili INT,
    CONSTRAINT FK_Oyunlar_Kategoriler
        FOREIGN KEY (KategoriID)
        REFERENCES Kategoriler(KategoriID),
    CONSTRAINT FK_Oyunlar_Yayincilar
        FOREIGN KEY (YayinciID)
        REFERENCES Yayincilar(YayinciID),
    CONSTRAINT CK_Oyunlar_Fiyat
        CHECK (Fiyat >= 0),
    CONSTRAINT CK_Oyunlar_Stok
        CHECK (Stok >= 0)
);
GO

CREATE TABLE Musteriler (
    MusteriID INT IDENTITY(1,1) PRIMARY KEY,
    AdSoyad NVARCHAR(100) NOT NULL,
    Email NVARCHAR(150) UNIQUE,
    Sehir NVARCHAR(50),
    KayitTarihi DATE NOT NULL DEFAULT GETDATE()
);
GO

CREATE TABLE Siparisler (
    SiparisID INT IDENTITY(1,1) PRIMARY KEY,
    MusteriID INT NOT NULL,
    SiparisTarihi DATE NOT NULL DEFAULT GETDATE(),
    SiparisDurumu NVARCHAR(30) NOT NULL DEFAULT N'Hazırlanıyor',
    CONSTRAINT FK_Siparisler_Musteriler
        FOREIGN KEY (MusteriID)
        REFERENCES Musteriler(MusteriID)
);
GO

CREATE TABLE SiparisDetay (
    SiparisDetayID INT IDENTITY(1,1) PRIMARY KEY,
    SiparisID INT NOT NULL,
    OyunID INT NOT NULL,
    Adet INT NOT NULL,
    BirimFiyat DECIMAL(10,2) NOT NULL,
    CONSTRAINT FK_SiparisDetay_Siparisler
        FOREIGN KEY (SiparisID)
        REFERENCES Siparisler(SiparisID),
    CONSTRAINT FK_SiparisDetay_Oyunlar
        FOREIGN KEY (OyunID)
        REFERENCES Oyunlar(OyunID),
    CONSTRAINT CK_SiparisDetay_Adet
        CHECK (Adet > 0),
    CONSTRAINT CK_SiparisDetay_BirimFiyat
        CHECK (BirimFiyat >= 0)
);
GO

CREATE TABLE Yorumlar (
    YorumID INT IDENTITY(1,1) PRIMARY KEY,
    MusteriID INT NOT NULL,
    OyunID INT NOT NULL,
    Puan INT NOT NULL,
    Yorum NVARCHAR(500),
    YorumTarihi DATE NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_Yorumlar_Musteriler
        FOREIGN KEY (MusteriID)
        REFERENCES Musteriler(MusteriID),
    CONSTRAINT FK_Yorumlar_Oyunlar
        FOREIGN KEY (OyunID)
        REFERENCES Oyunlar(OyunID),
    CONSTRAINT CK_Yorumlar_Puan
        CHECK (Puan BETWEEN 1 AND 5)
);
GO

-- 3. VERİ GİRİŞİ (INSERT INTO)
INSERT INTO Kategoriler (KategoriAdi)
VALUES
(N'Aksiyon'),
(N'RPG'),
(N'Macera'),
(N'Spor'),
(N'Bulmaca'),
(N'Korku'),
(N'Simülasyon'),
(N'Bağımsız'),
(N'Yarış'),
(N'Strateji');
GO

INSERT INTO Yayincilar (YayinciAdi, Ulke)
VALUES
(N'Rockstar Games', N'ABD'),
(N'CD Projekt', N'Polonya'),
(N'Nintendo', N'Japonya'),
(N'Electronic Arts', N'ABD'),
(N'Ubisoft', N'Fransa'),
(N'Valve', N'ABD'),
(N'Capcom', N'Japonya'),
(N'FromSoftware', N'Japonya'),
(N'Mojang Studios', N'İsveç'),
(N'Team Cherry', N'Avustralya'),
(N'Bethesda', N'ABD'),
(N'Activision', N'ABD');
GO

INSERT INTO Oyunlar (OyunAdi, KategoriID, YayinciID, Fiyat, Stok, CikisYili)
VALUES
(N'Grand Theft Auto V', 1, 1, 599.90, 50, 2013),
(N'The Witcher 3: Wild Hunt', 2, 2, 349.90, 40, 2015),
(N'The Legend of Zelda: Breath of the Wild', 3, 3, 1299.00, 25, 2017),
(N'EA Sports FC 25', 4, 4, 1209.90, 60, 2024),
(N'Assassins Creed Valhalla', 1, 5, 799.00, 35, 2020),
(N'Portal 2', 5, 6, 99.90, 80, 2011),
(N'Resident Evil 4', 6, 7, 899.00, 30, 2023),
(N'Elden Ring', 2, 8, 1199.00, 45, 2022),
(N'Minecraft', 7, 9, 549.00, 100, 2011),
(N'Hollow Knight', 8, 10, 149.90, 70, 2017),
(N'Red Dead Redemption 2', 3, 1, 899.90, 38, 2018),
(N'Cyberpunk 2077', 2, 2, 799.00, 42, 2020),
(N'Need for Speed Unbound', 9, 4, 699.00, 28, 2022),
(N'Half-Life 2', 1, 6, 99.90, 90, 2004),
(N'Monster Hunter Rise', 1, 7, 599.00, 33, 2021);
GO

INSERT INTO Musteriler (AdSoyad, Email, Sehir)
VALUES
(N'Ahmet Yılmaz', N'ahmet@example.com', N'İstanbul'),
(N'Elif Demir', N'elif@example.com', N'Ankara'),
(N'Mehmet Kaya', N'mehmet@example.com', N'İzmir'),
(N'Can Öztürk', N'can@example.com', N'İstanbul'),
(N'Ayşe Arslan', N'ayse@example.com', N'Antalya'),
(N'Burak Şahin', N'burak@example.com', N'İstanbul'),
(N'Selin Aydın', N'selin@example.com', N'İzmir'),
(N'Emre Koç', N'emre@example.com', N'Ankara'),
(N'Merve Polat', N'merve@example.com', N'Konya'),
(N'Deniz Çelik', N'deniz@example.com', N'Bursa');
GO

INSERT INTO Siparisler (MusteriID, SiparisTarihi, SiparisDurumu)
VALUES
(1, '2026-01-10', N'Tamamlandı'),
(2, '2026-01-15', N'Tamamlandı'),
(3, '2026-02-03', N'Tamamlandı'),
(4, '2026-03-01', N'Tamamlandı'),
(1, '2026-03-12', N'Tamamlandı'),
(5, '2026-04-05', N'Tamamlandı'),
(6, '2026-04-20', N'Tamamlandı'),
(7, '2026-05-02', N'Tamamlandı'),
(2, '2026-05-18', N'Tamamlandı'),
(8, '2026-06-07', N'Hazırlanıyor'),
(3, '2026-06-21', N'Tamamlandı'),
(4, '2026-09-15', N'Tamamlandı'),
(9, '2026-10-30', N'Hazırlanıyor'),
(10, '2026-11-05', N'Tamamlandı'),
(5, '2026-11-12', N'Hazırlanıyor');
GO

INSERT INTO SiparisDetay (SiparisID, OyunID, Adet, BirimFiyat)
VALUES
(1, 1, 1, 599.90),
(1, 6, 1, 99.90),
(2, 2, 1, 349.90),
(3, 5, 1, 799.00),
(3, 8, 1, 1199.00),
(4, 4, 1, 1209.90),
(4, 9, 1, 549.00),
(5, 1, 1, 599.90),
(5, 6, 1, 99.90),
(6, 7, 1, 899.00),
(7, 8, 1, 1199.00),
(7, 4, 1, 1209.90),
(8, 11, 1, 899.90),
(9, 10, 1, 149.90),
(9, 12, 1, 799.00),
(10, 13, 1, 699.00),
(10, 2, 1, 349.90),
(11, 15, 1, 599.00),
(12, 2, 1, 349.90),
(13, 10, 2, 149.90),
(14, 3, 1, 1299.00),
(15, 14, 2, 99.90);
GO

INSERT INTO Yorumlar (MusteriID, OyunID, Puan, Yorum)
VALUES
(1, 1, 5, N'Çok güzel bir oyun.'),
(2, 2, 5, N'Hikayesi ve dünyası harika.'),
(3, 8, 5, N'Zor ama çok eğlenceli.'),
(4, 4, 4, N'Güzel bir futbol oyunu.'),
(5, 7, 5, N'Atmosferi çok başarılı.'),
(6, 9, 5, N'Her yaştan oyuncuya uygun.'),
(7, 11, 5, N'Grafikleri ve hikayesi mükemmel.'),
(8, 13, 4, N'Yarış severler için güzel.'),
(9, 10, 5, N'Bağımsız oyunlar arasında favorim.'),
(10, 6, 4, N'Bulmaca mekanikleri çok güzel.'),
(1, 12, 5, N'Gelecek teması çok başarılı.'),
(2, 15, 4, N'Canavar avlamak eğlenceli.'),
(3, 3, 5, N'Açık dünyası mükemmel.'),
(4, 5, 4, N'Güzel bir macera oyunu.'),
(5, 14, 5, N'Klasik oyunlardan biri.');
GO

-- Tablo kayıt sayıları kontrolü
SELECT 'Kategoriler' AS Tablo, COUNT(*) AS KayitSayisi FROM Kategoriler
UNION ALL
SELECT 'Yayincilar', COUNT(*) FROM Yayincilar
UNION ALL
SELECT 'Oyunlar', COUNT(*) FROM Oyunlar
UNION ALL
SELECT 'Musteriler', COUNT(*) FROM Musteriler
UNION ALL
SELECT 'Siparisler', COUNT(*) FROM Siparisler
UNION ALL
SELECT 'SiparisDetay', COUNT(*) FROM SiparisDetay
UNION ALL
SELECT 'Yorumlar', COUNT(*) FROM Yorumlar;
GO

-- ============================================================================
-- 4. SQL SORGULARI (KOŞULLU, JOIN, GROUP BY, ALT SORGU, UPDATE, DELETE)
-- ============================================================================

-- 4.1. Basit ve Koşullu Sorgular
SELECT OyunID, OyunAdi, Fiyat, Stok, CikisYili
FROM Oyunlar
ORDER BY Fiyat DESC;
GO

SELECT OyunID, OyunAdi, Fiyat, Stok, CikisYili
FROM Oyunlar
WHERE Fiyat BETWEEN 500 AND 1000
  AND Stok > 30
ORDER BY Fiyat ASC;
GO

SELECT S.SiparisID, M.AdSoyad AS MusteriAdi, M.Sehir, S.SiparisTarihi, S.SiparisDurumu
FROM Siparisler S
INNER JOIN Musteriler M ON S.MusteriID = M.MusteriID
WHERE S.SiparisDurumu = N'Hazırlanıyor';
GO

-- 4.2. Birden Fazla Tabloya Dayalı Sorgular (JOIN) ve Gruplama (GROUP BY / HAVING)
SELECT O.OyunID, O.OyunAdi, K.KategoriAdi, Y.YayinciAdi, Y.Ulke, O.Fiyat
FROM Oyunlar O
INNER JOIN Kategoriler K ON O.KategoriID = K.KategoriID
INNER JOIN Yayincilar Y ON O.YayinciID = Y.YayinciID;
GO

SELECT SD.SiparisDetayID, S.SiparisID, M.AdSoyad AS MusteriAdi, O.OyunAdi,
       SD.Adet, SD.BirimFiyat, SD.Adet * SD.BirimFiyat AS ToplamTutar
FROM SiparisDetay SD
INNER JOIN Siparisler S ON SD.SiparisID = S.SiparisID
INNER JOIN Musteriler M ON S.MusteriID = M.MusteriID
INNER JOIN Oyunlar O ON SD.OyunID = O.OyunID;
GO

SELECT K.KategoriAdi, COUNT(O.OyunID) AS OyunSayisi, ISNULL(SUM(O.Stok), 0) AS ToplamStok
FROM Kategoriler K
LEFT JOIN Oyunlar O ON K.KategoriID = O.KategoriID
GROUP BY K.KategoriAdi
ORDER BY OyunSayisi DESC;
GO

SELECT K.KategoriAdi, COUNT(O.OyunID) AS OyunSayisi, SUM(O.Stok) AS ToplamStok,
       CAST(AVG(O.Fiyat) AS DECIMAL(10,2)) AS OrtalamaFiyat
FROM Oyunlar O
INNER JOIN Kategoriler K ON O.KategoriID = K.KategoriID
GROUP BY K.KategoriAdi
ORDER BY OrtalamaFiyat DESC;
GO

SELECT M.AdSoyad AS MusteriAdi, M.Sehir, COUNT(DISTINCT S.SiparisID) AS SiparisSayisi,
       SUM(SD.Adet * SD.BirimFiyat) AS ToplamHarcama
FROM Musteriler M
INNER JOIN Siparisler S ON M.MusteriID = S.MusteriID
INNER JOIN SiparisDetay SD ON S.SiparisID = SD.SiparisID
GROUP BY M.AdSoyad, M.Sehir
HAVING SUM(SD.Adet * SD.BirimFiyat) >= 1000
ORDER BY ToplamHarcama DESC;
GO

SELECT O.OyunAdi, SUM(SD.Adet) AS SatisAdedi, SUM(SD.Adet * SD.BirimFiyat) AS ToplamCiro
FROM SiparisDetay SD
INNER JOIN Oyunlar O ON SD.OyunID = O.OyunID
GROUP BY O.OyunAdi
ORDER BY SatisAdedi DESC, ToplamCiro DESC;
GO

-- 4.3. Alt Sorgular (Subquery)
SELECT OyunID, OyunAdi, Fiyat
FROM Oyunlar
WHERE Fiyat > (SELECT AVG(Fiyat) FROM Oyunlar)
ORDER BY Fiyat DESC;
GO

SELECT OyunID, OyunAdi, Fiyat
FROM Oyunlar
WHERE OyunID IN (SELECT OyunID FROM Yorumlar WHERE Puan = 5);
GO

-- 4.4. Veri Güncelleme ve Silme (UPDATE ve DELETE)
INSERT INTO Oyunlar (OyunAdi, KategoriID, YayinciID, Fiyat, Stok, CikisYili)
VALUES (N'Hades', 8, 10, 199.90, 40, 2020);

UPDATE Oyunlar
SET Fiyat = 249.90, Stok = 60
WHERE OyunAdi = N'Hades';

DELETE FROM Oyunlar
WHERE OyunAdi = N'Hades';
GO

-- ============================================================================
-- 5. DAHİLİ FONKSİYONLAR (STRING, TARİH, MATEMATİK)
-- ============================================================================

-- String Fonksiyonları: UPPER, LEFT, CONCAT
SELECT
    UPPER(AdSoyad) AS BuyukAdSoyad,
    LEFT(Sehir, 3) AS SehirKodu,
    CONCAT(UPPER(AdSoyad), ' - ', Sehir, ' (', Email, ')') AS MusteriBilgi
FROM Musteriler;
GO

-- Tarih Fonksiyonları: GETDATE(), DATEDIFF
SELECT
    S.SiparisID,
    M.AdSoyad AS MusteriAdi,
    S.SiparisTarihi,
    CAST(GETDATE() AS DATE) AS Bugun,
    DATEDIFF(DAY, S.SiparisTarihi, GETDATE()) AS GecenGun
FROM Siparisler S
INNER JOIN Musteriler M ON S.MusteriID = M.MusteriID;
GO

-- Matematik Fonksiyonları: COUNT, SUM, AVG
SELECT
    COUNT(*) AS OyunSayisi,
    SUM(Stok) AS ToplamStok,
    CAST(AVG(Fiyat) AS DECIMAL(10,2)) AS OrtalamaFiyat
FROM Oyunlar;
GO

-- ============================================================================
-- 6. BONUS GÖREVLER (STORED PROCEDURE, TRIGGER, INDEX)
-- ============================================================================

-- 6.1. Stored Procedures
CREATE OR ALTER PROCEDURE sp_YeniOyunEkle
    @OyunAdi NVARCHAR(150),
    @KategoriID INT,
    @YayinciID INT,
    @Fiyat DECIMAL(10,2),
    @Stok INT,
    @CikisYili INT
AS
BEGIN
    INSERT INTO Oyunlar (OyunAdi, KategoriID, YayinciID, Fiyat, Stok, CikisYili)
    VALUES (@OyunAdi, @KategoriID, @YayinciID, @Fiyat, @Stok, @CikisYili);
END;
GO

CREATE OR ALTER PROCEDURE sp_KategoriyeGoreOyunlar
    @KategoriAdi NVARCHAR(50)
AS
BEGIN
    SELECT O.OyunID, O.OyunAdi, K.KategoriAdi, Y.YayinciAdi, O.Fiyat, O.Stok
    FROM Oyunlar O
    INNER JOIN Kategoriler K ON O.KategoriID = K.KategoriID
    INNER JOIN Yayincilar Y ON O.YayinciID = Y.YayinciID
    WHERE K.KategoriAdi = @KategoriAdi;
END;
GO

EXEC sp_KategoriyeGoreOyunlar @KategoriAdi = N'RPG';
GO

-- 6.2. Triggers
CREATE OR ALTER TRIGGER trg_OyunSilininceYorumlariSil
ON Oyunlar
INSTEAD OF DELETE
AS
BEGIN
    DELETE FROM Yorumlar WHERE OyunID IN (SELECT OyunID FROM deleted);
    DELETE FROM SiparisDetay WHERE OyunID IN (SELECT OyunID FROM deleted);
    DELETE FROM Oyunlar WHERE OyunID IN (SELECT OyunID FROM deleted);
END;
GO

CREATE OR ALTER TRIGGER trg_SiparisEkleninceStokDus
ON SiparisDetay
AFTER INSERT
AS
BEGIN
    UPDATE O
    SET O.Stok = O.Stok - I.Adet
    FROM Oyunlar O
    INNER JOIN inserted I ON O.OyunID = I.OyunID;
END;
GO

-- 6.3. Index
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Oyunlar_OyunAdi')
CREATE NONCLUSTERED INDEX IX_Oyunlar_OyunAdi ON Oyunlar (OyunAdi);
GO
