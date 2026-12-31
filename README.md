# Sklep testowy (WooCommerce)

Sklep na zajęcia z CMS, L6, L7 i L8. Start z gołego WordPressa w Dockerze, nie z Playgroundu. WooCommerce doinstalowany do tej instancji.

WooCommerce, bo to sklep i blog w jednym: reklama i sprzedaż na tej samej stronie.

## Uruchomienie

    git clone <adres-repozytorium> && cd <folder>
    docker compose up -d
    docker compose --profile setup run --rm wpcli

Strona: http://localhost:8084. Panel: http://localhost:8084/wp-admin, login `admin`, hasło losowe, wypisane raz przez drugą komendę (`Admin password: ...`). Inny port lub własne hasło: skopiuj `.env.example` do `.env` przed pierwszym startem. `docker compose down` zostawia dane, `docker compose down -v` kasuje bazę i rdzeń. `wp-content` w folderze projektu zostaje.

Do gita idzie własny kod. WooCommerce, domyślne motywy, uploady i język są w `.gitignore`. Główny `.htaccess` jest w wolumenie kontenera, nie w repo.

## Katalog

Kategorie: Bluzy (3), Spodnie (2), Koszulki (1), Katalogi (1). Pięć produktów prostych i dwa wariantowe. Stan i SKU wariantu są na wariacji, nie na rodzicu.

| Produkt | Typ | SKU | VAT | Cena | Stan |
|---|---|---|---|---|---|
| Geometria | prosty | BLU-GEO-01 | 23% | 199,99, promocja 149,99 do 1.01.2027 | 19 |
| Abstrakcja | prosty | BLU-ABS-01 | 23% | 199,99 / 149,99 | 13 |
| Geometria Cargo | prosty | SPO-GEO-01 | 23% | 149 | 10 |
| Cargo Urban Tech | prosty | SPO-CUT-01 | 23% | 149 / 120 | 8 |
| Katalog wystawy 2026 | prosty | KAT-2026 | 5% | 39 | 25 |
| T-Shirt Japan | wariantowy, wzór | 100100 | 23% | na wariacjach | na wariacjach |
| Wzor 1 / Wzor 2 | wariacje | TSJ-WZOR-1, TSJ-WZOR-2 | po rodzicu | 100 / 79 | 11 i 7 |
| Bluza Oni | wariantowy, S/M/L | BLU-ONI-01 | 23% | na wariacjach | na wariacjach |
| S / M / L | wariacje | BLU-ONI-S, M, L | po rodzicu | 129, 129, 139 | 10, 8, 6 |

Pusta klasa podatkowa to domyślne 23%. Katalog ma klasę 5%. Kupon `CMSLAB`: 20% na Bluzy, limit 1 na klienta, do 17.01.2027. Użyty w zamówieniu 50.

## Wysyłka, płatności, zamówienia

Strefa Polska: Flat rate 15,99 zł, odbiór osobisty w Poznaniu 0 zł, darmowa dostawa od 250 zł. Płatności: przelew bankowy i płatność przy odbiorze.

Strony: Regulamin (warunki zamówienia), Prawo odstąpienia (zwroty), Polityka prywatności. Teksty z AI.

Dwa zamówienia testowe złożyłem na koncie `admin`. Zrzuty w [`zrzuty/`](zrzuty/): koszyk, checkout i potwierdzenie dla 49 (`01`–`03`) oraz dla 50 (`04`–`06`).

| ID | Status | Suma | Płatność | Zawartość |
|---|---|---|---|---|
| 49 | on-hold | 244,98 | przelew | T-Shirt Japan – Wzor 1, Abstrakcja, Flat rate |
| 50 | processing | 239,98 | przy odbiorze | Abstrakcja, Geometria, odbiór w Poznaniu, kupon cmslab |

## WooCommerce vs PrestaShop 9

Kolumna Woo jest z tego sklepu. Kolumnę Presta wziąłem z karty L6 i z informacji o wydaniu 9.0. PrestaShopu nie uruchamiałem.

| Kryterium | WooCommerce | PrestaShop 9 |
|---|---|---|
| Architektura | Wtyczka WordPressa | Osobna aplikacja, Symfony 6.4 |
| Środowisko | Docker, localhost:8084 | Karta: Codespaces + Docker |
| Warianty | Cena, SKU i stan na wariacji | Kombinacje, to samo na kombinację |
| Motyw / checkout | Twenty Twenty-Five, checkout blokowy | Hummingbird, Bootstrap 5 |
| API | Store API, `/wp-json/wc/store/v1/products` | Admin API (API Platform) |
| Rozszerzenia | WooCommerce, Two Factor, Limit Login Attempts | Moduły |
| Blog | Wpisy i sklep w jednym kokpicie | Sklep natywny, blog nie jest rdzeniem |
| Serwer | PHP 8.3, MariaDB 11 | Karta: PHP 8.1+, MariaDB |

Małej firmie z blogiem polecam WooCommerce: pisanie i sprzedaż w jednym miejscu. Sklepowi z 5000 produktów poleciłbym PrestaShop, bo katalog jest tam rdzeniem, nie wtyczką. Tej drugiej instalacji nie stawiałem.

## Hardening (L7)

| Komponent | Wersja | Status |
|---|---|---|
| WordPress | 7.2 (z 7.1.5, przycisk w kokpicie) | auto-update minor w compose |
| WooCommerce | 11.4.2 | aktywny, auto-update |
| Two Factor | 0.17.0 | aktywny, auto-update |
| Limit Login Attempts Reloaded | 3.4.14 | aktywny, auto-update |
| Twenty Twenty-Five | 1.5 | aktywny |
| Twenty Twenty-Four | 1.6 | zapasowy |

Konta założyłem sam: `blog` (editor) i `sklep` (shop_manager). 2FA tylko dla `admin`, Google Authenticator. Limit logowań blokuje adres IP, nie konto.

W `WORDPRESS_CONFIG_EXTRA`: `DISALLOW_FILE_EDIT` i `WP_AUTO_UPDATE_CORE` = minor. `FORCE_SSL_ADMIN` pominięte, bo lokalnie nie ma TLS. Soli nie przekręcałem, generuje je obraz przy instalacji. `.htaccess` przed `# BEGIN WordPress` blokuje `wp-config.php` i `xmlrpc.php`. W `uploads/` osobny plik blokuje PHP. Uprawnienia: katalogi 755, pliki 644, `wp-config.php` 640.

`wp-content/mu-plugins/mf-hardening.php` to snippet z karty. Usuwa znacznik generatora. Komunikat logowania i tak ujednolica Limit Login Attempts, bo podpina się pod `login_errors` później. Lista użytkowników pod `/wp-json/wp/v2/users` dla niezalogowanego zostaje otwarta.

## Audyt bezpieczeństwa (L8)

Raport: [`raport/raport-audytu.pdf`](raport/raport-audytu.pdf), lista kontrolna: [`audyt-L8.md`](audyt-L8.md).

Wtyczki nie są w repo. Po instalacji trzeba dodać WooCommerce, Two Factor, Limit Login Attempts Reloaded i WPScan (token API wpisuje się w kokpicie, nie w plikach).

Nagłówki są w `.htaccess` w wolumenie, przed `# BEGIN WordPress`. Wymagają `docker compose exec wordpress a2enmod headers` i restartu, ponownie po odtworzeniu kontenera.

    <IfModule mod_headers.c>
    Header always set X-Content-Type-Options "nosniff"
    Header always set X-Frame-Options "SAMEORIGIN"
    Header always set Referrer-Policy "strict-origin-when-cross-origin"
    Header always set Permissions-Policy "camera=(), microphone=(), geolocation=()"
    Header always set Content-Security-Policy-Report-Only "default-src 'self'; script-src 'self'; style-src 'self'; img-src 'self' data:; font-src 'self'"
    </IfModule>

Śledzenie źródła zamówień w WooCommerce jest wyłączone.

## Użycie AI w projekcie

Narzędzie: Hermes, asystent w terminalu, z dostępem do repozytorium i bazy sklepu.

Osobiście zrobiłem: start z gołego WordPressa, aktualizację core w kokpicie, konta `blog` i `sklep`, zmianę `blog` na Redaktora, 2FA, test limitu logowań, włączenie przelewu i płatności przy odbiorze, dwa zamówienia ze zrzutami, wklejenie `mf-hardening.php` z karty.

AI użyłem do: SKU, stanów, alt-tekstów, Bluzy Oni i klas VAT, metod wysyłki, szkiców stron prawnych i opisów produktów, bloku w `docker-compose.yml`, reguł `.htaccess`, instalacji wtyczek bezpieczeństwa oraz tej redakcji README i tabeli Woo vs Presta. Kolumna Presta nie pochodzi z mojej instalacji. Zdjęcia produktów wygenerowałem w ChatGPT.

Claude Code (asystent w terminalu) użyłem 31.12.2026 do zakresu L8 (audyt): diagnozy i ręcznego uruchomienia skanu WPScan, nagłówków bezpieczeństwa w `.htaccess`, testów dostępu i XSS na tymczasowych kontach, wyłączenia śledzenia zamówień, poprawki polityki prywatności, zrzutów, raportu i `audyt-L8.md`, zmian w `docker-compose.yml` i porządków w repo. Samodzielnie zmieniłem hasło `admin` i zrobiłem zrzuty wyników WPScan.
