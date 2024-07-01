# Function to remove diacritics from strings
function Remove-Diacritics($text) {
    $normalized = $text.Normalize([Text.NormalizationForm]::FormD)
    $sb = New-Object Text.StringBuilder
    
    for ($i = 0; $i -lt $normalized.Length; $i++) {
        $c = $normalized[$i]
        if ([Globalization.CharUnicodeInfo]::GetUnicodeCategory($c) -ne [Globalization.UnicodeCategory]::NonSpacingMark) {
            [void]$sb.Append($c)
        }
    }
    
    return $sb.ToString()
}

# Function to sanitize file names
function Sanitize-FileName($name) {
    $name = Remove-Diacritics $name
    $name = $name -replace '[^\w\-\. ]', ''
    $name = $name -replace '\s+', '-'
    return $name
}

# Rename files
$renames = @(
    @{Old="Binary Barnyard\Standards.md"; New="Binary-Barnyard-Standards.md"},
    @{Old="Project BTC\Characters\Entities.md"; New="Characters-Entities.md"},
    @{Old="Project BTC\Characters\Entities\Bosses.md"; New="Entities-Bosses.md"},
    @{Old="Project BTC\Characters\Entities\Enemies.md"; New="Entities-Enemies.md"},
    @{Old="Project BTC\Locations\Dungeons.md"; New="Locations-Dungeons.md"},
    @{Old="Project BTC\Locations\Sanctuaries.md"; New="Locations-Sanctuaries.md"},
    @{Old="Project BTC\Project Management\Phases.md"; New="Project-Management-Phases.md"},
    @{Old="Binary Barnyard\July '24\Meetings\Session 0\Agenda.md"; New="Session-0-Agenda.md"},
    @{Old="Binary Barnyard\July '24\Meetings\Session 0\Cheat Sheet.md"; New="Session-0-Cheat-Sheet.md"},
    @{Old="Binary Barnyard\July '24\Meetings\Session 0\Notes.md"; New="Session-0-Notes.md"}
)

foreach ($rename in $renames) {
    $oldPath = Join-Path -Path $PSScriptRoot -ChildPath $rename.Old
    $newName = Sanitize-FileName $rename.New
    $newPath = Join-Path -Path (Split-Path -Parent $oldPath) -ChildPath $newName
    
    if (Test-Path $oldPath) {
        Move-Item -Path $oldPath -Destination $newPath -Force
        Write-Host "Renamed: $oldPath -> $newPath"
    } else {
        Write-Host "File not found: $oldPath"
    }
}

Write-Host "File renaming completed."