# Template Infra для NestJS микросервисов

Этот репозиторий — шаблон инфраструктуры для микросервисов (NestJS в отдельных репозиториях).
Он даёт быстрый старт для разработки и локального prod-like окружения на Docker, а также деплой в Kubernetes через kustomize.

## Состав инфраструктуры

- **Сервисы приложений**
  - `auth-service` (пример NestJS‑сервиса, остальные подключаются так же)
  - `gateway` (API Gateway как отдельный сервис в k8s)
- **Инфраструктура**
  - `postgres` – основная БД
  - `redis` – кэш/сессии
  - `nats` – брокер сообщений (есть заготовка под Kafka)

## Файловая структура

- `docker/compose.dev.yml` – dev окружение (auth-service + postgres + redis + nats, с volume для кода)
- `docker/compose.prod.yml` – локальное prod-like окружение (без volume, с другими портами)
- `env/infra.dev.env.example` – пример env для dev
- `env/infra.prod.env.example` – пример env для prod
- `k8s/base` – базовые манифесты Kubernetes (namespace, postgres, redis, nats, auth-service, gateway, ingress)
- `k8s/overlays/dev` – dev overlay для kustomize
- `k8s/overlays/prod` – prod overlay для kustomize
- `scripts/*.sh` – удобные обёртки над `make` и Docker/Kubernetes
- `Makefile` – основные команды для работы с инфраструктурой

## Подготовка .env файлов

Скопируй примеры:

```bash
cp env/infra.dev.env.example env/infra.dev.env
cp env/infra.prod.env.example env/infra.prod.env
```

Отредактируй значения под себя (пароли БД, порты, пути к коду и т.п.).

## Запуск в Docker (dev)

Быстрый старт:

```bash
./scripts/up.sh dev
```

или напрямую:

```bash
make up-dev
```

Полезные команды:

- остановить dev окружение:

  ```bash
  ./scripts/down.sh dev
  # или
  make down-dev
  ```

- посмотреть логи:

  ```bash
  ./scripts/logs.sh
  # или
  make logs-dev
  ```

- полный ресет (остановить и удалить volumes):

  ```bash
  ./scripts/reset.sh
  # или
  make reset-dev
  ```

В `docker/compose.dev.yml` для `auth-service` по умолчанию смонтирован volume с локального пути
`../auth-service` в контейнер `/usr/src/app`. Можно переопределить через `AUTH_SERVICE_SRC_PATH` в `env/infra.dev.env`.

## Запуск в Docker (prod-like)

Для локального окружения, похожего на прод:

```bash
./scripts/up.sh prod
# или
make up-prod
```

Остановка:

```bash
./scripts/down.sh prod
# или
make down-prod
```

По умолчанию прод‑контейнер `auth-service` прокидывает порт `4000` на хост (`AUTH_SERVICE_HTTP_PORT`).

## Kubernetes (kustomize)

Применить dev overlay:

```bash
make k8s-dev-apply
```

Применить prod overlay:

```bash
make k8s-prod-apply
```

Удалить ресурсы:

```bash
make k8s-dev-destroy
make k8s-prod-destroy
```

В `k8s/base` описаны:

- `namespace.yml` – namespace `infra`
- `posgres.yml`, `redis.yml`, `nats.yml` – инфраструктурные сервисы
- `service-template.yml` – деплой и сервис для `auth-service`
- `gateway.yml` – деплой и сервис для `gateway`
- `ingress.yml` – Ingress, который направляет трафик на `gateway`

В overlays:

- `dev` – `nameSuffix: -dev`, лейбл `env=dev`, хост Ingress `infra.dev.local`
- `prod` – `nameSuffix: -prod`, лейбл `env=prod`, хост Ingress `infra.prod.local`, увеличено количество реплик для `auth-service`

## Добавление нового сервиса (пример)

1. **В Docker (dev/prod)**

   - В `docker/compose.dev.yml`/`compose.prod.yml` добавь новый сервис, аналогичный `auth-service`, например `payments-service`.
   - Определи переменные `PAYMENTS_SERVICE_IMAGE`, `PAYMENTS_SERVICE_HTTP_PORT` и путь к коду в env‑файлах.

2. **В Kubernetes**

   - Скопируй `k8s/base/service-template.yml` в новый файл, например `payments-service.yml`.
   - Переименуй ресурсы (`auth-service` → `payments-service`, label `app: payments-service`, имя образа и т.п.).
   - Подключи файл в `k8s/base/kustomization.yml` в секции `resources`.

3. **Код сервиса**
   - В отдельном репозитории NestJS выставь порт `3000` внутрь контейнера и используй env‑переменные, заданные здесь.

## Полезные команды Makefile

- `make help` – краткий список команд
- `make up-dev / down-dev / logs-dev / reset-dev`
- `make up-prod / down-prod`
- `make k8s-dev-apply / k8s-dev-destroy`
- `make k8s-prod-apply / k8s-prod-destroy`

Дальше ты можешь допиливать шаблон под свой стек (Kafka, дополнительные брокеры, мониторинг, траcing и т.д.), сохраняя общий паттерн.
