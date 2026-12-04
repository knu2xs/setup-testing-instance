#  Setup Testing Instance

1. Run `setup_pro.cmd` as administrator.
    - Creates directories for setup resources.
        - `C:\setup`
            - `C:\setup\pro`
            - `C:\setup\data`
    - Opens, in Explorer, the locations to retrieve either the daily build or release candidates.
    - Leave this command prompt window open.

2. Copy `setup.msi` with supporting files from correct location to `C:\setup\pro`. The necessary locations are already opened for you in Explorer.

3. Return to the command prompt, press enter and let the script continue. It will... 
    - Install Chocolatey
      
    - Use Chocolatey to install...
        - 7Zip
        - Git
        - VSCode
        
    - Install .NET Desktop Runtime 10 and WebView2 Runtime (ArcGIS Pro 3.8 prerequisites).

    - Download and silently install Miniconda for all users to `C:\ProgramData\miniconda3` using the [documented installer](https://www.anaconda.com/docs/getting-started/miniconda/install).

    - Install ArcGIS Pro for all users.

    - Copy US 2026 Business Analyst data to `C:\data\ba_data\usa_2026` and install its data license.

4. Optional: Install single-use license by running `license_single_use.cmd` as the current user (_not Administrator_).

5. Optional: Setup `arcgis` Conda environment by running `create_arcgis_environment.cmd` as the current user (_not Administrator_). This clones the default `arcgispro-py3` environment and sets ArcGIS Pro to use the new `arcgis` environment. Because Miniconda is installed for all users, the environment is usually created under `%USERPROFILE%\.conda\envs\arcgis`.
