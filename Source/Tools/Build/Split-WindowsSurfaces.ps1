# Regenerate the desktop depth/colour passes after editing the architectural shaders.
[CmdletBinding()]param()
$ErrorActionPreference='Stop'
$root=(Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
if(!(Test-Path -LiteralPath "$root/Assets/WitchIsland/Scenes/Windows.unity")){throw 'Missing island scene'}
$folder="$root\Assets\WitchIsland\Windows\Resources"
foreach($d in "$root","$root\Assets","$root\Assets\WitchIsland","$root\Assets\WitchIsland\Windows",$folder){
    if((Get-Item -LiteralPath $d).Attributes -band [IO.FileAttributes]::ReparsePoint){throw "Linked shader target $d"}
}
function New-IslandColourPass([string]$source,[string]$tags,[bool]$solid){
    $isSign=if($solid){''}else{'!'}
    if($solid){
        # There must be no discard in the solid pixel program. Do not force
        # depth writes in the ornament pass, which keeps every cutout test.
        $source=$source.Replace('if(art.a<.46)discard;','').Replace('if(flame<.01)discard;','').Replace('if(evening<.1)discard;','')
        if($source -match '\b(discard|clip)\b'){throw 'Recheck solid cutouts'}
        $source=$source.Replace('float4 WI_Frag(WI_Interpolators',"[earlydepthstencil]"+[char]10+'float4 WI_Frag(WI_Interpolators')
    }else{
        $source=$source.Replace('Name "HOUSE"','Name "ORNAMENT"')
    }
    $v=@"
WI_Interpolators WI_Filtered(WI_VIn i){
    WI_Interpolators o=WI_Vert(i);
    int tag=o.f3;
    if($isSign($tags))o.clipPos=float4(2.,2.,2.,1.);
    return o;
}
            ENDCG
"@
    return $source.Replace('#pragma vertex WI_Vert','#pragma vertex WI_Filtered').Replace('            ENDCG',$v)
}
$written=0
foreach($id in @('Depths_pine_area0_s116','Depths_pine_s118','Depths_works_s120','Depths_frost_s121','Depths_depository_s124','Depths_drum_s123','Depths_moss_s127')){
    $src="$root\Assets\WitchIsland\Art\Shaders\Architecture\$id.shader"
    $out="$folder\Solid_$id.shader"
    $s=[IO.File]::ReadAllText($src).Replace([string][char]13,'')
    foreach($key in @("Shader ""WitchIsland/Architecture/$id""",('        Pass'+[char]10),'Name "HOUSE"','Cull Off','ZWrite On','ZTest LEqual','Blend Off',
        '#pragma vertex WI_Vert','#pragma fragment WI_Frag','WI_Interpolators WI_Vert(WI_VIn i)','float4 WI_Frag(WI_Interpolators','nointerpolation int f3:','wig_fabric=int(round(COLOR.a*255.));','            ENDCG')){
        if([regex]::Matches($s,[regex]::Escape($key)).Count -ne 1){throw "Recheck $id token $key"}
    }
    $s=$s.Replace("WitchIsland/Architecture/$id","Hidden/WitchIsland/Solid_$id").Replace('#include "../','#include "Assets/WitchIsland/Art/Shaders/')
    $start=$s.IndexOf('        Pass'+[char]10)
    $stop=$s.LastIndexOf('    }'+[char]10+'    Fallback Off')
    if($stop -lt $start){throw "Recheck shader end $id"}
    $tags=if($id.StartsWith('Depths_pine')){'tag==18||tag==19||tag==22'}else{'tag==22'}
    $pass=$s.Substring($start,$stop-$start)
    $dst=$s.Substring(0,$start)+(New-IslandColourPass $pass $tags $true)+(New-IslandColourPass $pass $tags $false)+$s.Substring($stop)
    if(Test-Path -LiteralPath $out){
        if((Get-Item -LiteralPath $out).Attributes -band [IO.FileAttributes]::ReparsePoint){throw "Linked output $out"}
        if([IO.File]::ReadAllText($out) -ceq $dst){continue}
    }
    [IO.File]::WriteAllText($out,$dst,[Text.UTF8Encoding]::new($false))
    $written++
}
$written