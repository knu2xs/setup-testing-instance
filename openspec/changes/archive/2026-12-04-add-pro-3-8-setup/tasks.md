# Tasks

## 1. Setup script skeleton

- [x] 1.1 Update `setup_pro.cmd` in place, keeping the admin check, the `C:\setup\pro` creation, the Explorer windows for `\\metro`, `\\archive2\ProSetups`, and `C:\setup\pro`, and the `PAUSE`. Verify that running it non-elevated prints the admin error and exits 1.

## 2. Prerequisites

- [x] 2.1 Keep the Chocolatey bootstrap, `allowGlobalConfirmation`, and the installs for `7zip`, `vscode` (with its PATH `setx`), `git`, and `webview2-runtime`. Remove `choco install anaconda3` and its PATH `setx`. Verify with `findstr /i /c:"anaconda3" /c:"tools\Anaconda" setup_pro.cmd create_arcgis_environment.cmd`, which should return nothing.
- [x] 2.2 Replace `choco install dotnet-8.0-desktopruntime` with `choco install dotnet-10.0-desktopruntime`. After running, verify that `dotnet --list-runtimes` shows `Microsoft.WindowsDesktop.App 10.0.x`.

## 3. Miniconda

- [x] 3.1 Download `https://repo.anaconda.com/miniconda/Miniconda3-latest-Windows-x86_64.exe` to `C:\setup`. Install it silently with `START /WAIT "" ... /InstallationType=AllUsers /RegisterPython=0 /AddToPath=0 /S /D=C:\ProgramData\miniconda3`. Verify that `C:\ProgramData\miniconda3\condabin\conda.bat --version` runs.
- [x] 3.2 Add `C:\ProgramData\miniconda3\condabin` to the machine PATH with `setx /M`. Verify that `conda --version` works in a new prompt.

## 4. ArcGIS Pro and Business Analyst data

- [x] 4.1 Keep the Pro install: `msiexec /i C:\setup\pro\ArcGISPro.msi /qb ALLUSERS=1 SOFTWARE_CLASS=Professional AUTHORIZATION_TYPE=SINGLE_USE ACCEPTEULA=yes LOCK_AUTH_SETTINGS=FALSE`. Verify that every `msiexec` line in the script contains `LOCK_AUTH_SETTINGS=FALSE`.
- [x] 4.2 Point the robocopy at `\\esri.com\departments\Archive\business_analyst_public\US_2026\Builds\3.7.0.10\ESRI_BA_2026_US_Data_Update` with target `C:\data\ba_data\usa_2026`. Verify that both paths exist after a run.
- [x] 4.3 Point `DataLicInstall.exe` at `\\esri.com\departments\Archive\business_analyst_public\US_2026\Builds\3.7.0.10\SDLICs_US_2026\Internal-BA-USA-2026-NAT-MPI-06_15_27.sdlic`. Verify that US 2026 data shows as licensed in Pro's Business Analyst data source list.

## 5. Conda environment

- [x] 5.1 In `create_arcgis_environment.cmd`, keep `conda create -n arcgis --clone "%PROGRAMFILES%\ArcGIS\Pro\bin\Python\envs\arcgispro-py3"` unchanged. With Miniconda on PATH, it now uses Miniconda. Verify that `conda env list` shows `arcgis`.
- [x] 5.2 Keep `proenv.bat -p`, but pass the `arcgis` path read from `conda env list` instead of `C:\tools\Anaconda3\envs\arcgis`. Verify that Pro > Settings > Package Manager shows `arcgis` as the active environment.

## 6. Licensing and docs

- [x] 6.1 Update `license_single_use.cmd` to `\\Esri.com\software\Esri\Released\Authorization_Files\ArcGISPro3.8\Single Use\Pro_AdvancedSU.prvc`. Verify that running it as a standard user authorizes Pro Advanced single use.
- [x] 6.2 Update `README.md`:
  - Describe the 3.8 flow: .NET 10, WebView2, Miniconda installed silently, US 2026 data under `C:\data\ba_data`, and the `arcgis` env location.
  - Rename the `license-single-use.cmd` reference to `license_single_use.cmd`.

  Verify that every file name the README mentions exists in the repo.

## 7. Integration

- [x] 7.1 On a clean testing VM, run `setup_pro.cmd` elevated, then run `license_single_use.cmd` and `create_arcgis_environment.cmd` as a standard user. Confirm that Pro 3.8 launches with single use authorization, the `arcgis` env is active, and US 2026 Business Analyst data is available.
