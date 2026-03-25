@echo off
setlocal

echo [1/2] Stopping Tomcat...
cd /d "D:\Tomcat\bin"
call shutdown.bat

echo [2/2] Tomcat stop command sent.
echo MySQL service is left running on purpose.
pause
