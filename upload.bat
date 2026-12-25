@echo off
title Valkyrie GitHub Uploader
cd /d "%~dp0"
python upload_github.py %*
echo.
pause

