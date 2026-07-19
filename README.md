# NovaStore E-Ticaret Veri Yönetim Sistemi

## 1. Projenin amacı

Bu proje, SQL Server öğrenirken kullanmak için hazırlanmış basit bir e-ticaret veritabanı çalışmasıdır. Tablolar, ilişkiler, örnek veriler ve birkaç rapor sorgusu içerir.

## 2. Dosyalar

- `NovaStoreDB_Projesi.sql`: Ana SQL scripti.
- `README.md`: Kısa kullanım bilgisi.

## 3. SQL Server Management Studio ile çalıştırma

1. SQL Server Management Studio'yu açıp bir SQL Server'a bağlanın.
2. `NovaStoreDB_Projesi.sql` dosyasını açın.
3. Tüm scripti seçip **Execute** ile çalıştırın.
4. Sonuç sekmelerinden raporları ve doğrulama sorgularını inceleyin.

Script tekrar çalıştırılabilir. `NovaStoreDB` veritabanını tamamen silmez, önce bu projeye ait view ve tabloları kaldırıp tekrar oluşturur.

## 4. Script bölümleri

Scriptte veritabanı ve tablolar oluşturulur, örnek veriler eklenir. Daha sonra 6 rapor sorgusu, `dbo.vw_SiparisOzet` view'i ve birkaç kontrol sorgusu çalışır.

## 5. Projenin ilişkisel yapısı

Aşağıdaki görsel, oluşturulan tabloları ve aralarındaki primary key / foreign key ilişkilerini gösterir.

![NovaStoreDB ilişkisel tablo yapısı](NovaStoreDB_Iliskisel_Yapi.png)

Bu görselde `Categories-Products`, `Customers-Orders`, `Orders-OrderDetails` ve `Products-OrderDetails` bağlantıları gösterilmiştir.

## 6. Yedekleme komutu

Yedekleme komutu varsayılan olarak yorum satırındadır. Böylece `C:\Yedek` klasörü veya izinleri hazır değilse eğitim scripti hata vermez. Yedek almak istediğinizde komutun yorum işaretlerini kaldırın.

## 7. Yedek klasörü ve izin uyarısı

`C:\Yedek` klasörü önceden oluşturulmalı ve SQL Server servis hesabına bu klasöre yazma izni verilmelidir. Aksi durumda `BACKUP DATABASE` komutu başarısız olur.
