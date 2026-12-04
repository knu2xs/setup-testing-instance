conda create -n arcgis --clone "%PROGRAMFILES%\ArcGIS\Pro\bin\Python\envs\arcgispro-py3"

REM Miniconda is installed for all users, so a standard user's env may land in %USERPROFILE%\.conda\envs instead; ask conda where it is.
FOR /F "tokens=1,*" %%A IN ('CALL conda env list ^| findstr /B /C:"arcgis "') DO SET "ARCGIS_ENV=%%B"

CALL "%PROGRAMFILES%\ArcGIS\Pro\bin\Python\Scripts\proenv.bat" -p "%ARCGIS_ENV%"
