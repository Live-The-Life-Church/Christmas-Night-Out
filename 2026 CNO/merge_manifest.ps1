# Merge all extracted JSON batches in a dedicated directory; requires expected counts.
# .\merge_manifest.ps1 -Folder "C:\CNO\Extracted" -InsideCount 350 -OutsideCount 250
param([Parameter(Mandatory=$true)][string]$Folder,[Parameter(Mandatory=$true)][ValidateRange(0,2147483647)][int]$InsideCount,[Parameter(Mandatory=$true)][ValidateRange(0,2147483647)][int]$OutsideCount)
$ErrorActionPreference='Stop'
$files=@(Get-ChildItem -LiteralPath $Folder -File -Filter 'cno_2026_gallery_extracted_*.json')
if(!$files.Count){throw 'No extraction batch files found.'}
$seen=@{};$urls=@{}
foreach($file in $files){
  $raw=Get-Content -LiteralPath $file.FullName -Raw
  if(!$raw.TrimStart().StartsWith('[')){throw "Expected JSON array: $($file.Name)"}
  foreach($p in @($raw | ConvertFrom-Json)){
    if($p.location -notin @('inside','outside') -or "$($p.id)" -notmatch '^[1-9][0-9]*$'){throw "Invalid ID/location in $($file.Name)"}
    $tag=if($p.location -eq 'inside'){'IN'}else{'OUT'}
    if(-not ($p.filename -match ('^CNO_2026_'+$tag+'_([0-9]+)\.jpe?g
    $u=[uri]$p.url
    if(!$u.IsAbsoluteUri -or $u.Scheme -ne 'https' -or $u.Host -ne 'images.squarespace-cdn.com'){throw "Invalid URL: $($p.url)"}
    $key="$($p.location):$($p.id)"
    if($seen.ContainsKey($key)){if($seen[$key].url -cne $p.url){throw "Conflicting URLs for $key"};continue}
    if($urls.ContainsKey($p.url)){throw "URL assigned to multiple IDs: $($p.url)"}
    $urls[$p.url]=$true;$seen[$key]=[pscustomobject]@{id=[long]$p.id;location=$p.location;filename=$p.filename;url=$p.url}
  }
}
$result=@($seen.Values | Sort-Object location,id)
foreach($group in @(@{Name='inside';Count=$InsideCount},@{Name='outside';Count=$OutsideCount})){
  $rows=@($result | Where-Object { $_.location -eq $group.Name })
  if($rows.Count -ne $group.Count){throw "$($group.Name) count $($rows.Count) does not match expected $($group.Count)"}
  for($i=0;$i -lt $rows.Count;$i++){if($rows[$i].id -ne ($i+1)){throw "Missing or nonsequential $($group.Name) ID $($i+1)"}}
}
$out=Join-Path $Folder 'cno_2026_photos_manifest.json'
if(Test-Path -LiteralPath $out){throw "Output already exists: $out. Move it before rerunning."}
$json=ConvertTo-Json -InputObject $result -Depth 5
[IO.File]::WriteAllText($out,$json+[Environment]::NewLine,[System.Text.UTF8Encoding]::new($false))
Write-Host "Wrote $($result.Count) validated entries to $out. Review image quality and sample URLs before publishing."
))){throw "Invalid filename: $($p.filename)"}
    if([long]$Matches[1] -ne [long]$p.id){throw "Filename does not match ID: $($p.filename)"}
    $u=[uri]$p.url
    if(!$u.IsAbsoluteUri -or $u.Scheme -ne 'https' -or $u.Host -ne 'images.squarespace-cdn.com'){throw "Invalid URL: $($p.url)"}
    $key="$($p.location):$($p.id)"
    if($seen.ContainsKey($key)){if($seen[$key].url -cne $p.url){throw "Conflicting URLs for $key"};continue}
    if($urls.ContainsKey($p.url)){throw "URL assigned to multiple IDs: $($p.url)"}
    $urls[$p.url]=$true;$seen[$key]=[pscustomobject]@{id=[long]$p.id;location=$p.location;filename=$p.filename;url=$p.url}
  }
}
$result=@($seen.Values | Sort-Object location,id)
foreach($group in @(@{Name='inside';Count=$InsideCount},@{Name='outside';Count=$OutsideCount})){
  $rows=@($result | Where-Object { $_.location -eq $group.Name })
  if($rows.Count -ne $group.Count){throw "$($group.Name) count $($rows.Count) does not match expected $($group.Count)"}
  for($i=0;$i -lt $rows.Count;$i++){if($rows[$i].id -ne ($i+1)){throw "Missing or nonsequential $($group.Name) ID $($i+1)"}}
}
$out=Join-Path $Folder 'cno_2026_photos_manifest.json'
if(Test-Path -LiteralPath $out){throw "Output already exists: $out. Move it before rerunning."}
$json=ConvertTo-Json -InputObject $result -Depth 5
[IO.File]::WriteAllText($out,$json+[Environment]::NewLine,[System.Text.UTF8Encoding]::new($false))
Write-Host "Wrote $($result.Count) validated entries to $out. Review image quality and sample URLs before publishing."
