# Veteriner Klinik Yönetim Sistemi

Veteriner klinikleri için SQLite 3 ile hazırlanmış ilişkisel veri tabanı tasarımı.

**Hazırlayan:** [SerpensCaudas](https://github.com/SerpensCaudas)

10 tablo · 9 yabancı anahtar · 1 görünüm · 46 örnek kayıt · 12 örnek sorgu

## ER Diyagramı

```mermaid
erDiagram
    Sahip ||--o{ Hayvan : "sahibidir"
    Tur ||--o{ Hayvan : "türüdür"
    Hayvan ||--o{ Muayene : "olur"
    Veteriner ||--o{ Muayene : "eder"
    Muayene ||--o{ Odeme : "ödenir"
    Hayvan ||--o{ AsiKaydi : "aşılanır"
    Asi ||--o{ AsiKaydi : "uygulanır"
    Muayene ||--o{ Recete : "reçete yazılır"
    Ilac ||--o{ Recete : "yazılır"

    Sahip {
        INTEGER SahipNo PK
        TEXT Ad
        TEXT Soyad
        TEXT Email UK
        TEXT Telefon UK
        TEXT Adres
    }
    Tur {
        INTEGER TurNo PK
        TEXT TurAdi UK
    }
    Hayvan {
        INTEGER HayvanNo PK
        TEXT Ad
        TEXT Irk
        TEXT Cinsiyet
        DATE DogumTarihi
        TEXT MikroCipNo UK
        INTEGER SahipNo FK
        INTEGER TurNo FK
    }
    Veteriner {
        INTEGER VeterinerNo PK
        TEXT Ad
        TEXT Soyad
        TEXT UzmanlikAlani
        TEXT Telefon UK
    }
    Muayene {
        INTEGER MuayeneNo PK
        DATETIME MuayeneTarihi
        TEXT Sikayet
        TEXT Tani
        DECIMAL Ucret
        INTEGER HayvanNo FK
        INTEGER VeterinerNo FK
    }
    Odeme {
        INTEGER OdemeNo PK
        DATE Tarih
        DECIMAL Tutar
        TEXT OdemeYontemi
        INTEGER MuayeneNo FK
    }
    Asi {
        INTEGER AsiNo PK
        TEXT AsiAdi UK
        INTEGER TekrarGunu
        REAL Ucret
    }
    AsiKaydi {
        INTEGER AsiKayitNo PK
        DATE UygulamaTarihi
        TEXT PartiNo
        INTEGER HayvanNo FK
        INTEGER AsiNo FK
    }
    Ilac {
        INTEGER IlacNo PK
        TEXT IlacAdi UK
        TEXT Form
        DECIMAL BirimFiyat
        INTEGER StokAdedi
    }
    Recete {
        INTEGER ReceteNo PK
        TEXT Doz
        INTEGER SureGun
        INTEGER Adet
        INTEGER MuayeneNo FK
        INTEGER IlacNo FK
    }
```

Türetilmiş öznitelikler saklanmaz, sorguyla hesaplanır: `Yas` (Hayvan), `SonrakiTarih` (AsiKaydi), `Kalan` (Muayene, `v_FaturaOzeti` görünümü).

## Dosyalar

| Dosya | İçerik |
|---|---|
| [veteriner_klinik.sql](veteriner_klinik.sql) | Tablolar, görünüm ve örnek veriler |
| [veteriner_proje.db](veteriner_proje.db) | Hazır SQLite veri tabanı |
| [sorgular.sql](sorgular.sql) | 12 örnek sorgu |
| [poster.pdf](poster.pdf) | Proje posteri (A3) |

## Kurulum

```bash
sqlite3 yeni.db < veteriner_klinik.sql
sqlite3 -header -column yeni.db < sorgular.sql
```

`veteriner_klinik.sql` boş bir veri tabanında çalıştırılmalıdır. Yabancı anahtar denetimi SQLite'ta bağlantıya özeldir; her bağlantıda `PRAGMA foreign_keys = ON;` çalıştırın.

## Poster

![Proje posteri](poster.png)

## Bilinen sınırlar

- `v_FaturaOzeti` yalnızca muayene ücretini kapsar; aşı ve ilaç bedelleri dahil değildir.
- Fazla ödeme ve stok aşımı veri tabanında engellenmez.

Örnek kayıtlar kurgusaldır.
