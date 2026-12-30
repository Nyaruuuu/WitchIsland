param([string]$Source=(Resolve-Path -LiteralPath "$PSScriptRoot\..\..").Path,[string]$Only='',[switch]$Preview)
$ErrorActionPreference='Stop'
$refs=@((Get-ChildItem -LiteralPath "$PSHOME\ref" -Filter '*.dll').FullName)
$refs+=@('System.Drawing.Common.dll','System.Private.Windows.Core.dll','System.Private.Windows.GdiPlus.dll','System.Windows.Extensions.dll')|ForEach-Object {Join-Path $PSHOME $_}|Where-Object{Test-Path $_}
Add-Type -ReferencedAssemblies $refs -Path "$PSScriptRoot\EngraveAtlas.cs"
$dest=[IO.Path]::GetFullPath("$PSScriptRoot\..\..\Assets\WitchIsland\Windows\Resources\Folio")
$terrain=Get-Item -LiteralPath "$Source/Inputs/Folio/Relief.f32"
if($terrain.Length -ne 4202500){throw 'Expected 1025 x 1025 floating-point elevations'}
if($Preview){$dest=[IO.Path]::GetFullPath("$PSScriptRoot/../../Logs/Paper")}
[void][IO.Directory]::CreateDirectory($dest)
[EngraveAtlas]::Render($Source,[long]0,$dest,$Only)
Get-ChildItem $dest -Filter 'Plan*.png' |Select-Object Name,Length
