$ErrorActionPreference='Stop'
$root=[IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$modelRoot=Join-Path $root 'addons/core/models'
$before=@{};Get-ChildItem -LiteralPath $modelRoot -Filter *.p3d|ForEach-Object {$before[$_.Name]=(Get-FileHash -LiteralPath $_.FullName).Hash}
& (Join-Path $PSScriptRoot 'create-toc-models.ps1')
$out=Join-Path $root '.hemttout/rebuild-model-check';New-Item -ItemType Directory -Force $out|Out-Null
foreach($file in Get-ChildItem -LiteralPath $modelRoot -Filter *.p3d){
    if($before[$file.Name] -ne (Get-FileHash -LiteralPath $file.FullName).Hash){throw "Non-reproducible model: $($file.Name)"}
    $json=Join-Path $out ($file.BaseName+'.json')
    if(Test-Path -LiteralPath $json){Remove-Item -LiteralPath $json -Force}
    & hemtt utils p3d json $file.FullName $json
    if($LASTEXITCODE -ne 0){throw "Model format rejected: $($file.Name)"}
    $model=Get-Content -LiteralPath $json -Raw|ConvertFrom-Json
    if($model.lods.Count -ne 2 -or $model.lods[1].type_name -ne 'Geometry'){throw "Missing model geometry: $($file.Name)"}
    $points=$model.lods[0].points
    $low=($points|ForEach-Object {$_.coords[1]}|Measure-Object -Minimum).Minimum
    if([Math]::Abs($low) -gt 0.001){throw "Model does not stand on its base: $($file.Name)"}
    foreach($face in $model.lods[0].faces){
        $n=$model.lods[0].face_normals[$face.vertices[0].normal_index];$a,$b,$c=0..2|ForEach-Object {,$points[$face.vertices[$_].point_index].coords}
        $u=0..2|ForEach-Object {$b[$_]-$a[$_]};$v=0..2|ForEach-Object {$c[$_]-$a[$_]}
        $dot=$n[0]*($u[1]*$v[2]-$u[2]*$v[1])+$n[1]*($u[2]*$v[0]-$u[0]*$v[2])+$n[2]*($u[0]*$v[1]-$u[1]*$v[0])
        $s=0..2|ForEach-Object {,$face.vertices[$_].uv}
        $area=($s[1][0]-$s[0][0])*($s[2][1]-$s[0][1])-($s[2][0]-$s[0][0])*($s[1][1]-$s[0][1])
        if($dot -le 0 -or $area -ge 0){throw "Inside-out or mirrored face: $($file.Name)"}
    }
    if($model.lods[0].faces.Count -lt 6){throw "Empty visual mesh: $($file.Name)"}
    if($file.BaseName -in @('atlas_monitor','atlas_tripod','atlas_workstation','atlas_projection_screen')){
        $tag=@($model.lods[0].taggs|Where-Object {$_[0] -eq 'screen'})
        if($tag.Count -ne 1){throw "Missing screen selection: $($file.Name)"}
        if($tag[0][1].Count -ne ($model.lods[0].points.Count+$model.lods[0].faces.Count)){throw "Invalid screen selection weights: $($file.Name)"}
    }
    Write-Output "PASS $($file.Name): deterministic, upright, face direction, visual LOD, geometry LOD, selection checks"
}
