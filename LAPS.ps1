# Ensure TLS 1.2 is used for secure connections[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12# Check to see the package are installed and install if not# Ensure NuGet is available
IF ('NuGet' -notin (Get-PackageProvider).Name) {
    $null = Install-PackageProvider -Name 'NuGet' -Force -Scope CurrentUser
  }

# Get the latest version available from the PowerShell Gallery
$latestVersion = Find-Module -Name Microsoft.Graph | Select-Object -ExpandProperty Version

# Check if Microsoft.Graph is installed and up to date
$installedModule = Get-InstalledModule -Name Microsoft.Graph -ErrorAction SilentlyContinue

if (-not $installedModule) {
     Install-Module -Name Microsoft.Graph -Scope CurrentUser -Force  -AllowClobber
}
elseif ($installedModule.Version -lt $latestVersion) {
     Update-Module -Name Microsoft.Graph -Force
}
else {
 }Set-Clipboard -Value $null#Add the GUI Add-Type -AssemblyName System.Windows.FormsAdd-Type -AssemblyName System.DrawingAdd-Type -AssemblyName PresentationCore
#Import Module powershellImport-Module -name Microsoft.Graph.Authentication# Create a font (FontFamily, Size, Style)$font = New-Object System.Drawing.Font("Arial", 12, [System.Drawing.FontStyle]::Regular)# Create the form$form = New-Object System.Windows.Forms.Form$form.Text = “LAPS Lookup”$form.Width = 440$form.Height = 400# Label$label = New-Object System.Windows.Forms.Label$label.Text = “Enter Computer Name”$label.Font = $font$label.AutoSize = $true$label.Location = New-Object System.Drawing.Point(10,20)#Button1$button1 = New-Object System.Windows.Forms.Button$button1.Text = “Get LAPS Password”$button1.Font = $font$button1.AutoSize =$true$button1.Location = New-Object System.Drawing.Point(10,230)#Button2$button2 = New-Object System.Windows.Forms.Button$button2.Text = “Exit”$button2.Font = $font$button2.AutoSize =$true$button2.Location = New-Object System.Drawing.Point(320,230)# TextBox$textBox = New-Object System.Windows.Forms.TextBox$textBox.Location = New-Object System.Drawing.Point(10,60)$textBox.Size = New-Object System.Drawing.Size(250,10)$textBox.Font = $font# Result Label
$resultLabel = New-Object System.Windows.Forms.Label
$resultLabel.Location = New-Object System.Drawing.Point(10,120)
$resultLabel.AutoSize =$true
$resultLabel.Font = $font
#Button1 Click$button1.Add_Click({$Response = $null $NameTrim = $textBox.Text.Trim()
    if (-not $NameTrim) {
        [System.Windows.Forms.MessageBox]::Show("Please enter a computer name.","Error",[System.Windows.Forms.MessageBoxButtons]::OK,[System.Windows.Forms.MessageBoxIcon]::Warning)
        return
    }
 try {
        Connect-MgGraph -ClientID "29d847f1-b70c-49a4-9c15-adf1997e771e" -TenantId "b8df29df-bc3b-4398-b02e-7830de1e1b45" -Scope "DeviceLocalCredential.Read.All", "Device.Read.All" -NoWelcome       
        $Response = Get-LapsAADPassword -DeviceIds $NameTrim -IncludePasswords -AsPlainText -ErrorAction Stop

        if (-not $Response.Password) {
            $resultLabel.Text = "Failed to retrieve LAPS password."
        } else {
             $resultLabel.Text = "LAPS-Admin password:`n$($Response.Password)"
              [System.Windows.Forms.Clipboard]::SetText($Response.Password)
   
        }
    } catch {

        $resultLabel.Text = "Error: Computer not found or connection failed."
    } 
       
    })#Button2 Click$button2.Add_Click({if (Get-MgContext) {Disconnect-MgGraph  | Out-Null      } else {    }$form.Close() })#create the form$form.Controls.Add($label)$form.Controls.Add($button1)$form.Controls.Add($button2)$form.Controls.Add($textBox)$form.Controls.Add($resultLabel)# Show the form$form.Add_Shown({ $form.Activate() })[void]$form.ShowDialog()