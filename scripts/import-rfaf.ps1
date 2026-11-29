param(
    [string]$OutputPath = (Join-Path $PSScriptRoot '..\data\rfaf-2026-27.json'),
    [int[]]$Delegations = @(1,2,3,4,5,6,7,8),
    [switch]$IncludeRegional
)

$ErrorActionPreference = 'Stop'
$seasonCode = 22
$seasonLabel = '2026/2027'
$provinceByCode = @{
    1='Sevilla'; 2='Almería'; 3='Cádiz'; 4='Córdoba';
    5='Granada'; 6='Huelva'; 7='Jaén'; 8='Málaga'
}
$validCompetitionGroups = @('AFICIONADOS','JUVENILES','CADETES','INFANTILES','ALEVINES','BENJAMINES','PREBENJAMIN')
$excludedName = '(?i)femenin|f.?s*s.?|sala|copa|playa|beb[eé]|peñas|inclusiva|escuelas|juegos deportivos|convivencias'
$base = 'https://rfaf.es'
$widget = 'https://stars.rfaf.es'
# Windows PowerShell 5.1 does not always load this framework assembly by default.
Add-Type -AssemblyName System.Net.Http
$handler = [System.Net.Http.HttpClientHandler]::new()
$handler.CookieContainer = [System.Net.CookieContainer]::new()
$handler.UseCookies = $true
$http = [System.Net.Http.HttpClient]::new($handler)
$http.Timeout = [TimeSpan]::FromSeconds(35)
$http.DefaultRequestHeaders.UserAgent.ParseAdd('Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/131.0 Safari/537.36')
$http.DefaultRequestHeaders.Accept.ParseAdd('text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8')

function Get-Text([string]$html) {
    $plain = [regex]::Replace($html, '(?is)<br\s*/?>', ' ')
    $plain = [regex]::Replace($plain, '(?is)<[^>]+>', ' ')
    $plain = [System.Net.WebUtility]::HtmlDecode($plain)
    return [regex]::Replace($plain, '\s+', ' ').Trim()
}

function Get-BatchHtml([object[]]$items) {
    $output = [System.Collections.Generic.List[object]]::new()
    for ($offset=0; $offset -lt $items.Count; $offset += 4) {
        $pending = @(
            foreach ($item in @($items | Select-Object -Skip $offset -First 4)) {
                [pscustomobject]@{ Item=$item; Task=$http.GetStringAsync($item.url) }
            }
        )
        foreach ($entry in $pending) {
            try {
                [void]$entry.Task.Wait([TimeSpan]::FromSeconds(45))
                [void]$output.Add([pscustomobject]@{ Item=$entry.Item; Html=$entry.Task.GetAwaiter().GetResult(); Error=$null })
            } catch {
                [void]$output.Add([pscustomobject]@{ Item=$entry.Item; Html=''; Error=$_.Exception.GetBaseException().Message })
            }
        }
    }
    return $output.ToArray()
}

function Get-CompetitionOptions([string]$html, [int]$delegation) {
    $found = @()
    $optgroups = [regex]::Matches($html, '(?is)<optgroup\s+label="(?<label>[^"]+)"[^>]*>(?<body>.*?)</optgroup>')
    foreach ($optgroup in $optgroups) {
        $label = [System.Net.WebUtility]::HtmlDecode($optgroup.Groups['label'].Value).Trim()
        if ($label -notin $validCompetitionGroups) { continue }
        $options = [regex]::Matches($optgroup.Groups['body'].Value, '(?is)<option\s+value="(?<id>[^"]+)"[^>]*>(?<name>.*?)</option>')
        foreach ($option in $options) {
            $name = Get-Text $option.Groups['name'].Value
            if ([string]::IsNullOrWhiteSpace($name) -or $name -match $excludedName) { continue }
            if ($label -eq 'AFICIONADOS' -and $name -notmatch '(?i)Andaluza|Federaci[oó]n|Divisi[oó]n de Honor') { continue }
            if ($label -ne 'AFICIONADOS' -and $name -notmatch '(?i)Andaluza') { continue }
            $found += [pscustomobject]@{
                id=$option.Groups['id'].Value
                name=$name
                category=$label
                province=$provinceByCode[$delegation]
                delegation=$delegation
            }
        }
    }
    return $found
}

function Get-CompetitionGroups([string]$html) {
    $found = @()
    $rows = [regex]::Matches($html, '(?is)<tr\b[^>]*>(?<body>.*?)</tr>')
    foreach ($row in $rows) {
        $anchor = [regex]::Match($row.Groups['body'].Value, '(?is)<a\b[^>]*NFG_VisGrupos_Vis[^>]*codgrupo=(?<id>\d+)[^>]*>(?<name>.*?)</a>')
        if (-not $anchor.Success) { continue }
        $cells = [regex]::Matches($row.Groups['body'].Value, '(?is)<td\b[^>]*>(.*?)</td>')
        $teamCount = 0
        if ($cells.Count -gt 1) { [void][int]::TryParse((Get-Text $cells[1].Groups[1].Value), [ref]$teamCount) }
        $found += [pscustomobject]@{
            id=$anchor.Groups['id'].Value
            name=(Get-Text $anchor.Groups['name'].Value)
            teamCount=$teamCount
        }
    }
    return $found
}

function Parse-Standings([string]$html) {
    $rows = @()
    foreach ($row in [regex]::Matches($html, '(?is)<tr\b[^>]*>(?<body>.*?)</tr>')) {
        $cells = [regex]::Matches($row.Groups['body'].Value, '(?is)<td\b[^>]*>(.*?)</td>')
        if ($cells.Count -lt 15) { continue }
        $rankText = Get-Text $cells[1].Groups[1].Value
        $teamLink = [regex]::Match($cells[2].Groups[1].Value, '(?is)codequipo=(?<id>\d+)')
        $name = Get-Text $cells[2].Groups[1].Value
        if (-not $teamLink.Success -or [string]::IsNullOrWhiteSpace($name)) { continue }
        $numbers = @()
        foreach ($cellIndex in @(3,4,5,6,7,8,9,10,11,12,13)) {
            $value = Get-Text $cells[$cellIndex].Groups[1].Value
            $number = 0
            [void][int]::TryParse($value, [ref]$number)
            $numbers += $number
        }
        $form = @()
        if ($cells.Count -gt 14) {
            $formText = Get-Text $cells[14].Groups[1].Value
            $form = @([regex]::Matches($formText, '[GEP]') | ForEach-Object { $_.Value })
        }
        $rank = 0
        [void][int]::TryParse($rankText, [ref]$rank)
        $rows += [pscustomobject]@{
            id=$teamLink.Groups['id'].Value
            name=$name
            position=$rank
            points=$numbers[0]
            played=$numbers[1]+$numbers[5]
            won=$numbers[2]+$numbers[6]
            drawn=$numbers[3]+$numbers[7]
            lost=$numbers[4]+$numbers[8]
            goalsFor=$numbers[9]
            goalsAgainst=$numbers[10]
            form=$form
        }
    }
    return $rows
}

function Parse-Fixtures([string]$html) {
    $fixtures = @()
    $tables = [regex]::Matches($html, '(?is)<table\b[^>]*>(?<body>.*?)</table>')
    foreach ($table in $tables) {
        $body = $table.Groups['body'].Value
        $heading = [regex]::Match($body, '(?is)Jornada\s*(?<round>\d+).*?(?:id=fecha_jornada_org_\d+[^>]*>\s*\((?<date>[^<]+)\))?')
        if (-not $heading.Success) { continue }
        $roundNumber = [int]$heading.Groups['round'].Value
        $date = $heading.Groups['date'].Value.Trim('(',')',' ')
        foreach ($row in [regex]::Matches($body, '(?is)<tr\b[^>]*>(?<row>.*?)</tr>')) {
            $cells = [regex]::Matches($row.Groups['row'].Value, '(?is)<td\b[^>]*>(.*?)</td>')
            if ($cells.Count -lt 3) { continue }
            $home = Get-Text $cells[0].Groups[1].Value
            $away = Get-Text $cells[2].Groups[1].Value
            $scoreCells = [regex]::Matches($cells[1].Groups[1].Value, '(?is)<strong[^>]*>(.*?)</strong>')
            if ($scoreCells.Count -lt 2) { continue }
            $homeGoalsText = Get-Text $scoreCells[0].Groups[1].Value
            $awayGoalsText = Get-Text $scoreCells[1].Groups[1].Value
            $homeGoals = 0; $awayGoals = 0
            if (-not [int]::TryParse($homeGoalsText, [ref]$homeGoals) -or -not [int]::TryParse($awayGoalsText, [ref]$awayGoals)) { continue }
            if ([string]::IsNullOrWhiteSpace($home) -or [string]::IsNullOrWhiteSpace($away)) { continue }
            $fixtures += [pscustomobject]@{
                round=$roundNumber
                date=$date
                home=$home
                away=$away
                homeGoals=$homeGoals
                awayGoals=$awayGoals
                status='jugado'
            }
        }
    }
    return $fixtures
}

$catalogRequests = @(
    foreach ($delegation in $Delegations) {
        [pscustomobject]@{ delegation=$delegation; url="$widget/?widget_view=results&delegacion=$delegation" }
    }
)
$competitionQueue = @()
foreach ($page in (Get-BatchHtml $catalogRequests)) {
    if ($page.Error) { Write-Warning "Catálogo $($page.Item.delegation): $($page.Error)"; continue }
    $competitionQueue += Get-CompetitionOptions $page.Html $page.Item.delegation
}

if ($IncludeRegional) {
    $regional = @(
        [pscustomobject]@{ id='48465908'; name='3ª Federación'; category='AFICIONADOS'; province='Andalucía'; delegation=9 },
        [pscustomobject]@{ id='48465920'; name='División de Honor Sénior'; category='AFICIONADOS'; province='Andalucía'; delegation=9 }
    )
    $competitionQueue += $regional
}
$competitionQueue = @($competitionQueue | Sort-Object id,delegation -Unique)
Write-Host "Competiciones masculinas de fútbol campo detectadas: $($competitionQueue.Count)"

$competitionPages = @(
    foreach ($competition in $competitionQueue) {
        [pscustomobject]@{
            competition=$competition
            url="$base/pnfg/NPcd/NFG_VisCompeticiones_Vis?cod_primaria=1000123&codcompeticion=$($competition.id)"
        }
    }
)
$groupQueue = @()
foreach ($page in (Get-BatchHtml $competitionPages)) {
    if ($page.Error) { Write-Warning "Competición $($page.Item.competition.name): $($page.Error)"; continue }
    foreach ($group in (Get-CompetitionGroups $page.Html)) {
        $groupQueue += [pscustomobject]@{
            competition=$page.Item.competition
            group=$group
        }
    }
}
Write-Host "Grupos oficiales detectados: $($groupQueue.Count)"

$groupPages = @(
    foreach ($entry in $groupQueue) {
        [pscustomobject]@{
            groupEntry=$entry
            standingsUrl="$base/pnfg/NPcd/NFG_VisClasificacion?cod_primaria=1000120&codcompeticion=$($entry.competition.id)&codgrupo=$($entry.group.id)&codtemporada=$seasonCode"
            fixturesUrl="$base/pnfg/NPcd/NFG_VisCalendario_Vis?cod_primaria=1000120&codtemporada=$seasonCode&codcompeticion=$($entry.competition.id)&codgrupo=$($entry.group.id)"
        }
    }
)
$results = [System.Collections.Generic.List[object]]::new()
$batchSize = 8
for ($offset=0; $offset -lt $groupPages.Count; $offset += $batchSize) {
    $batch = @($groupPages | Select-Object -Skip $offset -First $batchSize)
    $standingsRequests = @($batch | ForEach-Object { [pscustomobject]@{ page=$_; kind='standings'; url=$_.standingsUrl } })
    $fixtureRequests = @($batch | ForEach-Object { [pscustomobject]@{ page=$_; kind='fixtures'; url=$_.fixturesUrl } })
    $standingsByGroup = @{}
    foreach ($page in (Get-BatchHtml $standingsRequests)) {
        if ($page.Error) { Write-Warning "Clasificación $($page.Item.page.groupEntry.group.id): $($page.Error)"; continue }
        $standingsByGroup[$page.Item.page.groupEntry.group.id] = $page.Html
    }
    $fixturesByGroup = @{}
    foreach ($page in (Get-BatchHtml $fixtureRequests)) {
        if ($page.Error) { Write-Warning "Calendario $($page.Item.page.groupEntry.group.id): $($page.Error)"; continue }
        $fixturesByGroup[$page.Item.page.groupEntry.group.id] = $page.Html
    }
    foreach ($page in $batch) {
        $entry = $page.groupEntry
        $standingsHtml = $standingsByGroup[$entry.group.id]
        $fixturesHtml = $fixturesByGroup[$entry.group.id]
        if (-not $standingsHtml) { continue }
        $rows = @(Parse-Standings $standingsHtml)
        $fixtures = if ($fixturesHtml) { @(Parse-Fixtures $fixturesHtml) } else { @() }
        $results.Add([pscustomobject]@{
            competitionId=$entry.competition.id
            competition=$entry.competition.name
            province=$entry.competition.province
            delegation=$entry.competition.delegation
            category=$entry.competition.category
            groupId=$entry.group.id
            group=$entry.group.name
            teamCount=$entry.group.teamCount
            standings=$rows
            matches=$fixtures
            dataUrl=$page.standingsUrl
        })
    }
    Write-Progress -Activity 'Importando ligas masculinas oficiales RFAF' -Status "$([Math]::Min($offset+$batchSize,$groupPages.Count)) / $($groupPages.Count) grupos" -PercentComplete ([int](100*[Math]::Min($offset+$batchSize,$groupPages.Count)/[Math]::Max(1,$groupPages.Count)))
}
Write-Progress -Activity 'Importando ligas masculinas oficiales RFAF' -Completed

$dataset = [pscustomobject]@{
    source='Real Federación Andaluza de Fútbol (RFAF)'
    season=$seasonLabel
    dataFetchedAt=(Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
    scope='Fútbol campo masculino; excluye fútbol sala, competiciones femeninas y copas.'
    provinces=@('Almería','Cádiz','Córdoba','Granada','Huelva','Jaén','Málaga','Sevilla')
    groups=@($results | Sort-Object province,category,competition,group)
    importWarnings=@()
}
$json = $dataset | ConvertTo-Json -Depth 10
$teamTotal = ($results | ForEach-Object { $_.standings.Count } | Measure-Object -Sum).Sum
$matchTotal = ($results | ForEach-Object { $_.matches.Count } | Measure-Object -Sum).Sum
if ($results.Count -eq 0 -or $teamTotal -eq 0) {
    if ($results.Count -gt 0) {
        throw "Se recibieron $($results.Count) páginas de grupo, pero el extractor no reconoció equipos (0 filas). Probablemente cambió el HTML de la clasificación RFAF; no se reemplazó el archivo."
    }
    throw "Se detectaron $($groupQueue.Count) grupos, pero ninguna página de clasificación llegó con contenido. No se reemplazó el archivo; revisa el acceso de PowerShell a rfaf.es."
}
$absoluteOutput = [System.IO.Path]::GetFullPath($OutputPath)
$directory = [System.IO.Path]::GetDirectoryName($absoluteOutput)
if (-not (Test-Path -LiteralPath $directory)) { New-Item -ItemType Directory -Force -Path $directory | Out-Null }
[System.IO.File]::WriteAllText($absoluteOutput,$json,[System.Text.UTF8Encoding]::new($false))
Write-Host "Guardado en $absoluteOutput ($($results.Count) grupos, $teamTotal equipos y $matchTotal marcadores)."
