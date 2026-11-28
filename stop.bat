@echo off
setlocal enabledelayedexpansion
chcp 65001 >nul

set "PROJECT_DIR=%~dp0"
cd /d "%PROJECT_DIR%"
set "CATALINA_HOME=%PROJECT_DIR%tomcat\apache-tomcat-10.1.36"
set "CATALINA_BASE=%CATALINA_HOME%"

if not defined JAVA_HOME (
    if exist "C:\Program Files\Eclipse Adoptium\jdk-21.0.13.9-hotspot" (
        set "JAVA_HOME=C:\Program Files\Eclipse Adoptium\jdk-21.0.13.9-hotspot"
    )
)

echo Dang tat Tomcat Server...
call "tomcat\apache-tomcat-10.1.36\bin\shutdown.bat"
echo Da giai phong cong 8080 va 8005.
