# Flutter'ın bazı Windows sürümlerinde impellerc, Türkçe karakter içeren yollara yazamıyor.
$ErrorActionPreference = 'Stop'
$work = Join-Path ([IO.Path]::GetTempPath()) ("kampus_avi_" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $work | Out-Null
Write-Output "Geçici derleme dizini $work"
Push-Location $PSScriptRoot
try {
    Copy-Item -Path lib, pubspec.yaml, pubspec.lock -Destination $work -Recurse
    New-Item -ItemType Directory -Path "$work/android/app" -Force | Out-Null
    Copy-Item -Path android/gradle, android/*.kts, android/gradle.properties, android/gradlew* -Destination "$work/android" -Recurse
    Copy-Item -Path android/app/src, android/app/*.kts -Destination "$work/android/app" -Recurse
    Set-Location -LiteralPath $work
    flutter --no-version-check pub get
    if ($LASTEXITCODE) { throw 'Paketler yüklenemedi.' }
    flutter --no-version-check build apk --debug --no-pub
    if ($LASTEXITCODE) { throw 'Derleme tamamlanamadı.' }
    Copy-Item -LiteralPath "build/app/outputs/flutter-apk/app-debug.apk" -Destination "$PSScriptRoot/KampusAvi.apk"
} finally {
    Pop-Location
}
