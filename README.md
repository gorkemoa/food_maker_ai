# ☕ GustoAI: Smart Recipe & Beverage Assistant

GustoAI, kullanıcıların ellerindeki malzemelere, zamanlarına ve yetenek seviyelerine göre yapay zeka destekli içecek ve yemek tarifleri üreten premium bir mobil uygulamadır. 

Özellikle iOS ekosisteminden ilham alan minimalist, elit ve akıcı arayüzü sayesinde kullanıcıya "native" bir uygulama hissiyatı verir. Tamamen yerel (local) çalışan veri yapısı sayesinde hızlıdır ve kullanıcı gizliliğini ön planda tutar.

---

## 🌟 Öne Çıkan Özellikler

* **Yapay Zeka Destekli Tarif Üretimi:**
  * **Kolay (Pratik):** Neredeyse hiç malzeme gerektirmeyen (Örn: Granül kahve, su, şeker).
  * **Orta (Ev/Market):** Standart mutfak veya market malzemeleriyle yapılabilen tarifler.
  * **Zor (Gurme):** Daha kompleks, barista veya şef dokunuşu isteyen üst düzey tarifler.
* **Kişiselleştirilmiş Deneyim:** * "Süte alerjim var", "Elimde sadece çikolata şurubu var" gibi ekstra girdilerle tarifi anında şekillendirme.
* **Geri Bildirim Sistemi:** Üretilen tarifleri beğenme / beğenmeme ve yapay zekayı bir sonraki tarif için eğitme.
* **Premium UI/UX:** Cupertino tasarım diliyle harmanlanmış, göz yormayan, profesyonel ve sade (Apple tarzı) arayüz.
* **Çoklu Dil Desteği:** 6 farklı dilde global kullanım (Türkçe, İngilizce, Almanca, İspanyolca, Portekizce, Endonezyaca).
* **Yerel Veritabanı:** Favoriler, geçmiş aramalar ve tercihler sadece kullanıcının cihazında (Local Storage) tutulur.

---

## 🛠 Kullanılan Teknolojiler

* **Framework:** Flutter (iOS ve Android)
* **Mimari:** MVVM (Model - View - ViewModel)
* **Tasarım Dili:** Cupertino & Özel Premium UI Bileşenleri
* **Yerel Depolama:** Hive / SharedPreferences (Hızlı ve güvenilir yerel veri yönetimi için)
* **Yapay Zeka Entegrasyonu:** grok 4.1 fast thinking
* **Durum Yönetimi (State Management):** Provider / Riverpod

---

## 📂 Klasör Yapısı (Basitleştirilmiş MVVM)

Proje, gereksiz karmaşadan uzak, sadece 4 ana klasörden oluşan temiz bir MVVM mimarisiyle inşa edilmiştir:

```text
lib/
├── models/         # Veri yapıları (Örn: RecipeModel, UserModel, AIResponse)
├── views/          # Arayüz sayfaları ve UI bileşenleri (Örn: HomeView, RecipeDetailView)
├── viewmodels/     # İş mantığı ve state yönetimi (Örn: HomeViewModel, AIViewModel)
└── services/           # Ortak servisler (LocalDB, API, Çoklu Dil, Tema ve Sabitler)