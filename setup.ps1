#!/usr/bin/env pwsh
# PromptBro - Setup & Build Script for Windows

Write-Host "🚀 PromptBro Setup Script" -ForegroundColor Cyan
Write-Host "========================" -ForegroundColor Cyan

# Check Flutter
Write-Host "`n📦 Checking Flutter..." -ForegroundColor Yellow
try {
    $flutterVersion = flutter --version 2>&1 | Select-String "Flutter"
    Write-Host "✅ Flutter found: $flutterVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ Flutter not found. Please install Flutter first." -ForegroundColor Red
    Write-Host "   Visit: https://flutter.dev/docs/get-started/install/windows" -ForegroundColor White
    exit 1
}

# Check Android SDK
Write-Host "`n📱 Checking Android SDK..." -ForegroundColor Yellow
$sdkPath = "$env:LOCALAPPDATA\Android\Sdk"
if (Test-Path $sdkPath) {
    Write-Host "✅ Android SDK found at: $sdkPath" -ForegroundColor Green
} else {
    Write-Host "❌ Android SDK not found at $sdkPath" -ForegroundColor Red
}

# Set ANDROID_SDK_ROOT
$env:ANDROID_SDK_ROOT = $sdkPath
$env:ANDROID_HOME = $sdkPath

# Flutter doctor
Write-Host "`n🩺 Running Flutter Doctor..." -ForegroundColor Yellow
flutter doctor

# Get packages
Write-Host "`n📥 Getting Flutter packages..." -ForegroundColor Yellow
Set-Location "C:\Android App"
flutter pub get

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Packages installed successfully!" -ForegroundColor Green
} else {
    Write-Host "❌ Package installation failed" -ForegroundColor Red
    exit 1
}

# Analyze code
Write-Host "`n🔍 Analyzing code..." -ForegroundColor Yellow
flutter analyze

# Build options
Write-Host "`n🏗️ Build Options:" -ForegroundColor Cyan
Write-Host "  1. Debug build (flutter run)"
Write-Host "  2. Release APK (flutter build apk --release)"
Write-Host "  3. Run on emulator"

$choice = Read-Host "`nEnter choice (1/2/3) or press Enter to skip"

switch ($choice) {
    "1" { flutter run }
    "2" {
        Write-Host "`n🏗️ Building release APK..." -ForegroundColor Yellow
        flutter build apk --release
        Write-Host "`n✅ APK built at: build\app\outputs\flutter-apk\app-release.apk" -ForegroundColor Green
    }
    "3" {
        Write-Host "`n📱 Available emulators:" -ForegroundColor Yellow
        flutter emulators
        $emId = Read-Host "Enter emulator ID"
        flutter emulators --launch $emId
        Start-Sleep -Seconds 30
        flutter run
    }
}

Write-Host "`n✨ Setup complete! Happy coding!" -ForegroundColor Green
