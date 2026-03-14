@echo off
setlocal

:: 1. Configuration
echo --- Django Project Automator ---
set /p PROJECT_NAME="Enter Project Name: "
set /p APP_NAME="Enter App Name: "
set /p USER_NAME="Admin Username: "
set /p USER_EMAIL="Admin Email: "
set /p USER_PASS="Admin Password: "

:: 2. Environment Setup
mkdir "%PROJECT_NAME%"
cd "%PROJECT_NAME%"
python -m venv venv
call venv\Scripts\activate

:: 3. Installation
python -m pip install --upgrade pip django
django-admin startproject "%PROJECT_NAME%" .
python manage.py startapp "%APP_NAME%"

:: 4. Update settings.py (Register the App)
powershell -Command "(Get-Content %PROJECT_NAME%\settings.py) -replace \"'django.contrib.staticfiles',\", (\"'django.contrib.staticfiles',\" + [char]10 + \"    '%APP_NAME%',\") | Set-Content %PROJECT_NAME%\settings.py"

:: 5. Create App-level urls.py
echo from django.urls import path > %APP_NAME%\urls.py
echo. >> %APP_NAME%\urls.py
echo urlpatterns = [ >> %APP_NAME%\urls.py
echo. >> %APP_NAME%\urls.py
echo ] >> %APP_NAME%\urls.py

:: 6. Update Project-level urls.py
:: This adds 'include' to imports and links your app's URLs to the root path
powershell -Command "(Get-Content %PROJECT_NAME%\urls.py) -replace 'from django.urls import path', 'from django.urls import path, include' -replace 'admin.site.urls\),', ('admin.site.urls),' + [char]10 + '    path('''', include(''%APP_NAME%.urls'')),') | Set-Content %PROJECT_NAME%\urls.py"

:: 7. Database & Superuser
echo Running Migrations...
python manage.py migrate
set DJANGO_SUPERUSER_PASSWORD=%USER_PASS%
python manage.py createsuperuser --no-input --username "%USER_NAME%" --email "%USER_EMAIL%"

:: 8. Finalize
python -m pip freeze > requirements.txt
echo ------------------------------------------
echo Setup Complete!
echo Project: %PROJECT_NAME%
echo App: %APP_NAME% (Registered and Linked)
echo ------------------------------------------
python manage.py runserver

endlocal
