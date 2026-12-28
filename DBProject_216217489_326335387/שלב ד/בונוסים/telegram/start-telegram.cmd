@echo off
rem Starts the program that sends the waiting alerts to Telegram. Close the window to stop it.
cd /d "%~dp0"
if not exist .env (
  copy .env.example .env >nul
  echo A new file named .env was created in this folder.
  echo Write the bot token and the chat id in it, save it, and run this file again.
  notepad .env
  pause
  exit /b 1
)
docker compose --env-file ../../.env --env-file .env up --build
pause
