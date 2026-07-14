@echo off
setlocal

cd /d "%~dp0\..\.."

echo.
echo =====================================================
echo           LINH XUAN SMART MAP RELEASE
echo =====================================================
echo.

echo [1/5] Generate JSON...
python tools\data_engine\main.py
if errorlevel 1 goto error

echo.
echo [2/5] Build Release APK...
flutter build apk --release
if errorlevel 1 goto error

echo.
echo [3/5] Tao thu muc release...
if not exist release\v1.0.0\apk (
    mkdir release\v1.0.0\apk
)

echo.
echo [4/5] Copy APK...
copy /Y build\app\outputs\flutter-apk\app-release.apk release\v1.0.0\apk\LinhXuanSmartMap_v1.0.0.apk

echo.
echo [5/5] Hoan thanh.
echo.

echo =====================================================
echo               BUILD SUCCESS
echo =====================================================

pause
exit

:error

echo.
echo =====================================================
echo                BUILD FAILED
echo =====================================================
pause
exit /b 1