@echo off
chcp 65001 >nul
:: Переходим в папку, в которой лежит этот bat-файл (в папку format)
cd /d "%~dp0"

:: Получаем чистый путь к папке на уровень выше (pandoc-markdown-to-docx-gost)
for %%i in ("%~dp0..") do set "gost=%%~fi"

for %%f in (*.md) do (
    echo Конвертирую: "%%f" ...
    pandoc "%%f" -o "%%~nf_ГОСТ.docx" --reference-doc="%gost%\reference_iu1.docx" --filter pandoc-crossref --lua-filter="%gost%\no-line.lua" --metadata-file="%gost%\crossref_config.yaml" --toc
)

echo.
echo Готово!
pause