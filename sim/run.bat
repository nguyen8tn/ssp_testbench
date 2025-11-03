@echo off
REM Windows batch script for running SPI UVM Testbench

setlocal

REM Default values
set SIM=questa
set TEST=spi_basic_test
set VERBOSITY=UVM_MEDIUM

REM Parse arguments
:parse_args
if "%~1"=="" goto run_sim
if "%~1"=="-sim" (
    set SIM=%~2
    shift
    shift
    goto parse_args
)
if "%~1"=="-test" (
    set TEST=%~2
    shift
    shift
    goto parse_args
)
if "%~1"=="-v" (
    set VERBOSITY=%~2
    shift
    shift
    goto parse_args
)
if "%~1"=="-h" goto show_help
if "%~1"=="-help" goto show_help
echo Unknown option: %~1
goto show_help

:show_help
echo Usage: run.bat [options]
echo.
echo Options:
echo   -sim ^<simulator^>     Simulator to use (questa/vcs/xcelium)
echo   -test ^<test_name^>    Test to run
echo   -v ^<verbosity^>       UVM verbosity level
echo   -h                   Display this help
exit /b 0

:run_sim
echo =========================================
echo SPI UVM Testbench Simulation
echo =========================================
echo Simulator: %SIM%
echo Test:      %TEST%
echo Verbosity: %VERBOSITY%
echo =========================================

make sim SIM=%SIM% TEST=%TEST% VERBOSITY=%VERBOSITY%

endlocal
