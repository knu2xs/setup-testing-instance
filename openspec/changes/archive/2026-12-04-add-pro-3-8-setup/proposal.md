# Proposal

## Why

`setup_pro.cmd` and its companion scripts target ArcGIS Pro 3.5. They install Anaconda through Chocolatey, pin .NET Desktop Runtime 8, and use US 2025 Business Analyst data and the Pro 3.5 single use authorization file. ArcGIS Pro 3.8 needs .NET Desktop Runtime 10; .NET 11 does not satisfy the requirement. Testing on 3.8 also calls for current Business Analyst data and the Pro 3.8 single use authorization file.

## What Changes

- Update `setup_pro.cmd` in place, which is the repo's convention of a single script kept current. Keep the current flow:
  - Check for admin rights.
  - Create `C:\setup\pro`.
  - Open the install shares (`\\metro`, `\\archive2\ProSetups`) and `C:\setup\pro` in Explorer.
  - Pause so the user can choose and copy the Pro build.
- Install Miniconda with the documented silent installer from `repo.anaconda.com` instead of `choco install anaconda3`. That Miniconda's `conda` creates the `arcgis` environment.
- Keep Chocolatey for 7-Zip, Git, VS Code, and WebView2 Runtime. Pin the .NET runtime to the Pro 3.8 requirement, .NET Desktop Runtime 10.
- Install ArcGIS Pro with `LOCK_AUTH_SETTINGS=FALSE`. Every MSI install the script runs must pass this property.
- Use `AUTHORIZATION_TYPE=SINGLE_USE`. Point `license_single_use.cmd` at `ArcGISPro3.8\Single Use\Pro_AdvancedSU.prvc`.
- Update Business Analyst data to the newest released build: US 2026, final build `3.7.0.10`, with its `Internal-BA-USA-2026-NAT-MPI-06_15_27.sdlic` license.
- In `create_arcgis_environment.cmd`, keep the `arcgis` clone command and the `proenv.bat` switch. Point the switch at the Miniconda env location.
- Update `README.md`:
  - Document the 3.8 flow.
  - Fix the `license-single-use.cmd` reference to `license_single_use.cmd`.

## Capabilities

### New Capabilities
- `testing-instance-setup`: Provisions a Windows testing instance with ArcGIS Pro, its prerequisites, a Python environment, Business Analyst data, and licensing.

### Modified Capabilities
<!-- none -->

## Impact

- Modified: `setup_pro.cmd`, `create_arcgis_environment.cmd`, `license_single_use.cmd`, and `README.md`.
- New external dependencies:
  - The Miniconda download from `https://repo.anaconda.com/miniconda/`.
  - The Chocolatey package `dotnet-10.0-desktopruntime`.
- Internal shares used:
  - `\\esri.com\departments\Archive\business_analyst_public\US_2026\Builds\3.7.0.10`
  - `\\Esri.com\software\Esri\Released\Authorization_Files\ArcGISPro3.8`
