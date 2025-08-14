# Ensure NuGet provider is available
if (-not (Get-PackageProvider -Name NuGet -ErrorAction SilentlyContinue)) {
    Install-PackageProvider -Name NuGet -Force -Scope CurrentUser
}

# Get latest version of Microsoft.Graph
$latestVersion = (Find-Module -Name Microsoft.Graph).Version

# Check installed version
$installedModule = Get-InstalledModule -Name Microsoft.Graph -ErrorAction SilentlyContinue

# Install or update as needed
if (-not $installedModule) {
    Install-Module -Name Microsoft.Graph -Scope CurrentUser -Force -AllowClobber
}
elseif ($installedModule.Version -lt $latestVersion) {
    Update-Module -Name Microsoft.Graph -Force
}
