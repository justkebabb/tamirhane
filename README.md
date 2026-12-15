# Tamirhane

Çağın İletişim'in servis kayıt uygulaması. Telefonda ve bilgisayarda aynı kayıtları gösterir.

- **Sayfa:** GitHub Pages (bu repo). Kayıtlar bu repoda **durmaz**.
- **Kayıtlar:** Supabase (ücretsiz plan), yalnızca dükkan hesabıyla giriş yapan görebilir.
- **Dolar kuru:** `.github/workflows/kur.yml` her iş günü Merkez Bankası'nın döviz satış kurunu `kur.json`'a yazar. Uygulama bu dosyayı okur; alınamazsa kur elle girilir.
- **Yazdır:** Normal tarayıcıda yazıcı penceresini doğrudan açar.
- **Müşteri takip linki:** "Haber ver" mesajlarındaki link `takip.html`'i açar. Müşteri yalnızca kendi cihazını, durumunu ve tarihleri görür. Her kaydın anahtarı veritabanında rastgele üretilir (`supabase/takip.sql`); kayıt numarasından tahmin edilemez.

## Kurulum sırası

### Supabase
1. supabase.com'da hesap aç, **New project** de. Bölge olarak Frankfurt (Central EU) seç. Veritabanı şifresini bir yere not et.
2. **Authentication > Users > Add user > Create new user**: dükkan için bir e-posta ve yeni bir şifre yaz (en az 6 karakter), **Auto Confirm User** işaretli olsun. Bu repo herkese açık olacağı için kişisel e-postanı değil, dükkana ayrı bir adres kullan.
3. **Authentication > Sign In / Providers** bölümünde **Allow new users to sign up** seçeneğini kapat. Böylece başka kimse hesap açamaz.
4. **SQL Editor**'e `supabase/kurulum.sql` dosyasının içeriğini yapıştır, iki yerdeki `DUKKAN_EPOSTASI` yazısını 2. adımdaki e-postayla değiştir ve **Run** de. Ardından `supabase/takip.sql` dosyasını da aynı şekilde çalıştır (müşteri takip linki için).
5. **Project Settings > API** bölümünden **Project URL** ve **anon public** anahtarını kopyala.

### GitHub
6. `tamirhane` adında **Public** bir repo aç (ücretsiz GitHub Pages public repo ister; kayıtlar repoda değil, Supabase'de).
7. Bu klasördeki dosyaları repoya yükle.
8. `config.js` içindeki üç bilgiyi doldur: Project URL, anon public anahtar, dükkan e-postası.
9. **Settings > Pages**: Source = *Deploy from a branch*, Branch = `main`, klasör = `/ (root)`. Adres: `https://KULLANICI-ADIN.github.io/tamirhane/`
10. **Settings > Actions > General > Workflow permissions**: *Read and write permissions* seç. Sonra **Actions** sekmesinde **TCMB dolar kuru > Run workflow** ile kuru bir kez çek.

### Kayıtları taşıma
11. Eski Tamirhane'de **Ayarlar > Yedek indir** de (JSON dosyası iner).
12. Yeni adreste giriş yap. Kurulum ekranında **Yedek dosyasını yükle** ile bu dosyayı seç ve onayla.
13. Servis listesindeki kayıt sayısını eski uygulamayla karşılaştır. Tutuyorsa bundan sonra yalnızca yeni adresi kullan; eski Tamirhane yedek olarak olduğu gibi kalır.
14. iPhone'da Safari ile adresi açıp **Paylaş > Ana Ekrana Ekle** de.

## Bilmen gerekenler
- Supabase ücretsiz planda **otomatik yedek yok**. Haftada bir **Ayarlar > Yedek indir** deyip dosyayı sakla.
- Proje 7 gün hiç kullanılmazsa Supabase onu duraklatır; panelden tek tıkla yeniden açılır. Her gün kullanılınca sorun olmaz.
- Şifreyi uygulamada **Ayarlar > Şifreyi Değiştir**'den değiştirebilirsin.
