param([string]$Only='',[switch]$Preview)
$ErrorActionPreference='Stop'
$refs=@((Get-ChildItem -LiteralPath "$PSHOME\ref" -Filter '*.dll').FullName)
$refs+=@('System.Drawing.Common.dll','System.Private.Windows.Core.dll','System.Private.Windows.GdiPlus.dll','System.Windows.Extensions.dll')|ForEach-Object {Join-Path $PSHOME $_}|Where-Object{Test-Path $_}
Add-Type -ReferencedAssemblies $refs -Path "$PSScriptRoot\BindPress.cs"
$dest=[IO.Path]::GetFullPath("$PSScriptRoot\..\..\Assets\WitchIsland\Windows\Resources\Folio")
if($Preview){$dest=[IO.Path]::GetFullPath("$PSScriptRoot/../../Logs/Paper")}
[void][IO.Directory]::CreateDirectory($dest)
[BindPress]::Run($dest,$Only)
Get-ChildItem $dest -Filter '*.png'|Measure-Object Length -Sum|Select-Object Count,Sum
