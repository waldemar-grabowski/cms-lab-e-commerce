# Audyt L8: lista kontrolna (31.12.2026)

Sklep testowy na `localhost:8084`. Testy wykonane z pomocą asystenta AI (Claude Code): żądania HTTP i tymczasowe konta `klient` i `redaktor`, usunięte po teście.

## A01: kontrola dostępu

| Próba | Klient | Redaktor | Gość |
|---|---|---|---|
| Użytkownicy, wtyczki, ustawienia, eksport danych, WPScan | odmowa | odmowa | przekierowanie do logowania (sprawdzone dla Użytkowników) |
| Zamówienia w kokpicie | odmowa (HTTP 500, strona błędu) | odmowa (HTTP 500) | nie sprawdzano |
| Cudze zamówienie 49 w „Moim koncie” i na stronie potwierdzenia | brak danych | brak danych | brak danych |
| Zamówienie 49 przez REST API | 403 | 403 | 401 (`wc/v3`) |
| Lista wpisów w kokpicie | odmowa | dostęp (zgodny z rolą) | nie sprawdzano |

Wynik: nie znaleziono obejścia. Sprawdzono tylko zamówienie 49, należące do `admin`. Rola Kierownik sklepu nie była testowana.

Dodatkowo (31.12.2026): dwa tymczasowe konta klientów. Klient B i gość nie zobaczyli zamówienia klienta A (nr 54, usunięte po teście) w „Moim koncie”, pod adresem potwierdzenia ani przez REST API. `/wp-json/wp/v2/users` pokazuje login `admin`.

## Injection i XSS

| Test | Wynik |
|---|---|
| Wyszukiwarka: dwa ładunki XSS i `' OR 1=1--` | brak niezakodowanego ładunku w odpowiedzi, brak błędów SQL |
| Recenzja od klienta z `<script>` i `<img onerror>` | znaczniki usunięte, zapisany sam tekst, recenzja czekała na moderację |
| Formularze checkoutu i „Moje konto” | **nie testowano** |

## Błędna konfiguracja

| Punkt | Wynik |
|---|---|
| Debug | `WP_DEBUG` wyłączony, brak `debug.log` |
| Listowanie katalogów | `uploads/` i `wc-logs/` 403, `plugins/` pusta strona |
| `wp-config.php`, `xmlrpc.php` | 403 |
| `readme.html` | **dostępny (200)** |
| Nazwy użytkowników | **widoczne** przez `/wp-json/wp/v2/users` i `/?author=1` |
| Domyślne konta | login `admin` istnieje; słabe hasło zmienione. Świeża instalacja z compose losuje hasło, baza ma domyślne hasła (port bazy nie jest wystawiony) |
| Nagłówki | dodane, CSP w Report-Only; `X-Powered-By` zdradza wersję PHP |
| WP-Cron | **nie działa** w kontenerze (adres `localhost:8084` jest w nim nieosiągalny) |

## Podatne komponenty (G1)

WPScan: brak znanych podatności w WordPressie 7.2, 4 wtyczkach i 2 motywach. Zgłoszone: słabe hasło (naprawione) i brak HTTPS (praca lokalna).

## RODO

| Wymaganie | Stan |
|---|---|
| Polityka prywatności | jest. Braki: konkretne okresy przechowywania, odbiorcy danych. Wzmiankę o analityce usunięto 31.12.2026 |
| Baner cookies z blokadą skryptów | brak. Śledzenie źródła zamówień w WooCommerce (ciasteczka `sbjs_*`) wyłączone 31.12.2026. Po zmianie 5 stron odwiedzonych bez dodawania do koszyka i logowania nie ustawiło ciasteczek |
| Eksport i usunięcie danych | są w WordPressie (Narzędzia), samego eksportu nie uruchamiano |
| Automatyczne usuwanie starych danych | nieustawione w WooCommerce |

Baneru nie dodano: sklep po tej zmianie ma korzystać tylko z ciasteczek niezbędnych (koszyk, logowanie). Jeśli dojdzie analityka lub marketing, potrzebna będzie zgoda.

### Dostawcy a umowy powierzenia

Obecnie sklep działa lokalnie, bez hostingu, poczty, kuriera i bramki płatności. Do sprawdzenia przed wdrożeniem:

| Dostawca | Dane | Umowa powierzenia |
|---|---|---|
| Hosting (do wyboru) | wszystkie dane sklepu i logi | wymagana |
| Poczta transakcyjna (do wyboru) | e-mail, treść zamówienia | wymagana |
| Kurier (do wyboru) | imię, nazwisko, adres, telefon | zwykle odrębny administrator, do weryfikacji |
| Biuro rachunkowe | dane z faktur | zwykle wymagana |
| Gravatar (Automattic) | skrót adresu e-mail, IP przeglądarki | opisać w polityce lub wyłączyć awatary |

### Szkic rejestru czynności

Okresy to propozycje do weryfikacji.

| Czynność i cel | Kategorie danych | Odbiorcy | Okres |
|---|---|---|---|
| Realizacja zamówień | imię, nazwisko, adres, e-mail, telefon, zamówienie | hosting, poczta, kurier | do przedawnienia roszczeń |
| Księgowość | dane z faktur | biuro rachunkowe, urząd skarbowy | 5 lat od końca roku podatkowego |
| Konta użytkowników | login, e-mail, profil, historia | hosting | do usunięcia konta |
| Recenzje | podpis, e-mail, IP, treść | hosting, Gravatar | do usunięcia recenzji |
| Bezpieczeństwo (limit logowań, logi) | IP, login, czas | hosting | np. do 90 dni |

## Licencje

### Fonty (z motywu Twenty Twenty-Five)

| Font | Licencja | Źródło |
|---|---|---|
| Manrope | SIL OFL 1.1 | https://github.com/sharanda/manrope |
| Fira Code | SIL OFL 1.1 | https://github.com/tonsky/FiraCode |

### Zdjęcia produktów

Zdjęcia wygenerowane przez AI w ChatGPT.

(1) Regulamin OpenAI dla Europy (https://openai.com/policies/eu-terms-of-use/): w relacji użytkownik–OpenAI prawa do wyników należą do użytkownika, o ile pozwala na to prawo. Obraz wygenerowany przez AI może nie być chroniony prawem autorskim, a podobne wyniki mogą dostać inne osoby.

| Produkt | Plik | Źródło / narzędzie | Licencja |
|---|---|---|---|
| Katalog wystawy 2026 | Future-Streetwear_-Exhibition-Catalog.jpeg | wygenerowane w ChatGPT (OpenAI) | wg regulaminu OpenAI (1) |
| Bluza Oni | Black-Hoodie-Studio-Product-Shot.png | wygenerowane w ChatGPT (OpenAI) | wg regulaminu OpenAI (1) |
| T-Shirt Japan, wzór 1 | Oni-Mask-Sakura-Streetwear-T-Shirt-3.jpeg | wygenerowane w ChatGPT (OpenAI) | wg regulaminu OpenAI (1) |
| T-Shirt Japan, wzór 2 | Tokyo-Oni-Streetwear-T-Shirt-1.jpeg | wygenerowane w ChatGPT (OpenAI) | wg regulaminu OpenAI (1) |
| Cargo Urban Tech | Tactical-Black-Cargo-Jogger-Pants-2.png | wygenerowane w ChatGPT (OpenAI) | wg regulaminu OpenAI (1) |
| Geometria Cargo | Geometric-Black-Cargo-Joggers-1.png | wygenerowane w ChatGPT (OpenAI) | wg regulaminu OpenAI (1) |
| Abstrakcja | Abstract-Navy-Red-and-White-Hoodie-2.jpeg | wygenerowane w ChatGPT (OpenAI) | wg regulaminu OpenAI (1) |
| Geometria | Geometric-Black-and-White-Hoodie-1-Medium.jpeg | wygenerowane w ChatGPT (OpenAI) | wg regulaminu OpenAI (1) |

W bibliotece są też pliki nieprzypisane do produktów (m.in. `katalog.jpg`, `Black-Cargo-Pants-Product-Shot.png`, `Black-Crew-Neck-T-Shirt-Mockup.png`). Należy je opisać lub usunąć.
