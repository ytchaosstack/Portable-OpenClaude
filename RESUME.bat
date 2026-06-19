@echo off
REM ===========================================================
REM  Portable-OpenClaude - Resume a previous session (Windows)
REM  Usage:
REM    RESUME.bat                 Pick a past session interactively
REM    RESUME.bat <session-id>    Resume that specific session
REM ===========================================================
if "%~1"=="" (
    call "%~dp0START.bat" --resume
) else (
    call "%~dp0START.bat" --resume %1
)
