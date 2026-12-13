param(
    [switch]$Restore
)

$ErrorActionPreference = "Stop"
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$modDesktop = Join-Path $scriptDir "Subnautica2\Content\FMOD\Desktop"
$backupDir = Join-Path $scriptDir "backup_en"

function Find-GameRoot {
    $candidates = New-Object System.Collections.Generic.List[string]
    $candidates.Add("C:\Program Files (x86)\Steam\steamapps\common\Subnautica2")
    $candidates.Add("C:\Program Files\Steam\steamapps\common\Subnautica2")

    foreach ($vdf in @(
        "C:\Program Files (x86)\Steam\steamapps\libraryfolders.vdf",
        "C:\Program Files\Steam\steamapps\libraryfolders.vdf"
    )) {
        if (Test-Path $vdf) {
            $matches = Select-String -Path $vdf -Pattern '"path"\s+"([^"]+)"'
            foreach ($m in $matches) {
                $lib = $m.Matches[0].Groups[1].Value -replace '\\\\', '\'
                $candidates.Add((Join-Path $lib "steamapps\common\Subnautica2"))
            }
        }
    }

    foreach ($c in $candidates | Select-Object -Unique) {
        if (Test-Path (Join-Path $c "Subnautica2\Content\FMOD\Desktop\Master.bank")) {
            return $c
        }
    }
    return $null
}

$gameRoot = Find-GameRoot
if (-not $gameRoot) {
    Write-Host "Не удалось автоматически найти папку Subnautica 2." -ForegroundColor Yellow
    $manual = Read-Host "Введите полный путь к папке игры (где лежит Subnautica2.exe)"
    $manual = $manual.Trim('"').Trim()
    if (-not (Test-Path (Join-Path $manual "Subnautica2\Content\FMOD\Desktop"))) {
        throw "Папка Subnautica2\Content\FMOD\Desktop не найдена по пути: $manual"
    }
    $gameRoot = $manual
}

$gameDesktop = Join-Path $gameRoot "Subnautica2\Content\FMOD\Desktop"
Write-Host "Найдена игра: $gameRoot" -ForegroundColor Cyan

if ($Restore) {
    if (-not (Test-Path $backupDir)) {
        throw "Папка резервных копий не найдена: $backupDir. Для отката используйте проверку целостности файлов в Steam."
    }
    $baks = Get-ChildItem -Path $backupDir -Filter "*.bank"
    if ($baks.Count -eq 0) {
        throw "В папке $backupDir нет файлов .bank."
    }
    foreach ($f in $baks) {
        Copy-Item -Path $f.FullName -Destination (Join-Path $gameDesktop $f.Name) -Force
        Write-Host "Восстановлен оригинал: $($f.Name)"
    }
    Write-Host "`nГотово! Оригинальная английская озвучка восстановлена." -ForegroundColor Green
    exit 0
}

$modBanks = Get-ChildItem -Path $modDesktop -Filter "*.bank"
if ($modBanks.Count -eq 0) {
    throw "Файлы озвучки не найдены в $modDesktop. Убедитесь, что архив полностью распакован!"
}

New-Item -ItemType Directory -Force -Path $backupDir | Out-Null

foreach ($f in $modBanks) {
    $gameFile = Join-Path $gameDesktop $f.Name
    $bakFile = Join-Path $backupDir $f.Name
    if ((Test-Path $gameFile) -and (-not (Test-Path $bakFile))) {
        Copy-Item -Path $gameFile -Destination $bakFile
        Write-Host "Сохранена резервная копия: $($f.Name)"
    }
}

foreach ($f in $modBanks) {
    Copy-Item -Path $f.FullName -Destination (Join-Path $gameDesktop $f.Name) -Force
    Write-Host "Установлен файл озвучки: $($f.Name)"
}

Write-Host "`nГотово! Русская озвучка Subnautica 2 установлена. Перезапустите игру, если она открыта." -ForegroundColor Green
