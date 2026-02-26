# import-dotenv

[🇷🇺 Russian version](README.ru.md)

PowerShell utility that automatically loads environment variables from `.env` files in your project directory hierarchy.

## Features

- 🔄 Automatic loading of `.env` files from your project hierarchy
- 📁 Traverses from current directory up to the filesystem root
- 🏠 Includes user home directory in the search path
- 💬 Supports comments in `.env` files (lines starting with `#`)
- 🔤 **Variable substitution** - Reference other variables with `$VAR` or `${VAR}` syntax
- 📝 **Quote handling** - Double quotes enable expansion, single quotes prevent it
- ⚡ Simple one-line integration into your PowerShell profile

## Installation

### Option 1: PowerShell Module (Recommended)

The Import-DotEnv module provides a professional PowerShell module installation:

#### Method 1a: Install to PowerShell Modules Directory

```powershell
# Create module directory
$modulePath = "$PROFILE\..\Modules\import-dotenv"
New-Item -ItemType Directory -Path $modulePath -Force | Out-Null

# Copy module files
Copy-Item -Path "import-dotenv.psm1", "import-dotenv.psd1" -Destination $modulePath -Force

# Import the module
Import-Module import-dotenv

# To auto-load on PowerShell startup, add to your $PROFILE:
notepad $PROFILE
# Add this line:
# Import-Module import-dotenv
```

#### Method 1b: Install with Direct Import

If you want to import the module directly from its location without copying to system directories:

```powershell
# Direct import from module path
Import-Module "C:\path\to\import-dotenv.psm1"

# Or add to $PROFILE for auto-loading:
notepad $PROFILE
# Add this line:
# Import-Module "C:\path\to\import-dotenv.psm1"
```

This method is convenient if:
- The module is located in your project
- You need multiple versions for different projects

#### Method 1c: System-wide Installation (Admin Required)

To install the module for all users on the computer:

```powershell
# Run PowerShell as Administrator, then:

$systemModulePath = "$PSHOME\Modules\import-dotenv"
New-Item -ItemType Directory -Path $systemModulePath -Force | Out-Null
Copy-Item -Path "import-dotenv.psm1", "import-dotenv.psd1" -Destination $systemModulePath -Force
```

#### Verify Module Installation

```powershell
# Check if module is loaded
Get-Module Import-DotEnv

# Test the function
Import-DotEnv
```

### Option 2: Direct Script Sourcing (Legacy)

For simpler setups, you can still source the script directly:

```powershell
. .\import-dotenv.ps1
```

To automatically load it when opening PowerShell, add to your profile:

```powershell
# Open your profile
notepad $PROFILE

# Add this line:
. "C:\path\to\import-dotenv.ps1"
```

## Variable Substitution

loaddotenv supports variable references in `.env` values. This allows you to:
- Build values by combining base variables
- Set up environment-specific configurations
- Reference common values without duplication

### Basic Syntax

```env
# Simple variable reference
BASE_URL=https://api.example.com
API_ENDPOINT=$BASE_URL/v1

# Using braces for clarity (when variable name is followed by other characters)
HOME_DIR=/home/user
PROJECT_ROOT=$HOME_DIR/projects

# Recursive references
GREETING=Hello
MESSAGE=$GREETING World
FULL_MESSAGE=$MESSAGE from PowerShell
```

### Quote Handling

```env
# Double quotes - enable variable expansion
DB_HOST=localhost
DB_PORT=5432
CONNECTION_STRING="Server=$DB_HOST;Port=$DB_PORT"
# → CONNECTION_STRING=Server=localhost;Port=5432

# Single quotes - prevent expansion (literal $VAR)
LITERAL_VALUE='$DB_HOST'
# → LITERAL_VALUE=$DB_HOST

# Unquoted - variable expansion enabled
UNQUOTED_REF=$DB_HOST
```

### Escape Sequences

In **double-quoted strings** (bash-compatible mode):
- Only `\"` is interpreted as an escaped quote
- `\n`, `\t`, `\\` are kept literal (not converted)

For interpreted escape sequences, use **`$'...'` syntax** (PowerShell style):

```env
# Bash-compatible: \n stays literal
MESSAGE="Line1\nLine2"        # Contains: Line1\nLine2 (not a newline)

# PowerShell escape syntax: \n is interpreted
MESSAGE=$'Line1\nLine2'       # Contains actual newline

# Double quotes with escaped quotes
QUOTE="He said \"Hello\""     # → He said "Hello"

# Single quotes - completely literal
LITERAL='$VAR\nno expansion'  # → $VAR\nno expansion
```

### Windows Environment Variables

You can use built-in Windows environment variables:

```env
# User home directory
APP_HOME=$USERPROFILE

# Temporary directory
TEMP_DIR=$TEMP

# Windows directory
SYSTEM_ROOT=$WINDIR

# System PATH
SYSTEM_PATH=$PATH

# Example complex configuration
APP_DATA=$USERPROFILE\AppData\Local\MyApp
LOG_DIR=$TEMP\MyApp\Logs
CONFIG_PATH=$APP_DATA\config.json
```

## Usage

Create a `.env` file in your project root or any parent directory:

```env
# Database Configuration
DATABASE_URL=postgresql://user:pass@localhost/mydb
DATABASE_PORT=5432

# API Keys
API_KEY=your-secret-key-here

# Feature Flags
DEBUG_MODE=true
```

The variables are automatically loaded into your current PowerShell session. Access them with:

```powershell
$Env:DATABASE_URL
$Env:API_KEY
```

### Removing Variables

To remove an environment variable, use an empty value in the `.env` file:

```env
# Remove a variable (equivalent to Remove-Item Env:VAR_NAME)
OLD_VARIABLE=
DEPRECATED_CONFIG=
```

This is useful for cleaning up variables that are no longer needed.

## How It Works

When sourced, the script:
1. Walks up the directory tree from your current location to the filesystem root
2. Reverses the list to process from root upward
3. Checks the user's home directory (`$USERPROFILE`)
4. For each directory containing a `.env` file, parses it and loads variables

### Variable Override Sequence (priority order, highest to lowest)

1. **Current working directory** — `.env` in the current folder (highest priority)
2. **Parent directories** — `.env` in parent folders (closer to current = higher priority)
3. **Home directory** — `.env` in `$USERPROFILE` (lowest priority)

Later values override earlier ones, so a variable defined in your project's `.env` will override the same variable from a parent directory or home directory.

## Security Notes

⚠️ **Never commit `.env` files to version control** — they often contain sensitive information like API keys and database credentials.

- The included `.gitignore` automatically excludes `.env` files
- Always use environment variables for sensitive configuration
- Consider using `.env.example` as a template for required variables

## Examples

### Example 1: Basic Usage with Module

```powershell
# In your project directory with .env file
PS C:\MyProject> Import-Module import-dotenv
PS C:\MyProject> $Env:API_KEY
your-secret-key-here

# Create scripts that use the loaded variables
PS C:\MyProject> $Env:DATABASE_URL
postgresql://user:pass@localhost/mydb
```

### Example 2: Variable Substitution

`.env` file:
```env
SERVER=db.example.com
PORT=5432
DATABASE=myapp

DB_USER=app_user
CONNECTION_STRING=postgresql://$DB_USER@$SERVER:$PORT/$DATABASE
```

Usage:
```powershell
PS C:\MyProject> $Env:CONNECTION_STRING
postgresql://app_user@db.example.com:5432/myapp
```

### Example 3: Directory Hierarchy

Project structure:
```
C:\
├── .env (DATABASE_URL=root-db)
└── Projects\
    ├── .env (DATABASE_URL=projects-db)
    └── MyProject\
        ├── .env (DATABASE_URL=myproject-db)
        └── src\
```

When running from `C:\Projects\MyProject\src\`:
```powershell
PS C:\Projects\MyProject\src> Import-DotEnv
PS C:\Projects\MyProject\src> $Env:DATABASE_URL
myproject-db  # Uses the nearest .env file (highest priority)
```

## Troubleshooting

### Problem: Variables are not loading

**Solution**: Make sure the `.env` file is in the current directory or a parent directory:

```powershell
# Check current directory
Get-Location

# Check if .env exists
Test-Path .env

# View contents
Get-Content .env
```

### Problem: Module not found

**Solution**: Verify that the module is installed in the correct location:

```powershell
# List installed modules
Get-Module -ListAvailable import-dotenv

# If not found, install manually
$modulePath = "$PROFILE\..\Modules\import-dotenv"
New-Item -ItemType Directory -Path $modulePath -Force | Out-Null
Copy-Item -Path "import-dotenv.psm1", "import-dotenv.psd1" -Destination $modulePath -Force
Import-Module import-dotenv
```

### Problem: Variables with spaces

**Solution**: Use quotes:

```env
# Wrong
GREETING=Hello World

# Correct
GREETING="Hello World"
```

### Problem: Special characters in values

**Solution**: Use escape sequences or single quotes:

```env
# Escaping
PATH_WITH_DOLLAR="Path with \$100"

# Or single quotes
PATH_WITH_DOLLAR='Path with $100'
```

## License

MIT

## Contacts

- **Author**: Nikolay Buslaev
- **GitHub**: https://github.com/NikolayBuslaev/import-dotenv
