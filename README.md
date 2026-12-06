# WordPress w Dockerze

Czysty WordPress (PHP 8.3 + Apache) z bazą MariaDB 11, do pracy lokalnej. Kod (`wp-content/`) leży w repozytorium, rdzeń WordPressa pochodzi z obrazu Dockera.

## Wymagania
Docker z Docker Compose. Do backupu: `zip` i `unzip` (macOS i Linux mają je domyślnie).

## Uruchomienie

    git clone <adres-repozytorium> && cd <folder>
    docker compose up -d
    docker compose --profile setup run --rm wpcli    # jednorazowa instalacja WordPressa

- Strona: http://localhost:8084
- Panel: http://localhost:8084/wp-admin, login `admin` / `admin`

Inne hasła lub port: skopiuj `.env.example` do `.env` i zmień wartości przed pierwszym uruchomieniem. Dane z `.env` nie trafiają do gita. Domyślne hasła są **tylko do pracy lokalnej**.

## Struktura

    docker-compose.yml     usługi: db, wordpress, wpcli (jednorazowa instalacja)
    wp-content/            motywy, wtyczki, uploady (własny kod commitujemy tutaj)
    scripts/backup.sh      zrzut bazy i wp-content do backups/wordpress-<data>.zip
    scripts/restore.sh     przywrócenie z takiego zipa
    .env.example           ustawienia do skopiowania

Do gita trafia tylko własny kod. Domyślne motywy, Akismet, uploady i pobrany język są w `.gitignore`.

## Backup i przywracanie

    ./scripts/backup.sh
    ./scripts/restore.sh backups/wordpress-XXXXXXXX-XXXXXX.zip

Przywracanie nadpisuje bazę i `wp-content`. Backup przywraca się poprawnie pod tym samym adresem (`localhost:8084`). Przy innym porcie trzeba po przywróceniu zmienić adres witryny w ustawieniach WordPressa.

Backup zawiera dane i hasła użytkowników, dlatego `backups/` jest w `.gitignore`. Nie dodawaj go do repozytorium.

## Zatrzymanie i sprzątanie

    docker compose down        # zatrzymanie, dane zostają
    docker compose down -v     # usunięcie także bazy i rdzenia WordPressa
                               # (wp-content w folderze projektu zostaje)
