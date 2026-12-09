@echo off
chcp 65001 >nul
setlocal

cd /d "%~dp0"

:: 1. Автопоиск pandoc.exe (в текущей, на 1 или 2 уровня выше)
set "PANDOC="
if exist "%~dp0pandoc.exe" for %%i in ("%~dp0pandoc.exe") do set "PANDOC=%%~fi"
if not defined PANDOC if exist "%~dp0..\pandoc.exe" for %%i in ("%~dp0..\pandoc.exe") do set "PANDOC=%%~fi"
if not defined PANDOC if exist "%~dp0..\..\pandoc.exe" for %%i in ("%~dp0..\..\pandoc.exe") do set "PANDOC=%%~fi"

:: 2. Автопоиск pandoc-crossref.exe
set "CROSSREF="
if exist "%~dp0pandoc-crossref.exe" for %%i in ("%~dp0pandoc-crossref.exe") do set "CROSSREF=%%~fi"
if not defined CROSSREF if exist "%~dp0..\pandoc-crossref.exe" for %%i in ("%~dp0..\pandoc-crossref.exe") do set "CROSSREF=%%~fi"
if not defined CROSSREF if exist "%~dp0..\..\pandoc-crossref.exe" for %%i in ("%~dp0..\..\pandoc-crossref.exe") do set "CROSSREF=%%~fi"

:: 3. Автопоиск папки с шаблонами (ищем где лежит reference_iu1.docx)
set "TPL_DIR="
if exist "%~dp0reference_iu1.docx" for %%i in ("%~dp0.") do set "TPL_DIR=%%~fi"
if not defined TPL_DIR if exist "%~dp0..\reference_iu1.docx" for %%i in ("%~dp0..") do set "TPL_DIR=%%~fi"
if not defined TPL_DIR if exist "%~dp0pandoc-ak4-template\reference_iu1.docx" for %%i in ("%~dp0pandoc-ak4-template") do set "TPL_DIR=%%~fi"

if defined TPL_DIR (
    set "REF=%TPL_DIR%\reference_iu1.docx"
    set "LUA=%TPL_DIR%\no-line.lua"
    set "META=%TPL_DIR%\crossref_config.yaml"
)

:: Проверка наличия всех компонентов
call :check "%PANDOC%"   "pandoc.exe"           || goto :fail
call :check "%CROSSREF%" "pandoc-crossref.exe"  || goto :fail
call :check "%REF%"      "reference_iu1.docx"   || goto :fail
call :check "%LUA%"      "no-line.lua"          || goto :fail
call :check "%META%"     "crossref_config.yaml" || goto :fail

echo === Найденные пути ===
echo Pandoc:   "%PANDOC%"
echo Crossref: "%CROSSREF%"
echo Шаблоны:  "%TPL_DIR%"
echo.

echo === Версии ===
"%PANDOC%"   --version | findstr /b /i "pandoc"
"%CROSSREF%" --version
if errorlevel 1 (
    echo [ОШИБКА] pandoc-crossref.exe не запускается - файл повреждён.
    goto :fail
)
echo.

set "found="
for %%f in (*.md) do (
    set "found=1"
    call :convert "%%f"
)
if not defined found echo [!] В папке скрипта нет файлов .md для конвертации.

echo.
echo Готово!
pause
exit /b 0


:convert
echo Конвертирую: %1 ...
"%PANDOC%" %1 -o "%~n1_ГОСТ.docx" --reference-doc="%REF%" -F "%CROSSREF%" --lua-filter="%LUA%" --metadata-file="%META%" --toc
if errorlevel 1 (
    echo     [ОШИБКА] код %errorlevel%
) else (
    echo     OK -^> "%~n1_ГОСТ.docx"
)
exit /b 0


:check
if "%~1"=="" (
    echo [ОШИБКА] Не найден файл: %~2
    exit /b 1
)
if not exist "%~1" (
    echo [ОШИБКА] Не найден файл: %~1
    exit /b 1
)
exit /b 0


:fail
echo.
echo Конвертация прервана.
pause
exit /b 1