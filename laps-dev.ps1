# LAPS Lookup 
# Fast loading with lazy module import
# David Cherry with help from Tom Yates

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
Set-Clipboard -Value $null

# Add GUI assemblies (these load quickly)
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName PresentationCore

# Create GUI immediately
$font = New-Object System.Drawing.Font("Arial", 12, [System.Drawing.FontStyle]::Regular)

$form = New-Object System.Windows.Forms.Form
$form.Text = "LAPS Lookup"
$form.Width = 440
$form.Height = 340


$label = New-Object System.Windows.Forms.Label
$label.Text = "Password for $env:computername"
$label.Font = $font
$label.AutoSize = $true
$label.Location = New-Object System.Drawing.Point(10,20)

$button1 = New-Object System.Windows.Forms.Button
$button1.Text = "Authenticate"
$button1.Font = $font
$button1.AutoSize = $true
$button1.Location = New-Object System.Drawing.Point(10,230)

$button2 = New-Object System.Windows.Forms.Button
$button2.Text = "Exit"
$button2.Font = $font
$button2.AutoSize = $true
$button2.Location = New-Object System.Drawing.Point(320,230)

$resultLabel = New-Object System.Windows.Forms.Label
$resultLabel.Location = New-Object System.Drawing.Point(10,120)
$resultLabel.AutoSize = $true
$resultLabel.Font = $font

# Flag to track module loading state
$script:moduleLoaded = $false
$script:authenticated = $false

# Function to ensure Graph modules are installed
function Ensure-GraphInstalled {
    $resultLabel.Text = "Checking Graph modules..."
    $form.Refresh()
    
    # Ensure NuGet is available
    if ('NuGet' -notin (Get-PackageProvider).Name) {
        $resultLabel.Text = "Installing NuGet provider..."
        $form.Refresh()
        $null = Install-PackageProvider -Name 'NuGet' -Force -Scope CurrentUser
    }
    

    $modules = @('Microsoft.Graph.Authentication', 'Microsoft.Graph.Identity.DirectoryManagement')
    Foreach ($module in $modules) {
        # Check if the module is installed
        $installedModule = Get-InstalledModule -Name $module -ErrorAction SilentlyContinue

        if (-not $installedModule) {
            # Install the module if not installed
            $resultLabel.Text = "Installing modules (may take a minute)..."
            $form.Refresh()
            Install-Module -Name $module -Scope CurrentUser -Force -AllowClobber
            $resultLabel.Text = "Graph modules installed successfully"
            $form.Refresh()
        }
        elseif ($installedModule.Version -lt (Find-Module -Name $module).Version) {
            # Update the module if a newer version is available
            Update-Module -Name $module -Force
        }
    }
}

# Button1 Click Event Handler - Initial authentication
$button1.Add_Click({
    if ($button1.Text -eq "Authenticate") {
        try {
            # Check and install modules if needed (only on first run)
            if (-not $script:moduleLoaded) {
                # First ensure modules are installed
                Ensure-GraphInstalled
                
                $resultLabel.Text = "Loading modules..."
                $form.Refresh()
                
                # Now load the required modules
                Import-Module Microsoft.Graph.Authentication -ErrorAction Stop
                Import-Module Microsoft.Graph.Identity.DirectoryManagement -ErrorAction Stop
                $script:moduleLoaded = $true
            }
            
            # Authenticate using your specific app registration
            Connect-MgGraph -ClientID "29d847f1-b70c-49a4-9c15-adf1997e771e" `
                           -TenantId "b8df29df-bc3b-4398-b02e-7830de1e1b45" `
                           -Scope "DeviceLocalCredential.Read.All", "Device.Read.All" `
                           -NoWelcome
            
            # Verify connection
            $context = Get-MgContext
            if ($context) {
                $button1.Text = "Get Password"
                $resultLabel.Text = "Authenticated. Click to get password."
                $script:authenticated = $true
                
                # Re-wire the button for password retrieval
                $button1.remove_Click($button1_Click)
                $button1.Add_Click({
                    try {
                        $resultLabel.Text = "Retrieving password..."
                        $form.Refresh()
                        
                        # Use the Graph cmdlet directly (most reliable)
                        $Response = Get-LapsAADPassword -DeviceIds $env:COMPUTERNAME `
                                                       -IncludePasswords `
                                                       -AsPlainText `
                                                       -ErrorAction Stop
                        
                        if ([string]::IsNullOrWhiteSpace($Response.Password)) {
                            $resultLabel.Text = "Failed to retrieve LAPS password."
                        } else {
                            $resultLabel.Text = "LAPS-Admin password:`n$($Response.Password)"
                            [System.Windows.Forms.Clipboard]::SetText($Response.Password)
                        }
                    }
                    catch {
                        $errorMsg = $_.Exception.Message
                        $resultLabel.Text = "Error: $errorMsg"
                    }
                })
            } else {
                throw "Failed to establish Graph context"
            }
        }
        catch {
            $errorMsg = $_.Exception.Message
            $resultLabel.Text = "Auth failed: $errorMsg"
            
            # Provide diagnostic information
            if ($errorMsg -like "*not recognized*") {
                $resultLabel.Text = "Module load failed. Checking installation..."
                
                # Check if modules are installed
                $authModule = Get-Module -ListAvailable -Name Microsoft.Graph.Authentication
                $lapsModule = Get-Module -ListAvailable -Name Microsoft.Graph.Identity.DirectoryManagement
                
                if (-not $authModule) {
                    $resultLabel.Text = "Microsoft.Graph.Authentication not installed"
                } elseif (-not $lapsModule) {
                    $resultLabel.Text = "Microsoft.Graph.Identity.DirectoryManagement not installed"
                } else {
                    $resultLabel.Text = "Modules found but failed to load: $errorMsg"
                }
            }
        }
    }
})

# Button2 Click Event Handler - Exit
$button2.Add_Click({
    if ($script:authenticated) {
        try {
            Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null
        } catch {}
    }
    $form.Close()
})

# Add controls to form
$form.Controls.Add($label)
$form.Controls.Add($button1)
$form.Controls.Add($button2)
$form.Controls.Add($resultLabel)

# Show the form
$form.Add_Shown({ $form.Activate() })
[void]$form.ShowDialog()