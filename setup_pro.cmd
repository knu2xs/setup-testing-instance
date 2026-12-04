ECHO OFF

NET SESSION >nul 2>&1

IF %ERRORLEVEL% EQU 0 (
   ECHO.

) ELSE (

   ECHO.-------------------------------------------------------------
   ECHO ERROR: YOU ARE NOT RUNNING THIS WITH ADMINISTRATOR PRIVILEGES.
   ECHO. -------------------------------------------------------------
   ECHO. If you're seeing this, it means you don't have admin privileges!
   ECHO.
   ECHO. You will need to restart this script with Administrator privileges by right-clicking and select "Run As Administrator"
   PAUSE

   EXIT /B 1
)

IF NOT EXIST "C:/setup" MKDIR "C:/setup"
IF NOT EXIST "C:/setup/pro" MKDIR "C:/setup/pro"

ECHO. Please copy ArcGIS Pro installation resources to C:/setup/pro
explorer \\metro
explorer \\archive2\ProSetups
explorer C:\setup\pro
PAUSE

@"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -InputFormat None -ExecutionPolicy Bypass -Command "[System.Net.ServicePointManager]::SecurityProtocol = 3072; iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))" && SET "PATH=%PATH%;%ALLUSERSPROFILE%\chocolatey\bin"

choco feature enable -n=allowGlobalConfirmation

choco install 7zip 

choco install vscode
setx /M path "%path%;C:\Program Files\Microsoft VS Code\bin"

choco install git 

REM ArcGIS Pro 3.8 requires .NET Desktop Runtime 10; the unpinned package can resolve to a newer major version.
choco install dotnet-10.0-desktopruntime

choco install webview2-runtime

REM Miniconda documented silent install: https://www.anaconda.com/docs/getting-started/miniconda/install
curl.exe -L -o "C:\setup\Miniconda3-latest-Windows-x86_64.exe" "https://repo.anaconda.com/miniconda/Miniconda3-latest-Windows-x86_64.exe"
START /WAIT "" "C:\setup\Miniconda3-latest-Windows-x86_64.exe" /InstallationType=AllUsers /RegisterPython=0 /AddToPath=0 /S /D=C:\ProgramData\miniconda3
setx /M path "%path%;C:\ProgramData\miniconda3\condabin"

CALL refreshenv

START /WAIT msiexec.exe /i "C:\setup\pro\ArcGISPro.msi" /qb ALLUSERS=1 SOFTWARE_CLASS=Professional AUTHORIZATION_TYPE=SINGLE_USE ACCEPTEULA=yes LOCK_AUTH_SETTINGS=FALSE

IF NOT EXIST "C:/data/ba_data" MKDIR "C:/data/ba_data"

CALL robocopy "\\esri.com\departments\Archive\business_analyst_public\US_2026\Builds\3.7.0.10\ESRI_BA_2026_US_Data_Update" "C:/data/ba_data/usa_2026" /mir /mt /z

CALL "%PROGRAMFILES%\ArcGIS\Pro\bin\DataLicInstall.exe" "\\esri.com\departments\Archive\business_analyst_public\US_2026\Builds\3.7.0.10\SDLICs_US_2026\Internal-BA-USA-2026-NAT-MPI-06_15_27.sdlic"
