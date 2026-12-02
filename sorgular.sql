-- Veteriner Klinik Yönetim Sistemi - Örnek Sorgular (SQLite 3)
-- Tüm sorgular SELECT'tir; veriyi değiştirmez.

-- 1. Muayene listesi: sahip, hayvan, veteriner, ücret (posterdeki sorgu)
SELECT s.Ad, s.Soyad, h.Ad AS Hayvan, v.Soyad AS Veteriner, m.Ucret
FROM Muayene m
JOIN Hayvan h    ON m.HayvanNo = h.HayvanNo
JOIN Sahip s     ON h.SahipNo = s.SahipNo
JOIN Veteriner v ON m.VeterinerNo = v.VeterinerNo
ORDER BY m.MuayeneNo;

-- 2. Hayvanların türü, sahibi ve bugünkü yaşı (türetilmiş öznitelik: Yas)
SELECT h.Ad AS Hayvan, t.TurAdi AS Tur, h.Irk,
       s.Ad || ' ' || s.Soyad AS Sahip,
       CAST(strftime('%Y', 'now', 'localtime') AS INTEGER)
       - CAST(strftime('%Y', h.DogumTarihi) AS INTEGER)
       - (strftime('%m-%d', 'now', 'localtime') < strftime('%m-%d', h.DogumTarihi)) AS Yas
FROM Hayvan h
JOIN Tur t   ON h.TurNo = t.TurNo
JOIN Sahip s ON h.SahipNo = s.SahipNo
ORDER BY h.Ad;

-- 3. Birden fazla hayvanı olan sahipler (GROUP BY + HAVING)
SELECT s.Ad, s.Soyad, COUNT(*) AS HayvanSayisi
FROM Sahip s
JOIN Hayvan h ON h.SahipNo = s.SahipNo
GROUP BY s.SahipNo, s.Ad, s.Soyad
HAVING COUNT(*) > 1;

-- 4. Tür başına hayvan sayısı (hayvanı olmayan tür de görünür)
SELECT t.TurAdi, COUNT(h.HayvanNo) AS HayvanSayisi
FROM Tur t
LEFT JOIN Hayvan h ON h.TurNo = t.TurNo
GROUP BY t.TurNo, t.TurAdi
ORDER BY HayvanSayisi DESC, t.TurAdi;

-- 5. Veteriner başına muayene sayısı, toplam ve ortalama ücret
SELECT v.Ad || ' ' || v.Soyad AS Veteriner,
       COUNT(m.MuayeneNo)         AS MuayeneSayisi,
       COALESCE(SUM(m.Ucret), 0)  AS ToplamUcret,
       ROUND(AVG(m.Ucret), 2)     AS OrtalamaUcret
FROM Veteriner v
LEFT JOIN Muayene m ON m.VeterinerNo = v.VeterinerNo
GROUP BY v.VeterinerNo, v.Ad, v.Soyad
ORDER BY ToplamUcret DESC;

-- 6. Borcu kalan muayeneler (görünüm + JOIN)
SELECT f.MuayeneNo, s.Ad || ' ' || s.Soyad AS Sahip, f.Hayvan,
       f.Ucret, f.Odenen, f.Kalan
FROM v_FaturaOzeti f
JOIN Muayene m ON m.MuayeneNo = f.MuayeneNo
JOIN Hayvan h  ON h.HayvanNo = m.HayvanNo
JOIN Sahip s   ON s.SahipNo = h.SahipNo
WHERE f.Kalan > 0
ORDER BY f.Kalan DESC;

-- 7. Aylara göre tahsilat
SELECT strftime('%Y-%m', Tarih) AS Ay,
       COUNT(*) AS OdemeSayisi, SUM(Tutar) AS Tahsilat
FROM Odeme
GROUP BY Ay
ORDER BY Ay;

-- 8. Ödeme yöntemine göre tahsilat
SELECT OdemeYontemi, COUNT(*) AS OdemeSayisi, SUM(Tutar) AS Toplam
FROM Odeme
GROUP BY OdemeYontemi
ORDER BY Toplam DESC;

-- 9. Aşı takvimi (türetilmiş öznitelik: SonrakiTarih)
--    Her hayvan ve aşı için son uygulama esas alınır.
SELECT h.Ad AS Hayvan, a.AsiAdi,
       MAX(k.UygulamaTarihi) AS SonUygulama,
       date(MAX(k.UygulamaTarihi), '+' || a.TekrarGunu || ' days') AS SonrakiTarih,
       CASE WHEN date(MAX(k.UygulamaTarihi), '+' || a.TekrarGunu || ' days')
                 < date('now', 'localtime')
            THEN 'Gecikti' ELSE 'Güncel' END AS Durum
FROM AsiKaydi k
JOIN Hayvan h ON h.HayvanNo = k.HayvanNo
JOIN Asi a    ON a.AsiNo = k.AsiNo
GROUP BY h.HayvanNo, h.Ad, a.AsiNo, a.AsiAdi, a.TekrarGunu
ORDER BY SonrakiTarih, h.Ad;

-- 10. Reçete dökümü (M:N ilişki: Muayene - Ilac)
SELECT m.MuayeneNo, h.Ad AS Hayvan, m.Tani, i.IlacAdi,
       r.Doz, r.SureGun, r.Adet
FROM Recete r
JOIN Muayene m ON m.MuayeneNo = r.MuayeneNo
JOIN Hayvan h  ON h.HayvanNo = m.HayvanNo
JOIN Ilac i    ON i.IlacNo = r.IlacNo
ORDER BY m.MuayeneNo, i.IlacAdi;

-- 11. Hiç aşı kaydı olmayan hayvanlar (alt sorgu: NOT EXISTS)
SELECT h.Ad AS Hayvan, t.TurAdi AS Tur
FROM Hayvan h
JOIN Tur t ON t.TurNo = h.TurNo
WHERE NOT EXISTS (SELECT 1 FROM AsiKaydi k WHERE k.HayvanNo = h.HayvanNo);

-- 12. Ücreti genel ortalamanın üstünde olan muayeneler (skaler alt sorgu)
SELECT m.MuayeneNo, h.Ad AS Hayvan, m.Tani, m.Ucret
FROM Muayene m
JOIN Hayvan h ON h.HayvanNo = m.HayvanNo
WHERE m.Ucret > (SELECT AVG(Ucret) FROM Muayene)
ORDER BY m.Ucret DESC;
