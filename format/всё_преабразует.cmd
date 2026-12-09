@echo off
chcp 65001 >nul
setlocal

cd /d "%~dp0"
for %%i in ("%~dp0..") do set "gost=%%~fi"

set "PANDOC=%gost%\pandoc.exe"
set "CROSSREF=%gost%\pandoc-crossref.exe"
set "REF=%gost%\reference_iu1.docx"
set "LUA=%gost%\no-line.lua"
set "META=%gost%\crossref_config.yaml"

call :check "%PANDOC%"   || goto :fail
call :check "%CROSSREF%" || goto :fail
call :check "%REF%"      || goto :fail
call :check "%LUA%"      || goto :fail
call :check "%META%"     || goto :fail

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
if not defined found echo [!] В папке нет ни одного .md файла.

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
if not exist %1 (
    echo [ОШИБКА] Не найден файл: %1
    exit /b 1
)
exit /b 0

:fail
echo.
echo Конвертация прервана.
pause
exit /b 1