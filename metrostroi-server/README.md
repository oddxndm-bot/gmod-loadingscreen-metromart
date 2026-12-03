# Garry's Mod — Metrostroi Windows Server

Базовая структура проекта для Windows 10/Windows Server VPS + GitHub Actions self-hosted runner.

## Важно
- GitHub Actions здесь автоматизирует установку/обновление на вашем Windows VPS.
- Сам VPS должен иметь публичный IPv4 (или другой доступный способ входящих подключений), открытый UDP-порт 27015 и работать постоянно.
- Не запускайте игровой сервер на GitHub-hosted runner: это временная машина, не игровой хостинг.
- Metrostroi и карты устанавливаются отдельно через Steam Workshop. Используйте только те коллекции и карты, на которые у вас есть доступ.
- В конфигурации по умолчанию указан режим `sandbox`: Metrostroi обычно работает как аддон поверх Sandbox, если выбранный вами пакет не требует другого gamemode.

## Структура

```text
metrostroi-server/
├── .github/workflows/deploy.yml
├── config/server.cfg
├── config/workshop.example.json
├── scripts/install-server.ps1
├── scripts/start-server.ps1
├── scripts/stop-server.ps1
├── scripts/open-firewall.ps1
├── .gitignore
└── README.md
```

## 1. Подготовьте Windows VPS
1. Установите Git for Windows (или скачайте ZIP репозитория).
2. Создайте GitHub self-hosted runner для репозитория: Settings → Actions → Runners → New self-hosted runner → Windows x64.
3. При настройке runner добавьте метки `self-hosted`, `windows`, `x64`.
4. Оставьте runner запущенным или настройте его как службу по официальной инструкции GitHub.
5. Убедитесь, что у VPS есть достаточно места, памяти и публичный IP.

## 2. GitHub Secret
В репозитории: Settings → Secrets and variables → Actions → New repository secret.
Создайте `GSLT` — токен Steam Game Server Account для App ID `4000`.
Не храните токен в файлах репозитория и никому его не отправляйте.

## 3. Установите сервер
Запустите workflow: Actions → Deploy Metrostroi Windows Server → Run workflow.
Он скачает SteamCMD и установит Garry's Mod Dedicated Server в `C:\\GModServer`.

## 4. Добавьте Workshop
1. Создайте Steam Workshop collection с Metrostroi, нужными поездами, зависимостями и картой.
2. Скопируйте числовой ID коллекции.
3. В `scripts/start-server.ps1` замените `YOUR_WORKSHOP_COLLECTION_ID` на свой ID.
4. Убедитесь, что карта из коллекции действительно установлена и её BSP-файл доступен серверу.
5. Для выбранной карты замените `gm_construct` на точное имя карты без `.bsp`.

`config/workshop.example.json` — памятка, а не автоматический источник загрузки. Коллекцию задаёт параметр `+host_workshop_collection`.

## 5. Запуск
Откройте PowerShell от администратора на VPS:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\start-server.ps1
```

Остановить сервер:

```powershell
.\scripts\stop-server.ps1
```

Для автозапуска 24/7 настройте Windows Task Scheduler на запуск `scripts\\start-server.ps1` при старте системы. Не полагайтесь на то, что длительный процесс останется привязанным к workflow GitHub Actions.

## 6. Сеть
Запустите PowerShell от администратора:

```powershell
.\scripts\open-firewall.ps1
```

Разрешите UDP 27015 в панели VPS-провайдера / облачном firewall. Для GMod обычно нужен UDP 27015; дополнительные порты зависят от конфигурации и функций сервера.

Подключение в консоли игры:

```text
connect YOUR_PUBLIC_IP:27015
```

## 7. Что нужно настроить вручную
- `hostname` в `config/server.cfg`.
- ID Workshop collection в `scripts/start-server.ps1`.
- Точное имя карты в `scripts/start-server.ps1`.
- GSLT в GitHub Secret `GSLT`.
- Правила firewall у провайдера.
- Проверьте совместимость выбранной сборки Metrostroi, поездов и карты.

## Полезные официальные ресурсы
- SteamCMD: https://developer.valvesoftware.com/wiki/SteamCMD
- Facepunch dedicated server: https://wiki.facepunch.com/gmod/Downloading_a_Dedicated_Server
- GitHub self-hosted runners: https://docs.github.com/actions/hosting-your-own-runners
- Steam Game Server Accounts: https://steamcommunity.com/dev/managegameservers
