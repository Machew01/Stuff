# Ensure TLS 1.2 is used for secure connections
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# Ensure NuGet is available
if (-not (Get-PackageProvider -Name NuGet -ErrorAction SilentlyContinue)) {
    Install-PackageProvider -Name 'NuGet' -Force -Scope CurrentUser
}

# Ensure Microsoft.Graph is installed and up to date
$latestVersion = (Find-Module -Name Microsoft.Graph).Version
$installedModule = Get-InstalledModule -Name Microsoft.Graph -ErrorAction SilentlyContinue
if (-not $installedModule) {
    Install-Module -Name Microsoft.Graph -Scope CurrentUser -Force -AllowClobber
} elseif ($installedModule.Version -lt $latestVersion) {
    Update-Module -Name Microsoft.Graph -Force
}

# Clear clipboard
Set-Clipboard -Value $null

# Load required assemblies
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName PresentationCore

# Import Microsoft Graph module
Import-Module Microsoft.Graph.Authentication

# Create font
$font = New-Object System.Drawing.Font("Arial", 12, [System.Drawing.FontStyle]::Regular)

# Create form
$form = New-Object System.Windows.Forms.Form
$form.Text = "LAPS Lookup"
$form.Width = 440
$form.Height = 400

# Create label
$label = New-Object System.Windows.Forms.Label
$label.Text = "Password for $env:COMPUTERNAME"
$label.Font = $font
$label.AutoSize = $true
$label.Location = New-Object System.Drawing.Point(10, 20)

# Create result label
$resultLabel = New-Object System.Windows.Forms.Label
$resultLabel.Location = New-Object System.Drawing.Point(10, 120)
$resultLabel.AutoSize = $true
$resultLabel.Font = $font

# Create Authenticate/Get Password button
$button1 = New-Object System.Windows.Forms.Button
$button1.Text = "Authenticate"
$button1.Font = $font
$button1.AutoSize = $true
$button1.Location = New-Object System.Drawing.Point(10, 230)

# Create Exit button
$button2 = New-Object System.Windows.Forms.Button
$button2.Text = "Exit"
$button2.Font = $font
$button2.AutoSize = $true
$button2.Location = New-Object System.Drawing.Point(320, 230)

# Button1 Click - Authenticate and Get Password
$button1.Add_Click({
    try {
        Connect-MgGraph -ClientID "29d847f1-b70c-49a4-9c15-adf1997e771e" `
                        -TenantId "b8df29df-bc3b-4398-b02e-7830de1e1b45" `
                        -Scope "DeviceLocalCredential.Read.All", "Device.Read.All" `
                        -NoWelcome
        $button1.Text = "Get Password"

        # Replace click handler with password retrieval
        $button1.Remove_Click($button1_Click)
        $button1.Add_Click({
            try {
                $Response = Get-LapsAADPassword -DeviceIds $env:COMPUTERNAME -IncludePasswords -AsPlainText -ErrorAction Stop
                if ([string]::IsNullOrWhiteSpace($Response.Password)) {
                    $resultLabel.Text = "Failed to retrieve LAPS password."
                } else {
                    $resultLabel.Text = "LAPS-Admin password:`n$($Response.Password)"
                    [System.Windows.Forms.Clipboard]::SetText($Response.Password)
                }
            } catch {
                $resultLabel.Text = "Error retrieving LAPS password: $_"
            }
        })
    } catch {
        $resultLabel.Text = "Error: Computer not found or connection failed."
    }
})

# Button2 Click - Exit
$button2.Add_Click({
    if (Get-MgContext) {
        Disconnect-MgGraph | Out-Null
    }
    $form.Close()
})

# Add controls to form
$form.Controls.Add($label)
$form.Controls.Add($button1)
$form.Controls.Add($button2)
$form.Controls.Add($resultLabel)

# Show form
$form.Add_Shown({ $form.Activate() })
[void]$form.ShowDialog()
