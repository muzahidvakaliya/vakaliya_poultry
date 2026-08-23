@echo off
set "FLUTTER_BIN=C:\Muzahid\VAKALIYA POULTRY SOLUTION\.tools\flutter\bin"
set "ANDROID_HOME=%LOCALAPPDATA%\Android\Sdk"
set "JAVA_HOME=C:\Program Files\Android\Android Studio\jbr"
set "PATH=%FLUTTER_BIN%;%ANDROID_HOME%\platform-tools;%ANDROID_HOME%\cmdline-tools\latest\bin;%ANDROID_HOME%\emulator;%JAVA_HOME%\bin;%PATH%"
cd /d "C:\Muzahid\VAKALIYA POULTRY SOLUTION\vakaliya_poultry"
echo.
echo === Flutter + Android ready ===
echo.
call flutter doctor
echo.
echo === Devices ===
call adb devices
call flutter devices
echo.
echo Connect phone with USB debugging ON, then run:
echo   flutter run
echo.
echo Or run in Chrome now:
echo   flutter run -d chrome
echo.
cmd /k
