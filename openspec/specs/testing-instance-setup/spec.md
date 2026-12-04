# Testing Instance Setup Specification

## Purpose

Provisions a Windows testing instance with ArcGIS Pro, its prerequisites, a conda Python environment, Business Analyst data, and licensing so the machine is ready for testing.

## Requirements

### Requirement: Administrator check
The setup script SHALL verify it is running with administrator privileges and SHALL exit without making changes when it is not.

#### Scenario: Not elevated
- **WHEN** the script is run without administrator privileges
- **THEN** it prints an error explaining how to rerun as administrator and exits with code 1

### Requirement: User-selected Pro build
The setup script SHALL create `C:\setup\pro`, open the Pro build shares and `C:\setup\pro` in Explorer, and pause until the user confirms the installation files are copied.

#### Scenario: Choosing a build
- **WHEN** the script reaches the install-media step
- **THEN** Explorer windows open for `\\metro`, `\\archive2\ProSetups`, and `C:\setup\pro`, and the script waits for a keypress before continuing

### Requirement: Pro 3.8 prerequisites
The setup script SHALL install Microsoft .NET Desktop Runtime 10 (x64) and WebView2 Runtime, and SHALL NOT rely on a later major version to satisfy this requirement.

#### Scenario: Runtime installed
- **WHEN** the prerequisite step completes
- **THEN** `dotnet --list-runtimes` lists a `Microsoft.WindowsDesktop.App 10.0.x` runtime

### Requirement: Miniconda installation
The setup script SHALL install Miniconda for all users with the documented silent installer downloaded from `repo.anaconda.com`, and SHALL NOT use Chocolatey to install conda.

#### Scenario: Miniconda available
- **WHEN** the Miniconda step completes
- **THEN** `C:\ProgramData\miniconda3\condabin\conda.bat` exists and `conda --version` runs

### Requirement: ArcGIS Pro installation
The setup script SHALL install ArcGIS Pro for all users with single use authorization, Professional software class, accepted EULA, and `LOCK_AUTH_SETTINGS=FALSE`. Every MSI install performed by the script SHALL include `LOCK_AUTH_SETTINGS=FALSE`.

#### Scenario: Pro installed with unlocked auth settings
- **WHEN** the Pro install step completes
- **THEN** ArcGIS Pro is installed under `%PROGRAMFILES%\ArcGIS\Pro` and its authorization settings can be changed by the user

### Requirement: Business Analyst data
The setup script SHALL copy the newest available internal US Business Analyst data build to the local data drive and SHALL install its national MPI data license.

#### Scenario: Data copied and licensed
- **WHEN** the Business Analyst step completes
- **THEN** the US 2026 build `3.7.0.10` data is mirrored to `C:\data\ba_data\usa_2026` and `DataLicInstall.exe` has applied `Internal-BA-USA-2026-NAT-MPI-06_15_27.sdlic`

### Requirement: arcgis conda environment
The environment script SHALL clone the Pro `arcgispro-py3` environment as `arcgis` using the Miniconda installation when run as the current user, and SHALL set ArcGIS Pro to use that environment wherever conda created it.

#### Scenario: Pro uses arcgis env
- **WHEN** `create_arcgis_environment.cmd` is run by a non-administrator user after setup
- **THEN** `conda env list` shows `arcgis` (typically under `%USERPROFILE%\.conda\envs\arcgis`) and ArcGIS Pro's active Python environment is set to that path

### Requirement: Single use license
The single use license script SHALL authorize ArcGIS Pro 3.8 Advanced using the Pro 3.8 single use authorization file and SHALL be run as the current user.

#### Scenario: Authorize as current user
- **WHEN** `license_single_use.cmd` is run by a non-administrator user
- **THEN** `SoftwareAuthorizationPro.exe` silently applies `ArcGISPro3.8\Single Use\Pro_AdvancedSU.prvc`
