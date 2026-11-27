@echo off
cd /d "%~dp0StudySync\frontend\studysync_app"
flutter build apk --debug
pause
