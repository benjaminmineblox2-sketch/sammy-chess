@echo off
rem Build SammyChess on Windows.
rem Produces sammy-chess.exe in this directory.
rem
rem Option A (this script): MinGW-w64 g++ on your PATH.
rem   Install from https://winlibs.com/ or via MSYS2 (https://www.msys2.org/),
rem   then make sure the folder containing g++.exe is on your PATH.
rem
rem Option B: MSVC + CMake (no MinGW needed). From a terminal in this folder:
rem   cmake -S . -B build
rem   cmake --build build --config Release
rem   The binary is then build\Release\sammy-chess.exe
rem
rem Option C: Clang. Replace g++ below with clang++ (same flags work).

setlocal
cd /d "%~dp0"

where g++ >nul 2>nul
if errorlevel 1 (
    echo error: g++ not found on PATH.
    echo.
    echo Install MinGW-w64 ^(https://winlibs.com/ or MSYS2 https://www.msys2.org/^)
    echo and add its bin folder to PATH, OR build with MSVC + CMake:
    echo   cmake -S . -B build
    echo   cmake --build build --config Release
    echo   ^(binary: build\Release\sammy-chess.exe^)
    exit /b 1
)

echo Building sammy-chess.exe with g++ ...

rem Prefer -march=native (fastest on this machine); fall back without it.
g++ -O3 -std=c++17 -march=native -pthread src\*.cpp -o sammy-chess.exe 2>nul
if errorlevel 1 (
    echo -march=native not supported here, rebuilding without it ...
    g++ -O3 -std=c++17 -pthread src\*.cpp -o sammy-chess.exe
    if errorlevel 1 (
        echo Build failed. See the errors above.
        exit /b 1
    )
)

echo Built sammy-chess.exe
echo.
echo Quick check:
(echo uci& echo isready& echo quit) | sammy-chess.exe
echo.
echo ============================================================
echo Add it to En Croissant:
echo   1. Open En Croissant, go to Engines.
echo   2. Add a new UCI engine and select this file:
echo        %CD%\sammy-chess.exe
echo   3. Name it SammyChess, then use it for analysis or play.
echo   Full steps: docs\GUI-SETUP.md
echo ============================================================

endlocal
