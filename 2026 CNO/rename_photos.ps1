# Dry run: .\rename_photos.ps1 -Folder "C:\SantaPhotos"
# Apply:   .\rename_photos.ps1 -Folder "C:\SantaPhotos" -Apply
# Folder must contain Inside and either Out or Outside. Work on a BACKED-UP copy.
param([Parameter(Mandatory=$true)][string]$Folder,[switch]$Apply)
$ErrorActionPreference='Stop'
$dirs=@(Get-ChildItem -LiteralPath $Folder -Directory)
$inside=@($dirs | Where-Object { $_.Name -eq 'Inside' })
$outside=@($dirs | Where-Object { $_.Name -in @('Out','Outside') })
if($inside.Count -ne 1 -or $outside.Count -ne 1){throw 'Expected exactly one Inside and one Out or Outside folder.'}
$plan=@()
foreach($group in @(@{Dir=$inside[0];Tag='IN'},@{Dir=$outside[0];Tag='OUT'})){
  $items=@(Get-ChildItem -LiteralPath $group.Dir.FullName -File | Where-Object { $_.Extension -in @('.jpg','.jpeg') })
  if(!$items.Count){throw "No JPEG files in $($group.Dir.FullName)"}
  $prefix='CNO_2026_'+$group.Tag+'_'
  $already=@($items | Where-Object { $_.BaseName -match ('^'+$prefix+'[0-9]+$') })
  if($already.Count -eq $items.Count){
    Write-Host "$($group.Dir.Name) already renamed; leaving unchanged."
    continue
  }
  if($already.Count -or @($items | Where-Object { $_.BaseName -notmatch '^IMG_[0-9]+$' }).Count){throw "Unexpected/mixed JPEG filenames in $($group.Dir.Name). No changes made."}
  $items=@($items | Sort-Object @{Expression={[long]($_.BaseName -replace '^IMG_','')}},Name)
  $width=[Math]::Max(4,$items.Count.ToString().Length)
  for($i=0;$i -lt $items.Count;$i++){
    $file=$items[$i]
    $new=$prefix+($i+1).ToString('D'+$width)+$file.Extension.ToLowerInvariant()
    $target=Join-Path $group.Dir.FullName $new
    if(Test-Path -LiteralPath $target){throw "Destination already exists: $target"}
    $plan += [pscustomobject]@{Location=$group.Dir.Name;Old=$file.Name;New=$new;Source=$file.FullName;Target=$target}
  }
}
$plan | Format-Table Location,Old,New -AutoSize
Write-Host "Total proposed renames: $($plan.Count)"
if(-not $Apply){Write-Host 'Dry run only. Review before adding -Apply.';return}
$done=@()
try{
  foreach($p in $plan){Rename-Item -LiteralPath $p.Source -NewName $p.New; $done += $p}
}catch{
  Write-Warning 'Rename failed; attempting to restore completed renames.'
  foreach($p in $done){try{Rename-Item -LiteralPath $p.Target -NewName $p.Old}catch{Write-Warning "Restore failed: $($p.Target)"}}
  throw
}
Write-Host "Renamed $($done.Count) files. Keep Inside and Out/Outside separate."
