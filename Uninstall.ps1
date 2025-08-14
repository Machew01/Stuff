# Define the file to delete
$shortcutName = "LAPS Dev.lnk"
$shortcutPath = "$env:USERPROFILE\OneDrive - MERCURY XRM LTD\Desktop\$shortcutName"
$startMenuPath = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\$shortcutName"
$targetPath = "C:\LAPS\laps-Dev.exe"  



# Delete the file if it exists
if (Test-Path $targetPath) {
    Remove-Item $targetPath -Force
   
} else {
    Write-Output "File not found: $targetPath"
}

# Delete the desktop shortcut if it exists
if (Test-Path $shortcutPath) {
    Remove-Item $shortcutPath -Force
   
} else {
   
}
# Delete the Start menu  shortcut if it exists
if (Test-Path $startMenuPath) {
    Remove-Item $startMenuPath -Force
   
} else {
   
}