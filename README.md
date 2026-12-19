# Клининг Агентство — мобильное приложение

Мобильное приложение для **цифровизации процессов деятельности клинингового агентства**. Позволяет вести **клиентов**, **сотрудников (клинеров)**, **заказы на уборку** и смотреть **отчёты** — всё в одном смартфоне вместо бумажных журналов и звонков.

Проект построен на **Flutter** и работает как REST-клиент для вашего бэкенда [AlexWebBackend](https://github.com/AlexOneWRLD/AlexWebBackend) (NestJS + Prisma + PostgreSQL + Redis).

---

## Возможности

- ✅ Авторизация и регистрация (JWT, по API бэкенда NestJS).
- ✅ Картотека **клиентов**: добавление, список, контакты и адреса.
- ✅ **Сотрудники**: список клинеров, рейтинг, переключатель «доступен/недоступен».
- ✅ **Заказы на уборку**: создание, тип услуги, адрес, цена, статус.
- ✅ **Отчёты**: количество заказов, выручка, занятость клинеров, статусы.
- ✅ Общий `.env` для локальной разработки (dev, localhost), отправляется в репозиторий.

---

## Технологии (стек)

| Категория | Технология |
| --- | --- |
| Фреймворк | Flutter (Dart) |
| Управление состоянием | Provider |
| HTTP | `http` package (REST-клиент) |
| Локальное хранение | shared_preferences (access-токен) |
| Backend API | NestJS (AlexWebBackend) |
| База данных | PostgreSQL + Prisma ORM |
| Кэш/сессии | Redis |
| Инфраструктура | Docker Compose, GitHub Actions |

---

## Требования

- **Flutter SDK** (stable, >= 3.19) и Dart.
- **Android SDK** — для сборки APK (`flutter build apk`).
- **Docker** — для поднятия базы данных и Redis.
- Бэкенд **AlexWebBackend**, запущенный локально на `http://localhost:4000`.

---

## Быстрый запуск

### 1. Клонируем репозиторий

```bash
git clone https://github.com/<ВАШ_ЛОГИН>/<НАЗВАНИЕ_РЕПО>.git
cd <НАЗВАНИЕ_РЕПО>
```

### 2. Устанавливаем зависимости Flutter

```bash
flutter pub get
```

### 3. Поднимаем базу данных через Docker

Из корня проекта:

```bash
docker compose up -d
```

Это запустит **PostgreSQL (порт 5433)** и **Redis (порт 6379)** — те же сервисы, что ожидает бэкенд AlexWebBackend.

### 4. Запускаем бэкенд (AlexWebBackend)

```bash
git clone https://github.com/AlexOneWRLD/AlexWebBackend.git
cd AlexWebBackend/backend
cp .env.example .env
yarn install --frozen-lockfile
docker compose up -d
yarn prisma migrate deploy
yarn start:dev
```

API будет доступен на `http://localhost:4000`.

### 5. Настраиваем URL API в приложении

Файл `lib/core/config/app_config.dart`:

```dart
static const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:4000', // для Android-эмулятора
);
```

- **Android-эмулятор** → `http://10.0.2.2:4000` (уже по умолчанию).
- **Физический телефон** → `http://<IP-компьютера>:4000`.
- **Физический телефон (эмуляция localhost)** → можно запустить через `--dart-define`:

```bash
flutter run --dart-define=API_BASE_URL=http://<IP-компьютера>:4000
```

### 6. Запускаем приложение

```bash
flutter run
```

---

## Сборка APK (для установки на смартфон)

Чтобы скачать приложение на телефон и поставить его **без ограничений** (sideload), соберите APK:

```bash
flutter build apk --release
```

Готовый файл появится в `build/app/outputs/flutter-apk/app-release.apk`.
Его можно перекинуть на смартфон и установить, разрешив «установку из неизвестных источников».

> Для компиляции под конкретный процессор:
> `flutter build apk --release --split-per-abi` (соберёт `armeabi-v7a`, `arm64-v8a`, `x86_64`).

---

## Переменные окружения (`.env`)

> Flutter не читает `.env`-файлы нативно. Поэтому `API_BASE_URL` задаётся в `lib/core/config/app_config.dart`, а файл `env.example` хранится в проекте как общий шаблон для локальной разработки (dev localhost). Это соответствует требованию «общий .env, выкладываем в репозиторий».

```env
API_BASE_URL=http://localhost:4000
API_TIMEOUT_SECONDS=20
```

---

## Docker Compose

`docker-compose.yml` поднимает базу и Redis для локальной разработки:

```bash
# Запуск
docker compose up -d

# Состояние
docker compose ps

# Логи PostgreSQL
docker compose logs -f db

# Остановить (данные сохраняются)
docker compose down
```

Параметры подключения совпадают с бэкендом AlexWebBackend: PostgreSQL `127.0.0.1:5433`, Redis `127.0.0.1:6379`.

---

## Автосборка APK через GitHub Actions

В репозитории есть `.github/workflows/build-apk.yml` — при пуше в ветку `main` GitHub автоматически соберёт APK и выложит его в артефакты (`Actions` → последний запуск → `apk`). Так APK собирается **бесплатно, на серверах GitHub**, без установки Flutter на ваш ПК.

```bash
git add .
git commit -m "feat: initial"
git push origin main
```

→ Открыть вкладку **Actions** → запуск → **Artifacts → apk**.

---

## Тестирование и Postman

### Unit-тесты

```bash
flutter test
```

Тесты лежат в `test/models_test.dart` и покрывают разбор моделей (`Order`, `Client`, `StaffMember`, `User`).

### Postman-коллекция

В папке `postman/` лежит готовая коллекция **`cleaning-app.postman_collection.json`** с полным набором запросов к API бэкенда: регистрация, вход, профиль, клиенты, сотрудники, заказы, отчёты. Импортируйте её в Postman и прогоните сценарий от регистрации до создания заказа.

---

## Структура приложения

```text
cleaning_app/
├── lib/
│   ├── main.dart                  # Точка входа, провайдеры, тема
│   ├── core/
│   │   ├── config/app_config.dart # URL API
│   │   └── theme/app_theme.dart   # Цвета, тема Material 3
│   ├── domain/models/             # User, Client, StaffMember, Order
│   ├── data/
│   │   ├── datasources/           # ApiClient, AuthStorage
│   │   └── repositories/          # Auth, Client, Staff, Order
│   └── presentation/
│       ├── providers/auth_provider.dart
│       ├── screens/               # Splash, Login, Home
│       └── widgets/               # OrdersTab, ClientsTab, StaffTab, ReportsTab
├── test/models_test.dart          # Unit-тесты
├── postman/                       # Postman-коллекция
├── .github/workflows/build-apk.yml# Автосборка APK
├── .env.example                   # Общий шаблон окружения (dev)
├── docker-compose.yml             # PostgreSQL + Redis
└── pubspec.yaml
```

---

## Фичи (итог)

1. **Авторизация с JWT** — безопасный вход, сохранение сессии.
2. **Картотека клиентов** — вся база клиентов в телефоне.
3. **Управление сотрудниками** — рейтинг и доступность клинеров.
4. **Заказы на уборку** — полный цикл: создание → статус → выполнение.
5. **Отчёты** — выручка, занятость, статусы в один экран.
6. **APK без ограничений** — устанавливается на любой Android-смартфон (sideload) и работает автономно.