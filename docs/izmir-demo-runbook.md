# DevFest İzmir 2026 Akış Kartı: 40 Dakika, Türkçe Ana Salon

- **Tarih ve Saat:** Cumartesi 5 Aralık 2026, MMO Tepekule Kongre Merkezi, İzmir.
- **Slot:** 40 dakika (planlanan konuşma **33:30**'da biter, **6:30** soru-cevap ve pay kalır).
- **Başlık:** *Backyard Barista on Cloud Run: Flutter & Cloud Run ile Multiplayer AI Oyunu*
- **Deste modu:** `--dart-define=DECK_LANG=tr --dart-define=DECK_CITY=izmir` (26 ana + 1 yedek slayt).
- **Ödüller (Konya ile aynı):** 1. Dash, 2. Google Cloud Gözlük, 3. Sticker Seti.
- **Yedekler:** `slides/build/slides/backyard_barista_deck.pdf` (27 sayfa) ve `slides/build/slides/speaker_notes.md`.

---

## 1. Saat Tablosu (00:00 - 33:30 Konuşma, 33:30 - 40:00 Soru-Cevap)

Yazılı konuşma ipuçları toplam `1.206` SAY kelimesi (`1.383` SAY + NEXT kelimesi: dakikada 140 kelimeyle yaklaşık `9,9 dk`). Kalan süre canlı oyun, yerel Gemma 4 demosu, kod gösterimi ve salon sorularına ayrılmıştır.

| Kronometre | Slaytlar | Bölüm | Süre |
|---|---|---|---|
| `00:00 - 03:30` | 1 - 5 | **Davet ve Tur:** kapak, kim konuşuyor, 4 sahnelik DevFest turu, 3 parçalı harita, şeker mi tuz mu oylaması (İzmir Bomba) | 3 dk 30 sn |
| `03:30 - 08:30` | 6 - 8 | **Tek Canlı Oyun:** 3 adım görseli (30 sn), konuşmacının 2 tepsisi (75 sn), salon QR ile oynar (2,5 dk), skor tablosu donar (30 sn) | 5 dk 00 sn |
| `08:30 - 16:30` | 9 - 15 | **Modelin Cevabı:** 4 araç ve yeşil testler / 5 hata, 5 kural haritası, Kural 1 (guard + bug), Kural 2 (enum + 21 yer + boş cevap) | 8 dk 00 sn |
| `16:30 - 28:30` | 16 - 23 | **Uygulamanın Kendisi:** Kural 3 (`OrderState` + unutulan satır + `identical()`), Kural 4 (`timeout` + Wi-Fi açıkken `OFFLINE_MODE=true` canlı Gemma 4 + Konya 3.581 çağrı kanıtı), Kural 5 (`proxy` + App Check notu + 322 token maliyeti) | 12 dk 00 sn |
| `28:30 - 33:30` | 24 - 26 | **Kapanış ve Podyum:** 2 sütunlu özet ("Tuzu kim yakalayacak? Kod!"), 3 tık podyum ve ödüller (2 dk), kapanış kartı | 5 dk 00 sn |
| `33:30 - 40:00` | 26 | **Soru-Cevap ve Pay:** 6+ dakika rahat soru-cevap (`esratech.com` ve `g.dev/esra` ekranda açık kalır) | 6 dk 30 sn |

**Geç kalırsan (telefondaki kronometreye göre):**

| Kronometre | Durum | Ne kesilir |
|---|---|---|
| `15:30` | Slayt 15 (`/empty-reply`) açılmadı | Slayt 14 (`/enum-feeds-schema`) atlanır, doğrudan boş cevaba geçilir (+1 dk 15 sn). |
| `22:30` | Slayt 20 (`/wifi-off-gemma`) açılmadı | Canlı Gemma sekmesine geçme; 19'dan 21'e atla, Gemma ölçümünü (5,0 - 8,4 sn) sözle ver (+2 dk 30 sn). |
| `27:30` | Slayt 23 (`/cost-honest`) açılmadı | Tek cümle: "En ucuz token hiç harcanmayan tokendır; Konya'da bir tepsi 322 token ölçüldü." (+1 dk). |
| `29:00` | Nerede olursan ol | Stage Navigator'dan `24. Özet: beş kural`. Slayt 24, 25 (podyum) ve 26 asla atlanmaz. |

---

## 2. Sahneden Önce (T-30 ve T-10 dk)

1. Şarj, HDMI adaptörü, telefon hotspot bağlantısı hazır. Ekranı genişlet (slaytlar projektörde, Presenter View laptopta), Rahatsız Etme açık, `caffeinate -dimsu &`.
2. **İzmir sürümünün canlıda olduğunu doğrula** (`feat/izmir-city-edition` PR 39 birleşip Cloud Run'a deploy edildikten sonra):
   - Canlı oyun sekmesini aç: `https://backyard-barista-389486729482.europe-west3.run.app/?remote_city=izmir`
   - Bir tatlı İzmir Bomba servis et, rozetin `Canlı Gemini 3.5 Flash-Lite` olduğunu gör, sekmenin sesini kapat.
   - `?board=prova` ile iki tepsi test et ve tablonun Slayt 8'de göründüğünü doğrula.
   - Sahne tablosunu sıfırla: `python3 tool/reset_leaderboard.py izmir-2026`.
3. **Çevrimdışı Türkçe İzmir destesi (Wi-Fi gerekmez):**
   ```bash
   cd ~/Documents/esradev/devfest-2026-backyard-barista-cloudrun-izmir/slides
   fvm flutter build web --release --no-web-resources-cdn --base-href / --dart-define=DECK_LANG=tr --dart-define=DECK_CITY=izmir
   python3 -m http.server 8107 --bind 127.0.0.1 --directory build/web
   ```
   `http://127.0.0.1:8107` adresini aç, menüden **Presenter View** penceresini ayır ve Baseus kumandanın ileri/geri (`PageDown`/`PageUp`) çalıştığını kontrol et.
4. **Yerel Gemma 4 sekmesi (T-10 dk, Wi-Fi AÇIK KALIR):**
   - `OFFLINE_MODE=true` bulut çağrısını koddan kapatır; **macOS Wi-Fi kapatılmaz**, böylece Slayt 25 Firestore Podium bağlantısı hiç kopmaz.
   - Ollama keep-alive ayarı ve model ısıtma:
     ```bash
     launchctl setenv OLLAMA_KEEP_ALIVE 30m
     brew services restart ollama
     curl -s http://localhost:11434/api/generate -d '{"model":"gemma4:12b-it-qat","prompt":"merhaba","think":false,"stream":false}' > /dev/null
     ollama ps
     ```
   - Yerel oyun sekmesi (`feat/izmir-city-edition` worktree'sinden):
     ```bash
     cd ~/Documents/esradev/devfest-2026-backyard-barista-cloudrun-izmir-game/flutter_client
     fvm flutter run -d chrome --dart-define=DEFAULT_CITY=izmir --dart-define=OFFLINE_MODE=true --dart-define=LOCAL_JUDGE_URL=http://localhost:11434/api/chat
     ```
   - Sahneden önce bir tuzlu İzmir Bomba gönder: `Yerel Gemma 4 (çevrimdışı)` rozetinin 5-8 saniyede geldiğini gör.

---

## 3. Üç Salon Sorusu ve Sessizlik Planı

| Slayt | Soru | Sessizlik ya da beklenmeyen cevap |
|---|---|---|
| 5 (`/sweet-or-salty`) | "A şeker diyenler? B diyenler?" | El say; 3 saniye sonra cevabı göster: "A şeker, B tuz." |
| 11 (`/guard-rule`) | "Kim tuz attı? Kaç yıldız aldınız? O bir yıldızı kim verdi?" | El kalkmazsa: "Ben attım, bir yıldız. Öneri Gemini'den, karar koddan." |
| 21 (`/hall-load-test`) | "Rozetinde Canlı Gemini yazanlar? Yerel JSON Şeması yazanlar?" | İkinci grup boşsa: "Bugün kota sınırına takılmadık; Konya'da 3.581 çağrıda takılmamıştı, düşseydi C planı hazırdı." |
| 24 (`/lesson-recap`) | "Tuzu kim yakalayacak: yapay zeka mı, kod mu?" | 3 saniye bekle, sonra net söyle: "Cevap: kod." |

---

## 4. Sahnede Söylenmeyecekler (Doğrulanmış Sınırlar)

- "Model hiç yanılmıyor" deme: guard yanıldığı durumlar için var.
- 8 sn, 15 sn ve 250 ms sınırdır, ölçüm değil. Ölçümler: Gemini 1,0 - 1,8 sn; yerel Gemma 5,0 - 8,4 sn (12 tepsi, `gemma4:12b-it-qat`, M3 Pro).
- Konya kanıtı (`3.581` `/api/gemini/generate` çağrısı, tamamı HTTP 200, `2026-11-21T11:54Z` dakikasında `341` istek zirvesi) Cloud Logging üzerinden doğrulandı; `322` token ise 20 Kasım Konya tepsisi ölçümüdür (ortalama fatura değil).
- Proxy'de App Check / kimlik kontrolü yok; `nginx limit_req` (`10 r/s`, `burst 20`) kopya başına hız sınırlar.
- `cafe_counter_screen.dart` hâlâ `2.830` satır ve `22` sınıf; düzelen dosya değil state modeli (`OrderState`).
- Yerel Gemma yalnızca sahnedeki laptopta (`localhost:11434`) çalışır; izleyicilerin telefonları ona ulaşamaz.
