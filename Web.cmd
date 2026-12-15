@echo off
cd /d "%~dp0"
if not exist build\web\main.dart.js (
 call flutter build web --no-web-resources-cdn --dart-define=USE_MOCK_API=false --dart-define=API_BASE_URL=http://127.0.0.1:8090
 if errorlevel 1 exit /b 1
)
node Web.mjs
