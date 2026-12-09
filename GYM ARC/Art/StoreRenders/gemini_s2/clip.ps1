param([string]$Name)
# save the clipboard image (Gemini "Copy image") as g_<Name>.png
Start-Sleep -Seconds 2
Add-Type -AssemblyName System.Windows.Forms; Add-Type -AssemblyName System.Drawing
$img = [System.Windows.Forms.Clipboard]::GetImage()
if ($img) { $img.Save("$PSScriptRoot\g_$Name.png", [System.Drawing.Imaging.ImageFormat]::Png); [System.Windows.Forms.Clipboard]::Clear(); "saved $Name $($img.Width)x$($img.Height)" } else { "NO IMAGE for $Name" }
