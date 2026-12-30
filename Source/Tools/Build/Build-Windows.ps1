#requires -Version 7.2
[CmdletBinding()]
param(
    [string]$Editor=$env:UNITY_EDITOR,
    [string]$OutputRoot
)
$ErrorActionPreference='Stop'
$project=(Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$version='6000.0.67f1'
if(!$Editor){$Editor=Join-Path $env:ProgramFiles "Unity/Hub/Editor/$version/Editor/Unity.exe"}
if(!(Test-Path -LiteralPath $Editor -PathType Leaf)){throw "Supply -Editor <path to Unity.exe>, Unity $version with Windows IL2CPP."}
$Editor=(Resolve-Path -LiteralPath $Editor).Path
if(!(Test-Path -LiteralPath "$project/Assets/WitchIsland/Scenes/Windows.unity")){throw 'Missing main scene'}
if(!$OutputRoot){$OutputRoot=Split-Path -LiteralPath $project}
$root=$ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputRoot)
$out=[IO.Path]::GetFullPath((Join-Path $root 'Windows'))
if($out.StartsWith($project+'\',[StringComparison]::OrdinalIgnoreCase) -or $out -eq $project){throw 'Choose an output outside the Unity project.'}
if($out -eq [Environment]::GetFolderPath('Windows')){throw 'Invalid output folder.'}
$node=[IO.DirectoryInfo]::new($out)
while($node){
    if($node.Exists -and ($node.Attributes -band [IO.FileAttributes]::ReparsePoint)){throw "Linked target $node"}
    $node=$node.Parent
}
if(Test-Path -LiteralPath $out){
    if(Get-ChildItem -LiteralPath $out -Force | Select-Object -First 1){
        $marker=Join-Path $out 'WitchIsland_Data/app.info'
        if(!(Test-Path -LiteralPath $marker) -or ((Get-Content -LiteralPath $marker) -join '|') -cne 'WitchIslandPublic|Witch Island Public'){
            throw "Unrecognized destination $out. Choose another -OutputRoot."
        }
        if(Get-ChildItem -LiteralPath $out -Force -Attributes ReparsePoint -Recurse | Select-Object -First 1){throw 'Linked build contents'}
    }
}
if(Test-Path -LiteralPath "$project/Temp/UnityLockfile"){
    try{[IO.File]::Open("$project/Temp/UnityLockfile",'Open','ReadWrite','None').Dispose()}catch{throw 'Close the project before running a batch build.'}
}
foreach($f in (Get-ChildItem -LiteralPath "$project/Assets" -File -Recurse -Force | Where-Object { $_.Length -ge 100 -and $_.Length -le 1024 })){
    if([Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes($f.FullName)).StartsWith('version https://git-lfs.github.com/spec/')){
        throw "Fetch Git LFS data before building: $($f.Name)"
    }
}
$null=& (Join-Path $PSScriptRoot 'Split-WindowsSurfaces.ps1')
[void][IO.Directory]::CreateDirectory("$project/Logs")
$log="$project\Logs\Build-Windows.log"
$original=$env:WITCH_PUBLIC_BUILD
try {
    $env:WITCH_PUBLIC_BUILD=$out
    $cmdline="-batchmode -nographics -quit -projectPath ""$project"" -buildTarget Win64 -executeMethod IslandPlayerBuild.Build -logFile ""$log"""
    $unity=Start-Process -FilePath $Editor -ArgumentList $cmdline -WorkingDirectory $project -WindowStyle Hidden -PassThru
    Write-Host "Unity $($unity.Id) - $log"
    $unity.WaitForExit()
    if($unity.ExitCode -ne 0 -or !(Test-Path -LiteralPath "$out/WitchIsland.exe") -or !(Test-Path -LiteralPath "$out/GameAssembly.dll")){
        throw "Build failed ($($unity.ExitCode)). See $log"
    }
} finally {
    $env:WITCH_PUBLIC_BUILD=$original
}
$stash=Join-Path "$project/Logs" ('Symbols-'+[Guid]::NewGuid().ToString('N'))
foreach($name in 'WitchIsland_BackUpThisFolder_ButDontShipItWithYourGame','WitchIsland_BurstDebugInformation_DoNotShip','Witch Island Public_BurstDebugInformation_DoNotShip','Witch Island Public_BackUpThisFolder_ButDontShipItWithYourGame'){
    $folder=Join-Path $out $name
    if(Test-Path -LiteralPath $folder -PathType Container){
        if((Resolve-Path -LiteralPath $folder).Path -ne "$out\$name" -or ((Get-Item -LiteralPath $folder).Attributes -band [IO.FileAttributes]::ReparsePoint)){throw "Unexpected folder $folder"}
        if(Get-ChildItem -LiteralPath $folder -Attributes ReparsePoint -Force -Recurse | Select-Object -First 1){throw "Linked file in $folder"}
        [void][IO.Directory]::CreateDirectory($stash)
        $dest=Join-Path $stash $name
        if([IO.Path]::GetFullPath($dest) -ne "$project\Logs\$(Split-Path $stash -Leaf)\$name"){throw "Unexpected path $dest"}
        Move-Item -LiteralPath $folder -Destination $dest
    }
}
Copy-Item -LiteralPath "$PSScriptRoot/Player.md" -Destination "$out/README.md"
Copy-Item -LiteralPath "$project/Tools/Folio/NotoSerifSC-OFL.txt" -Destination "$out/ThirdPartyNotices.txt"
Copy-Item -LiteralPath "$project/Tools/Optics/Rates/NVAPI/License.txt" -Destination "$out/NVAPI-License.txt"
Get-Content -LiteralPath "$project/Logs/BuildSummary.txt"
Write-Host "$out\WitchIsland.exe"
