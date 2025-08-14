if (-not (Get-PackageProvider -Name NuGet -ErrorAction SilentlyContinue)) {
   
    Install-PackageProvider -Name NuGet -Scope CurrentUser -force 
}