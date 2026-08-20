$f1 = Get-Content 'newday/newday.liquid'
$f2 = Get-Content 'newday/premiresim-draftorder.liquid'
for ($i = 0; $i -lt 1550; $i++) {
    $l1 = $f1[$i].Trim()
    $l2 = $f2[$i].Trim()
    if ($l1 -ne $l2) {
        Write-Output "Line $($i+1):"
        Write-Output "  newday: $l1"
        Write-Output "  draft : $l2"
    }
}
