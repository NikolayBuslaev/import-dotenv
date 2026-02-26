# import-dotenv

[🇬🇧 английская версия](README.md)

PowerShell утилита для автоматической загрузки переменных окружения из файлов `.env` в иерархии проекта.

## Возможности

- 🔄 Автоматическая загрузка файлов `.env` из иерархии проекта
- 📁 Обход от текущей директории до корня файловой системы
- 🏠 Включает домашнюю директорию пользователя в поиск
- 💬 Поддержка комментариев в файлах `.env` (строки начинающиеся с `#`)
- 🔤 **Подстановка переменных** - ссылки на переменные с синтаксисом `$VAR` или `${VAR}`
- 📝 **Обработка кавычек** - двойные кавычки включают расширение, одиночные - запрещают
- ⚡ Простая интеграция в профиль PowerShell

## Установка

### Вариант 1: PowerShell Модуль (Рекомендуется)

Модуль Import-DotEnv предоставляет профессиональную установку в виде PowerShell модуля.

#### Метод 1a: Установка в Директорию Модулей PowerShell

```powershell
# Создать директорию модуля
$modulePath = "$PROFILE\..\Modules\import-dotenv"
New-Item -ItemType Directory -Path $modulePath -Force | Out-Null

# Скопировать файлы модуля
Copy-Item -Path "import-dotenv.psm1", "import-dotenv.psd1" -Destination $modulePath -Force

# Импортировать модуль
Import-Module import-dotenv

# Для автоматической загрузки при запуске PowerShell добавьте в $PROFILE:
notepad $PROFILE
# Добавьте строку:
# Import-Module import-dotenv
```

#### Метод 1b: Прямой Импорт по Пути (Без Регистрации)

Если вы хотите импортировать модуль напрямую из текущего места без копирования в системные директории:

```powershell
# Импортировать модуль по полному пути
Import-Module "C:\path\to\import-dotenv.psm1"

# Или добавить в $PROFILE для автоматической загрузки:
notepad $PROFILE
# Добавьте строку:
# Import-Module "C:\path\to\import-dotenv.psm1"
```

Этот метод удобен если:
- Модуль находится в вашем проекте
- Вы не хотите копировать файлы в системные директории
- Вы хотите легко обновлять модуль

#### Метод 1c: Установка для Всех Пользователей (Требует Admin)

Для установки модуля для всех пользователей на компьютере:

```powershell
# Запустить PowerShell от администратора
# Затем выполнить:

$systemModulePath = "$PSHOME\Modules\import-dotenv"
New-Item -ItemType Directory -Path $systemModulePath -Force | Out-Null
Copy-Item -Path "import-dotenv.psm1", "import-dotenv.psd1" -Destination $systemModulePath -Force
```

#### Проверка Установки Модуля

```powershell
# Проверить, загружен ли модуль
Get-Module Import-DotEnv

# Проверить, доступен ли модуль для импорта
Get-Module -ListAvailable Import-DotEnv

# Посмотреть информацию о модуле
Get-Module Import-DotEnv | Format-List

# Получить справку по функции
Get-Help Import-DotEnv
Get-Help Import-DotEnv -Detailed
Get-Help Import-DotEnv -Examples
```

#### Использование Модуля

```powershell
# Импортировать модуль
Import-Module Import-DotEnv

# Загрузить переменные из .env файлов (выполняется автоматически при импорте)
Import-DotEnv
```

#### Автоматическая Загрузка при Запуске PowerShell

Чтобы модуль загружался автоматически каждый раз, когда вы запускаете PowerShell:

```powershell
# Открыть профиль PowerShell
notepad $PROFILE

# Добавить эту строку в профиль:
Import-Module Import-DotEnv
```

Если у вас нет профиля, создайте его:

```powershell
# Проверить, существует ли профиль
Test-Path $PROFILE

# Если нет, создать
if (-not (Test-Path $PROFILE)) {
    New-Item -ItemType File -Path $PROFILE -Force
}

# Открыть профиль
notepad $PROFILE
```

### Вариант 2: Прямой Импорт Скрипта (Устаревший)

Для более простых установок вы можете по-прежнему запускать скрипт напрямую:

```powershell
. .\import-dotenv.ps1
```

Для автоматической загрузки при запуске PowerShell добавьте в профиль:

```powershell
# Открыть профиль
notepad $PROFILE

# Добавить эту строку:
. "C:\path\to\import-dotenv.ps1"
```

## Подстановка Переменных

loaddotenv поддерживает ссылки на переменные в значениях файла `.env`. Это позволяет вам:
- Строить значения путем объединения базовых переменных
- Настраивать конфигурацию для разных окружений
- Ссылаться на общие значения без дублирования

### Базовый Синтаксис

```env
# Простая ссылка на переменную
BASE_URL=https://api.example.com
API_ENDPOINT=$BASE_URL/v1

# Использование фигурных скобок для ясности (когда после имени переменной идут другие символы)
HOME_DIR=/home/user
PROJECT_ROOT=${HOME_DIR}/projects

# Рекурсивные ссылки
GREETING=Hello
MESSAGE=$GREETING World
FULL_MESSAGE=$MESSAGE from PowerShell
```

### Обработка Кавычек

```env
# Двойные кавычки - включают расширение переменных
DB_HOST=localhost
DB_PORT=5432
CONNECTION_STRING="Server=$DB_HOST;Port=$DB_PORT"
# → CONNECTION_STRING=Server=localhost;Port=5432

# Одиночные кавычки - запрещают расширение (литерально $VAR)
LITERAL_VALUE='$DB_HOST'
# → LITERAL_VALUE=$DB_HOST

# Без кавычек - расширение переменных включено
UNQUOTED_REF=$DB_HOST
```

### Escape-последовательности

Escape-последовательности обрабатываются в строках в двойных кавычках:

```env
# Новая строка
MESSAGE="Line1\nLine2"

# Табуляция
CSV_FORMAT="Column1\tColumn2\tColumn3"

# Экранированный обратный слэш
WINDOWS_PATH="C:\\Users\\Name"

# Экранированная кавычка
QUOTE="He said \"Hello\""
```

### Переменные Окружения Windows

Вы можете использовать встроенные переменные окружения Windows:

```env
# Домашняя директория пользователя
APP_HOME=$USERPROFILE

# Временная директория
TEMP_DIR=$TEMP

# Директория Windows
SYSTEM_ROOT=$WINDIR

# Системный PATH
SYSTEM_PATH=$PATH

# Пример комплексной конфигурации
APP_DATA=$USERPROFILE\AppData\Local\MyApp
LOG_DIR=$TEMP\MyApp\Logs
CONFIG_PATH=$APP_DATA\config.json
```

## Использование

Создайте файл `.env` в корне проекта или в любой директории родителе:

```env
# Конфигурация Базы Данных
DATABASE_URL=postgresql://user:pass@localhost/mydb
DATABASE_PORT=5432

# API Ключи
API_KEY=your-secret-key-here

# Флаги Функциональности
DEBUG_MODE=true
```

Переменные автоматически загружаются в текущую сессию PowerShell. Обращайтесь к ним так:

```powershell
$Env:DATABASE_URL
$Env:API_KEY
$Env:DEBUG_MODE
```

### Удаление Переменных

Чтобы удалить переменную окружения, используйте пустое значение в `.env` файле:

```env
# Удалить переменную (эквивалентно Remove-Item Env:OLD_VARIABLE)
OLD_VARIABLE=
DEPRECATED_CONFIG=
```

Это полезно для очистки переменных которые больше не нужны.

## Как Это Работает

При запуске скрипт/модуль:
1. Начинает с текущей директории
2. Проходит вверх по дереву директорий до корня файловой системы
3. Переворачивает список для обработки от корня к верхнему уровню
4. Проверяет домашнюю директорию пользователя (`$USERPROFILE`)
5. Для каждой директории содержащей файл `.env`, парсит и загружает переменные

### Последовательность Переопределения Переменных (порядок приоритета)

1. **Текущая рабочая директория** — `.env` в текущей папке (высший приоритет)
2. **Директории родители** — `.env` в папках родителях (ближе к текущей = выше приоритет)
3. **Домашняя директория** — `.env` в `$USERPROFILE` (низший приоритет)

Более поздние значения переопределяют более ранние, поэтому переменная определенная в `.env` вашего проекта переопределит ту же переменную из директории родителя или домашней директории.

## Примеры

### Пример 1: Базовое Использование

```powershell
# В вашей директории проекта с файлом .env
PS C:\MyProject> Import-Module Import-DotEnv
PS C:\MyProject> $Env:API_KEY
your-secret-key-here

# Создавать скрипты используя загруженные переменные
PS C:\MyProject> $Env:DATABASE_URL
postgresql://user:pass@localhost/mydb
```

### Пример 2: Подстановка Переменных

Файл `.env`:
```env
# Базовые переменные
SERVER=db.example.com
PORT=5432
DATABASE=myapp

# Составные переменные используя подстановку
DB_USER=app_user
CONNECTION_STRING=postgresql://$DB_USER@$SERVER:$PORT/$DATABASE
```

Использование:
```powershell
PS C:\MyProject> $Env:CONNECTION_STRING
postgresql://app_user@db.example.com:5432/myapp
```

### Пример 3: Иерархия Файлов

Структура проекта:
```
C:\
├── .env (DATABASE_URL=root-db)
└── Projects\
    ├── .env (DATABASE_URL=projects-db)
    └── MyProject\
        ├── .env (DATABASE_URL=myproject-db)
        └── src\
```

При запуске скрипта из `C:\Projects\MyProject\src\`:
```powershell
PS C:\Projects\MyProject\src> Import-Module Import-DotEnv
PS C:\Projects\MyProject\src> $Env:DATABASE_URL
myproject-db  # Используется ближайший .env файл (с высшим приоритетом)
```

## Замечания Безопасности

⚠️ **Никогда не коммитьте файлы `.env` в систему контроля версий** — они часто содержат чувствительную информацию, такую как API ключи и учетные данные базы данных.

- Включенный `.gitignore` автоматически исключает файлы `.env`
- Всегда используйте переменные окружения для чувствительной конфигурации
- Рассмотрите использование `.env.example` как шаблона для требуемых переменных

## Возможные Проблемы

### Проблема: Переменные не загружаются

**Решение**: Убедитесь, что файл `.env` находится в текущей директории или директории родителе:

```powershell
# Проверить текущую директорию
Get-Location

# Проверить наличие .env файла
Test-Path .env

# Проверить содержимое
Get-Content .env
```

### Проблема: Модуль не найден

**Решение**: Убедитесь, что модуль установлен в правильное место:

```powershell
# Проверить установленные модули
Get-Module -ListAvailable import-dotenv

# Если модуль не найден, установить его вручную
$modulePath = "$PROFILE\..\Modules\import-dotenv"
New-Item -ItemType Directory -Path $modulePath -Force | Out-Null
Copy-Item -Path "import-dotenv.psm1", "import-dotenv.psd1" -Destination $modulePath -Force
Import-Module import-dotenv
```

### Проблема: Переменные с пробелами

**Решение**: Используйте кавычки:

```env
# Неправильно
GREETING=Hello World

# Правильно
GREETING="Hello World"
```

### Проблема: Специальные символы в значениях

**Решение**: Используйте escape-последовательности или одиночные кавычки:

```env
# Экранирование
PATH_WITH_DOLLAR="Path with \$100"

# Или одиночные кавычки
PATH_WITH_DOLLAR='Path with $100'
```

## Лицензия

MIT

## Контакты

- **Автор**: Nikolay Buslaev
- **GitHub**: https://github.com/NikolayBuslaev/import-dotenv
