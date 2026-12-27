@echo off
setlocal

title Automated Test Suite -- Cross-Patient EEG Seizure Detection

cd /d "%~dp0"

echo ===============================================================================
echo   AUTOMATED TEST RUNNER -- CROSS-PATIENT EEG SEIZURE DETECTION
echo ===============================================================================
echo.
echo [*] Working Directory: %CD%
echo [*] Running Python Unittest Suite...
echo.

python -m unittest discover -s tests -p "test_*.py" -v

if %ERRORLEVEL% equ 0 (
    echo.
    echo ===============================================================================
    echo   [PASS] ALL AUTOMATED TESTS EXECUTED AND PASSED SUCCESSFULLY!
    echo ===============================================================================
) else (
    echo.
    echo ===============================================================================
    echo   [FAIL] ONE OR MORE TESTS FAILED. CHECK THE TRACEBACK ABOVE.
    echo ===============================================================================
)

echo.
pause
