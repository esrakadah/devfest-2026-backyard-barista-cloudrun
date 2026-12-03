# DevFest İzmir 2026 Akış Kartı: 40 Dakika, Türkçe Ana Salon (Senior Mimari Sürüm)

- **Tarih ve Saat:** Cumartesi 5 Aralık 2026, MMO Tepekule Kongre Merkezi, İzmir.
- **Slot:** 40 dakika (konuşma **33:00**'da biter, **7:00** soru-cevap kalır; Slayt 5 haritası `4 + 6 + 19 + 11 = 40` dk).
- **Başlık:** *Backyard Barista on Cloud Run: Flutter & Cloud Run ile Multiplayer AI Oyunu*
- **Deste modu:** `--dart-define=DECK_LANG=tr --dart-define=DECK_CITY=izmir` (26 ana + 1 yedek slayt).
- **Ödüller (DevFest İzmir):** 1. Dash, 2. Google Cloud Gözlük, 3. Sticker Seti (slaytlarda `dash_original.png` yer tutucusu var; Cuma İzmir'e varınca gerçek ödül fotoğrafı çekilip `assets/images/izmir_prizes.jpg` ile değiştirilebilir).
- **Yedekler:** `slides/build/slides/backyard_barista_deck.pdf` (27 sayfa) ve `slides/build/slides/speaker_notes.md`.

---

## 1. Saat Tablosu (00:00 - 33:00 Konuşma, 33:00 - 40:00 Soru-Cevap)

| Kronometre | Slaytlar | Bölüm | Süre |
|---|---|---|---|
| `00:00 - 04:00` | 1 - 5 | **Açılış (Kanca önce):** kapak, *Hangisi şeker?* el oylaması (45 sn kanca), kim konuşuyor, 5 durak turu, 40 dk haritası | 4 dk 00 sn |
| `04:00 - 10:00` | 6 - 8 | **Tek Canlı Oyun:** 3 adım görseli + 2 örnek tepsi (2 dk 15 sn), salon QR ile oynar (3 dk), tablo donar (45 sn) | 6 dk 00 sn |
| `10:00 - 17:00` | 9 - 16 | **AI ve Async Sınırı:** 112 test + 5 sınır haritası, Kural 1 Intent-Only BFF (`/api/judge` `78 B` + `thinkingLevel: MINIMAL` + kapalı şema/fail-closed), Kural 2 kilitsiz `OrderEvaluating()` non-`const` lease + `LeaderboardService` write coalescing | 7 dk 00 sn |
| `17:00 - 29:00` | 17 - 23 | **Güvenlik, Dayanıklılık, Ekonomi:** Kural 3 Zero-Auth Firestore kuralları + `127.0.0.1` Workload Identity sidecar, Kural 4 tipli `JudgeAttemptResult` + `A -> B -> C` + 30 sn Circuit Breaker + Wi-Fi açıkken `OFFLINE_MODE=true` canlı Gemma 4 (+ LiteRT-LM / Cloud Run L4 GPU dipnotu) + NAT tek-kova `3.581` Konya kanıtı, Kural 5 token ekonomisi (`4.096+` implicit cache vs `322` token) + Flutter `--wasm` gerçek ölçümü (`902` vs `984 KiB` gzip) | 12 dk 00 sn |
| `29:00 - 33:00` | 24 - 26 | **Özet ve Podyum:** 5 kural tek cevap ("Şakayı model yazar, kararı kodunuz verir"), 3 tık podyum ve ödüller (2,5 dk), QR kapanış kartı | 4 dk 00 sn |
| `33:00 - 40:00` | 26 | **Soru-Cevap:** 7 dakika soru-cevap (`esratech.com` büyük QR ve `g.dev/esra` açık kalır) | 7 dk 00 sn |

**Geç kalırsan (telefondaki kronometreye göre):**

| Kronometre | Durum | Ne kesilir |
|---|---|---|
| `16:00` | Slayt 16 (`/write-coalescing`) açılmadı | Slayt 16 (`LeaderboardService` coalescing) tek cümleyle özetlenip geçilir (+1 dk 15 sn). |
| `23:30` | Slayt 20 (`/wifi-off-gemma`) açılmadı | Canlı Gemma sekmesine geçme; 19'dan 21'e atla, Gemma ölçümünü (5,0 - 8,4 sn) + LiteRT-LM / Cloud Run L4'ü sözle ver (+2 dk 30 sn). |
| `28:00` | Slayt 23 (`/wasm-benchmark`) açılmadı | Tek cümle: "Wasm hamda %11,3 küçük ama gzip ile 984 vs 902 KiB daha ağır; konferans Wi-Fi için JS/CanvasKit seçtik." (+1 dk). |
| `29:30` | Nerede olursan ol | Stage Navigator'dan `24. Özet: beş mimari sınır`. Slayt 24, 25 (podyum) ve 26 asla atlanmaz. |

---

## 2. Sahneden Önce (T-30 ve T-10 dk)

1. Şarj, HDMI adaptörü, telefon hotspot bağlantısı hazır. Ekranı genişlet (slaytlar projektörde, Presenter View laptopta), Rahatsız Etme açık, `caffeinate -dimsu &`.
2. **İzmir sürümünün canlıda olduğunu yalın QR adresiyle doğrula** (Cloud Run deploy sonrası):
   - **Parametresiz** canlı oyun sekmesini aç (QR kodun birebir adresi): `https://backyard-barista-389486729482.europe-west3.run.app` (`?remote_city=izmir` ekleme; varsayılan şehrin `İzmir Bomba` olarak açıldığını ve skor yazımlarının `events/izmir-2026` altına gittiğini gör).
   - Bir tatlı İzmir Bomba servis et; tarayıcı Network sekmesinde isteğin `/api/judge` adresine yalnız ~`78 B` `{cityId, ingredientIds}` olarak gittiğini ve rozetin `Canlı Gemini 3.5 Flash-Lite` olduğunu doğrula, sekmenin sesini kapat.
   - `?board=prova` ile prova yaparsan, deste sekmesini de `http://127.0.0.1:8107/?board=prova` ile açıp test et ve **sahneye çıkmadan önce deste sekmesinden `?board=prova` parametresini kaldırıp yalın `http://127.0.0.1:8107` adresine dön.**
   - Sahne tablosunu sıfırla: `python3 tool/reset_leaderboard.py izmir-2026`.
3. **Çevrimdışı Türkçe İzmir destesi (Wi-Fi gerekmez):**
   ```bash
   cd ~/Documents/esradev/devfest-2026-backyard-barista-cloudrun-izmir/slides
   fvm flutter build web --release --no-web-resources-cdn --base-href / --dart-define=DECK_LANG=tr --dart-define=DECK_CITY=izmir
   python3 -m http.server 8107 --bind 127.0.0.1 --directory build/web
   ```
   `http://127.0.0.1:8107` adresini aç, menüden **Presenter View** penceresini ayır ve Baseus kumandanın hem slayt hem Presenter View odağında ileri/geri (`PageDown`/`PageUp`) ile `B` yedek geçişini kontrol et.
4. **Yerel Gemma 4 sekmesi (T-10 dk, Wi-Fi AÇIK KALIR):**
   - `OFFLINE_MODE=true` bulut çağrısını koddan kapatır; **macOS Wi-Fi kapatılmaz**, böylece Slayt 25 Firestore Podium bağlantısı hiç kopmaz.
   - Ollama keep-alive ayarı (`2h`, 40 dk konuşma boyunca soğumaması için) ve model ısıtma:
     ```bash
     launchctl setenv OLLAMA_KEEP_ALIVE 2h
     brew services restart ollama
     curl -s http://localhost:11434/api/generate -d '{"model":"gemma4:12b-it-qat","prompt":"merhaba","think":false,"stream":false}' > /dev/null
     ollama ps
     ```
   - Yerel oyun sekmesi (aynı Chrome penceresinde sabit sekme olarak port `8108` üzerinde servis et):
     ```bash
     cd ~/Documents/esradev/devfest-2026-backyard-barista-cloudrun-izmir-game/flutter_client
     fvm flutter build web --release --no-web-resources-cdn --dart-define=DEFAULT_CITY=izmir --dart-define=OFFLINE_MODE=true --dart-define=LOCAL_JUDGE_URL=http://localhost:11434/api/chat
     python3 -m http.server 8108 --bind 127.0.0.1 --directory build/web
     ```
   - `http://127.0.0.1:8108` sekmesinde bir tuzlu İzmir Bomba gönder: `Yerel Gemma 4 (çevrimdışı)` rozetinin 5-8 saniyede geldiğini gör.

---

## 3. Dört Salon Sorusu ve Sessizlik Planı

| Slayt | Soru | Sessizlik ya da beklenmeyen cevap |
|---|---|---|
| 2 (`/sweet-or-salty`) | "A şeker diyenler? B diyenler?" | El say; 3 saniye sonra cevabı göster: "A şeker, B tuz." |
| 11 (`/guard-rule`) | "API key'i nginx'e saklasam açık LLM relay biter mi?" | El kalkmazsa: "Bitmez; çünkü eski `/api/gemini/generate` serbest prompt paslıyordu. Yeni `/api/judge` ise yalnız 78 byte'lık `{cityId, ingredientIds}` kabul eder." |
| 21 (`/hall-load-test`) | "Rozetinde Canlı Gemini yazanlar? Yerel JSON Şeması yazanlar?" | İkinci grup boşsa: "Bugün Circuit Breaker açılmadı; 429 fırtınasında 2 denemeden sonra 30 sn boyunca 0 ms yerel düşüş devredeydi." |
| 24 (`/lesson-recap`) | "Tuzu kim yakalayacak: yapay zeka mı, kod mu?" | 3 saniye bekle, sonra net söyle: "Cevap: kod." |

---

## 4. Doğrulanmış Teknik Sınırlar (Sahnede Söylenmeyecekler / Çerçeve)

- `/api/judge` BFF yalın `{cityId, ingredientIds}` (`78 B`) alır; eski `/api/gemini/generate` (`1.583 B`) ile kıyaslandığında %95 daha küçük ve serbest prompt enjeksiyonuna (`HTTP 400`) kapalıdır.
- Gemini `3.5 Flash-Lite` için `thinkingConfig: {"thinkingLevel": "MINIMAL"}` kullanılır; eski sayısal `thinkingBudget` bu modelde hata verir.
- `JudgeCircuitBreaker` yalnız altyapı/hız kesintilerinde (`JudgeAttemptRateLimited`, `JudgeAttemptTimedOut`) 2 ardışık hata sonrası 30 sn açılır; deterministik `422 guard_rejected` veya şema hataları devreyi açmaz.
- `firestore.rules` sıfır girişli oyun için `updatedAt == request.time`, sabit `startedAt`, `rounds <= 1 + elapsedSeconds / 3` ve `allow delete: if false` zorunlu kılar; reset işlemi Cloud Run içinde `127.0.0.1:8081` Workload Identity sidecar'ı (`admin_api.py`, `hmac.compare_digest`) ile çalışır.
- Flutter Web ölçümü (`flutter_client`, 1 Ara 2026): JS/CanvasKit `49,6 sn`, `main.dart.js` `2,94 MiB` (`902 KiB` gzip); `--wasm` `64,2 sn` (0 paket engeli), `.wasm + .mjs` `2,61 MiB` ham (-11,3%) / `984 KiB` gzip (+9,1%) + `3,4 MiB` `skwasm.wasm` ve COOP/COEP gereksinimi.
- Konya kanıtı (`3.581` çağrı, tamamı HTTP 200, `2026-11-21T11:54Z` dakikasında `341` istek zirvesi) Cloud Logging üzerinden doğrulandı; `322` token ise 20 Kasım Konya tepsisi ölçümüdür. Implicit Context Caching için `>= 4.096` token sabit önek gerekir.
- Gemma 4 (`gemma4:12b-it-qat`, `think: false`) yalnız konuşmacı laptopunda `localhost:11434` üzerinde çalışır (12 tepside 5,0 - 8,4 sn); 2026 gerçek ürün alternatifi istemcide LiteRT-LM (`.litertlm`, `E2B/E4B` 0,8 - 1,5 GB / WebGPU) veya sunucuda Cloud Run L4 GPU sidecar'ıdır.
