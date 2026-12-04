# Design

## Context

The repo keeps a single, current `setup_pro.cmd`. It was formerly `setup_pro_3.0.cmd` and is updated in place for each Pro release.

`setup_pro.cmd` runs elevated and performs these steps in order:
1. Admin check.
2. Create `C:\setup\pro`.
3. Open the shares in Explorer and pause.
4. Install Chocolatey.
5. Install tools with `choco`. Before this change that included `anaconda3`, `dotnet-8.0-desktopruntime`, and `webview2-runtime`.
6. Install the Pro MSI.
7. Robocopy Business Analyst data to `C:\data\ba_data` and install its `.sdlic`.

Two optional scripts run as the current user (not admin):
- `create_arcgis_environment.cmd` runs `conda create --clone` and then `proenv.bat`.
- `license_single_use.cmd` applies the single use authorization.

Paths verified on the internal shares as of 2026-12-04:
- The newest Business Analyst release is `\\esri.com\software\Esri\Released\Business_Analyst\2026_OnPremise_Data_Update_US`, released 2026-07-07.
  - Its `US_2026_BA_Desktop_Pro_Data.lnk` shortcut targets the final build, `3.7.0.10`, on the Archive share.
  - `US_2026` does not exist on `\\redarchive4`.
- `\\esri.com\departments\Archive\business_analyst_public\US_2026\Builds\3.7.0.10\ESRI_BA_2026_US_Data_Update` holds the uncompressed data. A `Compressed` sibling folder holds `.7z` archives of the same data.
- `\\esri.com\departments\Archive\business_analyst_public\US_2026\Builds\3.7.0.10\SDLICs_US_2026\Internal-BA-USA-2026-NAT-MPI-06_15_27.sdlic`. The license folder is `SDLICs_US_2026`, not `SDLICs` as in 2025.
- `\\Esri.com\software\Esri\Released\Authorization_Files\ArcGISPro3.8\Single Use\Pro_AdvancedSU.prvc`

## Goals / Non-Goals

**Goals:**
- Bring `setup_pro.cmd` and its companion scripts to Pro 3.8 without changing the step order.
- Install Miniconda with the documented silent installer.
- Pin the runtime prerequisites to what Pro 3.8 requires.

**Non-Goals:**
- Changing the conda clone command or the `proenv.bat` switching logic. Only the env path that `proenv.bat` receives changes.
- Moving the conda environment step back into the elevated script.
- Parameterizing builds or paths.

## Decisions

- **Update in place.** Update `setup_pro.cmd` instead of adding a per-version script. This follows the upstream rename of `setup_pro_3.0.cmd` to `setup_pro.cmd` and the deletion of `setup_pro_2.9.cmd`.
- **Install Miniconda for all users at `C:\ProgramData\miniconda3`.**
  - Download `https://repo.anaconda.com/miniconda/Miniconda3-latest-Windows-x86_64.exe` to `C:\setup` with `curl.exe`.
  - Run it with `START /WAIT "" <exe> /InstallationType=AllUsers /RegisterPython=0 /AddToPath=0 /S /D=C:\ProgramData\miniconda3`.
  - The all-users install fits the elevated script and the all-users Pro install.
  - Add `condabin` to the machine PATH with `setx /M`, so `conda` resolves in the user's later prompt for `create_arcgis_environment.cmd`.
  - Alternatives considered:
    - `choco install miniconda3`: rejected at the user's request.
    - A per-user (JustMe) install: rejected because the elevated script would install Miniconda into the admin's profile.
- **Resolve the `arcgis` env location from conda.**
  - The base install under `C:\ProgramData` is admin-writable only. When a standard user runs `conda create -n arcgis`, conda falls back to the first writable `envs_dirs` entry, normally `%USERPROFILE%\.conda\envs`.
  - `create_arcgis_environment.cmd` reads the env's path from `conda env list` and passes it to `proenv.bat -p`. This keeps the clone and switch commands as they were and avoids hard-coding a path that depends on who runs the script.
- **Install .NET Desktop Runtime 10 with `choco install dotnet-10.0-desktopruntime`.**
  - The unpinned `dotnet-desktopruntime` package can resolve to .NET 11, which Pro 3.8 does not accept.
  - Keep `webview2-runtime`, which Pro requires.
- **Pass `LOCK_AUTH_SETTINGS=FALSE` on every `msiexec` call.**
  - Pro is the only MSI today. The Business Analyst data is mirrored with robocopy, not installed by MSI.
  - Any MSI added later must carry the property.
- **Business Analyst data follows the existing pattern.**
  - Mirror the uncompressed data to `C:\data\ba_data\usa_2026` with `robocopy /mir /mt /z`.
  - Apply the NAT-MPI `.sdlic` with `DataLicInstall.exe`.
- **Single use license naming.**
  - The MSI property is `AUTHORIZATION_TYPE=SINGLE_USE`.
  - The helper script is `license_single_use.cmd`. Correct the README reference to it.
  - The license file is the 3.8 `Pro_AdvancedSU.prvc`.

## Risks / Trade-offs

- [Newer Miniconda builds may prompt for Anaconda channel Terms of Service on `conda create`] → The clone copies from a local env, so it should not contact the default channels. If a ToS error appears, run `conda tos accept` for the default channels before cloning.
- [`Miniconda3-latest` is not reproducible] → Acceptable for a testing instance. If reproducibility becomes important, pin a versioned installer URL.
- [The `conda env list` output format could change] → The parse matches a line that starts with `arcgis ` and takes the remaining text as the path. If the format changes, `proenv.bat` receives an empty path and fails visibly.
- [The BA data build is `3.7.0.10`, labeled for Pro 3.7] → Business Analyst data builds are forward compatible with later Pro releases. Confirm during the integration run that Pro 3.8 lists the US 2026 data as licensed.
- [The Archive share path may move] → The Released share's `.lnk` is the authoritative pointer. Re-read its target if the path stops resolving.
