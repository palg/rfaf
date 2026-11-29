param(
    [string]$SourceDirectory = (Join-Path $PSScriptRoot '..\spec'),
    [string]$OutputPath = (Join-Path $PSScriptRoot '..\data\clubs.json'),
    [int]$MaxTeamsPerGroup = 14
)

$ErrorActionPreference = 'Stop'
$provinceFiles = [ordered]@{
    almeria='Almería'; cadiz='Cádiz'; cordoba='Córdoba'; granada='Granada'
    huelva='Huelva'; jaen='Jaén'; malaga='Málaga'; sevilla='Sevilla'
}
$ageOrder = @('Prebenjamín','Benjamín','Alevín','Infantil','Cadete','Juvenil','Sénior')
$levelRank = @{
    '5ª Andaluza'=1; '4ª Andaluza'=2; '3ª Andaluza'=3; '2ª Andaluza'=4; '1ª Andaluza'=5
    'División de Honor'=6; 'Liga Nacional'=7; '1ª Federación'=8; '2ª Federación'=9; '3ª Federación'=10
}
$excluded = '(?i)femenin|f\.?s\.?|futbol\s+sala|futsal|playa|inclusiva|selecci[oó]n|escuelas|fomento|formaci[oó]n|beb[eé]|\+35|andando'
$encoding = [System.Text.Encoding]::GetEncoding(28591)
$records = [System.Collections.Generic.List[object]]::new()
$seen = @{}

function Get-CellText([string]$value) {
    $value = [regex]::Replace($value, '(?is)<br\s*/?>', ' ')
    $value = [regex]::Replace($value, '(?is)<[^>]+>', ' ')
    $value = [System.Net.WebUtility]::HtmlDecode($value)
    return [regex]::Replace($value, '\s+', ' ').Trim()
}

function Get-AgeCategory([string]$category) {
    if ($category -match '(?i)PREBENJAM[IÍ]N') { return 'Prebenjamín' }
    if ($category -match '(?i)BENJAM[IÍ]N') { return 'Benjamín' }
    if ($category -match '(?i)ALEV[IÍ]N') { return 'Alevín' }
    if ($category -match '(?i)INFANTIL') { return 'Infantil' }
    if ($category -match '(?i)CADETE') { return 'Cadete' }
    if ($category -match '(?i)JUVENIL') { return 'Juvenil' }
    if ($category -match '(?i)SENIOR|SÉNIOR|FEDERACI[OÓ]N') { return 'Sénior' }
    return $null
}

function Get-LevelCategory([string]$category) {
    if ($category -match '(?i)^DIVISI[OÓ]N\s+HONOR') { return 'División de Honor' }
    if ($category -match '(?i)^LIGA\s+NACIONAL') { return 'Liga Nacional' }
    if ($category -match '(?i)^(?<n>[1-5])[ªº]\s+ANDALUZA') { return "$($Matches.n)ª Andaluza" }
    if ($category -match '(?i)^(?<n>[1-3])[ªº]\s+FEDERACI[OÓ]N') { return "$($Matches.n)ª Federación" }
    return $null
}

foreach ($entry in $provinceFiles.GetEnumerator()) {
    $file = Join-Path $SourceDirectory "equipos_$($entry.Key).html"
    if (-not (Test-Path -LiteralPath $file)) { throw "Falta el fichero provincial: $file" }
    $html = [System.IO.File]::ReadAllText((Resolve-Path $file), $encoding)
    foreach ($row in [regex]::Matches($html, '(?is)<tr\b[^>]*>(?<body>.*?)</tr>')) {
        $body = $row.Groups['body'].Value
        $teamAnchor = [regex]::Match($body, '(?is)<a\b[^>]*NFG_VisEquipos\?[^>]*Codigo_Equipo=(?<id>\d+)[^>]*>')
        if (-not $teamAnchor.Success) { continue }
        $cells = [regex]::Matches($body, '(?is)<t[dh]\b[^>]*>(.*?)</t[dh]>')
        if ($cells.Count -lt 6) { continue }

        $officialCategory = Get-CellText $cells[5].Groups[1].Value
        if ([string]::IsNullOrWhiteSpace($officialCategory) -or $officialCategory -match $excluded) { continue }
        $age = Get-AgeCategory $officialCategory
        $level = Get-LevelCategory $officialCategory
        if (-not $age -or -not $level) { continue }
        if ($age -in @('Prebenjamín','Benjamín','Alevín') -and $level -in @('1ª Andaluza','División de Honor')) { continue }
        if ($age -in @('Prebenjamín','Benjamín') -and $level -eq 'Liga Nacional') { continue }

        $name = Get-CellText $cells[2].Groups[1].Value
        if ([string]::IsNullOrWhiteSpace($name)) { continue }
        $province = $entry.Value
        $teamId = $teamAnchor.Groups['id'].Value
        $key = "$province|$age|$level|$teamId"
        if ($seen.ContainsKey($key)) { continue }
        $seen[$key] = $true
        $records.Add([pscustomobject]@{
            id="rfaf-$teamId"
            federationTeamId=$teamId
            federationClubCode=(Get-CellText $cells[0].Groups[1].Value)
            name=$name
            province=$province
            ageCategory=$age
            levelCategory=$level
            officialCategory=$officialCategory
            sourceFile=[System.IO.Path]::GetFileName($file)
        })
    }
}

$provinces = [System.Collections.Generic.List[object]]::new()
foreach ($provinceName in $provinceFiles.Values) {
    $categories = [System.Collections.Generic.List[object]]::new()
    foreach ($age in $ageOrder) {
        $levels = [System.Collections.Generic.List[object]]::new()
        $provinceRecords = @($records | Where-Object { $_.province -eq $provinceName -and $_.ageCategory -eq $age })
        $levelNames = @($provinceRecords.levelCategory | Sort-Object -Unique | Sort-Object { if ($levelRank.ContainsKey($_)) { $levelRank[$_] } else { 99 } })
        foreach ($level in $levelNames) {
            $teams = @($provinceRecords | Where-Object levelCategory -eq $level)
            if ($teams.Count -le $MaxTeamsPerGroup) {
                $groupedTeams = @([pscustomobject]@{ name='Grupo único'; teams=$teams })
            } else {
                $groupedTeams = @()
                for ($offset=0; $offset -lt $teams.Count; $offset += $MaxTeamsPerGroup) {
                    $groupNumber = [int]($offset / $MaxTeamsPerGroup) + 1
                    $groupedTeams += [pscustomobject]@{
                        name="Grupo $groupNumber"
                        teams=@($teams | Select-Object -Skip $offset -First $MaxTeamsPerGroup)
                    }
                }
            }
            $levels.Add([pscustomobject]@{ name=$level; groups=$groupedTeams })
        }
        if ($levels.Count -gt 0) { $categories.Add([pscustomobject]@{ name=$age; levels=$levels.ToArray() }) }
    }
    $provinces.Add([pscustomobject]@{ name=$provinceName; ageCategories=$categories.ToArray() })
}

$database = [pscustomobject]@{
    schemaVersion=3
    source='Ficheros de equipos RFAF proporcionados por el usuario'
    generatedAt=(Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
    groupingRule="Agrupación de juego de hasta $MaxTeamsPerGroup equipos por grupo, según el orden de los ficheros fuente. Las fuentes no indican grupo de competición en estas filas."
    exclusions='Femeninos, fútbol sala, fútbol playa, inclusiva y registros sin categoría de edad o nivel reconocible.'
    counts=[pscustomobject]@{
        teams=$records.Count
        provinces=$provinces.Count
        ageCategoryBuckets=($provinces | ForEach-Object { $_.ageCategories.Count } | Measure-Object -Sum).Sum
        groups=($provinces | ForEach-Object { $_.ageCategories | ForEach-Object { $_.levels | ForEach-Object { $_.groups.Count } } } | Measure-Object -Sum).Sum
        maxTeamsPerGroup=$MaxTeamsPerGroup
    }
    provinces=$provinces.ToArray()
}

$absoluteOutput = [System.IO.Path]::GetFullPath($OutputPath)
$outputDirectory = [System.IO.Path]::GetDirectoryName($absoluteOutput)
if (-not (Test-Path -LiteralPath $outputDirectory)) { New-Item -ItemType Directory -Force -Path $outputDirectory | Out-Null }
$json = $database | ConvertTo-Json -Depth 30 -Compress
[System.IO.File]::WriteAllText($absoluteOutput, $json, [System.Text.UTF8Encoding]::new($false))
Write-Host "Base guardada: $absoluteOutput"
Write-Host "Equipos incluidos: $($database.counts.teams); grupos creados: $($database.counts.groups); máximo por grupo: $MaxTeamsPerGroup."
