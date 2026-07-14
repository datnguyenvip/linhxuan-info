@echo off
cd /d "%~dp0"

echo.
echo ==========================================
echo        LINH XUAN DATA ENGINE
echo ==========================================
echo.

python -m pip install -r requirements.txt

echo.

python main.py

echo.
echo ==========================================
echo FINISHED
echo ==========================================
pause
