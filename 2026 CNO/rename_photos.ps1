# Dry run: .\rename_photos.ps1 -Folder "C:\SantaPhotos"
# Apply:   .\rename_photos.ps1 -Folder "C:\SantaPhotos" -Apply
# Work ONLY on a backed-up copy of your photos.
param([Parameter(Mandatory=$true)][string]$Folder,[switch]$Apply)
$ErrorActionPreference='Stop'
$exts=@('.jpg','.jpeg','.png','.webp','.heic')
$items=@(Get-ChildItem -LiteralPath $Folder -File | Where-Object { $exts -contains $_.Extension.ToLowerInvariant() } | Sort-Object Name)
if (!$items.Count) { throw 'No supported photos found.' }
$width=[Math]::Max(4,$items.Count.ToString().Length)
$plan=@(for($i=0;$i -lt $items.Count;$i++){[pscustomobject]@{Old=$items[$i].Name;New=('CNO_2026_'+($i+1).ToString('D'+$width)+$items[$i].Extension.ToLowerInvariant())}})
$plan | Format-Table -AutoSize
Write-Host ("Photos: {0}; ordering: alphabetical by original filename" -f $plan.Count)
if(-not $Apply){Write-Host 'Dry run only. Review mapping, then add -Apply.';return}
# Two-phase move prevents collisions between old and new photo filenames.
$staged=@()
try{
  for($i=0;$i -lt $items.Count;$i++){
    $temp='__CNO_STAGE_'+[guid]::NewGuid().ToString('N')+$items[$i].Extension
    Rename-Item -LiteralPath $items[$i].FullName -NewName $temp
    $staged += [pscustomobject]@{Temp=$temp;Final=$plan[$i].New}
  }
  foreach($item in $staged){Rename-Item -LiteralPath (Join-Path $Folder $item.Temp) -NewName $item.Final}
  Write-Host "Renamed $($staged.Count) photos."
}catch{
  Write-Warning 'A rename failed; restore from original backup after examining the folder.'
  throw
}
