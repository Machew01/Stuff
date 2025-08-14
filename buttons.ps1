# Create a WPF Window
Add-Type -AssemblyName PresentationFramework

# Create the Window
$Window = New-Object System.Windows.Window
$Window.Title = "Button Text Change Example"
$Window.Width = 300
$Window.Height = 200

# Create a Button
$Button = New-Object System.Windows.Controls.Button
$Button.Content = "Click Me"
$Button.Width = 100
$Button.Height = 50
$Button.HorizontalAlignment = "Center"
$Button.VerticalAlignment = "Center"

# Add an Event Handler for the Button Click
$Button.Add_Click({
    $Button.Content = "Clicked!" # Change the button text
      $Button.Add_Click({   
      $Button.Content = "Clicked 2!" # Change the button text
})})

# Add the Button to the Window
$Window.Content = $Button

# Show the Window
$Window.ShowDialog()
