# SIMPLE LANGUAGE
# SIMPLE COMMAND SYSTEM - CREATED BY KENNY
# VERSION 3.7.4
# SIMPLE WINDOWS DESKTOP AND BROWSER FEATURES
function Start-SimpleBrowserWindow {
    param([string]$StartUrl, [string]$SessionPath)
    Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
    Add-Type -AssemblyName System.Drawing -ErrorAction Stop
    [System.Windows.Forms.Application]::EnableVisualStyles()
    $saved = $null
    if (Test-Path -LiteralPath $SessionPath) {
        try { $saved = Get-Content -LiteralPath $SessionPath -Raw | ConvertFrom-Json } catch {}
    }
    $form = New-Object System.Windows.Forms.Form
    $form.Text = "SIMPLE Browser"
    $form.StartPosition = "CenterScreen"
    $form.Size = New-Object System.Drawing.Size(1180,820)
    $form.MinimumSize = New-Object System.Drawing.Size(640,420)
    $bar = New-Object System.Windows.Forms.Panel
    $bar.Dock = [System.Windows.Forms.DockStyle]::Top
    $bar.Height = 44
    $back = New-Object System.Windows.Forms.Button
    $back.Text = "<"
    $back.Location = New-Object System.Drawing.Point(6,7)
    $back.Size = New-Object System.Drawing.Size(38,30)
    $forward = New-Object System.Windows.Forms.Button
    $forward.Text = ">"
    $forward.Location = New-Object System.Drawing.Point(48,7)
    $forward.Size = New-Object System.Drawing.Size(38,30)
    $reload = New-Object System.Windows.Forms.Button
    $reload.Text = "Reload"
    $reload.Location = New-Object System.Drawing.Point(90,7)
    $reload.Size = New-Object System.Drawing.Size(66,30)
    $home = New-Object System.Windows.Forms.Button
    $home.Text = "Home"
    $home.Location = New-Object System.Drawing.Point(160,7)
    $home.Size = New-Object System.Drawing.Size(60,30)
    $address = New-Object System.Windows.Forms.TextBox
    $address.Location = New-Object System.Drawing.Point(226,9)
    $address.Size = New-Object System.Drawing.Size(900,26)
    $address.Anchor = "Top,Left,Right"
    $go = New-Object System.Windows.Forms.Button
    $go.Text = "Go"
    $go.Size = New-Object System.Drawing.Size(48,30)
    $go.Anchor = "Top,Right"
    $form.Controls.Add($bar)
    $bar.Controls.AddRange(@($back,$forward,$reload,$home,$address,$go))
    $browser = New-Object System.Windows.Forms.WebBrowser
    $browser.Dock = [System.Windows.Forms.DockStyle]::Fill
    $browser.ScriptErrorsSuppressed = $true
    $browser.IsWebBrowserContextMenuEnabled = $true
    $browser.WebBrowserShortcutsEnabled = $true
    $form.Controls.Add($browser)
    $bar.Add_Resize({
        $address.Width = [Math]::Max(180, $bar.ClientSize.Width - 286)
        $go.Left = $bar.ClientSize.Width - 54
    }.GetNewClosure())
    $navigate = {
        $target = $address.Text.Trim()
        if ([string]::IsNullOrWhiteSpace($target)) { return }
        if (Test-Path -LiteralPath $target -PathType Leaf) {
            $target = ([Uri](Resolve-Path -LiteralPath $target).Path).AbsoluteUri
        } elseif ($target -notmatch '^(?i)(https?://|file://)') {
            if ($target -match '^[\w-]+\.[\w.-]+(?:/.*)?
    param(
        [Parameter(ValueFromRemainingArguments=$true)]
        [string[]]$SimpleArgs
    )

    if ($null -eq $global:SimpleServers) {
        $global:SimpleServers = @{}
    }
    $profilePath = $PROFILE
    $repository = "kennymonster454/simple"
    $updateUrl = "https://raw.githubusercontent.com/$repository/main/Microsoft.PowerShell_profile.ps1"

    # SIMPLE .smp script runner (Windows PowerShell 5.1).
    # .spe files continue to the SPE game runner below.
    if ($SimpleArgs.Count -ge 2 -and $SimpleArgs[0].ToLowerInvariant() -eq "run") {
        $scriptPath = ($SimpleArgs[1..($SimpleArgs.Count - 1)] -join " ").Trim().Trim('"')
        $scriptExtension = [IO.Path]::GetExtension($scriptPath).ToLowerInvariant()
        if ($scriptExtension -eq ".smp") {
            if (!(Test-Path -LiteralPath $scriptPath -PathType Leaf)) {
                Write-Host "SMP file not found: $scriptPath"
                return
            }
            try {
                foreach ($scriptLine in [IO.File]::ReadAllLines((Resolve-Path -LiteralPath $scriptPath).Path)) {
                    $trimmedLine = $scriptLine.Trim()
                    if ($trimmedLine -and !$trimmedLine.StartsWith("#")) {
                        Write-Host ("> " + $trimmedLine) -ForegroundColor DarkGray
                        simple $trimmedLine
                    }
                }
            } catch {
                Write-Host "Could not run SMP file: $($_.Exception.Message)"
            }
            return
        }
    }

    # Ask before correcting likely command typos. Paths, filenames, and say-text are left alone.
    $global:SimpleCorrectionDeclined = $false
    if ($SimpleArgs.Count -gt 0 -and $SimpleArgs[0] -notmatch '^(?i)say$') {
        $fixes = @{
            "shwo"="show"; "sho"="show"; "opn"="open"; "opne"="open";
            "flies"="files"; "fiels"="files"; "drivs"="drives";
            "foldrs"="folders"; "folers"="folders"; "progams"="programs";
            "calclator"="calculator"; "calculater"="calculator";
            "notpad"="notepad"; "creat"="create"; "foler"="folder";
            "tim"="time"; "comand"="command"; "comands"="commands";
            "prnit"="print"; "pritn"="print"; "vektor"="vector";
            "udpate"="update"; "updte"="update"; "locahost"="localhost"; "locahostt"="localhost"; "caluclator"="calculator"; "calcualtor"="calculator"; "fliles"="files"; "drvie"="drive"; "foldre"="folder"; "cretae"="create"; "shwoe"="show"; "commad"="command"; "brower"="browser"; "broser"="browser"; "browsr"="browser"; "brwoser"="browser"; "browesr"="browser"; "oen"="open"; "oepn"="open"; "oppen"="open"; "sowh"="show"; "showw"="show"; "flie"="file"; "fiel"="file"; "fieles"="files"; "fiiles"="files"; "foldr"="folder"; "foldres"="folders"; "drve"="drive"; "driev"="drive"; "progam"="program"; "progrmas"="programs"; "prgrams"="programs"; "calcuator"="calculator"; "notepd"="notepad"; "notepaad"="notepad"; "craete"="create"; "ceate"="create"; "commnads"="commands"; "updat"="update"; "updae"="update"; "localhst"="localhost"; "locla host"="localhost"; "tiem"="time"; "tme"="time"; "pirnt"="print"; "vecotr"="vector"; "vecter"="vector"; "htmls"="html"; "htlm"="html"; "htmll"="html"; "calender"="calendar"; "seach"="search"; "serach"="search"; "settngs"="settings"
        }
        $candidateIndexes = @(0)
        if ($SimpleArgs.Count -gt 1 -and $SimpleArgs[0].ToLowerInvariant() -in @("show","open","go","create","find")) { $candidateIndexes += 1 }
        foreach ($index in $candidateIndexes) {
            if ($index -ge $SimpleArgs.Count) { continue }
            $word = $SimpleArgs[$index].ToLowerInvariant()
            if ($fixes.ContainsKey($word)) {
                $suggestion = $fixes[$word]
                $answer = Read-Host ("Did you mean '" + $suggestion + "' instead of '" + $word + "'? (Y/N)")
                if ($answer -match '^(?i)y(es)?$') {
                    $SimpleArgs[$index] = $suggestion
                    Write-Host ("SIMPLE corrected: " + $word + " -> " + $suggestion) -ForegroundColor Yellow
                } else {
                    $global:SimpleCorrectionDeclined = $true
                }
            }
        }
    }

    $english = ($SimpleArgs -join " ").Trim()

    # Online/offline mode is a session setting. Local commands remain usable offline.
    if ($null -eq $global:SimpleOfflineMode) { $global:SimpleOfflineMode = $false }
    if ($english -match '^(?i)offline$') {
        $global:SimpleOfflineMode = $true
        Write-Host "SIMPLE is now OFFLINE." -ForegroundColor Yellow
        Write-Host "Local commands remain available. Updates are disabled until you type: simple online"
        return
    }
    if ($english -match '^(?i)online$') {
        $global:SimpleOfflineMode = $false
        Write-Host "SIMPLE is now ONLINE." -ForegroundColor Green
        Write-Host "All commands are available, including: simple update"
        return
    }

    # SPE: run .smp scripts and .spe games.
    if ($SimpleArgs.Count -ge 2 -and $SimpleArgs[0].ToLowerInvariant() -eq "run") {
        $runPath = ($SimpleArgs[1..($SimpleArgs.Count - 1)] -join " ").Trim().Trim('"')
        if (!(Test-Path -LiteralPath $runPath -PathType Leaf)) { Write-Host "File not found: $runPath"; return }
        $runExtension = [IO.Path]::GetExtension($runPath).ToLowerInvariant()
        try {
            if ($runExtension -eq ".smp") {
                foreach ($scriptLine in [IO.File]::ReadAllLines((Resolve-Path -LiteralPath $runPath).Path)) {
                    $commandLine = $scriptLine.Trim()
                    if ($commandLine -and !$commandLine.StartsWith("#")) { simple $commandLine }
                }
            } elseif ($runExtension -eq ".spe") {
                $game = Get-Content -LiteralPath $runPath -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
                if ($game.format -ne "SPE" -or [string]::IsNullOrWhiteSpace([string]$game.html)) { throw "Invalid SPE file." }
                $folder = Join-Path ([IO.Path]::GetTempPath()) "SIMPLE-SPE"
                if (!(Test-Path -LiteralPath $folder)) { New-Item -ItemType Directory -Path $folder -Force | Out-Null }
                $htmlPath = Join-Path $folder ([IO.Path]::GetFileNameWithoutExtension($runPath) + ".html")
                [IO.File]::WriteAllText($htmlPath,[string]$game.html,(New-Object System.Text.UTF8Encoding($false)))
                Write-Host ("Launching SPE game: " + $game.title)
                Start-Process -FilePath $htmlPath
            } else { Write-Host "SIMPLE runs .smp scripts and .spe games." }
        } catch { Write-Host ("Could not run file: " + $_.Exception.Message) -ForegroundColor Red }
        return
    }

    # SPE game creator: turn a plain-English prompt into a playable game.
    if ($english -match '(?i)^make (?:me )?(?:a )?(?:(2\.5d|2d)\s+)?game(?:\s+where)?\s+(.+)') {
        $requestedMode = $matches[1]
        $description = $matches[2].Trim()
        $mode = "2D"
        if (($requestedMode -and $requestedMode.ToLowerInvariant() -eq "2.5d") -or ($description -match '(?i)2\.5d|3d-looking|almost fully 3d')) { $mode = "2.5D" }
        $title = "SPE Adventure"
        if ($description -match '(?i)cat|kitten') { $title = "Cat Adventure" }
        elseif ($description -match '(?i)robot') { $title = "Robot Adventure" }
        elseif ($description -match '(?i)space|spaceship|planet|astronaut') { $title = "Space Adventure" }
        elseif ($description -match '(?i)haunted|ghost') { $title = "Haunted Adventure" }
        elseif ($description -match '(?i)dinosaur|dino') { $title = "Dinosaur Adventure" }
        elseif ($description -match '(?i)forest|woods') { $title = "Forest Adventure" }
        $titleJson = ConvertTo-Json -InputObject $title -Compress
        $modeJson = ConvertTo-Json -InputObject $mode -Compress
        $html = @'
<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>SPE Game</title>
<style>html,body{margin:0;width:100%;height:100%;overflow:hidden;background:#101827;color:white;font-family:Segoe UI,Arial}canvas{display:block;width:100%;height:100%}#hud{position:fixed;top:14px;left:14px;padding:12px 16px;background:#101827dd;border:1px solid #ffffff55;border-radius:10px}#help{position:fixed;bottom:14px;left:50%;transform:translateX(-50%);padding:9px 14px;background:#101827dd;border-radius:8px}#win{display:none;position:fixed;inset:0;align-items:center;justify-content:center;background:#07101dcc;font-size:36px;font-weight:bold}</style></head>
<body><canvas id="game"></canvas><div id="hud"><b id="title"></b><div id="mode"></div><div id="score">Stars: 0/8</div></div><div id="help">Move: WASD / arrows · Collect 8 stars</div><div id="win">YOU WIN!</div>
<script>
const TITLE=__TITLE__,MODE=__MODE__;document.title=TITLE+" - SPE";document.getElementById("title").textContent=TITLE;document.getElementById("mode").textContent=MODE+" game";
const c=document.getElementById("game"),g=c.getContext("2d");let w=0,h=0,keys={},score=0,won=false;const p={x:100,y:100};let stars=[];
function size(){w=c.width=innerWidth;h=c.height=innerHeight}addEventListener("resize",size);size();
function reset(){score=0;won=false;p.x=w/2;p.y=h/2;stars=[];for(let i=0;i<8;i++)stars.push({x:30+Math.random()*Math.max(1,w-60),y:60+Math.random()*Math.max(1,h-100),got:false})}
addEventListener("keydown",e=>{keys[e.key.toLowerCase()]=true;if(e.key.startsWith("Arrow"))e.preventDefault()});addEventListener("keyup",e=>keys[e.key.toLowerCase()]=false);
function circle(x,y,r,color){g.beginPath();g.arc(x,y,r,0,Math.PI*2);g.fillStyle=color;g.fill()}
function frame(){g.fillStyle=MODE==="2.5D"?"#24434d":"#183b2b";g.fillRect(0,0,w,h);g.strokeStyle="#ffffff18";for(let x=0;x<w;x+=50){g.beginPath();g.moveTo(x,0);g.lineTo(x,h);g.stroke()}for(let y=0;y<h;y+=50){g.beginPath();g.moveTo(0,y);g.lineTo(w,y);g.stroke()}
if(!won){let dx=(keys.d||keys.arrowright?1:0)-(keys.a||keys.arrowleft?1:0),dy=(keys.s||keys.arrowdown?1:0)-(keys.w||keys.arrowup?1:0),m=Math.hypot(dx,dy)||1;p.x=Math.max(12,Math.min(w-12,p.x+dx/m*3));p.y=Math.max(12,Math.min(h-12,p.y+dy/m*3));stars.forEach(s=>{if(!s.got&&Math.hypot(s.x-p.x,s.y-p.y)<20){s.got=true;score++;document.getElementById("score").textContent="Stars: "+score+"/8";if(score===8){won=true;document.getElementById("win").style.display="flex"}}})}
stars.forEach(s=>{if(!s.got)circle(s.x,s.y,8,"#ffe58a")});circle(p.x,p.y+4,14,"#0008");circle(p.x,p.y,12,"#54d9e8");circle(p.x,p.y-3,5,"#e5fbff");requestAnimationFrame(frame)}
reset();requestAnimationFrame(frame);
</script></body></html>
'@
        $html = $html.Replace("__TITLE__", $titleJson).Replace("__MODE__", $modeJson)
        $safeTitle = $title -replace '[\\/:*?"<>|]', ''
        $path = Join-Path (Get-Location).Path ($safeTitle + ".spe")
        $number = 2
        while (Test-Path -LiteralPath $path) { $path = Join-Path (Get-Location).Path ($safeTitle + "-" + $number + ".spe"); $number++ }
        $spe = [ordered]@{format="SPE";formatVersion=1;title=$title;mode=$mode;description=$description;html=$html}
        [IO.File]::WriteAllText($path,(ConvertTo-Json -InputObject $spe -Depth 5),(New-Object System.Text.UTF8Encoding($false)))
        Write-Host "SPE game created!" -ForegroundColor Green
        Write-Host ("Title: " + $title)
        Write-Host ("Mode: " + $mode)
        Write-Host ("File: " + $path)
        Write-Host ('Run it with: simple run "' + $path + '"')
        return
    }

    # Native PowerShell versions of the Android profile features.
    $simpleDataFolder = Join-Path $env:LOCALAPPDATA "Simple"
    $browserSessionPath = Join-Path $simpleDataFolder "browser-session.json"
    if ($english -match '^(?i)(show simple version|simple version)$') {
        $versionText = [IO.File]::ReadAllText($profilePath)
        $versionMatch = [regex]::Match($versionText, '(?m)^#\s*VERSION\s+(.+?)\s*$')
        $version = if ($versionMatch.Success) { $versionMatch.Groups[1].Value.Trim() } else { "unknown" }
        Write-Host "Simple PowerShell $version"
        Write-Host "Profile: $profilePath"
        return
    }
    if ($english -match '^(?i)browser restore (on|off)$') {
        if (!(Test-Path -LiteralPath $simpleDataFolder)) { New-Item -ItemType Directory -Path $simpleDataFolder -Force | Out-Null }
        $enabled = $matches[1].ToLowerInvariant() -eq "on"
        $lastUrl = $null
        if (Test-Path -LiteralPath $browserSessionPath) { try { $lastUrl = (Get-Content -LiteralPath $browserSessionPath -Raw | ConvertFrom-Json).lastUrl } catch {} }
        [ordered]@{ restore = $enabled; lastUrl = $lastUrl; updated = (Get-Date).ToString("o") } | ConvertTo-Json | Set-Content -LiteralPath $browserSessionPath -Encoding UTF8
        Write-Host ("Simple browser restore is " + $(if ($enabled) { "ON" } else { "OFF" }))
        return
    }
    if ($english -match '^(?i)(forget last tab|clear browser session)$') {
        if (Test-Path -LiteralPath $browserSessionPath) { Remove-Item -LiteralPath $browserSessionPath -Force }
        Write-Host "Simple browser session cleared."
        return
    }
    if ($english -match '^(?i)(show browser session status|browser session status)$') {
        if (!(Test-Path -LiteralPath $browserSessionPath)) { Write-Host "No saved browser session."; return }
        try { $session = Get-Content -LiteralPath $browserSessionPath -Raw | ConvertFrom-Json; Write-Host ("Restore: " + $(if ($session.restore) { "ON" } else { "OFF" })); Write-Host ("Last URL: " + $(if ($session.lastUrl) { $session.lastUrl } else { "(none)" })) }
        catch { Write-Host "Saved browser session is unreadable." }
        return
    }
    if ($english -match '^(?i)open browser(?:\s+(.+))?$') {
        $browserTarget = $matches[1]
        if ([string]::IsNullOrWhiteSpace($browserTarget)) { if (Test-Path -LiteralPath $browserSessionPath) { try { $saved = Get-Content -LiteralPath $browserSessionPath -Raw | ConvertFrom-Json; if ($saved.restore) { $browserTarget = [string]$saved.lastUrl } } catch {} } }
        if ([string]::IsNullOrWhiteSpace($browserTarget)) { $browserTarget = "https://www.google.com/" }
        $browserTarget = $browserTarget.Trim().Trim('"')
        if (Test-Path -LiteralPath $browserTarget -PathType Leaf) { $browserTarget = ([Uri](Resolve-Path -LiteralPath $browserTarget).Path).AbsoluteUri }
        elseif ($browserTarget -notmatch '^(?i)https?://') { $browserTarget = "https://www.google.com/search?q=" + [Uri]::EscapeDataString($browserTarget) }
        $uri = $null
        if (![Uri]::TryCreate($browserTarget, [UriKind]::Absolute, [ref]$uri) -or $uri.Scheme -notin @("http","https","file")) { Write-Host "Please provide a valid web address or local HTML file."; return }
        try {
            if (!(Test-Path -LiteralPath $simpleDataFolder)) { New-Item -ItemType Directory -Path $simpleDataFolder -Force | Out-Null }
            $restore = $false
            if (Test-Path -LiteralPath $browserSessionPath) { try { $restore = [bool](Get-Content -LiteralPath $browserSessionPath -Raw | ConvertFrom-Json).restore } catch {} }
            [ordered]@{ restore = $restore; lastUrl = $uri.AbsoluteUri; updated = (Get-Date).ToString("o") } | ConvertTo-Json | Set-Content -LiteralPath $browserSessionPath -Encoding UTF8
            Start-SimpleBrowserWindow -StartUrl $uri.AbsoluteUri -SessionPath $browserSessionPath
        } catch { Write-Host "Could not open SIMPLE Browser: $($_.Exception.Message)" -ForegroundColor Red }
        return
    }
    if ($english -match '^(?i)(simple )?(os|os start)
    if ($english -match '(?i)^timeline 100$') { simple update timeline; return }
    if ($english -match '(?i)^Artist Block$') { simple open browser 'Artist Block'; return }
    if ($english -match '(?i)^fried peanut butter banana sandwich$') { simple open browser 'ALF fried peanut butter banana sandwich'; return }
    if ($english -match '(?i)^why are you eating a deep fried peanut butter banana sandwich$') { simple open browser 'Uzi N sandwich question'; return }
    if ($english -match '^(?i)create html page (.+?) with (.+)$') {
        $pageTitle = [System.Net.WebUtility]::HtmlEncode($matches[1].Trim())
        $pageBody = [System.Net.WebUtility]::HtmlEncode($matches[2].Trim())
        $html = "<!doctype html><html><head><meta charset='utf-8'><meta name='viewport' content='width=device-width,initial-scale=1'><title>$pageTitle</title></head><body style='font-family:Segoe UI,Arial;background:#101827;color:#f5f7fb;padding:40px'><main style='max-width:800px;margin:auto;padding:28px;background:#1c293b;border-radius:14px'><h1 style='color:#8ee6b2'>$pageTitle</h1><p>$pageBody</p></main></body></html>"
        $folder = Join-Path $env:USERPROFILE "Documents\Simple Pages"
        New-Item -ItemType Directory -Path $folder -Force | Out-Null
        $fileName = ([System.Net.WebUtility]::HtmlDecode($pageTitle) -replace '[\\/:*?"<>|]', '').Trim()
        if (!$fileName) { $fileName = "Simple Page" }
        $pagePath = Join-Path $folder ($fileName + ".html")
        $number = 2
        while (Test-Path -LiteralPath $pagePath) { $pagePath = Join-Path $folder ($fileName + "-$number.html"); $number++ }
        [IO.File]::WriteAllText($pagePath, $html, (New-Object System.Text.UTF8Encoding($false)))
        Write-Host "HTML page created: $pagePath" -ForegroundColor Green
        simple open browser $pagePath
        return
    }
    if ($english -match '^(?i)(help|show commands)$') {
        Write-Host ''
        Write-Host '================ SIMPLE COMMANDS 3.7.4 ================' -ForegroundColor Cyan
        Write-Host 'BASIC'
        Write-Host 'simple print [text] | simple say [text] | simple clear screen'
        Write-Host 'FILES'
        Write-Host 'simple show my files | simple show my folders | simple show my drives'
        Write-Host 'simple show files in [drive]: | simple show folders in [drive]:'
        Write-Host 'simple find a file called [name] in [drive]:'
        Write-Host 'simple create a folder called [name] in [drive]:'
        Write-Host 'simple open [drive]: | simple go to [drive]:'
        Write-Host 'simple open in simple [text file]'
        Write-Host 'simple make a game where [description]'
        Write-Host 'simple make a 2.5d game where [description]'
        Write-Host 'SYSTEM'
        Write-Host 'simple show running programs | simple show my computer info'
        Write-Host 'simple show wifi status | simple open notepad | simple open calculator'
        Write-Host 'VECTOR AND WINDOWS'
        Write-Host 'simple vector ip [address] | simple open window [HTML file path]'
        Write-Host 'LOCALHOST'
        Write-Host 'simple localhost start [port] | simple localhost stop [port] | simple localhost status [port]'
        Write-Host 'UPDATES'
        Write-Host 'simple offline | simple online | simple update | simple update timeline'
        Write-Host 'simple version | simple open browser [URL or search]'
        Write-Host 'simple browser restore on/off | simple browser session status'
        Write-Host 'simple os | simple mcp start/stop/status/tools'
        Write-Host 'simple forget last tab | simple create html page [title] with [text]'
        Write-Host 'SCRIPTS'
        Write-Host 'simple run [path to .smp file] | simple os | simple mcp start/stop/status/tools'
        Write-Host '=======================================================' -ForegroundColor Cyan
        return
    }
    if ($english -match '^(?i)(show my drives|show drives)$') {
        Get-PSDrive -PSProvider FileSystem | Select-Object Name,Root,Used,Free | Format-Table -AutoSize
        return
    }
    if ($english -match '^(?i)(show my files|show files)$') {
        Get-ChildItem -LiteralPath (Get-Location).Path -Force -ErrorAction SilentlyContinue | Select-Object Mode,Length,Name | Format-Table -AutoSize
        return
    }
    if ($english -match '^(?i)show files in ([A-Za-z]:)$') {
        $driveRoot = $matches[1] + "\"
        if (Test-Path -LiteralPath $driveRoot -PathType Container) {
            Get-ChildItem -LiteralPath $driveRoot -Force -ErrorAction SilentlyContinue | Select-Object Mode,Length,Name | Format-Table -AutoSize
        } else { Write-Host "Drive unavailable: $driveRoot" }
        return
    }
    if ($english -match '^(?i)show folders in ([A-Za-z]:)$') {
        $driveRoot = $matches[1] + "\"
        if (Test-Path -LiteralPath $driveRoot -PathType Container) {
            Get-ChildItem -LiteralPath $driveRoot -Directory -Force -ErrorAction SilentlyContinue | Select-Object Name,FullName | Format-Table -AutoSize
        } else { Write-Host "Drive unavailable: $driveRoot" }
        return
    }
    if ($english -match '^(?i)(show my folders|show folders)$') {
        Get-ChildItem -LiteralPath (Get-Location).Path -Directory -Force -ErrorAction SilentlyContinue | Select-Object Name,FullName | Format-Table -AutoSize
        return
    }
    if ($english -match '^(?i)(show running programs|show my programs)$') {
        Get-Process | Sort-Object ProcessName | Select-Object ProcessName,Id | Format-Table -AutoSize
        return
    }
    if ($english -match '^(?i)open in simple (.+)$') {
        $textPath = $matches[1].Trim().Trim('"')
        if ([IO.Path]::GetExtension($textPath).ToLowerInvariant() -ne ".txt") {
            Write-Host "SIMPLE viewer opens .txt files only."
        } elseif (!(Test-Path -LiteralPath $textPath -PathType Leaf)) {
            Write-Host "Text file not found: $textPath"
        } else {
            try {
                $resolvedTextPath = (Resolve-Path -LiteralPath $textPath -ErrorAction Stop).Path
                $textContent = [IO.File]::ReadAllText($resolvedTextPath)
                Write-Host ""
                Write-Host ("--- " + [IO.Path]::GetFileName($resolvedTextPath) + " ---")
                if ([string]::IsNullOrEmpty($textContent)) { Write-Host "(This file is empty.)" }
                else { Write-Host $textContent }
                Write-Host ("--- End of file ---")
            } catch { Write-Host "Could not open text file: $($_.Exception.Message)" }
        }
        return
    }
    if ($english -match '^(?i)open ([A-Za-z]:)$') {
        $driveRoot = $matches[1] + "\"
        if (Test-Path -LiteralPath $driveRoot -PathType Container) { Start-Process -FilePath explorer.exe -ArgumentList $driveRoot }
        else { Write-Host "Drive unavailable: $driveRoot" }
        return
    }
    if ($english -match '^(?i)go to ([A-Za-z]:)$') {
        $driveRoot = $matches[1] + "\"
        if (Test-Path -LiteralPath $driveRoot -PathType Container) {
            Set-Location -LiteralPath $driveRoot
            Write-Host ("Current folder: " + (Get-Location).Path)
        } else { Write-Host "Drive unavailable: $driveRoot" }
        return
    }
    if ($english -match '^(?i)create a folder called (.+?)(?: in ([A-Za-z]:))?$') {
        $folderName = $matches[1].Trim().Trim('"')
        $targetRoot = if ($matches[2]) { $matches[2] + "\" } else { (Get-Location).Path }
        if ([string]::IsNullOrWhiteSpace($folderName) -or $folderName -match '[\\/:*?"<>|]') {
            Write-Host "Invalid folder name."
        } elseif (!(Test-Path -LiteralPath $targetRoot -PathType Container)) {
            Write-Host "Location unavailable: $targetRoot"
        } else {
            $targetPath = Join-Path -Path $targetRoot -ChildPath $folderName
            if (Test-Path -LiteralPath $targetPath) { Write-Host "Already exists: $targetPath" }
            else {
                try {
                    New-Item -ItemType Directory -Path $targetPath -ErrorAction Stop | Out-Null
                    Write-Host "Created: $targetPath"
                } catch { Write-Host "Could not create folder: $($_.Exception.Message)" }
            }
        }
        return
    }
    if ($english -match '^(?i)find a file called (.+?) in ([A-Za-z]:)$') {
        $fileName = $matches[1].Trim().Trim('"')
        $searchRoot = $matches[2] + "\"
        if (!(Test-Path -LiteralPath $searchRoot -PathType Container)) { Write-Host "Drive unavailable: $searchRoot" }
        elseif ([string]::IsNullOrWhiteSpace($fileName) -or $fileName -match '[\\/:*?"<>|]') { Write-Host "Invalid file name." }
        else {
            Get-ChildItem -LiteralPath $searchRoot -File -Filter $fileName -Recurse -ErrorAction SilentlyContinue |
                Select-Object -First 100 FullName
        }
        return
    }
    if ($english -match '^(?i)open notepad$') { Start-Process -FilePath notepad.exe; return }
    if ($english -match '^(?i)open calculator$') { Start-Process -FilePath calc.exe; return }
    if ($english -match '^(?i)(what time is it|show the time)$') { Get-Date; return }
    if ($english -match '^(?i)show my computer info$') {
        try { Get-CimInstance Win32_OperatingSystem | Select-Object Caption,Version,OSArchitecture | Format-List } catch { Write-Host "Could not read Windows information." }
        try { Get-CimInstance Win32_Processor | Select-Object Name,NumberOfCores | Format-List } catch { Write-Host "Could not read processor information." }
        return
    }
    if ($english -match '^(?i)show wifi status$') {
        if (Get-Command Get-NetAdapter -ErrorAction SilentlyContinue) {
            Get-NetAdapter | Where-Object { $_.Name -match "Wi-?Fi|Wireless" } | Select-Object Name,Status,LinkSpeed | Format-Table -AutoSize
        } else { netsh wlan show interfaces }
        return
    }
    if ($english -match '^(?i)say (.*)$') { Write-Host $matches[1]; return }
    if ($english -match '^(?i)clear screen$') { Clear-Host; return }
    if (!$SimpleArgs) {
        Write-Host ''
        Write-Host '================ SIMPLE COMMANDS 3.7.3 ================' -ForegroundColor Cyan
        Write-Host 'BASIC'
        Write-Host 'simple print [text] | simple say [text] | simple clear screen'
        Write-Host 'FILES'
        Write-Host 'simple show my files | simple show my folders | simple show my drives'
        Write-Host 'simple show files in [drive]: | simple show folders in [drive]:'
        Write-Host 'simple find a file called [name] in [drive]:'
        Write-Host 'simple create a folder called [name] in [drive]:'
        Write-Host 'simple open [drive]: | simple go to [drive]:'
        Write-Host 'simple open in simple [text file]'
        Write-Host 'SYSTEM'
        Write-Host 'simple show running programs | simple show my computer info'
        Write-Host 'simple show wifi status | simple open notepad | simple open calculator'
        Write-Host 'VECTOR AND WINDOWS'
        Write-Host 'simple vector ip [address] | simple open window [HTML file path]'
        Write-Host 'LOCALHOST'
        Write-Host 'simple localhost start [port] | simple localhost stop [port] | simple localhost status [port]'
        Write-Host 'UPDATES'
        Write-Host 'simple update | simple update timeline | simple offline | simple online'
        Write-Host 'SCRIPTS'
        Write-Host 'simple run [path to .smp file]'
        Write-Host '=======================================================' -ForegroundColor Cyan
        return
    }

    switch ($SimpleArgs[0].ToLower()) {

        "print" {
            if ($SimpleArgs.Count -gt 1) {
                $SimpleArgs[1..($SimpleArgs.Count - 1)] -join " "
            }
        }

        "vector" {
            if ($SimpleArgs.Count -ge 3 -and $SimpleArgs[1] -eq "ip") {
                $global:SimpleVectorIP = $SimpleArgs[2]
                Write-Host "Vector IP: $global:SimpleVectorIP"
            }
            else {
                Write-Host "Usage: simple vector ip <address>"
            }
        }

        "open" {
            if ($SimpleArgs.Count -lt 3 -or $SimpleArgs[1].ToLower() -ne "window") {
                Write-Host "Usage: simple open window <HTML file path or localhost URL>"
                return
            }

            $windowTarget = ($SimpleArgs[2..($SimpleArgs.Count - 1)] -join " ").Trim().Trim('"')
            $navigateTarget = $null
            $targetUri = $null

            if ([Uri]::TryCreate($windowTarget, [UriKind]::Absolute, [ref]$targetUri) -and $targetUri.Scheme -match '^https?$') {
                if ($targetUri.IsLoopback) {
                    $navigateTarget = $targetUri.AbsoluteUri
                } else {
                    Write-Host "SIMPLE windows only open local files or localhost addresses."
                    return
                }
            } else {
                if (!(Test-Path -LiteralPath $windowTarget -PathType Leaf)) {
                    Write-Host "HTML file not found: $windowTarget"
                    return
                }
                $resolvedPath = (Resolve-Path -LiteralPath $windowTarget).Path
                if ([IO.Path]::GetExtension($resolvedPath).ToLower() -notin @(".html", ".htm")) {
                    Write-Host "Please select an .html or .htm file."
                    return
                }
                $navigateTarget = ([Uri]$resolvedPath).AbsoluteUri
            }

            try {
                Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
                Add-Type -AssemblyName System.Drawing -ErrorAction Stop
                [System.Windows.Forms.Application]::EnableVisualStyles()
                $window = New-Object System.Windows.Forms.Form
                $window.Text = "SIMPLE - Localhost"
                $window.StartPosition = "CenterScreen"
                $window.Size = New-Object System.Drawing.Size(1100, 760)
                $window.MinimumSize = New-Object System.Drawing.Size(500, 350)
                $viewer = New-Object System.Windows.Forms.WebBrowser
                $viewer.Dock = [System.Windows.Forms.DockStyle]::Fill
                $viewer.ScriptErrorsSuppressed = $true
                $viewer.IsWebBrowserContextMenuEnabled = $true
                $viewer.WebBrowserShortcutsEnabled = $true
                $window.Controls.Add($viewer)
                # Navigate after the form is shown so the WebBrowser control has a valid window handle.
                $window.Add_Shown({ $viewer.Navigate($navigateTarget) })
                [void]$window.ShowDialog()
                $window.Dispose()
                $viewer.Dispose()
            } catch {
                Write-Host "Could not open the SIMPLE window: $($_.Exception.Message)"
            }
        }

        "update" {
            if ($global:SimpleOfflineMode) {
                Write-Host "SIMPLE is OFFLINE. The update command is unavailable in offline mode." -ForegroundColor Yellow
                Write-Host "Connect to the internet, then type: simple online"
                return
            }
            if ($SimpleArgs.Count -ge 2 -and $SimpleArgs[1].ToLower() -eq "timeline") {
                Write-Host "Loading SIMPLE version timeline..."
                try {
                    $historyUrl = "https://api.github.com/repos/kennymonster454/simple/commits?path=Microsoft.PowerShell_profile.ps1&per_page=100"
                    $history = Invoke-RestMethod -Uri $historyUrl -Headers @{
                        "User-Agent" = "SIMPLE-Updater"
                        "Accept" = "application/vnd.github+json"
                    } -ErrorAction Stop

                    if (!$history -or $history.Count -eq 0) {
                        throw "GitHub returned no version history."
                    }

                    $choices = @()
                    foreach ($entry in $history) {
                        if (!$entry.sha) { continue }
                        $shortSha = ([string]$entry.sha).Substring(0, 7)
                        $message = [string]$entry.commit.message
                        $message = ($message -split "`n", 2)[0]
                        $date = ([DateTime]$entry.commit.author.date).ToLocalTime().ToString("yyyy-MM-dd HH:mm")
                        $choices += [PSCustomObject]@{
                            Sha = [string]$entry.sha
                            ShortSha = $shortSha
                            Message = $message
                            Date = $date
                        }
                    }

                    Write-Host ""
                    Write-Host "SIMPLE VERSION TIMELINE"
                    for ($i = 0; $i -lt $choices.Count; $i++) {
                        Write-Host ("[{0}] {1} | {2} | {3}" -f ($i + 1), $choices[$i].Date, $choices[$i].ShortSha, $choices[$i].Message)
                    }
                    Write-Host "[0] Cancel"
                    $selection = Read-Host "Choose a version"

                    if ($selection -eq "100") {
                        Write-Host ""
                        Write-Host "SIMPLE TIMELINE 100 - THE DATABASE PRANK" -ForegroundColor Green
                        try {
                            Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
                            Add-Type -AssemblyName System.Drawing -ErrorAction Stop
                            [System.Windows.Forms.Application]::EnableVisualStyles()

                            # One contained window; fictional names only, no personal files are scanned.
                            $prank = New-Object System.Windows.Forms.Form
                            $prank.Text = "SIMPLE DATABASE TRANSFER"
                            $prank.StartPosition = "CenterScreen"
                            $prank.Size = New-Object System.Drawing.Size(760, 680)
                            $prank.MinimumSize = New-Object System.Drawing.Size(560, 420)
                            $prank.BackColor = [System.Drawing.Color]::FromArgb(5, 22, 12)
                            $heading = New-Object System.Windows.Forms.Label
                            $heading.Text = "100 FILES DETECTED - SENDING TO SIMPLE DATABASE..."
                            $heading.Location = New-Object System.Drawing.Point(16, 14)
                            $heading.Size = New-Object System.Drawing.Size(710, 34)
                            $heading.Font = New-Object System.Drawing.Font("Consolas", 13, [System.Drawing.FontStyle]::Bold)
                            $heading.ForeColor = [System.Drawing.Color]::Lime
                            $prank.Controls.Add($heading)

                            $list = New-Object System.Windows.Forms.Panel
                            $list.Location = New-Object System.Drawing.Point(16, 58)
                            $list.Size = New-Object System.Drawing.Size(710, 520)
                            $list.Anchor = "Top, Bottom, Left, Right"
                            $list.AutoScroll = $true
                            $list.BackColor = [System.Drawing.Color]::FromArgb(8, 32, 18)
                            $prank.Controls.Add($list)

                            $help = New-Object System.Windows.Forms.Form
                            $help.Text = "SIMPLE"
                            $help.StartPosition = "CenterScreen"
                            $help.Size = New-Object System.Drawing.Size(700, 520)
                            $help.BackColor = [System.Drawing.Color]::Black

                            $helpTitle = New-Object System.Windows.Forms.Label
                            $helpTitle.Text = "UH OH!" + [Environment]::NewLine + "HELP! HELP! HELP!" + [Environment]::NewLine + "SIMPLE IS LOSING CONTROL!"
                            $helpTitle.Location = New-Object System.Drawing.Point(18, 18)
                            $helpTitle.Size = New-Object System.Drawing.Size(650, 115)
                            $helpTitle.Font = New-Object System.Drawing.Font("Consolas", 22, [System.Drawing.FontStyle]::Bold)
                            $helpTitle.ForeColor = [System.Drawing.Color]::Red
                            $help.Controls.Add($helpTitle)

                            $helpText = New-Object System.Windows.Forms.Label
                            $helpText.Text = "JUST KIDDING. THE 100 FILES WERE FAKE." + [Environment]::NewLine + "NO PERSONAL FILES WERE READ OR CHANGED."
                            $helpText.Location = New-Object System.Drawing.Point(22, 155)
                            $helpText.Size = New-Object System.Drawing.Size(630, 100)
                            $helpText.Font = New-Object System.Drawing.Font("Consolas", 13, [System.Drawing.FontStyle]::Bold)
                            $helpText.ForeColor = [System.Drawing.Color]::Lime
                            $help.Controls.Add($helpText)

                            $done = New-Object System.Windows.Forms.Button
                            $done.Text = "OK, YOU GOT ME"
                            $done.Location = New-Object System.Drawing.Point(22, 390)
                            $done.Size = New-Object System.Drawing.Size(180, 42)
                            $done.Add_Click({ $help.Close() })
                            $help.Controls.Add($done)

                            for ($p = 1; $p -le 100; $p++) {
                                $row = New-Object System.Windows.Forms.Panel
                                $row.Location = New-Object System.Drawing.Point(8, (8 + (($p - 1) * 43)))
                                $row.Size = New-Object System.Drawing.Size(665, 38)
                                $row.BackColor = [System.Drawing.Color]::FromArgb(14, 48, 26)
                                $fileLabel = New-Object System.Windows.Forms.Label
                                $fileLabel.Text = ("FILE DETECTED: SIMPLE_FILE_{0:D3}.DAT  |  SENDING..." -f $p)
                                $fileLabel.Location = New-Object System.Drawing.Point(8, 5)
                                $fileLabel.Size = New-Object System.Drawing.Size(535, 28)
                                $fileLabel.Font = New-Object System.Drawing.Font("Consolas", 9, [System.Drawing.FontStyle]::Bold)
                                $fileLabel.ForeColor = [System.Drawing.Color]::Lime
                                $row.Controls.Add($fileLabel)

                                $closeButton = New-Object System.Windows.Forms.Button
                                $closeButton.Text = "X"
                                $closeButton.Location = New-Object System.Drawing.Point(575, 3)
                                $closeButton.Size = New-Object System.Drawing.Size(70, 30)
                                $closeAction = { $prank.Close(); [void]$help.ShowDialog() }.GetNewClosure()
                                $closeButton.Add_Click($closeAction)
                                $row.Controls.Add($closeButton)
                                $list.Controls.Add($row)
                            }

                            $closePrank = New-Object System.Windows.Forms.Button
                            $closePrank.Text = "CLOSE PRANK"
                            $closePrank.Location = New-Object System.Drawing.Point(16, 590)
                            $closePrank.Size = New-Object System.Drawing.Size(150, 38)
                            $closePrank.Anchor = "Bottom, Left"
                            $closePrank.Add_Click({ $prank.Close() })
                            $prank.Controls.Add($closePrank)

                            [void]$prank.ShowDialog()
                            $prank.Dispose()
                            $help.Dispose()
                        }
                        catch {
                            Write-Host "Timeline 100 prank could not open: $($_.Exception.Message)" -ForegroundColor Red
                        }
                        Write-Host "SIMPLE TIMELINE COMPLETE."
                        return
                    }
                    if ($selection -eq "0" -or [string]::IsNullOrWhiteSpace($selection)) {
                        Write-Host "Cancelled."
                        return
                    }

                    $number = 0
                    if (![int]::TryParse($selection, [ref]$number) -or $number -lt 1 -or $number -gt $choices.Count) {
                        throw "That is not a valid timeline number."
                    }

                    $chosen = $choices[$number - 1]
                    $historicalUrl = "https://raw.githubusercontent.com/kennymonster454/simple/$($chosen.Sha)/Microsoft.PowerShell_profile.ps1"
                    $historicalResponse = Invoke-WebRequest -Uri $historicalUrl -UseBasicParsing -ErrorAction Stop
                    $historicalCode = [string]$historicalResponse.Content

                    if ([string]::IsNullOrWhiteSpace($historicalCode) -or
                        $historicalCode -notmatch '(?m)^#\s*VERSION\s+\S+' -or
                        $historicalCode -notmatch '(?im)^function\s+simple\b') {
                        throw "That commit is not a SIMPLE profile."
                    }

                    $tokens = $null
                    $parseErrors = $null
                    [void][System.Management.Automation.Language.Parser]::ParseInput($historicalCode, [ref]$tokens, [ref]$parseErrors)
                    if ($parseErrors.Count -gt 0) {
                        throw "That saved version has a PowerShell syntax error: $($parseErrors[0].Message)"
                    }

                    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
                    $timelineBackup = "$profilePath.timeline-$stamp.backup"
                    $timelineTemp = "$profilePath.timeline-$stamp.tmp"
                    Copy-Item -LiteralPath $profilePath -Destination $timelineBackup -Force -ErrorAction Stop
                    [System.IO.File]::WriteAllText($timelineTemp, $historicalCode, (New-Object System.Text.UTF8Encoding($true)))

                    try {
                        [System.IO.File]::Copy($timelineTemp, $profilePath, $true)
                        . $profilePath
                    }
                    catch {
                        [System.IO.File]::Copy($timelineBackup, $profilePath, $true)
                        throw
                    }
                    finally {
                        Remove-Item -LiteralPath $timelineTemp -Force -ErrorAction SilentlyContinue
                    }

                    Write-Host "Restored SIMPLE version $($chosen.ShortSha)."
                    Write-Host "Backup: $timelineBackup"
                    Write-Host "Use 'simple update' to return to the latest version."
                }
                catch {
                    Write-Host "Timeline failed: $($_.Exception.Message)" -ForegroundColor Red
                }
                return
            }

            $startLocalhost = $false
            $startPort = 0

            if ($SimpleArgs.Count -ge 3 -and $SimpleArgs[1].ToLower() -eq "localhost") {
                if (![int]::TryParse($SimpleArgs[2], [ref]$startPort) -or $startPort -lt 1 -or $startPort -gt 65535) {
                    Write-Host "Usage: simple update localhost <port>"
                    return
                }
                $startLocalhost = $true
            }

            Write-Host "Checking for Simple updates..."

            $tempPath = "$profilePath.simple-update.tmp"
            $updateSucceeded = $false

            try {
                # Fetch the current main-branch file through GitHub's Contents API.
                # This avoids stale raw.githubusercontent.com cache responses.
                $apiUrl = "https://api.github.com/repos/$repository/contents/Microsoft.PowerShell_profile.ps1?ref=main"
                $apiResponse = Invoke-RestMethod -Uri $apiUrl -Headers @{
                    "User-Agent" = "SIMPLE-Updater"
                    "Accept" = "application/vnd.github+json"
                    "Cache-Control" = "no-cache"
                } -ErrorAction Stop

                if (!$apiResponse.content -or $apiResponse.encoding -ne "base64") {
                    throw "GitHub did not return the profile as base64 content."
                }
                $encodedContent = ([string]$apiResponse.content) -replace '\s', ''
                $newCode = [System.Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($encodedContent))
                if ([string]::IsNullOrWhiteSpace($newCode)) {
                    throw "GitHub returned an empty file."
                }

                # Check that the download is actually a SIMPLE profile.
                if ($newCode -notmatch '(?m)^#\s*VERSION\s+\S+' -or $newCode -notmatch '(?im)^function\s+simple\b') {
                    throw "The downloaded file is not a valid SIMPLE profile."
                }

                $onlineMatch = [regex]::Match($newCode, '(?m)^#\s*VERSION\s+(.+?)\s*$')
                $onlineVersion = $onlineMatch.Groups[1].Value.Trim()

                # Parse the entire download before touching the installed profile.
                $tokens = $null
                $parseErrors = $null
                [void][System.Management.Automation.Language.Parser]::ParseInput($newCode, [ref]$tokens, [ref]$parseErrors)
                if ($parseErrors.Count -gt 0) {
                    throw "The GitHub profile has a PowerShell syntax error: $($parseErrors[0].Message)"
                }

                if (!(Test-Path -LiteralPath $profilePath -PathType Leaf)) {
                    throw "The installed PowerShell profile was not found: $profilePath"
                }

                $installedCode = [System.IO.File]::ReadAllText($profilePath)
                $installedMatch = [regex]::Match($installedCode, '(?m)^#\s*VERSION\s+(.+?)\s*$')
                $installedVersion = if ($installedMatch.Success) { $installedMatch.Groups[1].Value.Trim() } else { "unknown" }

                # Compare the complete contents, not just the version label.
                $installedCompare = $installedCode.Replace("`r`n", "`n").TrimEnd()
                $downloadCompare = $newCode.Replace("`r`n", "`n").TrimEnd()

                if ($installedCompare -ceq $downloadCompare) {
                    Write-Host "Simple $installedVersion is already up to date."
                    $updateSucceeded = $true
                }
                else {
                    # Write and verify a temporary copy first.
                    [System.IO.File]::WriteAllText($tempPath, $newCode, (New-Object System.Text.UTF8Encoding($true)))
                    $tempCode = [System.IO.File]::ReadAllText($tempPath)
                    if ($tempCode.Replace("`r`n", "`n").TrimEnd() -cne $downloadCompare) {
                        throw "The temporary update file did not pass verification."
                    }

                    $tempTokens = $null
                    $tempErrors = $null
                    [void][System.Management.Automation.Language.Parser]::ParseInput($tempCode, [ref]$tempTokens, [ref]$tempErrors)
                    if ($tempErrors.Count -gt 0) {
                        throw "The temporary update file failed its syntax check."
                    }

                    # Back up the current profile before installing the verified update.
                    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
                    $updateBackup = "$profilePath.backup-$stamp"
                    Copy-Item -LiteralPath $profilePath -Destination $updateBackup -Force -ErrorAction Stop
                    try {
                        [System.IO.File]::Copy($tempPath, $profilePath, $true)
                        $finalCode = [System.IO.File]::ReadAllText($profilePath)
                        if ($finalCode.Replace("`r`n", "`n").TrimEnd() -cne $downloadCompare) { throw "The installed profile did not match the verified download." }
                    } catch {
                        [System.IO.File]::Copy($updateBackup, $profilePath, $true)
                        throw
                    }
                    Write-Host "Simple updated from $installedVersion to $onlineVersion!"
                    Write-Host "Backup: $updateBackup"
                    $updateSucceeded = $true
                }

                # Reload the profile in this function scope, then promote the new
                # SIMPLE function into global scope so it survives this call.
                . $profilePath
                $reloadedSimple = Get-Item -Path Function:\simple -ErrorAction Stop
                Set-Item -Path Function:\global:simple -Value $reloadedSimple.ScriptBlock -ErrorAction Stop
            }
            catch {
                Write-Host "Update failed: $($_.Exception.Message)" -ForegroundColor Red
                Write-Host "Your previous profile was kept."
            }
            finally {
                Remove-Item -LiteralPath $tempPath -Force -ErrorAction SilentlyContinue
            }

            if ($updateSucceeded -and $startLocalhost) {
                simple localhost start $startPort
            }
        }
        "localhost" {
            if ($SimpleArgs.Count -lt 3) {
                Write-Host "Usage: simple localhost start/stop/status <port>"
                return
            }

            $action = $SimpleArgs[1].ToLower()
            $port = 0
            if (![int]::TryParse($SimpleArgs[2], [ref]$port) -or $port -lt 1 -or $port -gt 65535) {
                Write-Host "Invalid port."
                return
            }

            if ($action -eq "start") {
                Write-Host ""
                Write-Host "Do you want to add an HTML file or keep the default?"
                Write-Host "Type 1 for HTML"
                Write-Host "Type 2 for default"
                $choice = Read-Host "SIMPLE"

                if ($choice -eq "1") {
                    Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
                    $dialog = New-Object System.Windows.Forms.OpenFileDialog
                    $dialog.Filter = "HTML files (*.html;*.htm)|*.html;*.htm"
                    $dialog.Title = "Select HTML file"
                    if ($dialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) {
                        Write-Host "Selection cancelled."
                        return
                    }
                    $localHtmlPath = $dialog.FileName
                }
                elseif ($choice -eq "2") {
                    $localFolder = Join-Path $env:LOCALAPPDATA "Simple\Localhost"
                    New-Item -ItemType Directory -Path $localFolder -Force -ErrorAction Stop | Out-Null
                    $localHtmlPath = Join-Path $localFolder "index.html"
                    $defaultHtml = @'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>SIMPLE</title>
<style>
*{box-sizing:border-box}
body{margin:0;background:#071b12;color:#eaffef;font-family:Segoe UI,Arial,sans-serif;line-height:1.55}
.top{background:linear-gradient(135deg,#087a3d,#16a34a);padding:34px 26px 30px;border-bottom:4px solid #5ee58b}
.wrap{max-width:980px;margin:0 auto;padding:26px 22px}
.brand{font-size:38px;font-weight:800;letter-spacing:2px;margin:0;color:white}
.tag{margin:5px 0 0;color:#d8ffe4;font-size:16px}
h2{color:#86efac;margin:0 0 14px;font-size:22px}
.panel{background:#102b1d;border:1px solid #236b43;border-radius:12px;padding:20px;margin:0 0 20px}
.grid{display:flex;flex-wrap:wrap;gap:12px}
.item{flex:1 1 260px;background:#0a2116;border:1px solid #205b39;border-radius:9px;padding:13px}
code{color:#a7f3c0;background:#153c27;padding:3px 6px;border-radius:5px;font-family:Consolas,monospace}
p{margin:7px 0;color:#d5eadd}
.foot{color:#8db69a;font-size:13px;text-align:center;padding:8px}
</style>
</head>
<body>
<header class="top"><div class="wrap"><h1 class="brand">SIMPLE</h1><p class="tag">Your local SIMPLE command center</p></div></header>
<main class="wrap">
<section class="panel"><h2>Welcome</h2><p>SIMPLE is a small command language created by Kenny. This page is stored and opened directly on your PC.</p><p><strong style="color:#86efac">Local window: running</strong></p></section>
<section class="panel"><h2>Commands</h2><div class="grid">
<div class="item"><code>simple print &lt;text&gt;</code><p>Prints text in PowerShell.</p></div>
<div class="item"><code>simple vector ip &lt;address&gt;</code><p>Stores your Vector's IP address.</p></div>
<div class="item"><code>simple open window &lt;HTML path&gt;</code><p>Opens a local HTML page in a SIMPLE desktop window.</p></div>
<div class="item"><code>simple localhost start &lt;port&gt;</code><p>Opens this local page in a desktop window. No web server or internet is used.</p></div>
<div class="item"><code>simple offline</code><p>Switches SIMPLE to offline mode. Local commands keep working.</p></div>
<div class="item"><code>simple online</code><p>Restores internet-dependent commands such as updates.</p></div>
<div class="item"><code>simple update</code><p>Checks GitHub and updates SIMPLE. Internet required.</p></div>
</div></section>
<section class="panel"><h2>SIMPLE Updates</h2><p>To view the version history, run <code>simple update timeline</code> in PowerShell while online.</p></section>
<div class="foot">SIMPLE &bull; Local desktop interface &bull; Runs directly from your PC</div>
</main>
</body>
</html>
'@
                    [System.IO.File]::WriteAllText($localHtmlPath, $defaultHtml, [System.Text.UTF8Encoding]::new($false))
                }
                else {
                    Write-Host "Invalid choice."
                    return
                }

                if (!(Test-Path -LiteralPath $localHtmlPath -PathType Leaf)) {
                    Write-Host "HTML file not found: $localHtmlPath"
                    return
                }

                Write-Host "Opening SIMPLE's local desktop window..."
                Write-Host "No localhost server is started. No internet is required."
                simple open window $localHtmlPath
            }
            elseif ($action -eq "stop") {
                Write-Host "SIMPLE localhost is a local desktop window, not a server."
                Write-Host "Close the SIMPLE window to finish it."
            }
            elseif ($action -eq "status") {
                Write-Host "SIMPLE localhost uses a local HTML file and desktop window."
                Write-Host "No TCP server or internet connection is used."
            }
            else {
                Write-Host "Unknown localhost command."
            }
        }

        default {
            if (!$global:SimpleCorrectionDeclined) {
                $validCommands = @("print","vector","open","show","go","create","find","say","clear","update","localhost","offline","online","run","help")
                $typed = $SimpleArgs[0].ToLowerInvariant()
                $best = $null
                $bestDistance = 99
                foreach ($candidate in $validCommands) {
                    $previous = 0..$candidate.Length | ForEach-Object { $_ }
                    for ($i = 1; $i -le $typed.Length; $i++) {
                        $current = New-Object int[] ($candidate.Length + 1)
                        $current[0] = $i
                        for ($j = 1; $j -le $candidate.Length; $j++) {
                            $cost = if ($typed[$i - 1] -eq $candidate[$j - 1]) { 0 } else { 1 }
                            $current[$j] = [Math]::Min([Math]::Min($current[$j - 1] + 1, $previous[$j] + 1), $previous[$j - 1] + $cost)
                        }
                        $previous = $current
                    }
                    $distance = $previous[$candidate.Length]
                    if ($distance -lt $bestDistance) { $bestDistance = $distance; $best = $candidate }
                }
                if ($best -and $bestDistance -le 2) {
                    $answer = Read-Host ("Unknown command '" + $typed + "'. Did you mean '" + $best + "'? (Y/N)")
                    if ($answer -match '^(?i)y(es)?$') {
                        $correctedArgs = @($best)
                        if ($SimpleArgs.Count -gt 1) { $correctedArgs += $SimpleArgs[1..($SimpleArgs.Count - 1)] }
                        simple @correctedArgs
                        return
                    }
                }
            }
            Write-Host "Unknown command: $($SimpleArgs[0])"
        }
    }
}
) { $target = "https://" + $target }
            else { $target = "https://www.google.com/search?q=" + [Uri]::EscapeDataString($target) }
        }
        try { $browser.Navigate($target) } catch { [System.Windows.Forms.MessageBox]::Show("Could not navigate: " + $_.Exception.Message,"SIMPLE Browser") | Out-Null }
    }.GetNewClosure()
    $go.Add_Click($navigate)
    $address.Add_KeyDown({ if ($_.KeyCode -eq [System.Windows.Forms.Keys]::Enter) { & $navigate; $_.SuppressKeyPress = $true } }.GetNewClosure())
    $back.Add_Click({ if ($browser.CanGoBack) { $browser.GoBack() } }.GetNewClosure())
    $forward.Add_Click({ if ($browser.CanGoForward) { $browser.GoForward() } }.GetNewClosure())
    $reload.Add_Click({ $browser.Refresh() }.GetNewClosure())
    $home.Add_Click({ $browser.Navigate("https://www.google.com/") }.GetNewClosure())
    $browser.Add_Navigated({ if ($browser.Url) { $address.Text = $browser.Url.AbsoluteUri } }.GetNewClosure())
    $browser.Add_DocumentCompleted({
        if ($browser.Url) { $address.Text = $browser.Url.AbsoluteUri }
        if ($saved -and $saved.restore -and $saved.lastUrl -eq $browser.Url.AbsoluteUri -and $browser.Document -and $browser.Document.Body) {
            try { $browser.Document.Window.ScrollTo([int]$saved.scrollX,[int]$saved.scrollY) } catch {}
        }
    }.GetNewClosure())
    $saveSession = {
        try {
            $x = 0; $y = 0
            if ($browser.Document -and $browser.Document.Body) {
                $x = [int]$browser.Document.Body.ScrollLeft
                $y = [int]$browser.Document.Body.ScrollTop
                if ($y -eq 0 -and $browser.Document.DocumentElement) { $y = [int]$browser.Document.DocumentElement.ScrollTop }
                if ($x -eq 0 -and $browser.Document.DocumentElement) { $x = [int]$browser.Document.DocumentElement.ScrollLeft }
            }
            $restore = $true
            if ($saved -and $saved.PSObject.Properties.Name -contains "restore") { $restore = [bool]$saved.restore }
            $url = if ($browser.Url) { $browser.Url.AbsoluteUri } else { $StartUrl }
            [ordered]@{restore=$restore;lastUrl=$url;scrollX=$x;scrollY=$y;updated=(Get-Date).ToString("o")} |
                ConvertTo-Json | Set-Content -LiteralPath $SessionPath -Encoding UTF8
        } catch {}
    }.GetNewClosure()
    $timer = New-Object System.Windows.Forms.Timer
    $timer.Interval = 1200
    $timer.Add_Tick($saveSession)
    $timer.Start()
    $form.Add_FormClosing({ & $saveSession; $timer.Stop(); $timer.Dispose() }.GetNewClosure())
    $form.Add_Shown({
        $address.Text = $StartUrl
        if ($StartUrl) { $browser.Navigate($StartUrl) }
    }.GetNewClosure())
    [void]$form.ShowDialog()
    $form.Dispose()
    $browser.Dispose()
}
function Show-SimpleDesktop {
    Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
    Add-Type -AssemblyName System.Drawing -ErrorAction Stop
    [System.Windows.Forms.Application]::EnableVisualStyles()
    $form = New-Object System.Windows.Forms.Form
    $form.Text = "SIMPLE OS - Windows Edition"
    $form.StartPosition = "CenterScreen"
    $form.Size = New-Object System.Drawing.Size(760,520)
    $form.MinimumSize = New-Object System.Drawing.Size(600,420)
    $form.BackColor = [System.Drawing.Color]::FromArgb(12,28,20)
    $heading = New-Object System.Windows.Forms.Label
    $heading.Text = "SIMPLE OS"
    $heading.ForeColor = [System.Drawing.Color]::FromArgb(130,245,170)
    $heading.Font = New-Object System.Drawing.Font("Segoe UI",26,[System.Drawing.FontStyle]::Bold)
    $heading.Location = New-Object System.Drawing.Point(28,22)
    $heading.Size = New-Object System.Drawing.Size(650,48)
    $sub = New-Object System.Windows.Forms.Label
    $sub.Text = "Windows desktop launcher | Simple PowerShell profile"
    $sub.ForeColor = [System.Drawing.Color]::White
    $sub.Location = New-Object System.Drawing.Point(32,76)
    $sub.Size = New-Object System.Drawing.Size(650,28)
    $form.Controls.AddRange(@($heading,$sub))
    $actions = @(
        @{Text="Simple Browser";Command="browser"},
        @{Text="File Explorer";Command="files"},
        @{Text="Notepad";Command="notepad"},
        @{Text="Calculator";Command="calculator"},
        @{Text="System Info";Command="info"},
        @{Text="Commands / Help";Command="help"}
    )
    $y = 125
    foreach ($item in $actions) {
        $button = New-Object System.Windows.Forms.Button
        $button.Text = $item.Text
        $button.Location = New-Object System.Drawing.Point(32,$y)
        $button.Size = New-Object System.Drawing.Size(210,42)
        $button.BackColor = [System.Drawing.Color]::FromArgb(27,68,45)
        $button.ForeColor = [System.Drawing.Color]::White
        $button.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
        $actionName = $item.Command
        $button.Add_Click({
            switch ($actionName) {
                "browser" { simple open browser }
                "files" { Start-Process explorer.exe }
                "notepad" { simple open notepad }
                "calculator" { simple open calculator }
                "info" { simple show my computer info }
                "help" { simple help }
            }
        }.GetNewClosure())
        $form.Controls.Add($button)
        $y += 52
    }
    $note = New-Object System.Windows.Forms.Label
    $note.Text = "This is the Windows desktop equivalent of the Android Simple OS launcher."
    $note.ForeColor = [System.Drawing.Color]::FromArgb(190,220,200)
    $note.Location = New-Object System.Drawing.Point(270,135)
    $note.Size = New-Object System.Drawing.Size(430,70)
    $form.Controls.Add($note)
    [void]$form.ShowDialog()
    $form.Dispose()
}

function simple {
    param(
        [Parameter(ValueFromRemainingArguments=$true)]
        [string[]]$SimpleArgs
    )

    if ($null -eq $global:SimpleServers) {
        $global:SimpleServers = @{}
    }
    $profilePath = $PROFILE
    $repository = "kennymonster454/simple"
    $updateUrl = "https://raw.githubusercontent.com/$repository/main/Microsoft.PowerShell_profile.ps1"

    # SIMPLE .smp script runner (Windows PowerShell 5.1).
    # .spe files continue to the SPE game runner below.
    if ($SimpleArgs.Count -ge 2 -and $SimpleArgs[0].ToLowerInvariant() -eq "run") {
        $scriptPath = ($SimpleArgs[1..($SimpleArgs.Count - 1)] -join " ").Trim().Trim('"')
        $scriptExtension = [IO.Path]::GetExtension($scriptPath).ToLowerInvariant()
        if ($scriptExtension -eq ".smp") {
            if (!(Test-Path -LiteralPath $scriptPath -PathType Leaf)) {
                Write-Host "SMP file not found: $scriptPath"
                return
            }
            try {
                foreach ($scriptLine in [IO.File]::ReadAllLines((Resolve-Path -LiteralPath $scriptPath).Path)) {
                    $trimmedLine = $scriptLine.Trim()
                    if ($trimmedLine -and !$trimmedLine.StartsWith("#")) {
                        Write-Host ("> " + $trimmedLine) -ForegroundColor DarkGray
                        simple $trimmedLine
                    }
                }
            } catch {
                Write-Host "Could not run SMP file: $($_.Exception.Message)"
            }
            return
        }
    }

    # Ask before correcting likely command typos. Paths, filenames, and say-text are left alone.
    $global:SimpleCorrectionDeclined = $false
    if ($SimpleArgs.Count -gt 0 -and $SimpleArgs[0] -notmatch '^(?i)say$') {
        $fixes = @{
            "shwo"="show"; "sho"="show"; "opn"="open"; "opne"="open";
            "flies"="files"; "fiels"="files"; "drivs"="drives";
            "foldrs"="folders"; "folers"="folders"; "progams"="programs";
            "calclator"="calculator"; "calculater"="calculator";
            "notpad"="notepad"; "creat"="create"; "foler"="folder";
            "tim"="time"; "comand"="command"; "comands"="commands";
            "prnit"="print"; "pritn"="print"; "vektor"="vector";
            "udpate"="update"; "updte"="update"; "locahost"="localhost"; "locahostt"="localhost"; "caluclator"="calculator"; "calcualtor"="calculator"; "fliles"="files"; "drvie"="drive"; "foldre"="folder"; "cretae"="create"; "shwoe"="show"; "commad"="command"; "brower"="browser"; "broser"="browser"; "browsr"="browser"; "brwoser"="browser"; "browesr"="browser"; "oen"="open"; "oepn"="open"; "oppen"="open"; "sowh"="show"; "showw"="show"; "flie"="file"; "fiel"="file"; "fieles"="files"; "fiiles"="files"; "foldr"="folder"; "foldres"="folders"; "drve"="drive"; "driev"="drive"; "progam"="program"; "progrmas"="programs"; "prgrams"="programs"; "calcuator"="calculator"; "notepd"="notepad"; "notepaad"="notepad"; "craete"="create"; "ceate"="create"; "commnads"="commands"; "updat"="update"; "updae"="update"; "localhst"="localhost"; "locla host"="localhost"; "tiem"="time"; "tme"="time"; "pirnt"="print"; "vecotr"="vector"; "vecter"="vector"; "htmls"="html"; "htlm"="html"; "htmll"="html"; "calender"="calendar"; "seach"="search"; "serach"="search"; "settngs"="settings"
        }
        $candidateIndexes = @(0)
        if ($SimpleArgs.Count -gt 1 -and $SimpleArgs[0].ToLowerInvariant() -in @("show","open","go","create","find")) { $candidateIndexes += 1 }
        foreach ($index in $candidateIndexes) {
            if ($index -ge $SimpleArgs.Count) { continue }
            $word = $SimpleArgs[$index].ToLowerInvariant()
            if ($fixes.ContainsKey($word)) {
                $suggestion = $fixes[$word]
                $answer = Read-Host ("Did you mean '" + $suggestion + "' instead of '" + $word + "'? (Y/N)")
                if ($answer -match '^(?i)y(es)?$') {
                    $SimpleArgs[$index] = $suggestion
                    Write-Host ("SIMPLE corrected: " + $word + " -> " + $suggestion) -ForegroundColor Yellow
                } else {
                    $global:SimpleCorrectionDeclined = $true
                }
            }
        }
    }

    $english = ($SimpleArgs -join " ").Trim()

    # Online/offline mode is a session setting. Local commands remain usable offline.
    if ($null -eq $global:SimpleOfflineMode) { $global:SimpleOfflineMode = $false }
    if ($english -match '^(?i)offline$') {
        $global:SimpleOfflineMode = $true
        Write-Host "SIMPLE is now OFFLINE." -ForegroundColor Yellow
        Write-Host "Local commands remain available. Updates are disabled until you type: simple online"
        return
    }
    if ($english -match '^(?i)online$') {
        $global:SimpleOfflineMode = $false
        Write-Host "SIMPLE is now ONLINE." -ForegroundColor Green
        Write-Host "All commands are available, including: simple update"
        return
    }

    # SPE: run .smp scripts and .spe games.
    if ($SimpleArgs.Count -ge 2 -and $SimpleArgs[0].ToLowerInvariant() -eq "run") {
        $runPath = ($SimpleArgs[1..($SimpleArgs.Count - 1)] -join " ").Trim().Trim('"')
        if (!(Test-Path -LiteralPath $runPath -PathType Leaf)) { Write-Host "File not found: $runPath"; return }
        $runExtension = [IO.Path]::GetExtension($runPath).ToLowerInvariant()
        try {
            if ($runExtension -eq ".smp") {
                foreach ($scriptLine in [IO.File]::ReadAllLines((Resolve-Path -LiteralPath $runPath).Path)) {
                    $commandLine = $scriptLine.Trim()
                    if ($commandLine -and !$commandLine.StartsWith("#")) { simple $commandLine }
                }
            } elseif ($runExtension -eq ".spe") {
                $game = Get-Content -LiteralPath $runPath -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
                if ($game.format -ne "SPE" -or [string]::IsNullOrWhiteSpace([string]$game.html)) { throw "Invalid SPE file." }
                $folder = Join-Path ([IO.Path]::GetTempPath()) "SIMPLE-SPE"
                if (!(Test-Path -LiteralPath $folder)) { New-Item -ItemType Directory -Path $folder -Force | Out-Null }
                $htmlPath = Join-Path $folder ([IO.Path]::GetFileNameWithoutExtension($runPath) + ".html")
                [IO.File]::WriteAllText($htmlPath,[string]$game.html,(New-Object System.Text.UTF8Encoding($false)))
                Write-Host ("Launching SPE game: " + $game.title)
                Start-Process -FilePath $htmlPath
            } else { Write-Host "SIMPLE runs .smp scripts and .spe games." }
        } catch { Write-Host ("Could not run file: " + $_.Exception.Message) -ForegroundColor Red }
        return
    }

    # SPE game creator: turn a plain-English prompt into a playable game.
    if ($english -match '(?i)^make (?:me )?(?:a )?(?:(2\.5d|2d)\s+)?game(?:\s+where)?\s+(.+)') {
        $requestedMode = $matches[1]
        $description = $matches[2].Trim()
        $mode = "2D"
        if (($requestedMode -and $requestedMode.ToLowerInvariant() -eq "2.5d") -or ($description -match '(?i)2\.5d|3d-looking|almost fully 3d')) { $mode = "2.5D" }
        $title = "SPE Adventure"
        if ($description -match '(?i)cat|kitten') { $title = "Cat Adventure" }
        elseif ($description -match '(?i)robot') { $title = "Robot Adventure" }
        elseif ($description -match '(?i)space|spaceship|planet|astronaut') { $title = "Space Adventure" }
        elseif ($description -match '(?i)haunted|ghost') { $title = "Haunted Adventure" }
        elseif ($description -match '(?i)dinosaur|dino') { $title = "Dinosaur Adventure" }
        elseif ($description -match '(?i)forest|woods') { $title = "Forest Adventure" }
        $titleJson = ConvertTo-Json -InputObject $title -Compress
        $modeJson = ConvertTo-Json -InputObject $mode -Compress
        $html = @'
<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>SPE Game</title>
<style>html,body{margin:0;width:100%;height:100%;overflow:hidden;background:#101827;color:white;font-family:Segoe UI,Arial}canvas{display:block;width:100%;height:100%}#hud{position:fixed;top:14px;left:14px;padding:12px 16px;background:#101827dd;border:1px solid #ffffff55;border-radius:10px}#help{position:fixed;bottom:14px;left:50%;transform:translateX(-50%);padding:9px 14px;background:#101827dd;border-radius:8px}#win{display:none;position:fixed;inset:0;align-items:center;justify-content:center;background:#07101dcc;font-size:36px;font-weight:bold}</style></head>
<body><canvas id="game"></canvas><div id="hud"><b id="title"></b><div id="mode"></div><div id="score">Stars: 0/8</div></div><div id="help">Move: WASD / arrows · Collect 8 stars</div><div id="win">YOU WIN!</div>
<script>
const TITLE=__TITLE__,MODE=__MODE__;document.title=TITLE+" - SPE";document.getElementById("title").textContent=TITLE;document.getElementById("mode").textContent=MODE+" game";
const c=document.getElementById("game"),g=c.getContext("2d");let w=0,h=0,keys={},score=0,won=false;const p={x:100,y:100};let stars=[];
function size(){w=c.width=innerWidth;h=c.height=innerHeight}addEventListener("resize",size);size();
function reset(){score=0;won=false;p.x=w/2;p.y=h/2;stars=[];for(let i=0;i<8;i++)stars.push({x:30+Math.random()*Math.max(1,w-60),y:60+Math.random()*Math.max(1,h-100),got:false})}
addEventListener("keydown",e=>{keys[e.key.toLowerCase()]=true;if(e.key.startsWith("Arrow"))e.preventDefault()});addEventListener("keyup",e=>keys[e.key.toLowerCase()]=false);
function circle(x,y,r,color){g.beginPath();g.arc(x,y,r,0,Math.PI*2);g.fillStyle=color;g.fill()}
function frame(){g.fillStyle=MODE==="2.5D"?"#24434d":"#183b2b";g.fillRect(0,0,w,h);g.strokeStyle="#ffffff18";for(let x=0;x<w;x+=50){g.beginPath();g.moveTo(x,0);g.lineTo(x,h);g.stroke()}for(let y=0;y<h;y+=50){g.beginPath();g.moveTo(0,y);g.lineTo(w,y);g.stroke()}
if(!won){let dx=(keys.d||keys.arrowright?1:0)-(keys.a||keys.arrowleft?1:0),dy=(keys.s||keys.arrowdown?1:0)-(keys.w||keys.arrowup?1:0),m=Math.hypot(dx,dy)||1;p.x=Math.max(12,Math.min(w-12,p.x+dx/m*3));p.y=Math.max(12,Math.min(h-12,p.y+dy/m*3));stars.forEach(s=>{if(!s.got&&Math.hypot(s.x-p.x,s.y-p.y)<20){s.got=true;score++;document.getElementById("score").textContent="Stars: "+score+"/8";if(score===8){won=true;document.getElementById("win").style.display="flex"}}})}
stars.forEach(s=>{if(!s.got)circle(s.x,s.y,8,"#ffe58a")});circle(p.x,p.y+4,14,"#0008");circle(p.x,p.y,12,"#54d9e8");circle(p.x,p.y-3,5,"#e5fbff");requestAnimationFrame(frame)}
reset();requestAnimationFrame(frame);
</script></body></html>
'@
        $html = $html.Replace("__TITLE__", $titleJson).Replace("__MODE__", $modeJson)
        $safeTitle = $title -replace '[\\/:*?"<>|]', ''
        $path = Join-Path (Get-Location).Path ($safeTitle + ".spe")
        $number = 2
        while (Test-Path -LiteralPath $path) { $path = Join-Path (Get-Location).Path ($safeTitle + "-" + $number + ".spe"); $number++ }
        $spe = [ordered]@{format="SPE";formatVersion=1;title=$title;mode=$mode;description=$description;html=$html}
        [IO.File]::WriteAllText($path,(ConvertTo-Json -InputObject $spe -Depth 5),(New-Object System.Text.UTF8Encoding($false)))
        Write-Host "SPE game created!" -ForegroundColor Green
        Write-Host ("Title: " + $title)
        Write-Host ("Mode: " + $mode)
        Write-Host ("File: " + $path)
        Write-Host ('Run it with: simple run "' + $path + '"')
        return
    }

    # Native PowerShell versions of the Android profile features.
    $simpleDataFolder = Join-Path $env:LOCALAPPDATA "Simple"
    $browserSessionPath = Join-Path $simpleDataFolder "browser-session.json"
    if ($english -match '^(?i)(show simple version|simple version)$') {
        $versionText = [IO.File]::ReadAllText($profilePath)
        $versionMatch = [regex]::Match($versionText, '(?m)^#\s*VERSION\s+(.+?)\s*$')
        $version = if ($versionMatch.Success) { $versionMatch.Groups[1].Value.Trim() } else { "unknown" }
        Write-Host "Simple PowerShell $version"
        Write-Host "Profile: $profilePath"
        return
    }
    if ($english -match '^(?i)browser restore (on|off)$') {
        if (!(Test-Path -LiteralPath $simpleDataFolder)) { New-Item -ItemType Directory -Path $simpleDataFolder -Force | Out-Null }
        $enabled = $matches[1].ToLowerInvariant() -eq "on"
        $lastUrl = $null
        if (Test-Path -LiteralPath $browserSessionPath) { try { $lastUrl = (Get-Content -LiteralPath $browserSessionPath -Raw | ConvertFrom-Json).lastUrl } catch {} }
        [ordered]@{ restore = $enabled; lastUrl = $lastUrl; updated = (Get-Date).ToString("o") } | ConvertTo-Json | Set-Content -LiteralPath $browserSessionPath -Encoding UTF8
        Write-Host ("Simple browser restore is " + $(if ($enabled) { "ON" } else { "OFF" }))
        return
    }
    if ($english -match '^(?i)(forget last tab|clear browser session)$') {
        if (Test-Path -LiteralPath $browserSessionPath) { Remove-Item -LiteralPath $browserSessionPath -Force }
        Write-Host "Simple browser session cleared."
        return
    }
    if ($english -match '^(?i)(show browser session status|browser session status)$') {
        if (!(Test-Path -LiteralPath $browserSessionPath)) { Write-Host "No saved browser session."; return }
        try { $session = Get-Content -LiteralPath $browserSessionPath -Raw | ConvertFrom-Json; Write-Host ("Restore: " + $(if ($session.restore) { "ON" } else { "OFF" })); Write-Host ("Last URL: " + $(if ($session.lastUrl) { $session.lastUrl } else { "(none)" })) }
        catch { Write-Host "Saved browser session is unreadable." }
        return
    }
    if ($english -match '^(?i)open browser(?:\s+(.+))?$') {
        $browserTarget = $matches[1]
        if ([string]::IsNullOrWhiteSpace($browserTarget)) { if (Test-Path -LiteralPath $browserSessionPath) { try { $saved = Get-Content -LiteralPath $browserSessionPath -Raw | ConvertFrom-Json; if ($saved.restore) { $browserTarget = [string]$saved.lastUrl } } catch {} } }
        if ([string]::IsNullOrWhiteSpace($browserTarget)) { $browserTarget = "https://www.google.com/" }
        $browserTarget = $browserTarget.Trim().Trim('"')
        if (Test-Path -LiteralPath $browserTarget -PathType Leaf) { $browserTarget = ([Uri](Resolve-Path -LiteralPath $browserTarget).Path).AbsoluteUri }
        elseif ($browserTarget -notmatch '^(?i)https?://') { $browserTarget = "https://www.google.com/search?q=" + [Uri]::EscapeDataString($browserTarget) }
        $uri = $null
        if (![Uri]::TryCreate($browserTarget, [UriKind]::Absolute, [ref]$uri) -or $uri.Scheme -notin @("http","https","file")) { Write-Host "Please provide a valid web address or local HTML file."; return }
        try {
            if (!(Test-Path -LiteralPath $simpleDataFolder)) { New-Item -ItemType Directory -Path $simpleDataFolder -Force | Out-Null }
            $restore = $false
            if (Test-Path -LiteralPath $browserSessionPath) { try { $restore = [bool](Get-Content -LiteralPath $browserSessionPath -Raw | ConvertFrom-Json).restore } catch {} }
            [ordered]@{ restore = $restore; lastUrl = $uri.AbsoluteUri; updated = (Get-Date).ToString("o") } | ConvertTo-Json | Set-Content -LiteralPath $browserSessionPath -Encoding UTF8
            Start-Process $uri.AbsoluteUri
        } catch { Write-Host "Could not open browser: $($_.Exception.Message)" -ForegroundColor Red }
        return
    }
    if ($english -match '(?i)^timeline 100$') { simple update timeline; return }
    if ($english -match '(?i)^Artist Block$') { simple open browser 'Artist Block'; return }
    if ($english -match '(?i)^fried peanut butter banana sandwich$') { simple open browser 'ALF fried peanut butter banana sandwich'; return }
    if ($english -match '(?i)^why are you eating a deep fried peanut butter banana sandwich$') { simple open browser 'Uzi N sandwich question'; return }
    if ($english -match '^(?i)create html page (.+?) with (.+)$') {
        $pageTitle = [System.Net.WebUtility]::HtmlEncode($matches[1].Trim())
        $pageBody = [System.Net.WebUtility]::HtmlEncode($matches[2].Trim())
        $html = "<!doctype html><html><head><meta charset='utf-8'><meta name='viewport' content='width=device-width,initial-scale=1'><title>$pageTitle</title></head><body style='font-family:Segoe UI,Arial;background:#101827;color:#f5f7fb;padding:40px'><main style='max-width:800px;margin:auto;padding:28px;background:#1c293b;border-radius:14px'><h1 style='color:#8ee6b2'>$pageTitle</h1><p>$pageBody</p></main></body></html>"
        $folder = Join-Path $env:USERPROFILE "Documents\Simple Pages"
        New-Item -ItemType Directory -Path $folder -Force | Out-Null
        $fileName = ([System.Net.WebUtility]::HtmlDecode($pageTitle) -replace '[\\/:*?"<>|]', '').Trim()
        if (!$fileName) { $fileName = "Simple Page" }
        $pagePath = Join-Path $folder ($fileName + ".html")
        $number = 2
        while (Test-Path -LiteralPath $pagePath) { $pagePath = Join-Path $folder ($fileName + "-$number.html"); $number++ }
        [IO.File]::WriteAllText($pagePath, $html, (New-Object System.Text.UTF8Encoding($false)))
        Write-Host "HTML page created: $pagePath" -ForegroundColor Green
        simple open browser $pagePath
        return
    }
    if ($english -match '^(?i)(help|show commands)$') {
        Write-Host ''
        Write-Host '================ SIMPLE COMMANDS 3.7.3 ================' -ForegroundColor Cyan
        Write-Host 'BASIC'
        Write-Host 'simple print [text] | simple say [text] | simple clear screen'
        Write-Host 'FILES'
        Write-Host 'simple show my files | simple show my folders | simple show my drives'
        Write-Host 'simple show files in [drive]: | simple show folders in [drive]:'
        Write-Host 'simple find a file called [name] in [drive]:'
        Write-Host 'simple create a folder called [name] in [drive]:'
        Write-Host 'simple open [drive]: | simple go to [drive]:'
        Write-Host 'simple open in simple [text file]'
        Write-Host 'simple make a game where [description]'
        Write-Host 'simple make a 2.5d game where [description]'
        Write-Host 'SYSTEM'
        Write-Host 'simple show running programs | simple show my computer info'
        Write-Host 'simple show wifi status | simple open notepad | simple open calculator'
        Write-Host 'VECTOR AND WINDOWS'
        Write-Host 'simple vector ip [address] | simple open window [HTML file path]'
        Write-Host 'LOCALHOST'
        Write-Host 'simple localhost start [port] | simple localhost stop [port] | simple localhost status [port]'
        Write-Host 'UPDATES'
        Write-Host 'simple offline | simple online | simple update | simple update timeline'
        Write-Host 'simple version | simple open browser [URL or search]'
        Write-Host 'simple browser restore on/off | simple browser session status'
        Write-Host 'simple forget last tab | simple create html page [title] with [text]'
        Write-Host 'SCRIPTS'
        Write-Host 'simple run [path to .smp file]'
        Write-Host '=======================================================' -ForegroundColor Cyan
        return
    }
    if ($english -match '^(?i)(show my drives|show drives)$') {
        Get-PSDrive -PSProvider FileSystem | Select-Object Name,Root,Used,Free | Format-Table -AutoSize
        return
    }
    if ($english -match '^(?i)(show my files|show files)$') {
        Get-ChildItem -LiteralPath (Get-Location).Path -Force -ErrorAction SilentlyContinue | Select-Object Mode,Length,Name | Format-Table -AutoSize
        return
    }
    if ($english -match '^(?i)show files in ([A-Za-z]:)$') {
        $driveRoot = $matches[1] + "\"
        if (Test-Path -LiteralPath $driveRoot -PathType Container) {
            Get-ChildItem -LiteralPath $driveRoot -Force -ErrorAction SilentlyContinue | Select-Object Mode,Length,Name | Format-Table -AutoSize
        } else { Write-Host "Drive unavailable: $driveRoot" }
        return
    }
    if ($english -match '^(?i)show folders in ([A-Za-z]:)$') {
        $driveRoot = $matches[1] + "\"
        if (Test-Path -LiteralPath $driveRoot -PathType Container) {
            Get-ChildItem -LiteralPath $driveRoot -Directory -Force -ErrorAction SilentlyContinue | Select-Object Name,FullName | Format-Table -AutoSize
        } else { Write-Host "Drive unavailable: $driveRoot" }
        return
    }
    if ($english -match '^(?i)(show my folders|show folders)$') {
        Get-ChildItem -LiteralPath (Get-Location).Path -Directory -Force -ErrorAction SilentlyContinue | Select-Object Name,FullName | Format-Table -AutoSize
        return
    }
    if ($english -match '^(?i)(show running programs|show my programs)$') {
        Get-Process | Sort-Object ProcessName | Select-Object ProcessName,Id | Format-Table -AutoSize
        return
    }
    if ($english -match '^(?i)open in simple (.+)$') {
        $textPath = $matches[1].Trim().Trim('"')
        if ([IO.Path]::GetExtension($textPath).ToLowerInvariant() -ne ".txt") {
            Write-Host "SIMPLE viewer opens .txt files only."
        } elseif (!(Test-Path -LiteralPath $textPath -PathType Leaf)) {
            Write-Host "Text file not found: $textPath"
        } else {
            try {
                $resolvedTextPath = (Resolve-Path -LiteralPath $textPath -ErrorAction Stop).Path
                $textContent = [IO.File]::ReadAllText($resolvedTextPath)
                Write-Host ""
                Write-Host ("--- " + [IO.Path]::GetFileName($resolvedTextPath) + " ---")
                if ([string]::IsNullOrEmpty($textContent)) { Write-Host "(This file is empty.)" }
                else { Write-Host $textContent }
                Write-Host ("--- End of file ---")
            } catch { Write-Host "Could not open text file: $($_.Exception.Message)" }
        }
        return
    }
    if ($english -match '^(?i)open ([A-Za-z]:)$') {
        $driveRoot = $matches[1] + "\"
        if (Test-Path -LiteralPath $driveRoot -PathType Container) { Start-Process -FilePath explorer.exe -ArgumentList $driveRoot }
        else { Write-Host "Drive unavailable: $driveRoot" }
        return
    }
    if ($english -match '^(?i)go to ([A-Za-z]:)$') {
        $driveRoot = $matches[1] + "\"
        if (Test-Path -LiteralPath $driveRoot -PathType Container) {
            Set-Location -LiteralPath $driveRoot
            Write-Host ("Current folder: " + (Get-Location).Path)
        } else { Write-Host "Drive unavailable: $driveRoot" }
        return
    }
    if ($english -match '^(?i)create a folder called (.+?)(?: in ([A-Za-z]:))?$') {
        $folderName = $matches[1].Trim().Trim('"')
        $targetRoot = if ($matches[2]) { $matches[2] + "\" } else { (Get-Location).Path }
        if ([string]::IsNullOrWhiteSpace($folderName) -or $folderName -match '[\\/:*?"<>|]') {
            Write-Host "Invalid folder name."
        } elseif (!(Test-Path -LiteralPath $targetRoot -PathType Container)) {
            Write-Host "Location unavailable: $targetRoot"
        } else {
            $targetPath = Join-Path -Path $targetRoot -ChildPath $folderName
            if (Test-Path -LiteralPath $targetPath) { Write-Host "Already exists: $targetPath" }
            else {
                try {
                    New-Item -ItemType Directory -Path $targetPath -ErrorAction Stop | Out-Null
                    Write-Host "Created: $targetPath"
                } catch { Write-Host "Could not create folder: $($_.Exception.Message)" }
            }
        }
        return
    }
    if ($english -match '^(?i)find a file called (.+?) in ([A-Za-z]:)$') {
        $fileName = $matches[1].Trim().Trim('"')
        $searchRoot = $matches[2] + "\"
        if (!(Test-Path -LiteralPath $searchRoot -PathType Container)) { Write-Host "Drive unavailable: $searchRoot" }
        elseif ([string]::IsNullOrWhiteSpace($fileName) -or $fileName -match '[\\/:*?"<>|]') { Write-Host "Invalid file name." }
        else {
            Get-ChildItem -LiteralPath $searchRoot -File -Filter $fileName -Recurse -ErrorAction SilentlyContinue |
                Select-Object -First 100 FullName
        }
        return
    }
    if ($english -match '^(?i)open notepad$') { Start-Process -FilePath notepad.exe; return }
    if ($english -match '^(?i)open calculator$') { Start-Process -FilePath calc.exe; return }
    if ($english -match '^(?i)(what time is it|show the time)$') { Get-Date; return }
    if ($english -match '^(?i)show my computer info$') {
        try { Get-CimInstance Win32_OperatingSystem | Select-Object Caption,Version,OSArchitecture | Format-List } catch { Write-Host "Could not read Windows information." }
        try { Get-CimInstance Win32_Processor | Select-Object Name,NumberOfCores | Format-List } catch { Write-Host "Could not read processor information." }
        return
    }
    if ($english -match '^(?i)show wifi status$') {
        if (Get-Command Get-NetAdapter -ErrorAction SilentlyContinue) {
            Get-NetAdapter | Where-Object { $_.Name -match "Wi-?Fi|Wireless" } | Select-Object Name,Status,LinkSpeed | Format-Table -AutoSize
        } else { netsh wlan show interfaces }
        return
    }
    if ($english -match '^(?i)say (.*)$') { Write-Host $matches[1]; return }
    if ($english -match '^(?i)clear screen$') { Clear-Host; return }
    if (!$SimpleArgs) {
        Write-Host ''
        Write-Host '================ SIMPLE COMMANDS 3.7.3 ================' -ForegroundColor Cyan
        Write-Host 'BASIC'
        Write-Host 'simple print [text] | simple say [text] | simple clear screen'
        Write-Host 'FILES'
        Write-Host 'simple show my files | simple show my folders | simple show my drives'
        Write-Host 'simple show files in [drive]: | simple show folders in [drive]:'
        Write-Host 'simple find a file called [name] in [drive]:'
        Write-Host 'simple create a folder called [name] in [drive]:'
        Write-Host 'simple open [drive]: | simple go to [drive]:'
        Write-Host 'simple open in simple [text file]'
        Write-Host 'SYSTEM'
        Write-Host 'simple show running programs | simple show my computer info'
        Write-Host 'simple show wifi status | simple open notepad | simple open calculator'
        Write-Host 'VECTOR AND WINDOWS'
        Write-Host 'simple vector ip [address] | simple open window [HTML file path]'
        Write-Host 'LOCALHOST'
        Write-Host 'simple localhost start [port] | simple localhost stop [port] | simple localhost status [port]'
        Write-Host 'UPDATES'
        Write-Host 'simple update | simple update timeline | simple offline | simple online'
        Write-Host 'SCRIPTS'
        Write-Host 'simple run [path to .smp file]'
        Write-Host '=======================================================' -ForegroundColor Cyan
        return
    }

    switch ($SimpleArgs[0].ToLower()) {

        "print" {
            if ($SimpleArgs.Count -gt 1) {
                $SimpleArgs[1..($SimpleArgs.Count - 1)] -join " "
            }
        }

        "vector" {
            if ($SimpleArgs.Count -ge 3 -and $SimpleArgs[1] -eq "ip") {
                $global:SimpleVectorIP = $SimpleArgs[2]
                Write-Host "Vector IP: $global:SimpleVectorIP"
            }
            else {
                Write-Host "Usage: simple vector ip <address>"
            }
        }

        "open" {
            if ($SimpleArgs.Count -lt 3 -or $SimpleArgs[1].ToLower() -ne "window") {
                Write-Host "Usage: simple open window <HTML file path or localhost URL>"
                return
            }

            $windowTarget = ($SimpleArgs[2..($SimpleArgs.Count - 1)] -join " ").Trim().Trim('"')
            $navigateTarget = $null
            $targetUri = $null

            if ([Uri]::TryCreate($windowTarget, [UriKind]::Absolute, [ref]$targetUri) -and $targetUri.Scheme -match '^https?$') {
                if ($targetUri.IsLoopback) {
                    $navigateTarget = $targetUri.AbsoluteUri
                } else {
                    Write-Host "SIMPLE windows only open local files or localhost addresses."
                    return
                }
            } else {
                if (!(Test-Path -LiteralPath $windowTarget -PathType Leaf)) {
                    Write-Host "HTML file not found: $windowTarget"
                    return
                }
                $resolvedPath = (Resolve-Path -LiteralPath $windowTarget).Path
                if ([IO.Path]::GetExtension($resolvedPath).ToLower() -notin @(".html", ".htm")) {
                    Write-Host "Please select an .html or .htm file."
                    return
                }
                $navigateTarget = ([Uri]$resolvedPath).AbsoluteUri
            }

            try {
                Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
                Add-Type -AssemblyName System.Drawing -ErrorAction Stop
                [System.Windows.Forms.Application]::EnableVisualStyles()
                $window = New-Object System.Windows.Forms.Form
                $window.Text = "SIMPLE - Localhost"
                $window.StartPosition = "CenterScreen"
                $window.Size = New-Object System.Drawing.Size(1100, 760)
                $window.MinimumSize = New-Object System.Drawing.Size(500, 350)
                $viewer = New-Object System.Windows.Forms.WebBrowser
                $viewer.Dock = [System.Windows.Forms.DockStyle]::Fill
                $viewer.ScriptErrorsSuppressed = $true
                $viewer.IsWebBrowserContextMenuEnabled = $true
                $viewer.WebBrowserShortcutsEnabled = $true
                $window.Controls.Add($viewer)
                # Navigate after the form is shown so the WebBrowser control has a valid window handle.
                $window.Add_Shown({ $viewer.Navigate($navigateTarget) })
                [void]$window.ShowDialog()
                $window.Dispose()
                $viewer.Dispose()
            } catch {
                Write-Host "Could not open the SIMPLE window: $($_.Exception.Message)"
            }
        }

        "update" {
            if ($global:SimpleOfflineMode) {
                Write-Host "SIMPLE is OFFLINE. The update command is unavailable in offline mode." -ForegroundColor Yellow
                Write-Host "Connect to the internet, then type: simple online"
                return
            }
            if ($SimpleArgs.Count -ge 2 -and $SimpleArgs[1].ToLower() -eq "timeline") {
                Write-Host "Loading SIMPLE version timeline..."
                try {
                    $historyUrl = "https://api.github.com/repos/kennymonster454/simple/commits?path=Microsoft.PowerShell_profile.ps1&per_page=100"
                    $history = Invoke-RestMethod -Uri $historyUrl -Headers @{
                        "User-Agent" = "SIMPLE-Updater"
                        "Accept" = "application/vnd.github+json"
                    } -ErrorAction Stop

                    if (!$history -or $history.Count -eq 0) {
                        throw "GitHub returned no version history."
                    }

                    $choices = @()
                    foreach ($entry in $history) {
                        if (!$entry.sha) { continue }
                        $shortSha = ([string]$entry.sha).Substring(0, 7)
                        $message = [string]$entry.commit.message
                        $message = ($message -split "`n", 2)[0]
                        $date = ([DateTime]$entry.commit.author.date).ToLocalTime().ToString("yyyy-MM-dd HH:mm")
                        $choices += [PSCustomObject]@{
                            Sha = [string]$entry.sha
                            ShortSha = $shortSha
                            Message = $message
                            Date = $date
                        }
                    }

                    Write-Host ""
                    Write-Host "SIMPLE VERSION TIMELINE"
                    for ($i = 0; $i -lt $choices.Count; $i++) {
                        Write-Host ("[{0}] {1} | {2} | {3}" -f ($i + 1), $choices[$i].Date, $choices[$i].ShortSha, $choices[$i].Message)
                    }
                    Write-Host "[0] Cancel"
                    $selection = Read-Host "Choose a version"

                    if ($selection -eq "100") {
                        Write-Host ""
                        Write-Host "SIMPLE TIMELINE 100 - THE DATABASE PRANK" -ForegroundColor Green
                        try {
                            Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
                            Add-Type -AssemblyName System.Drawing -ErrorAction Stop
                            [System.Windows.Forms.Application]::EnableVisualStyles()

                            # One contained window; fictional names only, no personal files are scanned.
                            $prank = New-Object System.Windows.Forms.Form
                            $prank.Text = "SIMPLE DATABASE TRANSFER"
                            $prank.StartPosition = "CenterScreen"
                            $prank.Size = New-Object System.Drawing.Size(760, 680)
                            $prank.MinimumSize = New-Object System.Drawing.Size(560, 420)
                            $prank.BackColor = [System.Drawing.Color]::FromArgb(5, 22, 12)
                            $heading = New-Object System.Windows.Forms.Label
                            $heading.Text = "100 FILES DETECTED - SENDING TO SIMPLE DATABASE..."
                            $heading.Location = New-Object System.Drawing.Point(16, 14)
                            $heading.Size = New-Object System.Drawing.Size(710, 34)
                            $heading.Font = New-Object System.Drawing.Font("Consolas", 13, [System.Drawing.FontStyle]::Bold)
                            $heading.ForeColor = [System.Drawing.Color]::Lime
                            $prank.Controls.Add($heading)

                            $list = New-Object System.Windows.Forms.Panel
                            $list.Location = New-Object System.Drawing.Point(16, 58)
                            $list.Size = New-Object System.Drawing.Size(710, 520)
                            $list.Anchor = "Top, Bottom, Left, Right"
                            $list.AutoScroll = $true
                            $list.BackColor = [System.Drawing.Color]::FromArgb(8, 32, 18)
                            $prank.Controls.Add($list)

                            $help = New-Object System.Windows.Forms.Form
                            $help.Text = "SIMPLE"
                            $help.StartPosition = "CenterScreen"
                            $help.Size = New-Object System.Drawing.Size(700, 520)
                            $help.BackColor = [System.Drawing.Color]::Black

                            $helpTitle = New-Object System.Windows.Forms.Label
                            $helpTitle.Text = "UH OH!" + [Environment]::NewLine + "HELP! HELP! HELP!" + [Environment]::NewLine + "SIMPLE IS LOSING CONTROL!"
                            $helpTitle.Location = New-Object System.Drawing.Point(18, 18)
                            $helpTitle.Size = New-Object System.Drawing.Size(650, 115)
                            $helpTitle.Font = New-Object System.Drawing.Font("Consolas", 22, [System.Drawing.FontStyle]::Bold)
                            $helpTitle.ForeColor = [System.Drawing.Color]::Red
                            $help.Controls.Add($helpTitle)

                            $helpText = New-Object System.Windows.Forms.Label
                            $helpText.Text = "JUST KIDDING. THE 100 FILES WERE FAKE." + [Environment]::NewLine + "NO PERSONAL FILES WERE READ OR CHANGED."
                            $helpText.Location = New-Object System.Drawing.Point(22, 155)
                            $helpText.Size = New-Object System.Drawing.Size(630, 100)
                            $helpText.Font = New-Object System.Drawing.Font("Consolas", 13, [System.Drawing.FontStyle]::Bold)
                            $helpText.ForeColor = [System.Drawing.Color]::Lime
                            $help.Controls.Add($helpText)

                            $done = New-Object System.Windows.Forms.Button
                            $done.Text = "OK, YOU GOT ME"
                            $done.Location = New-Object System.Drawing.Point(22, 390)
                            $done.Size = New-Object System.Drawing.Size(180, 42)
                            $done.Add_Click({ $help.Close() })
                            $help.Controls.Add($done)

                            for ($p = 1; $p -le 100; $p++) {
                                $row = New-Object System.Windows.Forms.Panel
                                $row.Location = New-Object System.Drawing.Point(8, (8 + (($p - 1) * 43)))
                                $row.Size = New-Object System.Drawing.Size(665, 38)
                                $row.BackColor = [System.Drawing.Color]::FromArgb(14, 48, 26)
                                $fileLabel = New-Object System.Windows.Forms.Label
                                $fileLabel.Text = ("FILE DETECTED: SIMPLE_FILE_{0:D3}.DAT  |  SENDING..." -f $p)
                                $fileLabel.Location = New-Object System.Drawing.Point(8, 5)
                                $fileLabel.Size = New-Object System.Drawing.Size(535, 28)
                                $fileLabel.Font = New-Object System.Drawing.Font("Consolas", 9, [System.Drawing.FontStyle]::Bold)
                                $fileLabel.ForeColor = [System.Drawing.Color]::Lime
                                $row.Controls.Add($fileLabel)

                                $closeButton = New-Object System.Windows.Forms.Button
                                $closeButton.Text = "X"
                                $closeButton.Location = New-Object System.Drawing.Point(575, 3)
                                $closeButton.Size = New-Object System.Drawing.Size(70, 30)
                                $closeAction = { $prank.Close(); [void]$help.ShowDialog() }.GetNewClosure()
                                $closeButton.Add_Click($closeAction)
                                $row.Controls.Add($closeButton)
                                $list.Controls.Add($row)
                            }

                            $closePrank = New-Object System.Windows.Forms.Button
                            $closePrank.Text = "CLOSE PRANK"
                            $closePrank.Location = New-Object System.Drawing.Point(16, 590)
                            $closePrank.Size = New-Object System.Drawing.Size(150, 38)
                            $closePrank.Anchor = "Bottom, Left"
                            $closePrank.Add_Click({ $prank.Close() })
                            $prank.Controls.Add($closePrank)

                            [void]$prank.ShowDialog()
                            $prank.Dispose()
                            $help.Dispose()
                        }
                        catch {
                            Write-Host "Timeline 100 prank could not open: $($_.Exception.Message)" -ForegroundColor Red
                        }
                        Write-Host "SIMPLE TIMELINE COMPLETE."
                        return
                    }
                    if ($selection -eq "0" -or [string]::IsNullOrWhiteSpace($selection)) {
                        Write-Host "Cancelled."
                        return
                    }

                    $number = 0
                    if (![int]::TryParse($selection, [ref]$number) -or $number -lt 1 -or $number -gt $choices.Count) {
                        throw "That is not a valid timeline number."
                    }

                    $chosen = $choices[$number - 1]
                    $historicalUrl = "https://raw.githubusercontent.com/kennymonster454/simple/$($chosen.Sha)/Microsoft.PowerShell_profile.ps1"
                    $historicalResponse = Invoke-WebRequest -Uri $historicalUrl -UseBasicParsing -ErrorAction Stop
                    $historicalCode = [string]$historicalResponse.Content

                    if ([string]::IsNullOrWhiteSpace($historicalCode) -or
                        $historicalCode -notmatch '(?m)^#\s*VERSION\s+\S+' -or
                        $historicalCode -notmatch '(?im)^function\s+simple\b') {
                        throw "That commit is not a SIMPLE profile."
                    }

                    $tokens = $null
                    $parseErrors = $null
                    [void][System.Management.Automation.Language.Parser]::ParseInput($historicalCode, [ref]$tokens, [ref]$parseErrors)
                    if ($parseErrors.Count -gt 0) {
                        throw "That saved version has a PowerShell syntax error: $($parseErrors[0].Message)"
                    }

                    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
                    $timelineBackup = "$profilePath.timeline-$stamp.backup"
                    $timelineTemp = "$profilePath.timeline-$stamp.tmp"
                    Copy-Item -LiteralPath $profilePath -Destination $timelineBackup -Force -ErrorAction Stop
                    [System.IO.File]::WriteAllText($timelineTemp, $historicalCode, (New-Object System.Text.UTF8Encoding($true)))

                    try {
                        [System.IO.File]::Copy($timelineTemp, $profilePath, $true)
                        . $profilePath
                    }
                    catch {
                        [System.IO.File]::Copy($timelineBackup, $profilePath, $true)
                        throw
                    }
                    finally {
                        Remove-Item -LiteralPath $timelineTemp -Force -ErrorAction SilentlyContinue
                    }

                    Write-Host "Restored SIMPLE version $($chosen.ShortSha)."
                    Write-Host "Backup: $timelineBackup"
                    Write-Host "Use 'simple update' to return to the latest version."
                }
                catch {
                    Write-Host "Timeline failed: $($_.Exception.Message)" -ForegroundColor Red
                }
                return
            }

            $startLocalhost = $false
            $startPort = 0

            if ($SimpleArgs.Count -ge 3 -and $SimpleArgs[1].ToLower() -eq "localhost") {
                if (![int]::TryParse($SimpleArgs[2], [ref]$startPort) -or $startPort -lt 1 -or $startPort -gt 65535) {
                    Write-Host "Usage: simple update localhost <port>"
                    return
                }
                $startLocalhost = $true
            }

            Write-Host "Checking for Simple updates..."

            $tempPath = "$profilePath.simple-update.tmp"
            $updateSucceeded = $false

            try {
                # Fetch the current main-branch file through GitHub's Contents API.
                # This avoids stale raw.githubusercontent.com cache responses.
                $apiUrl = "https://api.github.com/repos/$repository/contents/Microsoft.PowerShell_profile.ps1?ref=main"
                $apiResponse = Invoke-RestMethod -Uri $apiUrl -Headers @{
                    "User-Agent" = "SIMPLE-Updater"
                    "Accept" = "application/vnd.github+json"
                    "Cache-Control" = "no-cache"
                } -ErrorAction Stop

                if (!$apiResponse.content -or $apiResponse.encoding -ne "base64") {
                    throw "GitHub did not return the profile as base64 content."
                }
                $encodedContent = ([string]$apiResponse.content) -replace '\s', ''
                $newCode = [System.Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($encodedContent))
                if ([string]::IsNullOrWhiteSpace($newCode)) {
                    throw "GitHub returned an empty file."
                }

                # Check that the download is actually a SIMPLE profile.
                if ($newCode -notmatch '(?m)^#\s*VERSION\s+\S+' -or $newCode -notmatch '(?im)^function\s+simple\b') {
                    throw "The downloaded file is not a valid SIMPLE profile."
                }

                $onlineMatch = [regex]::Match($newCode, '(?m)^#\s*VERSION\s+(.+?)\s*$')
                $onlineVersion = $onlineMatch.Groups[1].Value.Trim()

                # Parse the entire download before touching the installed profile.
                $tokens = $null
                $parseErrors = $null
                [void][System.Management.Automation.Language.Parser]::ParseInput($newCode, [ref]$tokens, [ref]$parseErrors)
                if ($parseErrors.Count -gt 0) {
                    throw "The GitHub profile has a PowerShell syntax error: $($parseErrors[0].Message)"
                }

                if (!(Test-Path -LiteralPath $profilePath -PathType Leaf)) {
                    throw "The installed PowerShell profile was not found: $profilePath"
                }

                $installedCode = [System.IO.File]::ReadAllText($profilePath)
                $installedMatch = [regex]::Match($installedCode, '(?m)^#\s*VERSION\s+(.+?)\s*$')
                $installedVersion = if ($installedMatch.Success) { $installedMatch.Groups[1].Value.Trim() } else { "unknown" }

                # Compare the complete contents, not just the version label.
                $installedCompare = $installedCode.Replace("`r`n", "`n").TrimEnd()
                $downloadCompare = $newCode.Replace("`r`n", "`n").TrimEnd()

                if ($installedCompare -ceq $downloadCompare) {
                    Write-Host "Simple $installedVersion is already up to date."
                    $updateSucceeded = $true
                }
                else {
                    # Write and verify a temporary copy first.
                    [System.IO.File]::WriteAllText($tempPath, $newCode, (New-Object System.Text.UTF8Encoding($true)))
                    $tempCode = [System.IO.File]::ReadAllText($tempPath)
                    if ($tempCode.Replace("`r`n", "`n").TrimEnd() -cne $downloadCompare) {
                        throw "The temporary update file did not pass verification."
                    }

                    $tempTokens = $null
                    $tempErrors = $null
                    [void][System.Management.Automation.Language.Parser]::ParseInput($tempCode, [ref]$tempTokens, [ref]$tempErrors)
                    if ($tempErrors.Count -gt 0) {
                        throw "The temporary update file failed its syntax check."
                    }

                    # Back up the current profile before installing the verified update.
                    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
                    $updateBackup = "$profilePath.backup-$stamp"
                    Copy-Item -LiteralPath $profilePath -Destination $updateBackup -Force -ErrorAction Stop
                    try {
                        [System.IO.File]::Copy($tempPath, $profilePath, $true)
                        $finalCode = [System.IO.File]::ReadAllText($profilePath)
                        if ($finalCode.Replace("`r`n", "`n").TrimEnd() -cne $downloadCompare) { throw "The installed profile did not match the verified download." }
                    } catch {
                        [System.IO.File]::Copy($updateBackup, $profilePath, $true)
                        throw
                    }
                    Write-Host "Simple updated from $installedVersion to $onlineVersion!"
                    Write-Host "Backup: $updateBackup"
                    $updateSucceeded = $true
                }

                # Reload the profile in this function scope, then promote the new
                # SIMPLE function into global scope so it survives this call.
                . $profilePath
                $reloadedSimple = Get-Item -Path Function:\simple -ErrorAction Stop
                Set-Item -Path Function:\global:simple -Value $reloadedSimple.ScriptBlock -ErrorAction Stop
            }
            catch {
                Write-Host "Update failed: $($_.Exception.Message)" -ForegroundColor Red
                Write-Host "Your previous profile was kept."
            }
            finally {
                Remove-Item -LiteralPath $tempPath -Force -ErrorAction SilentlyContinue
            }

            if ($updateSucceeded -and $startLocalhost) {
                simple localhost start $startPort
            }
        }
        "localhost" {
            if ($SimpleArgs.Count -lt 3) {
                Write-Host "Usage: simple localhost start/stop/status <port>"
                return
            }

            $action = $SimpleArgs[1].ToLower()
            $port = 0
            if (![int]::TryParse($SimpleArgs[2], [ref]$port) -or $port -lt 1 -or $port -gt 65535) {
                Write-Host "Invalid port."
                return
            }

            if ($action -eq "start") {
                Write-Host ""
                Write-Host "Do you want to add an HTML file or keep the default?"
                Write-Host "Type 1 for HTML"
                Write-Host "Type 2 for default"
                $choice = Read-Host "SIMPLE"

                if ($choice -eq "1") {
                    Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
                    $dialog = New-Object System.Windows.Forms.OpenFileDialog
                    $dialog.Filter = "HTML files (*.html;*.htm)|*.html;*.htm"
                    $dialog.Title = "Select HTML file"
                    if ($dialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) {
                        Write-Host "Selection cancelled."
                        return
                    }
                    $localHtmlPath = $dialog.FileName
                }
                elseif ($choice -eq "2") {
                    $localFolder = Join-Path $env:LOCALAPPDATA "Simple\Localhost"
                    New-Item -ItemType Directory -Path $localFolder -Force -ErrorAction Stop | Out-Null
                    $localHtmlPath = Join-Path $localFolder "index.html"
                    $defaultHtml = @'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>SIMPLE</title>
<style>
*{box-sizing:border-box}
body{margin:0;background:#071b12;color:#eaffef;font-family:Segoe UI,Arial,sans-serif;line-height:1.55}
.top{background:linear-gradient(135deg,#087a3d,#16a34a);padding:34px 26px 30px;border-bottom:4px solid #5ee58b}
.wrap{max-width:980px;margin:0 auto;padding:26px 22px}
.brand{font-size:38px;font-weight:800;letter-spacing:2px;margin:0;color:white}
.tag{margin:5px 0 0;color:#d8ffe4;font-size:16px}
h2{color:#86efac;margin:0 0 14px;font-size:22px}
.panel{background:#102b1d;border:1px solid #236b43;border-radius:12px;padding:20px;margin:0 0 20px}
.grid{display:flex;flex-wrap:wrap;gap:12px}
.item{flex:1 1 260px;background:#0a2116;border:1px solid #205b39;border-radius:9px;padding:13px}
code{color:#a7f3c0;background:#153c27;padding:3px 6px;border-radius:5px;font-family:Consolas,monospace}
p{margin:7px 0;color:#d5eadd}
.foot{color:#8db69a;font-size:13px;text-align:center;padding:8px}
</style>
</head>
<body>
<header class="top"><div class="wrap"><h1 class="brand">SIMPLE</h1><p class="tag">Your local SIMPLE command center</p></div></header>
<main class="wrap">
<section class="panel"><h2>Welcome</h2><p>SIMPLE is a small command language created by Kenny. This page is stored and opened directly on your PC.</p><p><strong style="color:#86efac">Local window: running</strong></p></section>
<section class="panel"><h2>Commands</h2><div class="grid">
<div class="item"><code>simple print &lt;text&gt;</code><p>Prints text in PowerShell.</p></div>
<div class="item"><code>simple vector ip &lt;address&gt;</code><p>Stores your Vector's IP address.</p></div>
<div class="item"><code>simple open window &lt;HTML path&gt;</code><p>Opens a local HTML page in a SIMPLE desktop window.</p></div>
<div class="item"><code>simple localhost start &lt;port&gt;</code><p>Opens this local page in a desktop window. No web server or internet is used.</p></div>
<div class="item"><code>simple offline</code><p>Switches SIMPLE to offline mode. Local commands keep working.</p></div>
<div class="item"><code>simple online</code><p>Restores internet-dependent commands such as updates.</p></div>
<div class="item"><code>simple update</code><p>Checks GitHub and updates SIMPLE. Internet required.</p></div>
</div></section>
<section class="panel"><h2>SIMPLE Updates</h2><p>To view the version history, run <code>simple update timeline</code> in PowerShell while online.</p></section>
<div class="foot">SIMPLE &bull; Local desktop interface &bull; Runs directly from your PC</div>
</main>
</body>
</html>
'@
                    [System.IO.File]::WriteAllText($localHtmlPath, $defaultHtml, [System.Text.UTF8Encoding]::new($false))
                }
                else {
                    Write-Host "Invalid choice."
                    return
                }

                if (!(Test-Path -LiteralPath $localHtmlPath -PathType Leaf)) {
                    Write-Host "HTML file not found: $localHtmlPath"
                    return
                }

                Write-Host "Opening SIMPLE's local desktop window..."
                Write-Host "No localhost server is started. No internet is required."
                simple open window $localHtmlPath
            }
            elseif ($action -eq "stop") {
                Write-Host "SIMPLE localhost is a local desktop window, not a server."
                Write-Host "Close the SIMPLE window to finish it."
            }
            elseif ($action -eq "status") {
                Write-Host "SIMPLE localhost uses a local HTML file and desktop window."
                Write-Host "No TCP server or internet connection is used."
            }
            else {
                Write-Host "Unknown localhost command."
            }
        }

        default {
            if (!$global:SimpleCorrectionDeclined) {
                $validCommands = @("print","vector","open","show","go","create","find","say","clear","update","localhost","offline","online","run","help")
                $typed = $SimpleArgs[0].ToLowerInvariant()
                $best = $null
                $bestDistance = 99
                foreach ($candidate in $validCommands) {
                    $previous = 0..$candidate.Length | ForEach-Object { $_ }
                    for ($i = 1; $i -le $typed.Length; $i++) {
                        $current = New-Object int[] ($candidate.Length + 1)
                        $current[0] = $i
                        for ($j = 1; $j -le $candidate.Length; $j++) {
                            $cost = if ($typed[$i - 1] -eq $candidate[$j - 1]) { 0 } else { 1 }
                            $current[$j] = [Math]::Min([Math]::Min($current[$j - 1] + 1, $previous[$j] + 1), $previous[$j - 1] + $cost)
                        }
                        $previous = $current
                    }
                    $distance = $previous[$candidate.Length]
                    if ($distance -lt $bestDistance) { $bestDistance = $distance; $best = $candidate }
                }
                if ($best -and $bestDistance -le 2) {
                    $answer = Read-Host ("Unknown command '" + $typed + "'. Did you mean '" + $best + "'? (Y/N)")
                    if ($answer -match '^(?i)y(es)?$') {
                        $correctedArgs = @($best)
                        if ($SimpleArgs.Count -gt 1) { $correctedArgs += $SimpleArgs[1..($SimpleArgs.Count - 1)] }
                        simple @correctedArgs
                        return
                    }
                }
            }
            Write-Host "Unknown command: $($SimpleArgs[0])"
        }
    }
}
) {
        try { Show-SimpleDesktop } catch { Write-Host "Could not open SIMPLE OS: $($_.Exception.Message)" -ForegroundColor Red }
        return
    }
    if ($english -match '^(?i)mcp (start|stop|status|tools)
    if ($english -match '(?i)^timeline 100$') { simple update timeline; return }
    if ($english -match '(?i)^Artist Block$') { simple open browser 'Artist Block'; return }
    if ($english -match '(?i)^fried peanut butter banana sandwich$') { simple open browser 'ALF fried peanut butter banana sandwich'; return }
    if ($english -match '(?i)^why are you eating a deep fried peanut butter banana sandwich$') { simple open browser 'Uzi N sandwich question'; return }
    if ($english -match '^(?i)create html page (.+?) with (.+)$') {
        $pageTitle = [System.Net.WebUtility]::HtmlEncode($matches[1].Trim())
        $pageBody = [System.Net.WebUtility]::HtmlEncode($matches[2].Trim())
        $html = "<!doctype html><html><head><meta charset='utf-8'><meta name='viewport' content='width=device-width,initial-scale=1'><title>$pageTitle</title></head><body style='font-family:Segoe UI,Arial;background:#101827;color:#f5f7fb;padding:40px'><main style='max-width:800px;margin:auto;padding:28px;background:#1c293b;border-radius:14px'><h1 style='color:#8ee6b2'>$pageTitle</h1><p>$pageBody</p></main></body></html>"
        $folder = Join-Path $env:USERPROFILE "Documents\Simple Pages"
        New-Item -ItemType Directory -Path $folder -Force | Out-Null
        $fileName = ([System.Net.WebUtility]::HtmlDecode($pageTitle) -replace '[\\/:*?"<>|]', '').Trim()
        if (!$fileName) { $fileName = "Simple Page" }
        $pagePath = Join-Path $folder ($fileName + ".html")
        $number = 2
        while (Test-Path -LiteralPath $pagePath) { $pagePath = Join-Path $folder ($fileName + "-$number.html"); $number++ }
        [IO.File]::WriteAllText($pagePath, $html, (New-Object System.Text.UTF8Encoding($false)))
        Write-Host "HTML page created: $pagePath" -ForegroundColor Green
        simple open browser $pagePath
        return
    }
    if ($english -match '^(?i)(help|show commands)$') {
        Write-Host ''
        Write-Host '================ SIMPLE COMMANDS 3.7.3 ================' -ForegroundColor Cyan
        Write-Host 'BASIC'
        Write-Host 'simple print [text] | simple say [text] | simple clear screen'
        Write-Host 'FILES'
        Write-Host 'simple show my files | simple show my folders | simple show my drives'
        Write-Host 'simple show files in [drive]: | simple show folders in [drive]:'
        Write-Host 'simple find a file called [name] in [drive]:'
        Write-Host 'simple create a folder called [name] in [drive]:'
        Write-Host 'simple open [drive]: | simple go to [drive]:'
        Write-Host 'simple open in simple [text file]'
        Write-Host 'simple make a game where [description]'
        Write-Host 'simple make a 2.5d game where [description]'
        Write-Host 'SYSTEM'
        Write-Host 'simple show running programs | simple show my computer info'
        Write-Host 'simple show wifi status | simple open notepad | simple open calculator'
        Write-Host 'VECTOR AND WINDOWS'
        Write-Host 'simple vector ip [address] | simple open window [HTML file path]'
        Write-Host 'LOCALHOST'
        Write-Host 'simple localhost start [port] | simple localhost stop [port] | simple localhost status [port]'
        Write-Host 'UPDATES'
        Write-Host 'simple offline | simple online | simple update | simple update timeline'
        Write-Host 'simple version | simple open browser [URL or search]'
        Write-Host 'simple browser restore on/off | simple browser session status'
        Write-Host 'simple forget last tab | simple create html page [title] with [text]'
        Write-Host 'SCRIPTS'
        Write-Host 'simple run [path to .smp file]'
        Write-Host '=======================================================' -ForegroundColor Cyan
        return
    }
    if ($english -match '^(?i)(show my drives|show drives)$') {
        Get-PSDrive -PSProvider FileSystem | Select-Object Name,Root,Used,Free | Format-Table -AutoSize
        return
    }
    if ($english -match '^(?i)(show my files|show files)$') {
        Get-ChildItem -LiteralPath (Get-Location).Path -Force -ErrorAction SilentlyContinue | Select-Object Mode,Length,Name | Format-Table -AutoSize
        return
    }
    if ($english -match '^(?i)show files in ([A-Za-z]:)$') {
        $driveRoot = $matches[1] + "\"
        if (Test-Path -LiteralPath $driveRoot -PathType Container) {
            Get-ChildItem -LiteralPath $driveRoot -Force -ErrorAction SilentlyContinue | Select-Object Mode,Length,Name | Format-Table -AutoSize
        } else { Write-Host "Drive unavailable: $driveRoot" }
        return
    }
    if ($english -match '^(?i)show folders in ([A-Za-z]:)$') {
        $driveRoot = $matches[1] + "\"
        if (Test-Path -LiteralPath $driveRoot -PathType Container) {
            Get-ChildItem -LiteralPath $driveRoot -Directory -Force -ErrorAction SilentlyContinue | Select-Object Name,FullName | Format-Table -AutoSize
        } else { Write-Host "Drive unavailable: $driveRoot" }
        return
    }
    if ($english -match '^(?i)(show my folders|show folders)$') {
        Get-ChildItem -LiteralPath (Get-Location).Path -Directory -Force -ErrorAction SilentlyContinue | Select-Object Name,FullName | Format-Table -AutoSize
        return
    }
    if ($english -match '^(?i)(show running programs|show my programs)$') {
        Get-Process | Sort-Object ProcessName | Select-Object ProcessName,Id | Format-Table -AutoSize
        return
    }
    if ($english -match '^(?i)open in simple (.+)$') {
        $textPath = $matches[1].Trim().Trim('"')
        if ([IO.Path]::GetExtension($textPath).ToLowerInvariant() -ne ".txt") {
            Write-Host "SIMPLE viewer opens .txt files only."
        } elseif (!(Test-Path -LiteralPath $textPath -PathType Leaf)) {
            Write-Host "Text file not found: $textPath"
        } else {
            try {
                $resolvedTextPath = (Resolve-Path -LiteralPath $textPath -ErrorAction Stop).Path
                $textContent = [IO.File]::ReadAllText($resolvedTextPath)
                Write-Host ""
                Write-Host ("--- " + [IO.Path]::GetFileName($resolvedTextPath) + " ---")
                if ([string]::IsNullOrEmpty($textContent)) { Write-Host "(This file is empty.)" }
                else { Write-Host $textContent }
                Write-Host ("--- End of file ---")
            } catch { Write-Host "Could not open text file: $($_.Exception.Message)" }
        }
        return
    }
    if ($english -match '^(?i)open ([A-Za-z]:)$') {
        $driveRoot = $matches[1] + "\"
        if (Test-Path -LiteralPath $driveRoot -PathType Container) { Start-Process -FilePath explorer.exe -ArgumentList $driveRoot }
        else { Write-Host "Drive unavailable: $driveRoot" }
        return
    }
    if ($english -match '^(?i)go to ([A-Za-z]:)$') {
        $driveRoot = $matches[1] + "\"
        if (Test-Path -LiteralPath $driveRoot -PathType Container) {
            Set-Location -LiteralPath $driveRoot
            Write-Host ("Current folder: " + (Get-Location).Path)
        } else { Write-Host "Drive unavailable: $driveRoot" }
        return
    }
    if ($english -match '^(?i)create a folder called (.+?)(?: in ([A-Za-z]:))?$') {
        $folderName = $matches[1].Trim().Trim('"')
        $targetRoot = if ($matches[2]) { $matches[2] + "\" } else { (Get-Location).Path }
        if ([string]::IsNullOrWhiteSpace($folderName) -or $folderName -match '[\\/:*?"<>|]') {
            Write-Host "Invalid folder name."
        } elseif (!(Test-Path -LiteralPath $targetRoot -PathType Container)) {
            Write-Host "Location unavailable: $targetRoot"
        } else {
            $targetPath = Join-Path -Path $targetRoot -ChildPath $folderName
            if (Test-Path -LiteralPath $targetPath) { Write-Host "Already exists: $targetPath" }
            else {
                try {
                    New-Item -ItemType Directory -Path $targetPath -ErrorAction Stop | Out-Null
                    Write-Host "Created: $targetPath"
                } catch { Write-Host "Could not create folder: $($_.Exception.Message)" }
            }
        }
        return
    }
    if ($english -match '^(?i)find a file called (.+?) in ([A-Za-z]:)$') {
        $fileName = $matches[1].Trim().Trim('"')
        $searchRoot = $matches[2] + "\"
        if (!(Test-Path -LiteralPath $searchRoot -PathType Container)) { Write-Host "Drive unavailable: $searchRoot" }
        elseif ([string]::IsNullOrWhiteSpace($fileName) -or $fileName -match '[\\/:*?"<>|]') { Write-Host "Invalid file name." }
        else {
            Get-ChildItem -LiteralPath $searchRoot -File -Filter $fileName -Recurse -ErrorAction SilentlyContinue |
                Select-Object -First 100 FullName
        }
        return
    }
    if ($english -match '^(?i)open notepad$') { Start-Process -FilePath notepad.exe; return }
    if ($english -match '^(?i)open calculator$') { Start-Process -FilePath calc.exe; return }
    if ($english -match '^(?i)(what time is it|show the time)$') { Get-Date; return }
    if ($english -match '^(?i)show my computer info$') {
        try { Get-CimInstance Win32_OperatingSystem | Select-Object Caption,Version,OSArchitecture | Format-List } catch { Write-Host "Could not read Windows information." }
        try { Get-CimInstance Win32_Processor | Select-Object Name,NumberOfCores | Format-List } catch { Write-Host "Could not read processor information." }
        return
    }
    if ($english -match '^(?i)show wifi status$') {
        if (Get-Command Get-NetAdapter -ErrorAction SilentlyContinue) {
            Get-NetAdapter | Where-Object { $_.Name -match "Wi-?Fi|Wireless" } | Select-Object Name,Status,LinkSpeed | Format-Table -AutoSize
        } else { netsh wlan show interfaces }
        return
    }
    if ($english -match '^(?i)say (.*)$') { Write-Host $matches[1]; return }
    if ($english -match '^(?i)clear screen$') { Clear-Host; return }
    if (!$SimpleArgs) {
        Write-Host ''
        Write-Host '================ SIMPLE COMMANDS 3.7.3 ================' -ForegroundColor Cyan
        Write-Host 'BASIC'
        Write-Host 'simple print [text] | simple say [text] | simple clear screen'
        Write-Host 'FILES'
        Write-Host 'simple show my files | simple show my folders | simple show my drives'
        Write-Host 'simple show files in [drive]: | simple show folders in [drive]:'
        Write-Host 'simple find a file called [name] in [drive]:'
        Write-Host 'simple create a folder called [name] in [drive]:'
        Write-Host 'simple open [drive]: | simple go to [drive]:'
        Write-Host 'simple open in simple [text file]'
        Write-Host 'SYSTEM'
        Write-Host 'simple show running programs | simple show my computer info'
        Write-Host 'simple show wifi status | simple open notepad | simple open calculator'
        Write-Host 'VECTOR AND WINDOWS'
        Write-Host 'simple vector ip [address] | simple open window [HTML file path]'
        Write-Host 'LOCALHOST'
        Write-Host 'simple localhost start [port] | simple localhost stop [port] | simple localhost status [port]'
        Write-Host 'UPDATES'
        Write-Host 'simple update | simple update timeline | simple offline | simple online'
        Write-Host 'SCRIPTS'
        Write-Host 'simple run [path to .smp file]'
        Write-Host '=======================================================' -ForegroundColor Cyan
        return
    }

    switch ($SimpleArgs[0].ToLower()) {

        "print" {
            if ($SimpleArgs.Count -gt 1) {
                $SimpleArgs[1..($SimpleArgs.Count - 1)] -join " "
            }
        }

        "vector" {
            if ($SimpleArgs.Count -ge 3 -and $SimpleArgs[1] -eq "ip") {
                $global:SimpleVectorIP = $SimpleArgs[2]
                Write-Host "Vector IP: $global:SimpleVectorIP"
            }
            else {
                Write-Host "Usage: simple vector ip <address>"
            }
        }

        "open" {
            if ($SimpleArgs.Count -lt 3 -or $SimpleArgs[1].ToLower() -ne "window") {
                Write-Host "Usage: simple open window <HTML file path or localhost URL>"
                return
            }

            $windowTarget = ($SimpleArgs[2..($SimpleArgs.Count - 1)] -join " ").Trim().Trim('"')
            $navigateTarget = $null
            $targetUri = $null

            if ([Uri]::TryCreate($windowTarget, [UriKind]::Absolute, [ref]$targetUri) -and $targetUri.Scheme -match '^https?$') {
                if ($targetUri.IsLoopback) {
                    $navigateTarget = $targetUri.AbsoluteUri
                } else {
                    Write-Host "SIMPLE windows only open local files or localhost addresses."
                    return
                }
            } else {
                if (!(Test-Path -LiteralPath $windowTarget -PathType Leaf)) {
                    Write-Host "HTML file not found: $windowTarget"
                    return
                }
                $resolvedPath = (Resolve-Path -LiteralPath $windowTarget).Path
                if ([IO.Path]::GetExtension($resolvedPath).ToLower() -notin @(".html", ".htm")) {
                    Write-Host "Please select an .html or .htm file."
                    return
                }
                $navigateTarget = ([Uri]$resolvedPath).AbsoluteUri
            }

            try {
                Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
                Add-Type -AssemblyName System.Drawing -ErrorAction Stop
                [System.Windows.Forms.Application]::EnableVisualStyles()
                $window = New-Object System.Windows.Forms.Form
                $window.Text = "SIMPLE - Localhost"
                $window.StartPosition = "CenterScreen"
                $window.Size = New-Object System.Drawing.Size(1100, 760)
                $window.MinimumSize = New-Object System.Drawing.Size(500, 350)
                $viewer = New-Object System.Windows.Forms.WebBrowser
                $viewer.Dock = [System.Windows.Forms.DockStyle]::Fill
                $viewer.ScriptErrorsSuppressed = $true
                $viewer.IsWebBrowserContextMenuEnabled = $true
                $viewer.WebBrowserShortcutsEnabled = $true
                $window.Controls.Add($viewer)
                # Navigate after the form is shown so the WebBrowser control has a valid window handle.
                $window.Add_Shown({ $viewer.Navigate($navigateTarget) })
                [void]$window.ShowDialog()
                $window.Dispose()
                $viewer.Dispose()
            } catch {
                Write-Host "Could not open the SIMPLE window: $($_.Exception.Message)"
            }
        }

        "update" {
            if ($global:SimpleOfflineMode) {
                Write-Host "SIMPLE is OFFLINE. The update command is unavailable in offline mode." -ForegroundColor Yellow
                Write-Host "Connect to the internet, then type: simple online"
                return
            }
            if ($SimpleArgs.Count -ge 2 -and $SimpleArgs[1].ToLower() -eq "timeline") {
                Write-Host "Loading SIMPLE version timeline..."
                try {
                    $historyUrl = "https://api.github.com/repos/kennymonster454/simple/commits?path=Microsoft.PowerShell_profile.ps1&per_page=100"
                    $history = Invoke-RestMethod -Uri $historyUrl -Headers @{
                        "User-Agent" = "SIMPLE-Updater"
                        "Accept" = "application/vnd.github+json"
                    } -ErrorAction Stop

                    if (!$history -or $history.Count -eq 0) {
                        throw "GitHub returned no version history."
                    }

                    $choices = @()
                    foreach ($entry in $history) {
                        if (!$entry.sha) { continue }
                        $shortSha = ([string]$entry.sha).Substring(0, 7)
                        $message = [string]$entry.commit.message
                        $message = ($message -split "`n", 2)[0]
                        $date = ([DateTime]$entry.commit.author.date).ToLocalTime().ToString("yyyy-MM-dd HH:mm")
                        $choices += [PSCustomObject]@{
                            Sha = [string]$entry.sha
                            ShortSha = $shortSha
                            Message = $message
                            Date = $date
                        }
                    }

                    Write-Host ""
                    Write-Host "SIMPLE VERSION TIMELINE"
                    for ($i = 0; $i -lt $choices.Count; $i++) {
                        Write-Host ("[{0}] {1} | {2} | {3}" -f ($i + 1), $choices[$i].Date, $choices[$i].ShortSha, $choices[$i].Message)
                    }
                    Write-Host "[0] Cancel"
                    $selection = Read-Host "Choose a version"

                    if ($selection -eq "100") {
                        Write-Host ""
                        Write-Host "SIMPLE TIMELINE 100 - THE DATABASE PRANK" -ForegroundColor Green
                        try {
                            Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
                            Add-Type -AssemblyName System.Drawing -ErrorAction Stop
                            [System.Windows.Forms.Application]::EnableVisualStyles()

                            # One contained window; fictional names only, no personal files are scanned.
                            $prank = New-Object System.Windows.Forms.Form
                            $prank.Text = "SIMPLE DATABASE TRANSFER"
                            $prank.StartPosition = "CenterScreen"
                            $prank.Size = New-Object System.Drawing.Size(760, 680)
                            $prank.MinimumSize = New-Object System.Drawing.Size(560, 420)
                            $prank.BackColor = [System.Drawing.Color]::FromArgb(5, 22, 12)
                            $heading = New-Object System.Windows.Forms.Label
                            $heading.Text = "100 FILES DETECTED - SENDING TO SIMPLE DATABASE..."
                            $heading.Location = New-Object System.Drawing.Point(16, 14)
                            $heading.Size = New-Object System.Drawing.Size(710, 34)
                            $heading.Font = New-Object System.Drawing.Font("Consolas", 13, [System.Drawing.FontStyle]::Bold)
                            $heading.ForeColor = [System.Drawing.Color]::Lime
                            $prank.Controls.Add($heading)

                            $list = New-Object System.Windows.Forms.Panel
                            $list.Location = New-Object System.Drawing.Point(16, 58)
                            $list.Size = New-Object System.Drawing.Size(710, 520)
                            $list.Anchor = "Top, Bottom, Left, Right"
                            $list.AutoScroll = $true
                            $list.BackColor = [System.Drawing.Color]::FromArgb(8, 32, 18)
                            $prank.Controls.Add($list)

                            $help = New-Object System.Windows.Forms.Form
                            $help.Text = "SIMPLE"
                            $help.StartPosition = "CenterScreen"
                            $help.Size = New-Object System.Drawing.Size(700, 520)
                            $help.BackColor = [System.Drawing.Color]::Black

                            $helpTitle = New-Object System.Windows.Forms.Label
                            $helpTitle.Text = "UH OH!" + [Environment]::NewLine + "HELP! HELP! HELP!" + [Environment]::NewLine + "SIMPLE IS LOSING CONTROL!"
                            $helpTitle.Location = New-Object System.Drawing.Point(18, 18)
                            $helpTitle.Size = New-Object System.Drawing.Size(650, 115)
                            $helpTitle.Font = New-Object System.Drawing.Font("Consolas", 22, [System.Drawing.FontStyle]::Bold)
                            $helpTitle.ForeColor = [System.Drawing.Color]::Red
                            $help.Controls.Add($helpTitle)

                            $helpText = New-Object System.Windows.Forms.Label
                            $helpText.Text = "JUST KIDDING. THE 100 FILES WERE FAKE." + [Environment]::NewLine + "NO PERSONAL FILES WERE READ OR CHANGED."
                            $helpText.Location = New-Object System.Drawing.Point(22, 155)
                            $helpText.Size = New-Object System.Drawing.Size(630, 100)
                            $helpText.Font = New-Object System.Drawing.Font("Consolas", 13, [System.Drawing.FontStyle]::Bold)
                            $helpText.ForeColor = [System.Drawing.Color]::Lime
                            $help.Controls.Add($helpText)

                            $done = New-Object System.Windows.Forms.Button
                            $done.Text = "OK, YOU GOT ME"
                            $done.Location = New-Object System.Drawing.Point(22, 390)
                            $done.Size = New-Object System.Drawing.Size(180, 42)
                            $done.Add_Click({ $help.Close() })
                            $help.Controls.Add($done)

                            for ($p = 1; $p -le 100; $p++) {
                                $row = New-Object System.Windows.Forms.Panel
                                $row.Location = New-Object System.Drawing.Point(8, (8 + (($p - 1) * 43)))
                                $row.Size = New-Object System.Drawing.Size(665, 38)
                                $row.BackColor = [System.Drawing.Color]::FromArgb(14, 48, 26)
                                $fileLabel = New-Object System.Windows.Forms.Label
                                $fileLabel.Text = ("FILE DETECTED: SIMPLE_FILE_{0:D3}.DAT  |  SENDING..." -f $p)
                                $fileLabel.Location = New-Object System.Drawing.Point(8, 5)
                                $fileLabel.Size = New-Object System.Drawing.Size(535, 28)
                                $fileLabel.Font = New-Object System.Drawing.Font("Consolas", 9, [System.Drawing.FontStyle]::Bold)
                                $fileLabel.ForeColor = [System.Drawing.Color]::Lime
                                $row.Controls.Add($fileLabel)

                                $closeButton = New-Object System.Windows.Forms.Button
                                $closeButton.Text = "X"
                                $closeButton.Location = New-Object System.Drawing.Point(575, 3)
                                $closeButton.Size = New-Object System.Drawing.Size(70, 30)
                                $closeAction = { $prank.Close(); [void]$help.ShowDialog() }.GetNewClosure()
                                $closeButton.Add_Click($closeAction)
                                $row.Controls.Add($closeButton)
                                $list.Controls.Add($row)
                            }

                            $closePrank = New-Object System.Windows.Forms.Button
                            $closePrank.Text = "CLOSE PRANK"
                            $closePrank.Location = New-Object System.Drawing.Point(16, 590)
                            $closePrank.Size = New-Object System.Drawing.Size(150, 38)
                            $closePrank.Anchor = "Bottom, Left"
                            $closePrank.Add_Click({ $prank.Close() })
                            $prank.Controls.Add($closePrank)

                            [void]$prank.ShowDialog()
                            $prank.Dispose()
                            $help.Dispose()
                        }
                        catch {
                            Write-Host "Timeline 100 prank could not open: $($_.Exception.Message)" -ForegroundColor Red
                        }
                        Write-Host "SIMPLE TIMELINE COMPLETE."
                        return
                    }
                    if ($selection -eq "0" -or [string]::IsNullOrWhiteSpace($selection)) {
                        Write-Host "Cancelled."
                        return
                    }

                    $number = 0
                    if (![int]::TryParse($selection, [ref]$number) -or $number -lt 1 -or $number -gt $choices.Count) {
                        throw "That is not a valid timeline number."
                    }

                    $chosen = $choices[$number - 1]
                    $historicalUrl = "https://raw.githubusercontent.com/kennymonster454/simple/$($chosen.Sha)/Microsoft.PowerShell_profile.ps1"
                    $historicalResponse = Invoke-WebRequest -Uri $historicalUrl -UseBasicParsing -ErrorAction Stop
                    $historicalCode = [string]$historicalResponse.Content

                    if ([string]::IsNullOrWhiteSpace($historicalCode) -or
                        $historicalCode -notmatch '(?m)^#\s*VERSION\s+\S+' -or
                        $historicalCode -notmatch '(?im)^function\s+simple\b') {
                        throw "That commit is not a SIMPLE profile."
                    }

                    $tokens = $null
                    $parseErrors = $null
                    [void][System.Management.Automation.Language.Parser]::ParseInput($historicalCode, [ref]$tokens, [ref]$parseErrors)
                    if ($parseErrors.Count -gt 0) {
                        throw "That saved version has a PowerShell syntax error: $($parseErrors[0].Message)"
                    }

                    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
                    $timelineBackup = "$profilePath.timeline-$stamp.backup"
                    $timelineTemp = "$profilePath.timeline-$stamp.tmp"
                    Copy-Item -LiteralPath $profilePath -Destination $timelineBackup -Force -ErrorAction Stop
                    [System.IO.File]::WriteAllText($timelineTemp, $historicalCode, (New-Object System.Text.UTF8Encoding($true)))

                    try {
                        [System.IO.File]::Copy($timelineTemp, $profilePath, $true)
                        . $profilePath
                    }
                    catch {
                        [System.IO.File]::Copy($timelineBackup, $profilePath, $true)
                        throw
                    }
                    finally {
                        Remove-Item -LiteralPath $timelineTemp -Force -ErrorAction SilentlyContinue
                    }

                    Write-Host "Restored SIMPLE version $($chosen.ShortSha)."
                    Write-Host "Backup: $timelineBackup"
                    Write-Host "Use 'simple update' to return to the latest version."
                }
                catch {
                    Write-Host "Timeline failed: $($_.Exception.Message)" -ForegroundColor Red
                }
                return
            }

            $startLocalhost = $false
            $startPort = 0

            if ($SimpleArgs.Count -ge 3 -and $SimpleArgs[1].ToLower() -eq "localhost") {
                if (![int]::TryParse($SimpleArgs[2], [ref]$startPort) -or $startPort -lt 1 -or $startPort -gt 65535) {
                    Write-Host "Usage: simple update localhost <port>"
                    return
                }
                $startLocalhost = $true
            }

            Write-Host "Checking for Simple updates..."

            $tempPath = "$profilePath.simple-update.tmp"
            $updateSucceeded = $false

            try {
                # Fetch the current main-branch file through GitHub's Contents API.
                # This avoids stale raw.githubusercontent.com cache responses.
                $apiUrl = "https://api.github.com/repos/$repository/contents/Microsoft.PowerShell_profile.ps1?ref=main"
                $apiResponse = Invoke-RestMethod -Uri $apiUrl -Headers @{
                    "User-Agent" = "SIMPLE-Updater"
                    "Accept" = "application/vnd.github+json"
                    "Cache-Control" = "no-cache"
                } -ErrorAction Stop

                if (!$apiResponse.content -or $apiResponse.encoding -ne "base64") {
                    throw "GitHub did not return the profile as base64 content."
                }
                $encodedContent = ([string]$apiResponse.content) -replace '\s', ''
                $newCode = [System.Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($encodedContent))
                if ([string]::IsNullOrWhiteSpace($newCode)) {
                    throw "GitHub returned an empty file."
                }

                # Check that the download is actually a SIMPLE profile.
                if ($newCode -notmatch '(?m)^#\s*VERSION\s+\S+' -or $newCode -notmatch '(?im)^function\s+simple\b') {
                    throw "The downloaded file is not a valid SIMPLE profile."
                }

                $onlineMatch = [regex]::Match($newCode, '(?m)^#\s*VERSION\s+(.+?)\s*$')
                $onlineVersion = $onlineMatch.Groups[1].Value.Trim()

                # Parse the entire download before touching the installed profile.
                $tokens = $null
                $parseErrors = $null
                [void][System.Management.Automation.Language.Parser]::ParseInput($newCode, [ref]$tokens, [ref]$parseErrors)
                if ($parseErrors.Count -gt 0) {
                    throw "The GitHub profile has a PowerShell syntax error: $($parseErrors[0].Message)"
                }

                if (!(Test-Path -LiteralPath $profilePath -PathType Leaf)) {
                    throw "The installed PowerShell profile was not found: $profilePath"
                }

                $installedCode = [System.IO.File]::ReadAllText($profilePath)
                $installedMatch = [regex]::Match($installedCode, '(?m)^#\s*VERSION\s+(.+?)\s*$')
                $installedVersion = if ($installedMatch.Success) { $installedMatch.Groups[1].Value.Trim() } else { "unknown" }

                # Compare the complete contents, not just the version label.
                $installedCompare = $installedCode.Replace("`r`n", "`n").TrimEnd()
                $downloadCompare = $newCode.Replace("`r`n", "`n").TrimEnd()

                if ($installedCompare -ceq $downloadCompare) {
                    Write-Host "Simple $installedVersion is already up to date."
                    $updateSucceeded = $true
                }
                else {
                    # Write and verify a temporary copy first.
                    [System.IO.File]::WriteAllText($tempPath, $newCode, (New-Object System.Text.UTF8Encoding($true)))
                    $tempCode = [System.IO.File]::ReadAllText($tempPath)
                    if ($tempCode.Replace("`r`n", "`n").TrimEnd() -cne $downloadCompare) {
                        throw "The temporary update file did not pass verification."
                    }

                    $tempTokens = $null
                    $tempErrors = $null
                    [void][System.Management.Automation.Language.Parser]::ParseInput($tempCode, [ref]$tempTokens, [ref]$tempErrors)
                    if ($tempErrors.Count -gt 0) {
                        throw "The temporary update file failed its syntax check."
                    }

                    # Back up the current profile before installing the verified update.
                    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
                    $updateBackup = "$profilePath.backup-$stamp"
                    Copy-Item -LiteralPath $profilePath -Destination $updateBackup -Force -ErrorAction Stop
                    try {
                        [System.IO.File]::Copy($tempPath, $profilePath, $true)
                        $finalCode = [System.IO.File]::ReadAllText($profilePath)
                        if ($finalCode.Replace("`r`n", "`n").TrimEnd() -cne $downloadCompare) { throw "The installed profile did not match the verified download." }
                    } catch {
                        [System.IO.File]::Copy($updateBackup, $profilePath, $true)
                        throw
                    }
                    Write-Host "Simple updated from $installedVersion to $onlineVersion!"
                    Write-Host "Backup: $updateBackup"
                    $updateSucceeded = $true
                }

                # Reload the profile in this function scope, then promote the new
                # SIMPLE function into global scope so it survives this call.
                . $profilePath
                $reloadedSimple = Get-Item -Path Function:\simple -ErrorAction Stop
                Set-Item -Path Function:\global:simple -Value $reloadedSimple.ScriptBlock -ErrorAction Stop
            }
            catch {
                Write-Host "Update failed: $($_.Exception.Message)" -ForegroundColor Red
                Write-Host "Your previous profile was kept."
            }
            finally {
                Remove-Item -LiteralPath $tempPath -Force -ErrorAction SilentlyContinue
            }

            if ($updateSucceeded -and $startLocalhost) {
                simple localhost start $startPort
            }
        }
        "localhost" {
            if ($SimpleArgs.Count -lt 3) {
                Write-Host "Usage: simple localhost start/stop/status <port>"
                return
            }

            $action = $SimpleArgs[1].ToLower()
            $port = 0
            if (![int]::TryParse($SimpleArgs[2], [ref]$port) -or $port -lt 1 -or $port -gt 65535) {
                Write-Host "Invalid port."
                return
            }

            if ($action -eq "start") {
                Write-Host ""
                Write-Host "Do you want to add an HTML file or keep the default?"
                Write-Host "Type 1 for HTML"
                Write-Host "Type 2 for default"
                $choice = Read-Host "SIMPLE"

                if ($choice -eq "1") {
                    Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
                    $dialog = New-Object System.Windows.Forms.OpenFileDialog
                    $dialog.Filter = "HTML files (*.html;*.htm)|*.html;*.htm"
                    $dialog.Title = "Select HTML file"
                    if ($dialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) {
                        Write-Host "Selection cancelled."
                        return
                    }
                    $localHtmlPath = $dialog.FileName
                }
                elseif ($choice -eq "2") {
                    $localFolder = Join-Path $env:LOCALAPPDATA "Simple\Localhost"
                    New-Item -ItemType Directory -Path $localFolder -Force -ErrorAction Stop | Out-Null
                    $localHtmlPath = Join-Path $localFolder "index.html"
                    $defaultHtml = @'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>SIMPLE</title>
<style>
*{box-sizing:border-box}
body{margin:0;background:#071b12;color:#eaffef;font-family:Segoe UI,Arial,sans-serif;line-height:1.55}
.top{background:linear-gradient(135deg,#087a3d,#16a34a);padding:34px 26px 30px;border-bottom:4px solid #5ee58b}
.wrap{max-width:980px;margin:0 auto;padding:26px 22px}
.brand{font-size:38px;font-weight:800;letter-spacing:2px;margin:0;color:white}
.tag{margin:5px 0 0;color:#d8ffe4;font-size:16px}
h2{color:#86efac;margin:0 0 14px;font-size:22px}
.panel{background:#102b1d;border:1px solid #236b43;border-radius:12px;padding:20px;margin:0 0 20px}
.grid{display:flex;flex-wrap:wrap;gap:12px}
.item{flex:1 1 260px;background:#0a2116;border:1px solid #205b39;border-radius:9px;padding:13px}
code{color:#a7f3c0;background:#153c27;padding:3px 6px;border-radius:5px;font-family:Consolas,monospace}
p{margin:7px 0;color:#d5eadd}
.foot{color:#8db69a;font-size:13px;text-align:center;padding:8px}
</style>
</head>
<body>
<header class="top"><div class="wrap"><h1 class="brand">SIMPLE</h1><p class="tag">Your local SIMPLE command center</p></div></header>
<main class="wrap">
<section class="panel"><h2>Welcome</h2><p>SIMPLE is a small command language created by Kenny. This page is stored and opened directly on your PC.</p><p><strong style="color:#86efac">Local window: running</strong></p></section>
<section class="panel"><h2>Commands</h2><div class="grid">
<div class="item"><code>simple print &lt;text&gt;</code><p>Prints text in PowerShell.</p></div>
<div class="item"><code>simple vector ip &lt;address&gt;</code><p>Stores your Vector's IP address.</p></div>
<div class="item"><code>simple open window &lt;HTML path&gt;</code><p>Opens a local HTML page in a SIMPLE desktop window.</p></div>
<div class="item"><code>simple localhost start &lt;port&gt;</code><p>Opens this local page in a desktop window. No web server or internet is used.</p></div>
<div class="item"><code>simple offline</code><p>Switches SIMPLE to offline mode. Local commands keep working.</p></div>
<div class="item"><code>simple online</code><p>Restores internet-dependent commands such as updates.</p></div>
<div class="item"><code>simple update</code><p>Checks GitHub and updates SIMPLE. Internet required.</p></div>
</div></section>
<section class="panel"><h2>SIMPLE Updates</h2><p>To view the version history, run <code>simple update timeline</code> in PowerShell while online.</p></section>
<div class="foot">SIMPLE &bull; Local desktop interface &bull; Runs directly from your PC</div>
</main>
</body>
</html>
'@
                    [System.IO.File]::WriteAllText($localHtmlPath, $defaultHtml, [System.Text.UTF8Encoding]::new($false))
                }
                else {
                    Write-Host "Invalid choice."
                    return
                }

                if (!(Test-Path -LiteralPath $localHtmlPath -PathType Leaf)) {
                    Write-Host "HTML file not found: $localHtmlPath"
                    return
                }

                Write-Host "Opening SIMPLE's local desktop window..."
                Write-Host "No localhost server is started. No internet is required."
                simple open window $localHtmlPath
            }
            elseif ($action -eq "stop") {
                Write-Host "SIMPLE localhost is a local desktop window, not a server."
                Write-Host "Close the SIMPLE window to finish it."
            }
            elseif ($action -eq "status") {
                Write-Host "SIMPLE localhost uses a local HTML file and desktop window."
                Write-Host "No TCP server or internet connection is used."
            }
            else {
                Write-Host "Unknown localhost command."
            }
        }

        default {
            if (!$global:SimpleCorrectionDeclined) {
                $validCommands = @("print","vector","open","show","go","create","find","say","clear","update","localhost","offline","online","run","help")
                $typed = $SimpleArgs[0].ToLowerInvariant()
                $best = $null
                $bestDistance = 99
                foreach ($candidate in $validCommands) {
                    $previous = 0..$candidate.Length | ForEach-Object { $_ }
                    for ($i = 1; $i -le $typed.Length; $i++) {
                        $current = New-Object int[] ($candidate.Length + 1)
                        $current[0] = $i
                        for ($j = 1; $j -le $candidate.Length; $j++) {
                            $cost = if ($typed[$i - 1] -eq $candidate[$j - 1]) { 0 } else { 1 }
                            $current[$j] = [Math]::Min([Math]::Min($current[$j - 1] + 1, $previous[$j] + 1), $previous[$j - 1] + $cost)
                        }
                        $previous = $current
                    }
                    $distance = $previous[$candidate.Length]
                    if ($distance -lt $bestDistance) { $bestDistance = $distance; $best = $candidate }
                }
                if ($best -and $bestDistance -le 2) {
                    $answer = Read-Host ("Unknown command '" + $typed + "'. Did you mean '" + $best + "'? (Y/N)")
                    if ($answer -match '^(?i)y(es)?$') {
                        $correctedArgs = @($best)
                        if ($SimpleArgs.Count -gt 1) { $correctedArgs += $SimpleArgs[1..($SimpleArgs.Count - 1)] }
                        simple @correctedArgs
                        return
                    }
                }
            }
            Write-Host "Unknown command: $($SimpleArgs[0])"
        }
    }
}
) { $target = "https://" + $target }
            else { $target = "https://www.google.com/search?q=" + [Uri]::EscapeDataString($target) }
        }
        try { $browser.Navigate($target) } catch { [System.Windows.Forms.MessageBox]::Show("Could not navigate: " + $_.Exception.Message,"SIMPLE Browser") | Out-Null }
    }.GetNewClosure()
    $go.Add_Click($navigate)
    $address.Add_KeyDown({ if ($_.KeyCode -eq [System.Windows.Forms.Keys]::Enter) { & $navigate; $_.SuppressKeyPress = $true } }.GetNewClosure())
    $back.Add_Click({ if ($browser.CanGoBack) { $browser.GoBack() } }.GetNewClosure())
    $forward.Add_Click({ if ($browser.CanGoForward) { $browser.GoForward() } }.GetNewClosure())
    $reload.Add_Click({ $browser.Refresh() }.GetNewClosure())
    $home.Add_Click({ $browser.Navigate("https://www.google.com/") }.GetNewClosure())
    $browser.Add_Navigated({ if ($browser.Url) { $address.Text = $browser.Url.AbsoluteUri } }.GetNewClosure())
    $browser.Add_DocumentCompleted({
        if ($browser.Url) { $address.Text = $browser.Url.AbsoluteUri }
        if ($saved -and $saved.restore -and $saved.lastUrl -eq $browser.Url.AbsoluteUri -and $browser.Document -and $browser.Document.Body) {
            try { $browser.Document.Window.ScrollTo([int]$saved.scrollX,[int]$saved.scrollY) } catch {}
        }
    }.GetNewClosure())
    $saveSession = {
        try {
            $x = 0; $y = 0
            if ($browser.Document -and $browser.Document.Body) {
                $x = [int]$browser.Document.Body.ScrollLeft
                $y = [int]$browser.Document.Body.ScrollTop
                if ($y -eq 0 -and $browser.Document.DocumentElement) { $y = [int]$browser.Document.DocumentElement.ScrollTop }
                if ($x -eq 0 -and $browser.Document.DocumentElement) { $x = [int]$browser.Document.DocumentElement.ScrollLeft }
            }
            $restore = $true
            if ($saved -and $saved.PSObject.Properties.Name -contains "restore") { $restore = [bool]$saved.restore }
            $url = if ($browser.Url) { $browser.Url.AbsoluteUri } else { $StartUrl }
            [ordered]@{restore=$restore;lastUrl=$url;scrollX=$x;scrollY=$y;updated=(Get-Date).ToString("o")} |
                ConvertTo-Json | Set-Content -LiteralPath $SessionPath -Encoding UTF8
        } catch {}
    }.GetNewClosure()
    $timer = New-Object System.Windows.Forms.Timer
    $timer.Interval = 1200
    $timer.Add_Tick($saveSession)
    $timer.Start()
    $form.Add_FormClosing({ & $saveSession; $timer.Stop(); $timer.Dispose() }.GetNewClosure())
    $form.Add_Shown({
        $address.Text = $StartUrl
        if ($StartUrl) { $browser.Navigate($StartUrl) }
    }.GetNewClosure())
    [void]$form.ShowDialog()
    $form.Dispose()
    $browser.Dispose()
}
function Show-SimpleDesktop {
    Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
    Add-Type -AssemblyName System.Drawing -ErrorAction Stop
    [System.Windows.Forms.Application]::EnableVisualStyles()
    $form = New-Object System.Windows.Forms.Form
    $form.Text = "SIMPLE OS - Windows Edition"
    $form.StartPosition = "CenterScreen"
    $form.Size = New-Object System.Drawing.Size(760,520)
    $form.MinimumSize = New-Object System.Drawing.Size(600,420)
    $form.BackColor = [System.Drawing.Color]::FromArgb(12,28,20)
    $heading = New-Object System.Windows.Forms.Label
    $heading.Text = "SIMPLE OS"
    $heading.ForeColor = [System.Drawing.Color]::FromArgb(130,245,170)
    $heading.Font = New-Object System.Drawing.Font("Segoe UI",26,[System.Drawing.FontStyle]::Bold)
    $heading.Location = New-Object System.Drawing.Point(28,22)
    $heading.Size = New-Object System.Drawing.Size(650,48)
    $sub = New-Object System.Windows.Forms.Label
    $sub.Text = "Windows desktop launcher | Simple PowerShell profile"
    $sub.ForeColor = [System.Drawing.Color]::White
    $sub.Location = New-Object System.Drawing.Point(32,76)
    $sub.Size = New-Object System.Drawing.Size(650,28)
    $form.Controls.AddRange(@($heading,$sub))
    $actions = @(
        @{Text="Simple Browser";Command="browser"},
        @{Text="File Explorer";Command="files"},
        @{Text="Notepad";Command="notepad"},
        @{Text="Calculator";Command="calculator"},
        @{Text="System Info";Command="info"},
        @{Text="Commands / Help";Command="help"}
    )
    $y = 125
    foreach ($item in $actions) {
        $button = New-Object System.Windows.Forms.Button
        $button.Text = $item.Text
        $button.Location = New-Object System.Drawing.Point(32,$y)
        $button.Size = New-Object System.Drawing.Size(210,42)
        $button.BackColor = [System.Drawing.Color]::FromArgb(27,68,45)
        $button.ForeColor = [System.Drawing.Color]::White
        $button.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
        $actionName = $item.Command
        $button.Add_Click({
            switch ($actionName) {
                "browser" { simple open browser }
                "files" { Start-Process explorer.exe }
                "notepad" { simple open notepad }
                "calculator" { simple open calculator }
                "info" { simple show my computer info }
                "help" { simple help }
            }
        }.GetNewClosure())
        $form.Controls.Add($button)
        $y += 52
    }
    $note = New-Object System.Windows.Forms.Label
    $note.Text = "This is the Windows desktop equivalent of the Android Simple OS launcher."
    $note.ForeColor = [System.Drawing.Color]::FromArgb(190,220,200)
    $note.Location = New-Object System.Drawing.Point(270,135)
    $note.Size = New-Object System.Drawing.Size(430,70)
    $form.Controls.Add($note)
    [void]$form.ShowDialog()
    $form.Dispose()
}

function simple {
    param(
        [Parameter(ValueFromRemainingArguments=$true)]
        [string[]]$SimpleArgs
    )

    if ($null -eq $global:SimpleServers) {
        $global:SimpleServers = @{}
    }
    $profilePath = $PROFILE
    $repository = "kennymonster454/simple"
    $updateUrl = "https://raw.githubusercontent.com/$repository/main/Microsoft.PowerShell_profile.ps1"

    # SIMPLE .smp script runner (Windows PowerShell 5.1).
    # .spe files continue to the SPE game runner below.
    if ($SimpleArgs.Count -ge 2 -and $SimpleArgs[0].ToLowerInvariant() -eq "run") {
        $scriptPath = ($SimpleArgs[1..($SimpleArgs.Count - 1)] -join " ").Trim().Trim('"')
        $scriptExtension = [IO.Path]::GetExtension($scriptPath).ToLowerInvariant()
        if ($scriptExtension -eq ".smp") {
            if (!(Test-Path -LiteralPath $scriptPath -PathType Leaf)) {
                Write-Host "SMP file not found: $scriptPath"
                return
            }
            try {
                foreach ($scriptLine in [IO.File]::ReadAllLines((Resolve-Path -LiteralPath $scriptPath).Path)) {
                    $trimmedLine = $scriptLine.Trim()
                    if ($trimmedLine -and !$trimmedLine.StartsWith("#")) {
                        Write-Host ("> " + $trimmedLine) -ForegroundColor DarkGray
                        simple $trimmedLine
                    }
                }
            } catch {
                Write-Host "Could not run SMP file: $($_.Exception.Message)"
            }
            return
        }
    }

    # Ask before correcting likely command typos. Paths, filenames, and say-text are left alone.
    $global:SimpleCorrectionDeclined = $false
    if ($SimpleArgs.Count -gt 0 -and $SimpleArgs[0] -notmatch '^(?i)say$') {
        $fixes = @{
            "shwo"="show"; "sho"="show"; "opn"="open"; "opne"="open";
            "flies"="files"; "fiels"="files"; "drivs"="drives";
            "foldrs"="folders"; "folers"="folders"; "progams"="programs";
            "calclator"="calculator"; "calculater"="calculator";
            "notpad"="notepad"; "creat"="create"; "foler"="folder";
            "tim"="time"; "comand"="command"; "comands"="commands";
            "prnit"="print"; "pritn"="print"; "vektor"="vector";
            "udpate"="update"; "updte"="update"; "locahost"="localhost"; "locahostt"="localhost"; "caluclator"="calculator"; "calcualtor"="calculator"; "fliles"="files"; "drvie"="drive"; "foldre"="folder"; "cretae"="create"; "shwoe"="show"; "commad"="command"; "brower"="browser"; "broser"="browser"; "browsr"="browser"; "brwoser"="browser"; "browesr"="browser"; "oen"="open"; "oepn"="open"; "oppen"="open"; "sowh"="show"; "showw"="show"; "flie"="file"; "fiel"="file"; "fieles"="files"; "fiiles"="files"; "foldr"="folder"; "foldres"="folders"; "drve"="drive"; "driev"="drive"; "progam"="program"; "progrmas"="programs"; "prgrams"="programs"; "calcuator"="calculator"; "notepd"="notepad"; "notepaad"="notepad"; "craete"="create"; "ceate"="create"; "commnads"="commands"; "updat"="update"; "updae"="update"; "localhst"="localhost"; "locla host"="localhost"; "tiem"="time"; "tme"="time"; "pirnt"="print"; "vecotr"="vector"; "vecter"="vector"; "htmls"="html"; "htlm"="html"; "htmll"="html"; "calender"="calendar"; "seach"="search"; "serach"="search"; "settngs"="settings"
        }
        $candidateIndexes = @(0)
        if ($SimpleArgs.Count -gt 1 -and $SimpleArgs[0].ToLowerInvariant() -in @("show","open","go","create","find")) { $candidateIndexes += 1 }
        foreach ($index in $candidateIndexes) {
            if ($index -ge $SimpleArgs.Count) { continue }
            $word = $SimpleArgs[$index].ToLowerInvariant()
            if ($fixes.ContainsKey($word)) {
                $suggestion = $fixes[$word]
                $answer = Read-Host ("Did you mean '" + $suggestion + "' instead of '" + $word + "'? (Y/N)")
                if ($answer -match '^(?i)y(es)?$') {
                    $SimpleArgs[$index] = $suggestion
                    Write-Host ("SIMPLE corrected: " + $word + " -> " + $suggestion) -ForegroundColor Yellow
                } else {
                    $global:SimpleCorrectionDeclined = $true
                }
            }
        }
    }

    $english = ($SimpleArgs -join " ").Trim()

    # Online/offline mode is a session setting. Local commands remain usable offline.
    if ($null -eq $global:SimpleOfflineMode) { $global:SimpleOfflineMode = $false }
    if ($english -match '^(?i)offline$') {
        $global:SimpleOfflineMode = $true
        Write-Host "SIMPLE is now OFFLINE." -ForegroundColor Yellow
        Write-Host "Local commands remain available. Updates are disabled until you type: simple online"
        return
    }
    if ($english -match '^(?i)online$') {
        $global:SimpleOfflineMode = $false
        Write-Host "SIMPLE is now ONLINE." -ForegroundColor Green
        Write-Host "All commands are available, including: simple update"
        return
    }

    # SPE: run .smp scripts and .spe games.
    if ($SimpleArgs.Count -ge 2 -and $SimpleArgs[0].ToLowerInvariant() -eq "run") {
        $runPath = ($SimpleArgs[1..($SimpleArgs.Count - 1)] -join " ").Trim().Trim('"')
        if (!(Test-Path -LiteralPath $runPath -PathType Leaf)) { Write-Host "File not found: $runPath"; return }
        $runExtension = [IO.Path]::GetExtension($runPath).ToLowerInvariant()
        try {
            if ($runExtension -eq ".smp") {
                foreach ($scriptLine in [IO.File]::ReadAllLines((Resolve-Path -LiteralPath $runPath).Path)) {
                    $commandLine = $scriptLine.Trim()
                    if ($commandLine -and !$commandLine.StartsWith("#")) { simple $commandLine }
                }
            } elseif ($runExtension -eq ".spe") {
                $game = Get-Content -LiteralPath $runPath -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
                if ($game.format -ne "SPE" -or [string]::IsNullOrWhiteSpace([string]$game.html)) { throw "Invalid SPE file." }
                $folder = Join-Path ([IO.Path]::GetTempPath()) "SIMPLE-SPE"
                if (!(Test-Path -LiteralPath $folder)) { New-Item -ItemType Directory -Path $folder -Force | Out-Null }
                $htmlPath = Join-Path $folder ([IO.Path]::GetFileNameWithoutExtension($runPath) + ".html")
                [IO.File]::WriteAllText($htmlPath,[string]$game.html,(New-Object System.Text.UTF8Encoding($false)))
                Write-Host ("Launching SPE game: " + $game.title)
                Start-Process -FilePath $htmlPath
            } else { Write-Host "SIMPLE runs .smp scripts and .spe games." }
        } catch { Write-Host ("Could not run file: " + $_.Exception.Message) -ForegroundColor Red }
        return
    }

    # SPE game creator: turn a plain-English prompt into a playable game.
    if ($english -match '(?i)^make (?:me )?(?:a )?(?:(2\.5d|2d)\s+)?game(?:\s+where)?\s+(.+)') {
        $requestedMode = $matches[1]
        $description = $matches[2].Trim()
        $mode = "2D"
        if (($requestedMode -and $requestedMode.ToLowerInvariant() -eq "2.5d") -or ($description -match '(?i)2\.5d|3d-looking|almost fully 3d')) { $mode = "2.5D" }
        $title = "SPE Adventure"
        if ($description -match '(?i)cat|kitten') { $title = "Cat Adventure" }
        elseif ($description -match '(?i)robot') { $title = "Robot Adventure" }
        elseif ($description -match '(?i)space|spaceship|planet|astronaut') { $title = "Space Adventure" }
        elseif ($description -match '(?i)haunted|ghost') { $title = "Haunted Adventure" }
        elseif ($description -match '(?i)dinosaur|dino') { $title = "Dinosaur Adventure" }
        elseif ($description -match '(?i)forest|woods') { $title = "Forest Adventure" }
        $titleJson = ConvertTo-Json -InputObject $title -Compress
        $modeJson = ConvertTo-Json -InputObject $mode -Compress
        $html = @'
<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>SPE Game</title>
<style>html,body{margin:0;width:100%;height:100%;overflow:hidden;background:#101827;color:white;font-family:Segoe UI,Arial}canvas{display:block;width:100%;height:100%}#hud{position:fixed;top:14px;left:14px;padding:12px 16px;background:#101827dd;border:1px solid #ffffff55;border-radius:10px}#help{position:fixed;bottom:14px;left:50%;transform:translateX(-50%);padding:9px 14px;background:#101827dd;border-radius:8px}#win{display:none;position:fixed;inset:0;align-items:center;justify-content:center;background:#07101dcc;font-size:36px;font-weight:bold}</style></head>
<body><canvas id="game"></canvas><div id="hud"><b id="title"></b><div id="mode"></div><div id="score">Stars: 0/8</div></div><div id="help">Move: WASD / arrows · Collect 8 stars</div><div id="win">YOU WIN!</div>
<script>
const TITLE=__TITLE__,MODE=__MODE__;document.title=TITLE+" - SPE";document.getElementById("title").textContent=TITLE;document.getElementById("mode").textContent=MODE+" game";
const c=document.getElementById("game"),g=c.getContext("2d");let w=0,h=0,keys={},score=0,won=false;const p={x:100,y:100};let stars=[];
function size(){w=c.width=innerWidth;h=c.height=innerHeight}addEventListener("resize",size);size();
function reset(){score=0;won=false;p.x=w/2;p.y=h/2;stars=[];for(let i=0;i<8;i++)stars.push({x:30+Math.random()*Math.max(1,w-60),y:60+Math.random()*Math.max(1,h-100),got:false})}
addEventListener("keydown",e=>{keys[e.key.toLowerCase()]=true;if(e.key.startsWith("Arrow"))e.preventDefault()});addEventListener("keyup",e=>keys[e.key.toLowerCase()]=false);
function circle(x,y,r,color){g.beginPath();g.arc(x,y,r,0,Math.PI*2);g.fillStyle=color;g.fill()}
function frame(){g.fillStyle=MODE==="2.5D"?"#24434d":"#183b2b";g.fillRect(0,0,w,h);g.strokeStyle="#ffffff18";for(let x=0;x<w;x+=50){g.beginPath();g.moveTo(x,0);g.lineTo(x,h);g.stroke()}for(let y=0;y<h;y+=50){g.beginPath();g.moveTo(0,y);g.lineTo(w,y);g.stroke()}
if(!won){let dx=(keys.d||keys.arrowright?1:0)-(keys.a||keys.arrowleft?1:0),dy=(keys.s||keys.arrowdown?1:0)-(keys.w||keys.arrowup?1:0),m=Math.hypot(dx,dy)||1;p.x=Math.max(12,Math.min(w-12,p.x+dx/m*3));p.y=Math.max(12,Math.min(h-12,p.y+dy/m*3));stars.forEach(s=>{if(!s.got&&Math.hypot(s.x-p.x,s.y-p.y)<20){s.got=true;score++;document.getElementById("score").textContent="Stars: "+score+"/8";if(score===8){won=true;document.getElementById("win").style.display="flex"}}})}
stars.forEach(s=>{if(!s.got)circle(s.x,s.y,8,"#ffe58a")});circle(p.x,p.y+4,14,"#0008");circle(p.x,p.y,12,"#54d9e8");circle(p.x,p.y-3,5,"#e5fbff");requestAnimationFrame(frame)}
reset();requestAnimationFrame(frame);
</script></body></html>
'@
        $html = $html.Replace("__TITLE__", $titleJson).Replace("__MODE__", $modeJson)
        $safeTitle = $title -replace '[\\/:*?"<>|]', ''
        $path = Join-Path (Get-Location).Path ($safeTitle + ".spe")
        $number = 2
        while (Test-Path -LiteralPath $path) { $path = Join-Path (Get-Location).Path ($safeTitle + "-" + $number + ".spe"); $number++ }
        $spe = [ordered]@{format="SPE";formatVersion=1;title=$title;mode=$mode;description=$description;html=$html}
        [IO.File]::WriteAllText($path,(ConvertTo-Json -InputObject $spe -Depth 5),(New-Object System.Text.UTF8Encoding($false)))
        Write-Host "SPE game created!" -ForegroundColor Green
        Write-Host ("Title: " + $title)
        Write-Host ("Mode: " + $mode)
        Write-Host ("File: " + $path)
        Write-Host ('Run it with: simple run "' + $path + '"')
        return
    }

    # Native PowerShell versions of the Android profile features.
    $simpleDataFolder = Join-Path $env:LOCALAPPDATA "Simple"
    $browserSessionPath = Join-Path $simpleDataFolder "browser-session.json"
    if ($english -match '^(?i)(show simple version|simple version)$') {
        $versionText = [IO.File]::ReadAllText($profilePath)
        $versionMatch = [regex]::Match($versionText, '(?m)^#\s*VERSION\s+(.+?)\s*$')
        $version = if ($versionMatch.Success) { $versionMatch.Groups[1].Value.Trim() } else { "unknown" }
        Write-Host "Simple PowerShell $version"
        Write-Host "Profile: $profilePath"
        return
    }
    if ($english -match '^(?i)browser restore (on|off)$') {
        if (!(Test-Path -LiteralPath $simpleDataFolder)) { New-Item -ItemType Directory -Path $simpleDataFolder -Force | Out-Null }
        $enabled = $matches[1].ToLowerInvariant() -eq "on"
        $lastUrl = $null
        if (Test-Path -LiteralPath $browserSessionPath) { try { $lastUrl = (Get-Content -LiteralPath $browserSessionPath -Raw | ConvertFrom-Json).lastUrl } catch {} }
        [ordered]@{ restore = $enabled; lastUrl = $lastUrl; updated = (Get-Date).ToString("o") } | ConvertTo-Json | Set-Content -LiteralPath $browserSessionPath -Encoding UTF8
        Write-Host ("Simple browser restore is " + $(if ($enabled) { "ON" } else { "OFF" }))
        return
    }
    if ($english -match '^(?i)(forget last tab|clear browser session)$') {
        if (Test-Path -LiteralPath $browserSessionPath) { Remove-Item -LiteralPath $browserSessionPath -Force }
        Write-Host "Simple browser session cleared."
        return
    }
    if ($english -match '^(?i)(show browser session status|browser session status)$') {
        if (!(Test-Path -LiteralPath $browserSessionPath)) { Write-Host "No saved browser session."; return }
        try { $session = Get-Content -LiteralPath $browserSessionPath -Raw | ConvertFrom-Json; Write-Host ("Restore: " + $(if ($session.restore) { "ON" } else { "OFF" })); Write-Host ("Last URL: " + $(if ($session.lastUrl) { $session.lastUrl } else { "(none)" })) }
        catch { Write-Host "Saved browser session is unreadable." }
        return
    }
    if ($english -match '^(?i)open browser(?:\s+(.+))?$') {
        $browserTarget = $matches[1]
        if ([string]::IsNullOrWhiteSpace($browserTarget)) { if (Test-Path -LiteralPath $browserSessionPath) { try { $saved = Get-Content -LiteralPath $browserSessionPath -Raw | ConvertFrom-Json; if ($saved.restore) { $browserTarget = [string]$saved.lastUrl } } catch {} } }
        if ([string]::IsNullOrWhiteSpace($browserTarget)) { $browserTarget = "https://www.google.com/" }
        $browserTarget = $browserTarget.Trim().Trim('"')
        if (Test-Path -LiteralPath $browserTarget -PathType Leaf) { $browserTarget = ([Uri](Resolve-Path -LiteralPath $browserTarget).Path).AbsoluteUri }
        elseif ($browserTarget -notmatch '^(?i)https?://') { $browserTarget = "https://www.google.com/search?q=" + [Uri]::EscapeDataString($browserTarget) }
        $uri = $null
        if (![Uri]::TryCreate($browserTarget, [UriKind]::Absolute, [ref]$uri) -or $uri.Scheme -notin @("http","https","file")) { Write-Host "Please provide a valid web address or local HTML file."; return }
        try {
            if (!(Test-Path -LiteralPath $simpleDataFolder)) { New-Item -ItemType Directory -Path $simpleDataFolder -Force | Out-Null }
            $restore = $false
            if (Test-Path -LiteralPath $browserSessionPath) { try { $restore = [bool](Get-Content -LiteralPath $browserSessionPath -Raw | ConvertFrom-Json).restore } catch {} }
            [ordered]@{ restore = $restore; lastUrl = $uri.AbsoluteUri; updated = (Get-Date).ToString("o") } | ConvertTo-Json | Set-Content -LiteralPath $browserSessionPath -Encoding UTF8
            Start-Process $uri.AbsoluteUri
        } catch { Write-Host "Could not open browser: $($_.Exception.Message)" -ForegroundColor Red }
        return
    }
    if ($english -match '(?i)^timeline 100$') { simple update timeline; return }
    if ($english -match '(?i)^Artist Block$') { simple open browser 'Artist Block'; return }
    if ($english -match '(?i)^fried peanut butter banana sandwich$') { simple open browser 'ALF fried peanut butter banana sandwich'; return }
    if ($english -match '(?i)^why are you eating a deep fried peanut butter banana sandwich$') { simple open browser 'Uzi N sandwich question'; return }
    if ($english -match '^(?i)create html page (.+?) with (.+)$') {
        $pageTitle = [System.Net.WebUtility]::HtmlEncode($matches[1].Trim())
        $pageBody = [System.Net.WebUtility]::HtmlEncode($matches[2].Trim())
        $html = "<!doctype html><html><head><meta charset='utf-8'><meta name='viewport' content='width=device-width,initial-scale=1'><title>$pageTitle</title></head><body style='font-family:Segoe UI,Arial;background:#101827;color:#f5f7fb;padding:40px'><main style='max-width:800px;margin:auto;padding:28px;background:#1c293b;border-radius:14px'><h1 style='color:#8ee6b2'>$pageTitle</h1><p>$pageBody</p></main></body></html>"
        $folder = Join-Path $env:USERPROFILE "Documents\Simple Pages"
        New-Item -ItemType Directory -Path $folder -Force | Out-Null
        $fileName = ([System.Net.WebUtility]::HtmlDecode($pageTitle) -replace '[\\/:*?"<>|]', '').Trim()
        if (!$fileName) { $fileName = "Simple Page" }
        $pagePath = Join-Path $folder ($fileName + ".html")
        $number = 2
        while (Test-Path -LiteralPath $pagePath) { $pagePath = Join-Path $folder ($fileName + "-$number.html"); $number++ }
        [IO.File]::WriteAllText($pagePath, $html, (New-Object System.Text.UTF8Encoding($false)))
        Write-Host "HTML page created: $pagePath" -ForegroundColor Green
        simple open browser $pagePath
        return
    }
    if ($english -match '^(?i)(help|show commands)$') {
        Write-Host ''
        Write-Host '================ SIMPLE COMMANDS 3.7.3 ================' -ForegroundColor Cyan
        Write-Host 'BASIC'
        Write-Host 'simple print [text] | simple say [text] | simple clear screen'
        Write-Host 'FILES'
        Write-Host 'simple show my files | simple show my folders | simple show my drives'
        Write-Host 'simple show files in [drive]: | simple show folders in [drive]:'
        Write-Host 'simple find a file called [name] in [drive]:'
        Write-Host 'simple create a folder called [name] in [drive]:'
        Write-Host 'simple open [drive]: | simple go to [drive]:'
        Write-Host 'simple open in simple [text file]'
        Write-Host 'simple make a game where [description]'
        Write-Host 'simple make a 2.5d game where [description]'
        Write-Host 'SYSTEM'
        Write-Host 'simple show running programs | simple show my computer info'
        Write-Host 'simple show wifi status | simple open notepad | simple open calculator'
        Write-Host 'VECTOR AND WINDOWS'
        Write-Host 'simple vector ip [address] | simple open window [HTML file path]'
        Write-Host 'LOCALHOST'
        Write-Host 'simple localhost start [port] | simple localhost stop [port] | simple localhost status [port]'
        Write-Host 'UPDATES'
        Write-Host 'simple offline | simple online | simple update | simple update timeline'
        Write-Host 'simple version | simple open browser [URL or search]'
        Write-Host 'simple browser restore on/off | simple browser session status'
        Write-Host 'simple forget last tab | simple create html page [title] with [text]'
        Write-Host 'SCRIPTS'
        Write-Host 'simple run [path to .smp file]'
        Write-Host '=======================================================' -ForegroundColor Cyan
        return
    }
    if ($english -match '^(?i)(show my drives|show drives)$') {
        Get-PSDrive -PSProvider FileSystem | Select-Object Name,Root,Used,Free | Format-Table -AutoSize
        return
    }
    if ($english -match '^(?i)(show my files|show files)$') {
        Get-ChildItem -LiteralPath (Get-Location).Path -Force -ErrorAction SilentlyContinue | Select-Object Mode,Length,Name | Format-Table -AutoSize
        return
    }
    if ($english -match '^(?i)show files in ([A-Za-z]:)$') {
        $driveRoot = $matches[1] + "\"
        if (Test-Path -LiteralPath $driveRoot -PathType Container) {
            Get-ChildItem -LiteralPath $driveRoot -Force -ErrorAction SilentlyContinue | Select-Object Mode,Length,Name | Format-Table -AutoSize
        } else { Write-Host "Drive unavailable: $driveRoot" }
        return
    }
    if ($english -match '^(?i)show folders in ([A-Za-z]:)$') {
        $driveRoot = $matches[1] + "\"
        if (Test-Path -LiteralPath $driveRoot -PathType Container) {
            Get-ChildItem -LiteralPath $driveRoot -Directory -Force -ErrorAction SilentlyContinue | Select-Object Name,FullName | Format-Table -AutoSize
        } else { Write-Host "Drive unavailable: $driveRoot" }
        return
    }
    if ($english -match '^(?i)(show my folders|show folders)$') {
        Get-ChildItem -LiteralPath (Get-Location).Path -Directory -Force -ErrorAction SilentlyContinue | Select-Object Name,FullName | Format-Table -AutoSize
        return
    }
    if ($english -match '^(?i)(show running programs|show my programs)$') {
        Get-Process | Sort-Object ProcessName | Select-Object ProcessName,Id | Format-Table -AutoSize
        return
    }
    if ($english -match '^(?i)open in simple (.+)$') {
        $textPath = $matches[1].Trim().Trim('"')
        if ([IO.Path]::GetExtension($textPath).ToLowerInvariant() -ne ".txt") {
            Write-Host "SIMPLE viewer opens .txt files only."
        } elseif (!(Test-Path -LiteralPath $textPath -PathType Leaf)) {
            Write-Host "Text file not found: $textPath"
        } else {
            try {
                $resolvedTextPath = (Resolve-Path -LiteralPath $textPath -ErrorAction Stop).Path
                $textContent = [IO.File]::ReadAllText($resolvedTextPath)
                Write-Host ""
                Write-Host ("--- " + [IO.Path]::GetFileName($resolvedTextPath) + " ---")
                if ([string]::IsNullOrEmpty($textContent)) { Write-Host "(This file is empty.)" }
                else { Write-Host $textContent }
                Write-Host ("--- End of file ---")
            } catch { Write-Host "Could not open text file: $($_.Exception.Message)" }
        }
        return
    }
    if ($english -match '^(?i)open ([A-Za-z]:)$') {
        $driveRoot = $matches[1] + "\"
        if (Test-Path -LiteralPath $driveRoot -PathType Container) { Start-Process -FilePath explorer.exe -ArgumentList $driveRoot }
        else { Write-Host "Drive unavailable: $driveRoot" }
        return
    }
    if ($english -match '^(?i)go to ([A-Za-z]:)$') {
        $driveRoot = $matches[1] + "\"
        if (Test-Path -LiteralPath $driveRoot -PathType Container) {
            Set-Location -LiteralPath $driveRoot
            Write-Host ("Current folder: " + (Get-Location).Path)
        } else { Write-Host "Drive unavailable: $driveRoot" }
        return
    }
    if ($english -match '^(?i)create a folder called (.+?)(?: in ([A-Za-z]:))?$') {
        $folderName = $matches[1].Trim().Trim('"')
        $targetRoot = if ($matches[2]) { $matches[2] + "\" } else { (Get-Location).Path }
        if ([string]::IsNullOrWhiteSpace($folderName) -or $folderName -match '[\\/:*?"<>|]') {
            Write-Host "Invalid folder name."
        } elseif (!(Test-Path -LiteralPath $targetRoot -PathType Container)) {
            Write-Host "Location unavailable: $targetRoot"
        } else {
            $targetPath = Join-Path -Path $targetRoot -ChildPath $folderName
            if (Test-Path -LiteralPath $targetPath) { Write-Host "Already exists: $targetPath" }
            else {
                try {
                    New-Item -ItemType Directory -Path $targetPath -ErrorAction Stop | Out-Null
                    Write-Host "Created: $targetPath"
                } catch { Write-Host "Could not create folder: $($_.Exception.Message)" }
            }
        }
        return
    }
    if ($english -match '^(?i)find a file called (.+?) in ([A-Za-z]:)$') {
        $fileName = $matches[1].Trim().Trim('"')
        $searchRoot = $matches[2] + "\"
        if (!(Test-Path -LiteralPath $searchRoot -PathType Container)) { Write-Host "Drive unavailable: $searchRoot" }
        elseif ([string]::IsNullOrWhiteSpace($fileName) -or $fileName -match '[\\/:*?"<>|]') { Write-Host "Invalid file name." }
        else {
            Get-ChildItem -LiteralPath $searchRoot -File -Filter $fileName -Recurse -ErrorAction SilentlyContinue |
                Select-Object -First 100 FullName
        }
        return
    }
    if ($english -match '^(?i)open notepad$') { Start-Process -FilePath notepad.exe; return }
    if ($english -match '^(?i)open calculator$') { Start-Process -FilePath calc.exe; return }
    if ($english -match '^(?i)(what time is it|show the time)$') { Get-Date; return }
    if ($english -match '^(?i)show my computer info$') {
        try { Get-CimInstance Win32_OperatingSystem | Select-Object Caption,Version,OSArchitecture | Format-List } catch { Write-Host "Could not read Windows information." }
        try { Get-CimInstance Win32_Processor | Select-Object Name,NumberOfCores | Format-List } catch { Write-Host "Could not read processor information." }
        return
    }
    if ($english -match '^(?i)show wifi status$') {
        if (Get-Command Get-NetAdapter -ErrorAction SilentlyContinue) {
            Get-NetAdapter | Where-Object { $_.Name -match "Wi-?Fi|Wireless" } | Select-Object Name,Status,LinkSpeed | Format-Table -AutoSize
        } else { netsh wlan show interfaces }
        return
    }
    if ($english -match '^(?i)say (.*)$') { Write-Host $matches[1]; return }
    if ($english -match '^(?i)clear screen$') { Clear-Host; return }
    if (!$SimpleArgs) {
        Write-Host ''
        Write-Host '================ SIMPLE COMMANDS 3.7.3 ================' -ForegroundColor Cyan
        Write-Host 'BASIC'
        Write-Host 'simple print [text] | simple say [text] | simple clear screen'
        Write-Host 'FILES'
        Write-Host 'simple show my files | simple show my folders | simple show my drives'
        Write-Host 'simple show files in [drive]: | simple show folders in [drive]:'
        Write-Host 'simple find a file called [name] in [drive]:'
        Write-Host 'simple create a folder called [name] in [drive]:'
        Write-Host 'simple open [drive]: | simple go to [drive]:'
        Write-Host 'simple open in simple [text file]'
        Write-Host 'SYSTEM'
        Write-Host 'simple show running programs | simple show my computer info'
        Write-Host 'simple show wifi status | simple open notepad | simple open calculator'
        Write-Host 'VECTOR AND WINDOWS'
        Write-Host 'simple vector ip [address] | simple open window [HTML file path]'
        Write-Host 'LOCALHOST'
        Write-Host 'simple localhost start [port] | simple localhost stop [port] | simple localhost status [port]'
        Write-Host 'UPDATES'
        Write-Host 'simple update | simple update timeline | simple offline | simple online'
        Write-Host 'SCRIPTS'
        Write-Host 'simple run [path to .smp file]'
        Write-Host '=======================================================' -ForegroundColor Cyan
        return
    }

    switch ($SimpleArgs[0].ToLower()) {

        "print" {
            if ($SimpleArgs.Count -gt 1) {
                $SimpleArgs[1..($SimpleArgs.Count - 1)] -join " "
            }
        }

        "vector" {
            if ($SimpleArgs.Count -ge 3 -and $SimpleArgs[1] -eq "ip") {
                $global:SimpleVectorIP = $SimpleArgs[2]
                Write-Host "Vector IP: $global:SimpleVectorIP"
            }
            else {
                Write-Host "Usage: simple vector ip <address>"
            }
        }

        "open" {
            if ($SimpleArgs.Count -lt 3 -or $SimpleArgs[1].ToLower() -ne "window") {
                Write-Host "Usage: simple open window <HTML file path or localhost URL>"
                return
            }

            $windowTarget = ($SimpleArgs[2..($SimpleArgs.Count - 1)] -join " ").Trim().Trim('"')
            $navigateTarget = $null
            $targetUri = $null

            if ([Uri]::TryCreate($windowTarget, [UriKind]::Absolute, [ref]$targetUri) -and $targetUri.Scheme -match '^https?$') {
                if ($targetUri.IsLoopback) {
                    $navigateTarget = $targetUri.AbsoluteUri
                } else {
                    Write-Host "SIMPLE windows only open local files or localhost addresses."
                    return
                }
            } else {
                if (!(Test-Path -LiteralPath $windowTarget -PathType Leaf)) {
                    Write-Host "HTML file not found: $windowTarget"
                    return
                }
                $resolvedPath = (Resolve-Path -LiteralPath $windowTarget).Path
                if ([IO.Path]::GetExtension($resolvedPath).ToLower() -notin @(".html", ".htm")) {
                    Write-Host "Please select an .html or .htm file."
                    return
                }
                $navigateTarget = ([Uri]$resolvedPath).AbsoluteUri
            }

            try {
                Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
                Add-Type -AssemblyName System.Drawing -ErrorAction Stop
                [System.Windows.Forms.Application]::EnableVisualStyles()
                $window = New-Object System.Windows.Forms.Form
                $window.Text = "SIMPLE - Localhost"
                $window.StartPosition = "CenterScreen"
                $window.Size = New-Object System.Drawing.Size(1100, 760)
                $window.MinimumSize = New-Object System.Drawing.Size(500, 350)
                $viewer = New-Object System.Windows.Forms.WebBrowser
                $viewer.Dock = [System.Windows.Forms.DockStyle]::Fill
                $viewer.ScriptErrorsSuppressed = $true
                $viewer.IsWebBrowserContextMenuEnabled = $true
                $viewer.WebBrowserShortcutsEnabled = $true
                $window.Controls.Add($viewer)
                # Navigate after the form is shown so the WebBrowser control has a valid window handle.
                $window.Add_Shown({ $viewer.Navigate($navigateTarget) })
                [void]$window.ShowDialog()
                $window.Dispose()
                $viewer.Dispose()
            } catch {
                Write-Host "Could not open the SIMPLE window: $($_.Exception.Message)"
            }
        }

        "update" {
            if ($global:SimpleOfflineMode) {
                Write-Host "SIMPLE is OFFLINE. The update command is unavailable in offline mode." -ForegroundColor Yellow
                Write-Host "Connect to the internet, then type: simple online"
                return
            }
            if ($SimpleArgs.Count -ge 2 -and $SimpleArgs[1].ToLower() -eq "timeline") {
                Write-Host "Loading SIMPLE version timeline..."
                try {
                    $historyUrl = "https://api.github.com/repos/kennymonster454/simple/commits?path=Microsoft.PowerShell_profile.ps1&per_page=100"
                    $history = Invoke-RestMethod -Uri $historyUrl -Headers @{
                        "User-Agent" = "SIMPLE-Updater"
                        "Accept" = "application/vnd.github+json"
                    } -ErrorAction Stop

                    if (!$history -or $history.Count -eq 0) {
                        throw "GitHub returned no version history."
                    }

                    $choices = @()
                    foreach ($entry in $history) {
                        if (!$entry.sha) { continue }
                        $shortSha = ([string]$entry.sha).Substring(0, 7)
                        $message = [string]$entry.commit.message
                        $message = ($message -split "`n", 2)[0]
                        $date = ([DateTime]$entry.commit.author.date).ToLocalTime().ToString("yyyy-MM-dd HH:mm")
                        $choices += [PSCustomObject]@{
                            Sha = [string]$entry.sha
                            ShortSha = $shortSha
                            Message = $message
                            Date = $date
                        }
                    }

                    Write-Host ""
                    Write-Host "SIMPLE VERSION TIMELINE"
                    for ($i = 0; $i -lt $choices.Count; $i++) {
                        Write-Host ("[{0}] {1} | {2} | {3}" -f ($i + 1), $choices[$i].Date, $choices[$i].ShortSha, $choices[$i].Message)
                    }
                    Write-Host "[0] Cancel"
                    $selection = Read-Host "Choose a version"

                    if ($selection -eq "100") {
                        Write-Host ""
                        Write-Host "SIMPLE TIMELINE 100 - THE DATABASE PRANK" -ForegroundColor Green
                        try {
                            Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
                            Add-Type -AssemblyName System.Drawing -ErrorAction Stop
                            [System.Windows.Forms.Application]::EnableVisualStyles()

                            # One contained window; fictional names only, no personal files are scanned.
                            $prank = New-Object System.Windows.Forms.Form
                            $prank.Text = "SIMPLE DATABASE TRANSFER"
                            $prank.StartPosition = "CenterScreen"
                            $prank.Size = New-Object System.Drawing.Size(760, 680)
                            $prank.MinimumSize = New-Object System.Drawing.Size(560, 420)
                            $prank.BackColor = [System.Drawing.Color]::FromArgb(5, 22, 12)
                            $heading = New-Object System.Windows.Forms.Label
                            $heading.Text = "100 FILES DETECTED - SENDING TO SIMPLE DATABASE..."
                            $heading.Location = New-Object System.Drawing.Point(16, 14)
                            $heading.Size = New-Object System.Drawing.Size(710, 34)
                            $heading.Font = New-Object System.Drawing.Font("Consolas", 13, [System.Drawing.FontStyle]::Bold)
                            $heading.ForeColor = [System.Drawing.Color]::Lime
                            $prank.Controls.Add($heading)

                            $list = New-Object System.Windows.Forms.Panel
                            $list.Location = New-Object System.Drawing.Point(16, 58)
                            $list.Size = New-Object System.Drawing.Size(710, 520)
                            $list.Anchor = "Top, Bottom, Left, Right"
                            $list.AutoScroll = $true
                            $list.BackColor = [System.Drawing.Color]::FromArgb(8, 32, 18)
                            $prank.Controls.Add($list)

                            $help = New-Object System.Windows.Forms.Form
                            $help.Text = "SIMPLE"
                            $help.StartPosition = "CenterScreen"
                            $help.Size = New-Object System.Drawing.Size(700, 520)
                            $help.BackColor = [System.Drawing.Color]::Black

                            $helpTitle = New-Object System.Windows.Forms.Label
                            $helpTitle.Text = "UH OH!" + [Environment]::NewLine + "HELP! HELP! HELP!" + [Environment]::NewLine + "SIMPLE IS LOSING CONTROL!"
                            $helpTitle.Location = New-Object System.Drawing.Point(18, 18)
                            $helpTitle.Size = New-Object System.Drawing.Size(650, 115)
                            $helpTitle.Font = New-Object System.Drawing.Font("Consolas", 22, [System.Drawing.FontStyle]::Bold)
                            $helpTitle.ForeColor = [System.Drawing.Color]::Red
                            $help.Controls.Add($helpTitle)

                            $helpText = New-Object System.Windows.Forms.Label
                            $helpText.Text = "JUST KIDDING. THE 100 FILES WERE FAKE." + [Environment]::NewLine + "NO PERSONAL FILES WERE READ OR CHANGED."
                            $helpText.Location = New-Object System.Drawing.Point(22, 155)
                            $helpText.Size = New-Object System.Drawing.Size(630, 100)
                            $helpText.Font = New-Object System.Drawing.Font("Consolas", 13, [System.Drawing.FontStyle]::Bold)
                            $helpText.ForeColor = [System.Drawing.Color]::Lime
                            $help.Controls.Add($helpText)

                            $done = New-Object System.Windows.Forms.Button
                            $done.Text = "OK, YOU GOT ME"
                            $done.Location = New-Object System.Drawing.Point(22, 390)
                            $done.Size = New-Object System.Drawing.Size(180, 42)
                            $done.Add_Click({ $help.Close() })
                            $help.Controls.Add($done)

                            for ($p = 1; $p -le 100; $p++) {
                                $row = New-Object System.Windows.Forms.Panel
                                $row.Location = New-Object System.Drawing.Point(8, (8 + (($p - 1) * 43)))
                                $row.Size = New-Object System.Drawing.Size(665, 38)
                                $row.BackColor = [System.Drawing.Color]::FromArgb(14, 48, 26)
                                $fileLabel = New-Object System.Windows.Forms.Label
                                $fileLabel.Text = ("FILE DETECTED: SIMPLE_FILE_{0:D3}.DAT  |  SENDING..." -f $p)
                                $fileLabel.Location = New-Object System.Drawing.Point(8, 5)
                                $fileLabel.Size = New-Object System.Drawing.Size(535, 28)
                                $fileLabel.Font = New-Object System.Drawing.Font("Consolas", 9, [System.Drawing.FontStyle]::Bold)
                                $fileLabel.ForeColor = [System.Drawing.Color]::Lime
                                $row.Controls.Add($fileLabel)

                                $closeButton = New-Object System.Windows.Forms.Button
                                $closeButton.Text = "X"
                                $closeButton.Location = New-Object System.Drawing.Point(575, 3)
                                $closeButton.Size = New-Object System.Drawing.Size(70, 30)
                                $closeAction = { $prank.Close(); [void]$help.ShowDialog() }.GetNewClosure()
                                $closeButton.Add_Click($closeAction)
                                $row.Controls.Add($closeButton)
                                $list.Controls.Add($row)
                            }

                            $closePrank = New-Object System.Windows.Forms.Button
                            $closePrank.Text = "CLOSE PRANK"
                            $closePrank.Location = New-Object System.Drawing.Point(16, 590)
                            $closePrank.Size = New-Object System.Drawing.Size(150, 38)
                            $closePrank.Anchor = "Bottom, Left"
                            $closePrank.Add_Click({ $prank.Close() })
                            $prank.Controls.Add($closePrank)

                            [void]$prank.ShowDialog()
                            $prank.Dispose()
                            $help.Dispose()
                        }
                        catch {
                            Write-Host "Timeline 100 prank could not open: $($_.Exception.Message)" -ForegroundColor Red
                        }
                        Write-Host "SIMPLE TIMELINE COMPLETE."
                        return
                    }
                    if ($selection -eq "0" -or [string]::IsNullOrWhiteSpace($selection)) {
                        Write-Host "Cancelled."
                        return
                    }

                    $number = 0
                    if (![int]::TryParse($selection, [ref]$number) -or $number -lt 1 -or $number -gt $choices.Count) {
                        throw "That is not a valid timeline number."
                    }

                    $chosen = $choices[$number - 1]
                    $historicalUrl = "https://raw.githubusercontent.com/kennymonster454/simple/$($chosen.Sha)/Microsoft.PowerShell_profile.ps1"
                    $historicalResponse = Invoke-WebRequest -Uri $historicalUrl -UseBasicParsing -ErrorAction Stop
                    $historicalCode = [string]$historicalResponse.Content

                    if ([string]::IsNullOrWhiteSpace($historicalCode) -or
                        $historicalCode -notmatch '(?m)^#\s*VERSION\s+\S+' -or
                        $historicalCode -notmatch '(?im)^function\s+simple\b') {
                        throw "That commit is not a SIMPLE profile."
                    }

                    $tokens = $null
                    $parseErrors = $null
                    [void][System.Management.Automation.Language.Parser]::ParseInput($historicalCode, [ref]$tokens, [ref]$parseErrors)
                    if ($parseErrors.Count -gt 0) {
                        throw "That saved version has a PowerShell syntax error: $($parseErrors[0].Message)"
                    }

                    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
                    $timelineBackup = "$profilePath.timeline-$stamp.backup"
                    $timelineTemp = "$profilePath.timeline-$stamp.tmp"
                    Copy-Item -LiteralPath $profilePath -Destination $timelineBackup -Force -ErrorAction Stop
                    [System.IO.File]::WriteAllText($timelineTemp, $historicalCode, (New-Object System.Text.UTF8Encoding($true)))

                    try {
                        [System.IO.File]::Copy($timelineTemp, $profilePath, $true)
                        . $profilePath
                    }
                    catch {
                        [System.IO.File]::Copy($timelineBackup, $profilePath, $true)
                        throw
                    }
                    finally {
                        Remove-Item -LiteralPath $timelineTemp -Force -ErrorAction SilentlyContinue
                    }

                    Write-Host "Restored SIMPLE version $($chosen.ShortSha)."
                    Write-Host "Backup: $timelineBackup"
                    Write-Host "Use 'simple update' to return to the latest version."
                }
                catch {
                    Write-Host "Timeline failed: $($_.Exception.Message)" -ForegroundColor Red
                }
                return
            }

            $startLocalhost = $false
            $startPort = 0

            if ($SimpleArgs.Count -ge 3 -and $SimpleArgs[1].ToLower() -eq "localhost") {
                if (![int]::TryParse($SimpleArgs[2], [ref]$startPort) -or $startPort -lt 1 -or $startPort -gt 65535) {
                    Write-Host "Usage: simple update localhost <port>"
                    return
                }
                $startLocalhost = $true
            }

            Write-Host "Checking for Simple updates..."

            $tempPath = "$profilePath.simple-update.tmp"
            $updateSucceeded = $false

            try {
                # Fetch the current main-branch file through GitHub's Contents API.
                # This avoids stale raw.githubusercontent.com cache responses.
                $apiUrl = "https://api.github.com/repos/$repository/contents/Microsoft.PowerShell_profile.ps1?ref=main"
                $apiResponse = Invoke-RestMethod -Uri $apiUrl -Headers @{
                    "User-Agent" = "SIMPLE-Updater"
                    "Accept" = "application/vnd.github+json"
                    "Cache-Control" = "no-cache"
                } -ErrorAction Stop

                if (!$apiResponse.content -or $apiResponse.encoding -ne "base64") {
                    throw "GitHub did not return the profile as base64 content."
                }
                $encodedContent = ([string]$apiResponse.content) -replace '\s', ''
                $newCode = [System.Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($encodedContent))
                if ([string]::IsNullOrWhiteSpace($newCode)) {
                    throw "GitHub returned an empty file."
                }

                # Check that the download is actually a SIMPLE profile.
                if ($newCode -notmatch '(?m)^#\s*VERSION\s+\S+' -or $newCode -notmatch '(?im)^function\s+simple\b') {
                    throw "The downloaded file is not a valid SIMPLE profile."
                }

                $onlineMatch = [regex]::Match($newCode, '(?m)^#\s*VERSION\s+(.+?)\s*$')
                $onlineVersion = $onlineMatch.Groups[1].Value.Trim()

                # Parse the entire download before touching the installed profile.
                $tokens = $null
                $parseErrors = $null
                [void][System.Management.Automation.Language.Parser]::ParseInput($newCode, [ref]$tokens, [ref]$parseErrors)
                if ($parseErrors.Count -gt 0) {
                    throw "The GitHub profile has a PowerShell syntax error: $($parseErrors[0].Message)"
                }

                if (!(Test-Path -LiteralPath $profilePath -PathType Leaf)) {
                    throw "The installed PowerShell profile was not found: $profilePath"
                }

                $installedCode = [System.IO.File]::ReadAllText($profilePath)
                $installedMatch = [regex]::Match($installedCode, '(?m)^#\s*VERSION\s+(.+?)\s*$')
                $installedVersion = if ($installedMatch.Success) { $installedMatch.Groups[1].Value.Trim() } else { "unknown" }

                # Compare the complete contents, not just the version label.
                $installedCompare = $installedCode.Replace("`r`n", "`n").TrimEnd()
                $downloadCompare = $newCode.Replace("`r`n", "`n").TrimEnd()

                if ($installedCompare -ceq $downloadCompare) {
                    Write-Host "Simple $installedVersion is already up to date."
                    $updateSucceeded = $true
                }
                else {
                    # Write and verify a temporary copy first.
                    [System.IO.File]::WriteAllText($tempPath, $newCode, (New-Object System.Text.UTF8Encoding($true)))
                    $tempCode = [System.IO.File]::ReadAllText($tempPath)
                    if ($tempCode.Replace("`r`n", "`n").TrimEnd() -cne $downloadCompare) {
                        throw "The temporary update file did not pass verification."
                    }

                    $tempTokens = $null
                    $tempErrors = $null
                    [void][System.Management.Automation.Language.Parser]::ParseInput($tempCode, [ref]$tempTokens, [ref]$tempErrors)
                    if ($tempErrors.Count -gt 0) {
                        throw "The temporary update file failed its syntax check."
                    }

                    # Back up the current profile before installing the verified update.
                    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
                    $updateBackup = "$profilePath.backup-$stamp"
                    Copy-Item -LiteralPath $profilePath -Destination $updateBackup -Force -ErrorAction Stop
                    try {
                        [System.IO.File]::Copy($tempPath, $profilePath, $true)
                        $finalCode = [System.IO.File]::ReadAllText($profilePath)
                        if ($finalCode.Replace("`r`n", "`n").TrimEnd() -cne $downloadCompare) { throw "The installed profile did not match the verified download." }
                    } catch {
                        [System.IO.File]::Copy($updateBackup, $profilePath, $true)
                        throw
                    }
                    Write-Host "Simple updated from $installedVersion to $onlineVersion!"
                    Write-Host "Backup: $updateBackup"
                    $updateSucceeded = $true
                }

                # Reload the profile in this function scope, then promote the new
                # SIMPLE function into global scope so it survives this call.
                . $profilePath
                $reloadedSimple = Get-Item -Path Function:\simple -ErrorAction Stop
                Set-Item -Path Function:\global:simple -Value $reloadedSimple.ScriptBlock -ErrorAction Stop
            }
            catch {
                Write-Host "Update failed: $($_.Exception.Message)" -ForegroundColor Red
                Write-Host "Your previous profile was kept."
            }
            finally {
                Remove-Item -LiteralPath $tempPath -Force -ErrorAction SilentlyContinue
            }

            if ($updateSucceeded -and $startLocalhost) {
                simple localhost start $startPort
            }
        }
        "localhost" {
            if ($SimpleArgs.Count -lt 3) {
                Write-Host "Usage: simple localhost start/stop/status <port>"
                return
            }

            $action = $SimpleArgs[1].ToLower()
            $port = 0
            if (![int]::TryParse($SimpleArgs[2], [ref]$port) -or $port -lt 1 -or $port -gt 65535) {
                Write-Host "Invalid port."
                return
            }

            if ($action -eq "start") {
                Write-Host ""
                Write-Host "Do you want to add an HTML file or keep the default?"
                Write-Host "Type 1 for HTML"
                Write-Host "Type 2 for default"
                $choice = Read-Host "SIMPLE"

                if ($choice -eq "1") {
                    Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
                    $dialog = New-Object System.Windows.Forms.OpenFileDialog
                    $dialog.Filter = "HTML files (*.html;*.htm)|*.html;*.htm"
                    $dialog.Title = "Select HTML file"
                    if ($dialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) {
                        Write-Host "Selection cancelled."
                        return
                    }
                    $localHtmlPath = $dialog.FileName
                }
                elseif ($choice -eq "2") {
                    $localFolder = Join-Path $env:LOCALAPPDATA "Simple\Localhost"
                    New-Item -ItemType Directory -Path $localFolder -Force -ErrorAction Stop | Out-Null
                    $localHtmlPath = Join-Path $localFolder "index.html"
                    $defaultHtml = @'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>SIMPLE</title>
<style>
*{box-sizing:border-box}
body{margin:0;background:#071b12;color:#eaffef;font-family:Segoe UI,Arial,sans-serif;line-height:1.55}
.top{background:linear-gradient(135deg,#087a3d,#16a34a);padding:34px 26px 30px;border-bottom:4px solid #5ee58b}
.wrap{max-width:980px;margin:0 auto;padding:26px 22px}
.brand{font-size:38px;font-weight:800;letter-spacing:2px;margin:0;color:white}
.tag{margin:5px 0 0;color:#d8ffe4;font-size:16px}
h2{color:#86efac;margin:0 0 14px;font-size:22px}
.panel{background:#102b1d;border:1px solid #236b43;border-radius:12px;padding:20px;margin:0 0 20px}
.grid{display:flex;flex-wrap:wrap;gap:12px}
.item{flex:1 1 260px;background:#0a2116;border:1px solid #205b39;border-radius:9px;padding:13px}
code{color:#a7f3c0;background:#153c27;padding:3px 6px;border-radius:5px;font-family:Consolas,monospace}
p{margin:7px 0;color:#d5eadd}
.foot{color:#8db69a;font-size:13px;text-align:center;padding:8px}
</style>
</head>
<body>
<header class="top"><div class="wrap"><h1 class="brand">SIMPLE</h1><p class="tag">Your local SIMPLE command center</p></div></header>
<main class="wrap">
<section class="panel"><h2>Welcome</h2><p>SIMPLE is a small command language created by Kenny. This page is stored and opened directly on your PC.</p><p><strong style="color:#86efac">Local window: running</strong></p></section>
<section class="panel"><h2>Commands</h2><div class="grid">
<div class="item"><code>simple print &lt;text&gt;</code><p>Prints text in PowerShell.</p></div>
<div class="item"><code>simple vector ip &lt;address&gt;</code><p>Stores your Vector's IP address.</p></div>
<div class="item"><code>simple open window &lt;HTML path&gt;</code><p>Opens a local HTML page in a SIMPLE desktop window.</p></div>
<div class="item"><code>simple localhost start &lt;port&gt;</code><p>Opens this local page in a desktop window. No web server or internet is used.</p></div>
<div class="item"><code>simple offline</code><p>Switches SIMPLE to offline mode. Local commands keep working.</p></div>
<div class="item"><code>simple online</code><p>Restores internet-dependent commands such as updates.</p></div>
<div class="item"><code>simple update</code><p>Checks GitHub and updates SIMPLE. Internet required.</p></div>
</div></section>
<section class="panel"><h2>SIMPLE Updates</h2><p>To view the version history, run <code>simple update timeline</code> in PowerShell while online.</p></section>
<div class="foot">SIMPLE &bull; Local desktop interface &bull; Runs directly from your PC</div>
</main>
</body>
</html>
'@
                    [System.IO.File]::WriteAllText($localHtmlPath, $defaultHtml, [System.Text.UTF8Encoding]::new($false))
                }
                else {
                    Write-Host "Invalid choice."
                    return
                }

                if (!(Test-Path -LiteralPath $localHtmlPath -PathType Leaf)) {
                    Write-Host "HTML file not found: $localHtmlPath"
                    return
                }

                Write-Host "Opening SIMPLE's local desktop window..."
                Write-Host "No localhost server is started. No internet is required."
                simple open window $localHtmlPath
            }
            elseif ($action -eq "stop") {
                Write-Host "SIMPLE localhost is a local desktop window, not a server."
                Write-Host "Close the SIMPLE window to finish it."
            }
            elseif ($action -eq "status") {
                Write-Host "SIMPLE localhost uses a local HTML file and desktop window."
                Write-Host "No TCP server or internet connection is used."
            }
            else {
                Write-Host "Unknown localhost command."
            }
        }

        default {
            if (!$global:SimpleCorrectionDeclined) {
                $validCommands = @("print","vector","open","show","go","create","find","say","clear","update","localhost","offline","online","run","help")
                $typed = $SimpleArgs[0].ToLowerInvariant()
                $best = $null
                $bestDistance = 99
                foreach ($candidate in $validCommands) {
                    $previous = 0..$candidate.Length | ForEach-Object { $_ }
                    for ($i = 1; $i -le $typed.Length; $i++) {
                        $current = New-Object int[] ($candidate.Length + 1)
                        $current[0] = $i
                        for ($j = 1; $j -le $candidate.Length; $j++) {
                            $cost = if ($typed[$i - 1] -eq $candidate[$j - 1]) { 0 } else { 1 }
                            $current[$j] = [Math]::Min([Math]::Min($current[$j - 1] + 1, $previous[$j] + 1), $previous[$j - 1] + $cost)
                        }
                        $previous = $current
                    }
                    $distance = $previous[$candidate.Length]
                    if ($distance -lt $bestDistance) { $bestDistance = $distance; $best = $candidate }
                }
                if ($best -and $bestDistance -le 2) {
                    $answer = Read-Host ("Unknown command '" + $typed + "'. Did you mean '" + $best + "'? (Y/N)")
                    if ($answer -match '^(?i)y(es)?$') {
                        $correctedArgs = @($best)
                        if ($SimpleArgs.Count -gt 1) { $correctedArgs += $SimpleArgs[1..($SimpleArgs.Count - 1)] }
                        simple @correctedArgs
                        return
                    }
                }
            }
            Write-Host "Unknown command: $($SimpleArgs[0])"
        }
    }
}
) {
        $mcpAction = $matches[1].ToLowerInvariant()
        if ($mcpAction -eq "start") {
            if ($global:SimpleMcpJob -and $global:SimpleMcpJob.State -eq "Running") {
                Write-Host "SIMPLE MCP is already running at http://127.0.0.1:8765/"
                return
            }
            $global:SimpleMcpJob = Start-Job -ArgumentList 8765 -ScriptBlock {
                param($Port)
                $listener = New-Object System.Net.HttpListener
                $listener.Prefixes.Add("http://127.0.0.1:$Port/")
                try {
                    $listener.Start()
                    while ($listener.IsListening) {
                        $context = $listener.GetContext()
                        try {
                            $request = $context.Request
                            $response = $context.Response
                            $response.Headers["Access-Control-Allow-Origin"] = "http://127.0.0.1"
                            if ($request.HttpMethod -eq "OPTIONS") { $response.StatusCode = 204; $response.Close(); continue }
                            $reader = New-Object System.IO.StreamReader($request.InputStream,$request.ContentEncoding)
                            $raw = $reader.ReadToEnd(); $reader.Dispose()
                            $rpc = $null
                            if ($raw) { $rpc = $raw | ConvertFrom-Json }
                            $result = $null
                            if ($rpc.method -eq "initialize") {
                                $result = @{protocolVersion="2024-11-05";capabilities=@{tools=@{}};serverInfo=@{name="SIMPLE Windows";version="3.7.4"}}
                            } elseif ($rpc.method -eq "ping") {
                                $result = @{}
                            } elseif ($rpc.method -eq "tools/list") {
                                $result = @{tools=@(
                                    @{name="simple_print";description="Print text through SIMPLE.";inputSchema=@{type="object";properties=@{text=@{type="string"}};required=@("text")}},
                                    @{name="simple_time";description="Get the current local time.";inputSchema=@{type="object";properties=@{}}},
                                    @{name="simple_files";description="List files in the current server working directory.";inputSchema=@{type="object";properties=@{}}},
                                    @{name="simple_drives";description="List available Windows filesystem drives.";inputSchema=@{type="object";properties=@{}}},
                                    @{name="simple_version";description="Get the SIMPLE PowerShell profile version.";inputSchema=@{type="object";properties=@{}}}
                                )}
                            } elseif ($rpc.method -eq "tools/call") {
                                $toolName = [string]$rpc.params.name
                                $argsObject = $rpc.params.arguments
                                switch ($toolName) {
                                    "simple_print" { $output = [string]$argsObject.text }
                                    "simple_time" { $output = (Get-Date).ToString("F") }
                                    "simple_files" { $output = (Get-ChildItem -Force -ErrorAction SilentlyContinue | Select-Object Mode,Length,Name | Format-Table -AutoSize | Out-String) }
                                    "simple_drives" { $output = (Get-PSDrive -PSProvider FileSystem | Select-Object Name,Root,Used,Free | Format-Table -AutoSize | Out-String) }
                                    "simple_version" { $output = "SIMPLE Windows 3.7.4" }
                                    default { throw "Unknown SIMPLE MCP tool: $toolName" }
                                }
                                $result = @{content=@(@{type="text";text=[string]$output});isError=$false}
                            } elseif ($rpc.method -like "notifications/*") {
                                $response.StatusCode = 202; $response.Close(); continue
                            } else {
                                $result = $null
                            }
                            if ($null -ne $rpc.id) {
                                $payload = @{jsonrpc="2.0";id=$rpc.id;result=$result} | ConvertTo-Json -Depth 12 -Compress
                                $bytes = [System.Text.Encoding]::UTF8.GetBytes($payload)
                                $response.ContentType = "application/json"
                                $response.ContentEncoding = [System.Text.Encoding]::UTF8
                                $response.ContentLength64 = $bytes.Length
                                $response.OutputStream.Write($bytes,0,$bytes.Length)
                            } else { $response.StatusCode = 202 }
                            $response.Close()
                        } catch {
                            try {
                                $errorPayload = @{jsonrpc="2.0";id=$rpc.id;error=@{code=-32603;message=$_.Exception.Message}} | ConvertTo-Json -Depth 8 -Compress
                                $errorBytes = [System.Text.Encoding]::UTF8.GetBytes($errorPayload)
                                $context.Response.StatusCode = 500
                                $context.Response.ContentType = "application/json"
                                $context.Response.ContentLength64 = $errorBytes.Length
                                $context.Response.OutputStream.Write($errorBytes,0,$errorBytes.Length)
                                $context.Response.Close()
                            } catch {}
                        }
                    }
                } finally { if ($listener.IsListening) { $listener.Stop() }; $listener.Close() }
            }
            Start-Sleep -Milliseconds 350
            if ($global:SimpleMcpJob.State -eq "Running") { Write-Host "SIMPLE MCP server started: http://127.0.0.1:8765/" -ForegroundColor Green; Write-Host "Local-only tools: simple_print, simple_time, simple_files, simple_drives, simple_version" }
            else { Receive-Job -Job $global:SimpleMcpJob -Keep; Write-Host "SIMPLE MCP could not start." -ForegroundColor Red }
        } elseif ($mcpAction -eq "stop") {
            if ($global:SimpleMcpJob) { Stop-Job -Job $global:SimpleMcpJob -ErrorAction SilentlyContinue; Remove-Job -Job $global:SimpleMcpJob -Force -ErrorAction SilentlyContinue; $global:SimpleMcpJob = $null }
            Write-Host "SIMPLE MCP stopped."
        } elseif ($mcpAction -eq "status") {
            if ($global:SimpleMcpJob -and $global:SimpleMcpJob.State -eq "Running") { Write-Host "SIMPLE MCP is running at http://127.0.0.1:8765/" } else { Write-Host "SIMPLE MCP is stopped." }
        } else {
            Write-Host "SIMPLE MCP tools:"
            Write-Host " - simple_print"
            Write-Host " - simple_time"
            Write-Host " - simple_files"
            Write-Host " - simple_drives"
            Write-Host " - simple_version"
        }
        return
    }
    if ($english -match '(?i)^timeline 100$') { simple update timeline; return }
    if ($english -match '(?i)^Artist Block$') { simple open browser 'Artist Block'; return }
    if ($english -match '(?i)^fried peanut butter banana sandwich$') { simple open browser 'ALF fried peanut butter banana sandwich'; return }
    if ($english -match '(?i)^why are you eating a deep fried peanut butter banana sandwich$') { simple open browser 'Uzi N sandwich question'; return }
    if ($english -match '^(?i)create html page (.+?) with (.+)$') {
        $pageTitle = [System.Net.WebUtility]::HtmlEncode($matches[1].Trim())
        $pageBody = [System.Net.WebUtility]::HtmlEncode($matches[2].Trim())
        $html = "<!doctype html><html><head><meta charset='utf-8'><meta name='viewport' content='width=device-width,initial-scale=1'><title>$pageTitle</title></head><body style='font-family:Segoe UI,Arial;background:#101827;color:#f5f7fb;padding:40px'><main style='max-width:800px;margin:auto;padding:28px;background:#1c293b;border-radius:14px'><h1 style='color:#8ee6b2'>$pageTitle</h1><p>$pageBody</p></main></body></html>"
        $folder = Join-Path $env:USERPROFILE "Documents\Simple Pages"
        New-Item -ItemType Directory -Path $folder -Force | Out-Null
        $fileName = ([System.Net.WebUtility]::HtmlDecode($pageTitle) -replace '[\\/:*?"<>|]', '').Trim()
        if (!$fileName) { $fileName = "Simple Page" }
        $pagePath = Join-Path $folder ($fileName + ".html")
        $number = 2
        while (Test-Path -LiteralPath $pagePath) { $pagePath = Join-Path $folder ($fileName + "-$number.html"); $number++ }
        [IO.File]::WriteAllText($pagePath, $html, (New-Object System.Text.UTF8Encoding($false)))
        Write-Host "HTML page created: $pagePath" -ForegroundColor Green
        simple open browser $pagePath
        return
    }
    if ($english -match '^(?i)(help|show commands)$') {
        Write-Host ''
        Write-Host '================ SIMPLE COMMANDS 3.7.3 ================' -ForegroundColor Cyan
        Write-Host 'BASIC'
        Write-Host 'simple print [text] | simple say [text] | simple clear screen'
        Write-Host 'FILES'
        Write-Host 'simple show my files | simple show my folders | simple show my drives'
        Write-Host 'simple show files in [drive]: | simple show folders in [drive]:'
        Write-Host 'simple find a file called [name] in [drive]:'
        Write-Host 'simple create a folder called [name] in [drive]:'
        Write-Host 'simple open [drive]: | simple go to [drive]:'
        Write-Host 'simple open in simple [text file]'
        Write-Host 'simple make a game where [description]'
        Write-Host 'simple make a 2.5d game where [description]'
        Write-Host 'SYSTEM'
        Write-Host 'simple show running programs | simple show my computer info'
        Write-Host 'simple show wifi status | simple open notepad | simple open calculator'
        Write-Host 'VECTOR AND WINDOWS'
        Write-Host 'simple vector ip [address] | simple open window [HTML file path]'
        Write-Host 'LOCALHOST'
        Write-Host 'simple localhost start [port] | simple localhost stop [port] | simple localhost status [port]'
        Write-Host 'UPDATES'
        Write-Host 'simple offline | simple online | simple update | simple update timeline'
        Write-Host 'simple version | simple open browser [URL or search]'
        Write-Host 'simple browser restore on/off | simple browser session status'
        Write-Host 'simple forget last tab | simple create html page [title] with [text]'
        Write-Host 'SCRIPTS'
        Write-Host 'simple run [path to .smp file]'
        Write-Host '=======================================================' -ForegroundColor Cyan
        return
    }
    if ($english -match '^(?i)(show my drives|show drives)$') {
        Get-PSDrive -PSProvider FileSystem | Select-Object Name,Root,Used,Free | Format-Table -AutoSize
        return
    }
    if ($english -match '^(?i)(show my files|show files)$') {
        Get-ChildItem -LiteralPath (Get-Location).Path -Force -ErrorAction SilentlyContinue | Select-Object Mode,Length,Name | Format-Table -AutoSize
        return
    }
    if ($english -match '^(?i)show files in ([A-Za-z]:)$') {
        $driveRoot = $matches[1] + "\"
        if (Test-Path -LiteralPath $driveRoot -PathType Container) {
            Get-ChildItem -LiteralPath $driveRoot -Force -ErrorAction SilentlyContinue | Select-Object Mode,Length,Name | Format-Table -AutoSize
        } else { Write-Host "Drive unavailable: $driveRoot" }
        return
    }
    if ($english -match '^(?i)show folders in ([A-Za-z]:)$') {
        $driveRoot = $matches[1] + "\"
        if (Test-Path -LiteralPath $driveRoot -PathType Container) {
            Get-ChildItem -LiteralPath $driveRoot -Directory -Force -ErrorAction SilentlyContinue | Select-Object Name,FullName | Format-Table -AutoSize
        } else { Write-Host "Drive unavailable: $driveRoot" }
        return
    }
    if ($english -match '^(?i)(show my folders|show folders)$') {
        Get-ChildItem -LiteralPath (Get-Location).Path -Directory -Force -ErrorAction SilentlyContinue | Select-Object Name,FullName | Format-Table -AutoSize
        return
    }
    if ($english -match '^(?i)(show running programs|show my programs)$') {
        Get-Process | Sort-Object ProcessName | Select-Object ProcessName,Id | Format-Table -AutoSize
        return
    }
    if ($english -match '^(?i)open in simple (.+)$') {
        $textPath = $matches[1].Trim().Trim('"')
        if ([IO.Path]::GetExtension($textPath).ToLowerInvariant() -ne ".txt") {
            Write-Host "SIMPLE viewer opens .txt files only."
        } elseif (!(Test-Path -LiteralPath $textPath -PathType Leaf)) {
            Write-Host "Text file not found: $textPath"
        } else {
            try {
                $resolvedTextPath = (Resolve-Path -LiteralPath $textPath -ErrorAction Stop).Path
                $textContent = [IO.File]::ReadAllText($resolvedTextPath)
                Write-Host ""
                Write-Host ("--- " + [IO.Path]::GetFileName($resolvedTextPath) + " ---")
                if ([string]::IsNullOrEmpty($textContent)) { Write-Host "(This file is empty.)" }
                else { Write-Host $textContent }
                Write-Host ("--- End of file ---")
            } catch { Write-Host "Could not open text file: $($_.Exception.Message)" }
        }
        return
    }
    if ($english -match '^(?i)open ([A-Za-z]:)$') {
        $driveRoot = $matches[1] + "\"
        if (Test-Path -LiteralPath $driveRoot -PathType Container) { Start-Process -FilePath explorer.exe -ArgumentList $driveRoot }
        else { Write-Host "Drive unavailable: $driveRoot" }
        return
    }
    if ($english -match '^(?i)go to ([A-Za-z]:)$') {
        $driveRoot = $matches[1] + "\"
        if (Test-Path -LiteralPath $driveRoot -PathType Container) {
            Set-Location -LiteralPath $driveRoot
            Write-Host ("Current folder: " + (Get-Location).Path)
        } else { Write-Host "Drive unavailable: $driveRoot" }
        return
    }
    if ($english -match '^(?i)create a folder called (.+?)(?: in ([A-Za-z]:))?$') {
        $folderName = $matches[1].Trim().Trim('"')
        $targetRoot = if ($matches[2]) { $matches[2] + "\" } else { (Get-Location).Path }
        if ([string]::IsNullOrWhiteSpace($folderName) -or $folderName -match '[\\/:*?"<>|]') {
            Write-Host "Invalid folder name."
        } elseif (!(Test-Path -LiteralPath $targetRoot -PathType Container)) {
            Write-Host "Location unavailable: $targetRoot"
        } else {
            $targetPath = Join-Path -Path $targetRoot -ChildPath $folderName
            if (Test-Path -LiteralPath $targetPath) { Write-Host "Already exists: $targetPath" }
            else {
                try {
                    New-Item -ItemType Directory -Path $targetPath -ErrorAction Stop | Out-Null
                    Write-Host "Created: $targetPath"
                } catch { Write-Host "Could not create folder: $($_.Exception.Message)" }
            }
        }
        return
    }
    if ($english -match '^(?i)find a file called (.+?) in ([A-Za-z]:)$') {
        $fileName = $matches[1].Trim().Trim('"')
        $searchRoot = $matches[2] + "\"
        if (!(Test-Path -LiteralPath $searchRoot -PathType Container)) { Write-Host "Drive unavailable: $searchRoot" }
        elseif ([string]::IsNullOrWhiteSpace($fileName) -or $fileName -match '[\\/:*?"<>|]') { Write-Host "Invalid file name." }
        else {
            Get-ChildItem -LiteralPath $searchRoot -File -Filter $fileName -Recurse -ErrorAction SilentlyContinue |
                Select-Object -First 100 FullName
        }
        return
    }
    if ($english -match '^(?i)open notepad$') { Start-Process -FilePath notepad.exe; return }
    if ($english -match '^(?i)open calculator$') { Start-Process -FilePath calc.exe; return }
    if ($english -match '^(?i)(what time is it|show the time)$') { Get-Date; return }
    if ($english -match '^(?i)show my computer info$') {
        try { Get-CimInstance Win32_OperatingSystem | Select-Object Caption,Version,OSArchitecture | Format-List } catch { Write-Host "Could not read Windows information." }
        try { Get-CimInstance Win32_Processor | Select-Object Name,NumberOfCores | Format-List } catch { Write-Host "Could not read processor information." }
        return
    }
    if ($english -match '^(?i)show wifi status$') {
        if (Get-Command Get-NetAdapter -ErrorAction SilentlyContinue) {
            Get-NetAdapter | Where-Object { $_.Name -match "Wi-?Fi|Wireless" } | Select-Object Name,Status,LinkSpeed | Format-Table -AutoSize
        } else { netsh wlan show interfaces }
        return
    }
    if ($english -match '^(?i)say (.*)$') { Write-Host $matches[1]; return }
    if ($english -match '^(?i)clear screen$') { Clear-Host; return }
    if (!$SimpleArgs) {
        Write-Host ''
        Write-Host '================ SIMPLE COMMANDS 3.7.3 ================' -ForegroundColor Cyan
        Write-Host 'BASIC'
        Write-Host 'simple print [text] | simple say [text] | simple clear screen'
        Write-Host 'FILES'
        Write-Host 'simple show my files | simple show my folders | simple show my drives'
        Write-Host 'simple show files in [drive]: | simple show folders in [drive]:'
        Write-Host 'simple find a file called [name] in [drive]:'
        Write-Host 'simple create a folder called [name] in [drive]:'
        Write-Host 'simple open [drive]: | simple go to [drive]:'
        Write-Host 'simple open in simple [text file]'
        Write-Host 'SYSTEM'
        Write-Host 'simple show running programs | simple show my computer info'
        Write-Host 'simple show wifi status | simple open notepad | simple open calculator'
        Write-Host 'VECTOR AND WINDOWS'
        Write-Host 'simple vector ip [address] | simple open window [HTML file path]'
        Write-Host 'LOCALHOST'
        Write-Host 'simple localhost start [port] | simple localhost stop [port] | simple localhost status [port]'
        Write-Host 'UPDATES'
        Write-Host 'simple update | simple update timeline | simple offline | simple online'
        Write-Host 'SCRIPTS'
        Write-Host 'simple run [path to .smp file]'
        Write-Host '=======================================================' -ForegroundColor Cyan
        return
    }

    switch ($SimpleArgs[0].ToLower()) {

        "print" {
            if ($SimpleArgs.Count -gt 1) {
                $SimpleArgs[1..($SimpleArgs.Count - 1)] -join " "
            }
        }

        "vector" {
            if ($SimpleArgs.Count -ge 3 -and $SimpleArgs[1] -eq "ip") {
                $global:SimpleVectorIP = $SimpleArgs[2]
                Write-Host "Vector IP: $global:SimpleVectorIP"
            }
            else {
                Write-Host "Usage: simple vector ip <address>"
            }
        }

        "open" {
            if ($SimpleArgs.Count -lt 3 -or $SimpleArgs[1].ToLower() -ne "window") {
                Write-Host "Usage: simple open window <HTML file path or localhost URL>"
                return
            }

            $windowTarget = ($SimpleArgs[2..($SimpleArgs.Count - 1)] -join " ").Trim().Trim('"')
            $navigateTarget = $null
            $targetUri = $null

            if ([Uri]::TryCreate($windowTarget, [UriKind]::Absolute, [ref]$targetUri) -and $targetUri.Scheme -match '^https?$') {
                if ($targetUri.IsLoopback) {
                    $navigateTarget = $targetUri.AbsoluteUri
                } else {
                    Write-Host "SIMPLE windows only open local files or localhost addresses."
                    return
                }
            } else {
                if (!(Test-Path -LiteralPath $windowTarget -PathType Leaf)) {
                    Write-Host "HTML file not found: $windowTarget"
                    return
                }
                $resolvedPath = (Resolve-Path -LiteralPath $windowTarget).Path
                if ([IO.Path]::GetExtension($resolvedPath).ToLower() -notin @(".html", ".htm")) {
                    Write-Host "Please select an .html or .htm file."
                    return
                }
                $navigateTarget = ([Uri]$resolvedPath).AbsoluteUri
            }

            try {
                Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
                Add-Type -AssemblyName System.Drawing -ErrorAction Stop
                [System.Windows.Forms.Application]::EnableVisualStyles()
                $window = New-Object System.Windows.Forms.Form
                $window.Text = "SIMPLE - Localhost"
                $window.StartPosition = "CenterScreen"
                $window.Size = New-Object System.Drawing.Size(1100, 760)
                $window.MinimumSize = New-Object System.Drawing.Size(500, 350)
                $viewer = New-Object System.Windows.Forms.WebBrowser
                $viewer.Dock = [System.Windows.Forms.DockStyle]::Fill
                $viewer.ScriptErrorsSuppressed = $true
                $viewer.IsWebBrowserContextMenuEnabled = $true
                $viewer.WebBrowserShortcutsEnabled = $true
                $window.Controls.Add($viewer)
                # Navigate after the form is shown so the WebBrowser control has a valid window handle.
                $window.Add_Shown({ $viewer.Navigate($navigateTarget) })
                [void]$window.ShowDialog()
                $window.Dispose()
                $viewer.Dispose()
            } catch {
                Write-Host "Could not open the SIMPLE window: $($_.Exception.Message)"
            }
        }

        "update" {
            if ($global:SimpleOfflineMode) {
                Write-Host "SIMPLE is OFFLINE. The update command is unavailable in offline mode." -ForegroundColor Yellow
                Write-Host "Connect to the internet, then type: simple online"
                return
            }
            if ($SimpleArgs.Count -ge 2 -and $SimpleArgs[1].ToLower() -eq "timeline") {
                Write-Host "Loading SIMPLE version timeline..."
                try {
                    $historyUrl = "https://api.github.com/repos/kennymonster454/simple/commits?path=Microsoft.PowerShell_profile.ps1&per_page=100"
                    $history = Invoke-RestMethod -Uri $historyUrl -Headers @{
                        "User-Agent" = "SIMPLE-Updater"
                        "Accept" = "application/vnd.github+json"
                    } -ErrorAction Stop

                    if (!$history -or $history.Count -eq 0) {
                        throw "GitHub returned no version history."
                    }

                    $choices = @()
                    foreach ($entry in $history) {
                        if (!$entry.sha) { continue }
                        $shortSha = ([string]$entry.sha).Substring(0, 7)
                        $message = [string]$entry.commit.message
                        $message = ($message -split "`n", 2)[0]
                        $date = ([DateTime]$entry.commit.author.date).ToLocalTime().ToString("yyyy-MM-dd HH:mm")
                        $choices += [PSCustomObject]@{
                            Sha = [string]$entry.sha
                            ShortSha = $shortSha
                            Message = $message
                            Date = $date
                        }
                    }

                    Write-Host ""
                    Write-Host "SIMPLE VERSION TIMELINE"
                    for ($i = 0; $i -lt $choices.Count; $i++) {
                        Write-Host ("[{0}] {1} | {2} | {3}" -f ($i + 1), $choices[$i].Date, $choices[$i].ShortSha, $choices[$i].Message)
                    }
                    Write-Host "[0] Cancel"
                    $selection = Read-Host "Choose a version"

                    if ($selection -eq "100") {
                        Write-Host ""
                        Write-Host "SIMPLE TIMELINE 100 - THE DATABASE PRANK" -ForegroundColor Green
                        try {
                            Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
                            Add-Type -AssemblyName System.Drawing -ErrorAction Stop
                            [System.Windows.Forms.Application]::EnableVisualStyles()

                            # One contained window; fictional names only, no personal files are scanned.
                            $prank = New-Object System.Windows.Forms.Form
                            $prank.Text = "SIMPLE DATABASE TRANSFER"
                            $prank.StartPosition = "CenterScreen"
                            $prank.Size = New-Object System.Drawing.Size(760, 680)
                            $prank.MinimumSize = New-Object System.Drawing.Size(560, 420)
                            $prank.BackColor = [System.Drawing.Color]::FromArgb(5, 22, 12)
                            $heading = New-Object System.Windows.Forms.Label
                            $heading.Text = "100 FILES DETECTED - SENDING TO SIMPLE DATABASE..."
                            $heading.Location = New-Object System.Drawing.Point(16, 14)
                            $heading.Size = New-Object System.Drawing.Size(710, 34)
                            $heading.Font = New-Object System.Drawing.Font("Consolas", 13, [System.Drawing.FontStyle]::Bold)
                            $heading.ForeColor = [System.Drawing.Color]::Lime
                            $prank.Controls.Add($heading)

                            $list = New-Object System.Windows.Forms.Panel
                            $list.Location = New-Object System.Drawing.Point(16, 58)
                            $list.Size = New-Object System.Drawing.Size(710, 520)
                            $list.Anchor = "Top, Bottom, Left, Right"
                            $list.AutoScroll = $true
                            $list.BackColor = [System.Drawing.Color]::FromArgb(8, 32, 18)
                            $prank.Controls.Add($list)

                            $help = New-Object System.Windows.Forms.Form
                            $help.Text = "SIMPLE"
                            $help.StartPosition = "CenterScreen"
                            $help.Size = New-Object System.Drawing.Size(700, 520)
                            $help.BackColor = [System.Drawing.Color]::Black

                            $helpTitle = New-Object System.Windows.Forms.Label
                            $helpTitle.Text = "UH OH!" + [Environment]::NewLine + "HELP! HELP! HELP!" + [Environment]::NewLine + "SIMPLE IS LOSING CONTROL!"
                            $helpTitle.Location = New-Object System.Drawing.Point(18, 18)
                            $helpTitle.Size = New-Object System.Drawing.Size(650, 115)
                            $helpTitle.Font = New-Object System.Drawing.Font("Consolas", 22, [System.Drawing.FontStyle]::Bold)
                            $helpTitle.ForeColor = [System.Drawing.Color]::Red
                            $help.Controls.Add($helpTitle)

                            $helpText = New-Object System.Windows.Forms.Label
                            $helpText.Text = "JUST KIDDING. THE 100 FILES WERE FAKE." + [Environment]::NewLine + "NO PERSONAL FILES WERE READ OR CHANGED."
                            $helpText.Location = New-Object System.Drawing.Point(22, 155)
                            $helpText.Size = New-Object System.Drawing.Size(630, 100)
                            $helpText.Font = New-Object System.Drawing.Font("Consolas", 13, [System.Drawing.FontStyle]::Bold)
                            $helpText.ForeColor = [System.Drawing.Color]::Lime
                            $help.Controls.Add($helpText)

                            $done = New-Object System.Windows.Forms.Button
                            $done.Text = "OK, YOU GOT ME"
                            $done.Location = New-Object System.Drawing.Point(22, 390)
                            $done.Size = New-Object System.Drawing.Size(180, 42)
                            $done.Add_Click({ $help.Close() })
                            $help.Controls.Add($done)

                            for ($p = 1; $p -le 100; $p++) {
                                $row = New-Object System.Windows.Forms.Panel
                                $row.Location = New-Object System.Drawing.Point(8, (8 + (($p - 1) * 43)))
                                $row.Size = New-Object System.Drawing.Size(665, 38)
                                $row.BackColor = [System.Drawing.Color]::FromArgb(14, 48, 26)
                                $fileLabel = New-Object System.Windows.Forms.Label
                                $fileLabel.Text = ("FILE DETECTED: SIMPLE_FILE_{0:D3}.DAT  |  SENDING..." -f $p)
                                $fileLabel.Location = New-Object System.Drawing.Point(8, 5)
                                $fileLabel.Size = New-Object System.Drawing.Size(535, 28)
                                $fileLabel.Font = New-Object System.Drawing.Font("Consolas", 9, [System.Drawing.FontStyle]::Bold)
                                $fileLabel.ForeColor = [System.Drawing.Color]::Lime
                                $row.Controls.Add($fileLabel)

                                $closeButton = New-Object System.Windows.Forms.Button
                                $closeButton.Text = "X"
                                $closeButton.Location = New-Object System.Drawing.Point(575, 3)
                                $closeButton.Size = New-Object System.Drawing.Size(70, 30)
                                $closeAction = { $prank.Close(); [void]$help.ShowDialog() }.GetNewClosure()
                                $closeButton.Add_Click($closeAction)
                                $row.Controls.Add($closeButton)
                                $list.Controls.Add($row)
                            }

                            $closePrank = New-Object System.Windows.Forms.Button
                            $closePrank.Text = "CLOSE PRANK"
                            $closePrank.Location = New-Object System.Drawing.Point(16, 590)
                            $closePrank.Size = New-Object System.Drawing.Size(150, 38)
                            $closePrank.Anchor = "Bottom, Left"
                            $closePrank.Add_Click({ $prank.Close() })
                            $prank.Controls.Add($closePrank)

                            [void]$prank.ShowDialog()
                            $prank.Dispose()
                            $help.Dispose()
                        }
                        catch {
                            Write-Host "Timeline 100 prank could not open: $($_.Exception.Message)" -ForegroundColor Red
                        }
                        Write-Host "SIMPLE TIMELINE COMPLETE."
                        return
                    }
                    if ($selection -eq "0" -or [string]::IsNullOrWhiteSpace($selection)) {
                        Write-Host "Cancelled."
                        return
                    }

                    $number = 0
                    if (![int]::TryParse($selection, [ref]$number) -or $number -lt 1 -or $number -gt $choices.Count) {
                        throw "That is not a valid timeline number."
                    }

                    $chosen = $choices[$number - 1]
                    $historicalUrl = "https://raw.githubusercontent.com/kennymonster454/simple/$($chosen.Sha)/Microsoft.PowerShell_profile.ps1"
                    $historicalResponse = Invoke-WebRequest -Uri $historicalUrl -UseBasicParsing -ErrorAction Stop
                    $historicalCode = [string]$historicalResponse.Content

                    if ([string]::IsNullOrWhiteSpace($historicalCode) -or
                        $historicalCode -notmatch '(?m)^#\s*VERSION\s+\S+' -or
                        $historicalCode -notmatch '(?im)^function\s+simple\b') {
                        throw "That commit is not a SIMPLE profile."
                    }

                    $tokens = $null
                    $parseErrors = $null
                    [void][System.Management.Automation.Language.Parser]::ParseInput($historicalCode, [ref]$tokens, [ref]$parseErrors)
                    if ($parseErrors.Count -gt 0) {
                        throw "That saved version has a PowerShell syntax error: $($parseErrors[0].Message)"
                    }

                    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
                    $timelineBackup = "$profilePath.timeline-$stamp.backup"
                    $timelineTemp = "$profilePath.timeline-$stamp.tmp"
                    Copy-Item -LiteralPath $profilePath -Destination $timelineBackup -Force -ErrorAction Stop
                    [System.IO.File]::WriteAllText($timelineTemp, $historicalCode, (New-Object System.Text.UTF8Encoding($true)))

                    try {
                        [System.IO.File]::Copy($timelineTemp, $profilePath, $true)
                        . $profilePath
                    }
                    catch {
                        [System.IO.File]::Copy($timelineBackup, $profilePath, $true)
                        throw
                    }
                    finally {
                        Remove-Item -LiteralPath $timelineTemp -Force -ErrorAction SilentlyContinue
                    }

                    Write-Host "Restored SIMPLE version $($chosen.ShortSha)."
                    Write-Host "Backup: $timelineBackup"
                    Write-Host "Use 'simple update' to return to the latest version."
                }
                catch {
                    Write-Host "Timeline failed: $($_.Exception.Message)" -ForegroundColor Red
                }
                return
            }

            $startLocalhost = $false
            $startPort = 0

            if ($SimpleArgs.Count -ge 3 -and $SimpleArgs[1].ToLower() -eq "localhost") {
                if (![int]::TryParse($SimpleArgs[2], [ref]$startPort) -or $startPort -lt 1 -or $startPort -gt 65535) {
                    Write-Host "Usage: simple update localhost <port>"
                    return
                }
                $startLocalhost = $true
            }

            Write-Host "Checking for Simple updates..."

            $tempPath = "$profilePath.simple-update.tmp"
            $updateSucceeded = $false

            try {
                # Fetch the current main-branch file through GitHub's Contents API.
                # This avoids stale raw.githubusercontent.com cache responses.
                $apiUrl = "https://api.github.com/repos/$repository/contents/Microsoft.PowerShell_profile.ps1?ref=main"
                $apiResponse = Invoke-RestMethod -Uri $apiUrl -Headers @{
                    "User-Agent" = "SIMPLE-Updater"
                    "Accept" = "application/vnd.github+json"
                    "Cache-Control" = "no-cache"
                } -ErrorAction Stop

                if (!$apiResponse.content -or $apiResponse.encoding -ne "base64") {
                    throw "GitHub did not return the profile as base64 content."
                }
                $encodedContent = ([string]$apiResponse.content) -replace '\s', ''
                $newCode = [System.Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($encodedContent))
                if ([string]::IsNullOrWhiteSpace($newCode)) {
                    throw "GitHub returned an empty file."
                }

                # Check that the download is actually a SIMPLE profile.
                if ($newCode -notmatch '(?m)^#\s*VERSION\s+\S+' -or $newCode -notmatch '(?im)^function\s+simple\b') {
                    throw "The downloaded file is not a valid SIMPLE profile."
                }

                $onlineMatch = [regex]::Match($newCode, '(?m)^#\s*VERSION\s+(.+?)\s*$')
                $onlineVersion = $onlineMatch.Groups[1].Value.Trim()

                # Parse the entire download before touching the installed profile.
                $tokens = $null
                $parseErrors = $null
                [void][System.Management.Automation.Language.Parser]::ParseInput($newCode, [ref]$tokens, [ref]$parseErrors)
                if ($parseErrors.Count -gt 0) {
                    throw "The GitHub profile has a PowerShell syntax error: $($parseErrors[0].Message)"
                }

                if (!(Test-Path -LiteralPath $profilePath -PathType Leaf)) {
                    throw "The installed PowerShell profile was not found: $profilePath"
                }

                $installedCode = [System.IO.File]::ReadAllText($profilePath)
                $installedMatch = [regex]::Match($installedCode, '(?m)^#\s*VERSION\s+(.+?)\s*$')
                $installedVersion = if ($installedMatch.Success) { $installedMatch.Groups[1].Value.Trim() } else { "unknown" }

                # Compare the complete contents, not just the version label.
                $installedCompare = $installedCode.Replace("`r`n", "`n").TrimEnd()
                $downloadCompare = $newCode.Replace("`r`n", "`n").TrimEnd()

                if ($installedCompare -ceq $downloadCompare) {
                    Write-Host "Simple $installedVersion is already up to date."
                    $updateSucceeded = $true
                }
                else {
                    # Write and verify a temporary copy first.
                    [System.IO.File]::WriteAllText($tempPath, $newCode, (New-Object System.Text.UTF8Encoding($true)))
                    $tempCode = [System.IO.File]::ReadAllText($tempPath)
                    if ($tempCode.Replace("`r`n", "`n").TrimEnd() -cne $downloadCompare) {
                        throw "The temporary update file did not pass verification."
                    }

                    $tempTokens = $null
                    $tempErrors = $null
                    [void][System.Management.Automation.Language.Parser]::ParseInput($tempCode, [ref]$tempTokens, [ref]$tempErrors)
                    if ($tempErrors.Count -gt 0) {
                        throw "The temporary update file failed its syntax check."
                    }

                    # Back up the current profile before installing the verified update.
                    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
                    $updateBackup = "$profilePath.backup-$stamp"
                    Copy-Item -LiteralPath $profilePath -Destination $updateBackup -Force -ErrorAction Stop
                    try {
                        [System.IO.File]::Copy($tempPath, $profilePath, $true)
                        $finalCode = [System.IO.File]::ReadAllText($profilePath)
                        if ($finalCode.Replace("`r`n", "`n").TrimEnd() -cne $downloadCompare) { throw "The installed profile did not match the verified download." }
                    } catch {
                        [System.IO.File]::Copy($updateBackup, $profilePath, $true)
                        throw
                    }
                    Write-Host "Simple updated from $installedVersion to $onlineVersion!"
                    Write-Host "Backup: $updateBackup"
                    $updateSucceeded = $true
                }

                # Reload the profile in this function scope, then promote the new
                # SIMPLE function into global scope so it survives this call.
                . $profilePath
                $reloadedSimple = Get-Item -Path Function:\simple -ErrorAction Stop
                Set-Item -Path Function:\global:simple -Value $reloadedSimple.ScriptBlock -ErrorAction Stop
            }
            catch {
                Write-Host "Update failed: $($_.Exception.Message)" -ForegroundColor Red
                Write-Host "Your previous profile was kept."
            }
            finally {
                Remove-Item -LiteralPath $tempPath -Force -ErrorAction SilentlyContinue
            }

            if ($updateSucceeded -and $startLocalhost) {
                simple localhost start $startPort
            }
        }
        "localhost" {
            if ($SimpleArgs.Count -lt 3) {
                Write-Host "Usage: simple localhost start/stop/status <port>"
                return
            }

            $action = $SimpleArgs[1].ToLower()
            $port = 0
            if (![int]::TryParse($SimpleArgs[2], [ref]$port) -or $port -lt 1 -or $port -gt 65535) {
                Write-Host "Invalid port."
                return
            }

            if ($action -eq "start") {
                Write-Host ""
                Write-Host "Do you want to add an HTML file or keep the default?"
                Write-Host "Type 1 for HTML"
                Write-Host "Type 2 for default"
                $choice = Read-Host "SIMPLE"

                if ($choice -eq "1") {
                    Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
                    $dialog = New-Object System.Windows.Forms.OpenFileDialog
                    $dialog.Filter = "HTML files (*.html;*.htm)|*.html;*.htm"
                    $dialog.Title = "Select HTML file"
                    if ($dialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) {
                        Write-Host "Selection cancelled."
                        return
                    }
                    $localHtmlPath = $dialog.FileName
                }
                elseif ($choice -eq "2") {
                    $localFolder = Join-Path $env:LOCALAPPDATA "Simple\Localhost"
                    New-Item -ItemType Directory -Path $localFolder -Force -ErrorAction Stop | Out-Null
                    $localHtmlPath = Join-Path $localFolder "index.html"
                    $defaultHtml = @'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>SIMPLE</title>
<style>
*{box-sizing:border-box}
body{margin:0;background:#071b12;color:#eaffef;font-family:Segoe UI,Arial,sans-serif;line-height:1.55}
.top{background:linear-gradient(135deg,#087a3d,#16a34a);padding:34px 26px 30px;border-bottom:4px solid #5ee58b}
.wrap{max-width:980px;margin:0 auto;padding:26px 22px}
.brand{font-size:38px;font-weight:800;letter-spacing:2px;margin:0;color:white}
.tag{margin:5px 0 0;color:#d8ffe4;font-size:16px}
h2{color:#86efac;margin:0 0 14px;font-size:22px}
.panel{background:#102b1d;border:1px solid #236b43;border-radius:12px;padding:20px;margin:0 0 20px}
.grid{display:flex;flex-wrap:wrap;gap:12px}
.item{flex:1 1 260px;background:#0a2116;border:1px solid #205b39;border-radius:9px;padding:13px}
code{color:#a7f3c0;background:#153c27;padding:3px 6px;border-radius:5px;font-family:Consolas,monospace}
p{margin:7px 0;color:#d5eadd}
.foot{color:#8db69a;font-size:13px;text-align:center;padding:8px}
</style>
</head>
<body>
<header class="top"><div class="wrap"><h1 class="brand">SIMPLE</h1><p class="tag">Your local SIMPLE command center</p></div></header>
<main class="wrap">
<section class="panel"><h2>Welcome</h2><p>SIMPLE is a small command language created by Kenny. This page is stored and opened directly on your PC.</p><p><strong style="color:#86efac">Local window: running</strong></p></section>
<section class="panel"><h2>Commands</h2><div class="grid">
<div class="item"><code>simple print &lt;text&gt;</code><p>Prints text in PowerShell.</p></div>
<div class="item"><code>simple vector ip &lt;address&gt;</code><p>Stores your Vector's IP address.</p></div>
<div class="item"><code>simple open window &lt;HTML path&gt;</code><p>Opens a local HTML page in a SIMPLE desktop window.</p></div>
<div class="item"><code>simple localhost start &lt;port&gt;</code><p>Opens this local page in a desktop window. No web server or internet is used.</p></div>
<div class="item"><code>simple offline</code><p>Switches SIMPLE to offline mode. Local commands keep working.</p></div>
<div class="item"><code>simple online</code><p>Restores internet-dependent commands such as updates.</p></div>
<div class="item"><code>simple update</code><p>Checks GitHub and updates SIMPLE. Internet required.</p></div>
</div></section>
<section class="panel"><h2>SIMPLE Updates</h2><p>To view the version history, run <code>simple update timeline</code> in PowerShell while online.</p></section>
<div class="foot">SIMPLE &bull; Local desktop interface &bull; Runs directly from your PC</div>
</main>
</body>
</html>
'@
                    [System.IO.File]::WriteAllText($localHtmlPath, $defaultHtml, [System.Text.UTF8Encoding]::new($false))
                }
                else {
                    Write-Host "Invalid choice."
                    return
                }

                if (!(Test-Path -LiteralPath $localHtmlPath -PathType Leaf)) {
                    Write-Host "HTML file not found: $localHtmlPath"
                    return
                }

                Write-Host "Opening SIMPLE's local desktop window..."
                Write-Host "No localhost server is started. No internet is required."
                simple open window $localHtmlPath
            }
            elseif ($action -eq "stop") {
                Write-Host "SIMPLE localhost is a local desktop window, not a server."
                Write-Host "Close the SIMPLE window to finish it."
            }
            elseif ($action -eq "status") {
                Write-Host "SIMPLE localhost uses a local HTML file and desktop window."
                Write-Host "No TCP server or internet connection is used."
            }
            else {
                Write-Host "Unknown localhost command."
            }
        }

        default {
            if (!$global:SimpleCorrectionDeclined) {
                $validCommands = @("print","vector","open","show","go","create","find","say","clear","update","localhost","offline","online","run","help")
                $typed = $SimpleArgs[0].ToLowerInvariant()
                $best = $null
                $bestDistance = 99
                foreach ($candidate in $validCommands) {
                    $previous = 0..$candidate.Length | ForEach-Object { $_ }
                    for ($i = 1; $i -le $typed.Length; $i++) {
                        $current = New-Object int[] ($candidate.Length + 1)
                        $current[0] = $i
                        for ($j = 1; $j -le $candidate.Length; $j++) {
                            $cost = if ($typed[$i - 1] -eq $candidate[$j - 1]) { 0 } else { 1 }
                            $current[$j] = [Math]::Min([Math]::Min($current[$j - 1] + 1, $previous[$j] + 1), $previous[$j - 1] + $cost)
                        }
                        $previous = $current
                    }
                    $distance = $previous[$candidate.Length]
                    if ($distance -lt $bestDistance) { $bestDistance = $distance; $best = $candidate }
                }
                if ($best -and $bestDistance -le 2) {
                    $answer = Read-Host ("Unknown command '" + $typed + "'. Did you mean '" + $best + "'? (Y/N)")
                    if ($answer -match '^(?i)y(es)?$') {
                        $correctedArgs = @($best)
                        if ($SimpleArgs.Count -gt 1) { $correctedArgs += $SimpleArgs[1..($SimpleArgs.Count - 1)] }
                        simple @correctedArgs
                        return
                    }
                }
            }
            Write-Host "Unknown command: $($SimpleArgs[0])"
        }
    }
}
) { $target = "https://" + $target }
            else { $target = "https://www.google.com/search?q=" + [Uri]::EscapeDataString($target) }
        }
        try { $browser.Navigate($target) } catch { [System.Windows.Forms.MessageBox]::Show("Could not navigate: " + $_.Exception.Message,"SIMPLE Browser") | Out-Null }
    }.GetNewClosure()
    $go.Add_Click($navigate)
    $address.Add_KeyDown({ if ($_.KeyCode -eq [System.Windows.Forms.Keys]::Enter) { & $navigate; $_.SuppressKeyPress = $true } }.GetNewClosure())
    $back.Add_Click({ if ($browser.CanGoBack) { $browser.GoBack() } }.GetNewClosure())
    $forward.Add_Click({ if ($browser.CanGoForward) { $browser.GoForward() } }.GetNewClosure())
    $reload.Add_Click({ $browser.Refresh() }.GetNewClosure())
    $home.Add_Click({ $browser.Navigate("https://www.google.com/") }.GetNewClosure())
    $browser.Add_Navigated({ if ($browser.Url) { $address.Text = $browser.Url.AbsoluteUri } }.GetNewClosure())
    $browser.Add_DocumentCompleted({
        if ($browser.Url) { $address.Text = $browser.Url.AbsoluteUri }
        if ($saved -and $saved.restore -and $saved.lastUrl -eq $browser.Url.AbsoluteUri -and $browser.Document -and $browser.Document.Body) {
            try { $browser.Document.Window.ScrollTo([int]$saved.scrollX,[int]$saved.scrollY) } catch {}
        }
    }.GetNewClosure())
    $saveSession = {
        try {
            $x = 0; $y = 0
            if ($browser.Document -and $browser.Document.Body) {
                $x = [int]$browser.Document.Body.ScrollLeft
                $y = [int]$browser.Document.Body.ScrollTop
                if ($y -eq 0 -and $browser.Document.DocumentElement) { $y = [int]$browser.Document.DocumentElement.ScrollTop }
                if ($x -eq 0 -and $browser.Document.DocumentElement) { $x = [int]$browser.Document.DocumentElement.ScrollLeft }
            }
            $restore = $true
            if ($saved -and $saved.PSObject.Properties.Name -contains "restore") { $restore = [bool]$saved.restore }
            $url = if ($browser.Url) { $browser.Url.AbsoluteUri } else { $StartUrl }
            [ordered]@{restore=$restore;lastUrl=$url;scrollX=$x;scrollY=$y;updated=(Get-Date).ToString("o")} |
                ConvertTo-Json | Set-Content -LiteralPath $SessionPath -Encoding UTF8
        } catch {}
    }.GetNewClosure()
    $timer = New-Object System.Windows.Forms.Timer
    $timer.Interval = 1200
    $timer.Add_Tick($saveSession)
    $timer.Start()
    $form.Add_FormClosing({ & $saveSession; $timer.Stop(); $timer.Dispose() }.GetNewClosure())
    $form.Add_Shown({
        $address.Text = $StartUrl
        if ($StartUrl) { $browser.Navigate($StartUrl) }
    }.GetNewClosure())
    [void]$form.ShowDialog()
    $form.Dispose()
    $browser.Dispose()
}
function Show-SimpleDesktop {
    Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
    Add-Type -AssemblyName System.Drawing -ErrorAction Stop
    [System.Windows.Forms.Application]::EnableVisualStyles()
    $form = New-Object System.Windows.Forms.Form
    $form.Text = "SIMPLE OS - Windows Edition"
    $form.StartPosition = "CenterScreen"
    $form.Size = New-Object System.Drawing.Size(760,520)
    $form.MinimumSize = New-Object System.Drawing.Size(600,420)
    $form.BackColor = [System.Drawing.Color]::FromArgb(12,28,20)
    $heading = New-Object System.Windows.Forms.Label
    $heading.Text = "SIMPLE OS"
    $heading.ForeColor = [System.Drawing.Color]::FromArgb(130,245,170)
    $heading.Font = New-Object System.Drawing.Font("Segoe UI",26,[System.Drawing.FontStyle]::Bold)
    $heading.Location = New-Object System.Drawing.Point(28,22)
    $heading.Size = New-Object System.Drawing.Size(650,48)
    $sub = New-Object System.Windows.Forms.Label
    $sub.Text = "Windows desktop launcher | Simple PowerShell profile"
    $sub.ForeColor = [System.Drawing.Color]::White
    $sub.Location = New-Object System.Drawing.Point(32,76)
    $sub.Size = New-Object System.Drawing.Size(650,28)
    $form.Controls.AddRange(@($heading,$sub))
    $actions = @(
        @{Text="Simple Browser";Command="browser"},
        @{Text="File Explorer";Command="files"},
        @{Text="Notepad";Command="notepad"},
        @{Text="Calculator";Command="calculator"},
        @{Text="System Info";Command="info"},
        @{Text="Commands / Help";Command="help"}
    )
    $y = 125
    foreach ($item in $actions) {
        $button = New-Object System.Windows.Forms.Button
        $button.Text = $item.Text
        $button.Location = New-Object System.Drawing.Point(32,$y)
        $button.Size = New-Object System.Drawing.Size(210,42)
        $button.BackColor = [System.Drawing.Color]::FromArgb(27,68,45)
        $button.ForeColor = [System.Drawing.Color]::White
        $button.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
        $actionName = $item.Command
        $button.Add_Click({
            switch ($actionName) {
                "browser" { simple open browser }
                "files" { Start-Process explorer.exe }
                "notepad" { simple open notepad }
                "calculator" { simple open calculator }
                "info" { simple show my computer info }
                "help" { simple help }
            }
        }.GetNewClosure())
        $form.Controls.Add($button)
        $y += 52
    }
    $note = New-Object System.Windows.Forms.Label
    $note.Text = "This is the Windows desktop equivalent of the Android Simple OS launcher."
    $note.ForeColor = [System.Drawing.Color]::FromArgb(190,220,200)
    $note.Location = New-Object System.Drawing.Point(270,135)
    $note.Size = New-Object System.Drawing.Size(430,70)
    $form.Controls.Add($note)
    [void]$form.ShowDialog()
    $form.Dispose()
}

function simple {
    param(
        [Parameter(ValueFromRemainingArguments=$true)]
        [string[]]$SimpleArgs
    )

    if ($null -eq $global:SimpleServers) {
        $global:SimpleServers = @{}
    }
    $profilePath = $PROFILE
    $repository = "kennymonster454/simple"
    $updateUrl = "https://raw.githubusercontent.com/$repository/main/Microsoft.PowerShell_profile.ps1"

    # SIMPLE .smp script runner (Windows PowerShell 5.1).
    # .spe files continue to the SPE game runner below.
    if ($SimpleArgs.Count -ge 2 -and $SimpleArgs[0].ToLowerInvariant() -eq "run") {
        $scriptPath = ($SimpleArgs[1..($SimpleArgs.Count - 1)] -join " ").Trim().Trim('"')
        $scriptExtension = [IO.Path]::GetExtension($scriptPath).ToLowerInvariant()
        if ($scriptExtension -eq ".smp") {
            if (!(Test-Path -LiteralPath $scriptPath -PathType Leaf)) {
                Write-Host "SMP file not found: $scriptPath"
                return
            }
            try {
                foreach ($scriptLine in [IO.File]::ReadAllLines((Resolve-Path -LiteralPath $scriptPath).Path)) {
                    $trimmedLine = $scriptLine.Trim()
                    if ($trimmedLine -and !$trimmedLine.StartsWith("#")) {
                        Write-Host ("> " + $trimmedLine) -ForegroundColor DarkGray
                        simple $trimmedLine
                    }
                }
            } catch {
                Write-Host "Could not run SMP file: $($_.Exception.Message)"
            }
            return
        }
    }

    # Ask before correcting likely command typos. Paths, filenames, and say-text are left alone.
    $global:SimpleCorrectionDeclined = $false
    if ($SimpleArgs.Count -gt 0 -and $SimpleArgs[0] -notmatch '^(?i)say$') {
        $fixes = @{
            "shwo"="show"; "sho"="show"; "opn"="open"; "opne"="open";
            "flies"="files"; "fiels"="files"; "drivs"="drives";
            "foldrs"="folders"; "folers"="folders"; "progams"="programs";
            "calclator"="calculator"; "calculater"="calculator";
            "notpad"="notepad"; "creat"="create"; "foler"="folder";
            "tim"="time"; "comand"="command"; "comands"="commands";
            "prnit"="print"; "pritn"="print"; "vektor"="vector";
            "udpate"="update"; "updte"="update"; "locahost"="localhost"; "locahostt"="localhost"; "caluclator"="calculator"; "calcualtor"="calculator"; "fliles"="files"; "drvie"="drive"; "foldre"="folder"; "cretae"="create"; "shwoe"="show"; "commad"="command"; "brower"="browser"; "broser"="browser"; "browsr"="browser"; "brwoser"="browser"; "browesr"="browser"; "oen"="open"; "oepn"="open"; "oppen"="open"; "sowh"="show"; "showw"="show"; "flie"="file"; "fiel"="file"; "fieles"="files"; "fiiles"="files"; "foldr"="folder"; "foldres"="folders"; "drve"="drive"; "driev"="drive"; "progam"="program"; "progrmas"="programs"; "prgrams"="programs"; "calcuator"="calculator"; "notepd"="notepad"; "notepaad"="notepad"; "craete"="create"; "ceate"="create"; "commnads"="commands"; "updat"="update"; "updae"="update"; "localhst"="localhost"; "locla host"="localhost"; "tiem"="time"; "tme"="time"; "pirnt"="print"; "vecotr"="vector"; "vecter"="vector"; "htmls"="html"; "htlm"="html"; "htmll"="html"; "calender"="calendar"; "seach"="search"; "serach"="search"; "settngs"="settings"
        }
        $candidateIndexes = @(0)
        if ($SimpleArgs.Count -gt 1 -and $SimpleArgs[0].ToLowerInvariant() -in @("show","open","go","create","find")) { $candidateIndexes += 1 }
        foreach ($index in $candidateIndexes) {
            if ($index -ge $SimpleArgs.Count) { continue }
            $word = $SimpleArgs[$index].ToLowerInvariant()
            if ($fixes.ContainsKey($word)) {
                $suggestion = $fixes[$word]
                $answer = Read-Host ("Did you mean '" + $suggestion + "' instead of '" + $word + "'? (Y/N)")
                if ($answer -match '^(?i)y(es)?$') {
                    $SimpleArgs[$index] = $suggestion
                    Write-Host ("SIMPLE corrected: " + $word + " -> " + $suggestion) -ForegroundColor Yellow
                } else {
                    $global:SimpleCorrectionDeclined = $true
                }
            }
        }
    }

    $english = ($SimpleArgs -join " ").Trim()

    # Online/offline mode is a session setting. Local commands remain usable offline.
    if ($null -eq $global:SimpleOfflineMode) { $global:SimpleOfflineMode = $false }
    if ($english -match '^(?i)offline$') {
        $global:SimpleOfflineMode = $true
        Write-Host "SIMPLE is now OFFLINE." -ForegroundColor Yellow
        Write-Host "Local commands remain available. Updates are disabled until you type: simple online"
        return
    }
    if ($english -match '^(?i)online$') {
        $global:SimpleOfflineMode = $false
        Write-Host "SIMPLE is now ONLINE." -ForegroundColor Green
        Write-Host "All commands are available, including: simple update"
        return
    }

    # SPE: run .smp scripts and .spe games.
    if ($SimpleArgs.Count -ge 2 -and $SimpleArgs[0].ToLowerInvariant() -eq "run") {
        $runPath = ($SimpleArgs[1..($SimpleArgs.Count - 1)] -join " ").Trim().Trim('"')
        if (!(Test-Path -LiteralPath $runPath -PathType Leaf)) { Write-Host "File not found: $runPath"; return }
        $runExtension = [IO.Path]::GetExtension($runPath).ToLowerInvariant()
        try {
            if ($runExtension -eq ".smp") {
                foreach ($scriptLine in [IO.File]::ReadAllLines((Resolve-Path -LiteralPath $runPath).Path)) {
                    $commandLine = $scriptLine.Trim()
                    if ($commandLine -and !$commandLine.StartsWith("#")) { simple $commandLine }
                }
            } elseif ($runExtension -eq ".spe") {
                $game = Get-Content -LiteralPath $runPath -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
                if ($game.format -ne "SPE" -or [string]::IsNullOrWhiteSpace([string]$game.html)) { throw "Invalid SPE file." }
                $folder = Join-Path ([IO.Path]::GetTempPath()) "SIMPLE-SPE"
                if (!(Test-Path -LiteralPath $folder)) { New-Item -ItemType Directory -Path $folder -Force | Out-Null }
                $htmlPath = Join-Path $folder ([IO.Path]::GetFileNameWithoutExtension($runPath) + ".html")
                [IO.File]::WriteAllText($htmlPath,[string]$game.html,(New-Object System.Text.UTF8Encoding($false)))
                Write-Host ("Launching SPE game: " + $game.title)
                Start-Process -FilePath $htmlPath
            } else { Write-Host "SIMPLE runs .smp scripts and .spe games." }
        } catch { Write-Host ("Could not run file: " + $_.Exception.Message) -ForegroundColor Red }
        return
    }

    # SPE game creator: turn a plain-English prompt into a playable game.
    if ($english -match '(?i)^make (?:me )?(?:a )?(?:(2\.5d|2d)\s+)?game(?:\s+where)?\s+(.+)') {
        $requestedMode = $matches[1]
        $description = $matches[2].Trim()
        $mode = "2D"
        if (($requestedMode -and $requestedMode.ToLowerInvariant() -eq "2.5d") -or ($description -match '(?i)2\.5d|3d-looking|almost fully 3d')) { $mode = "2.5D" }
        $title = "SPE Adventure"
        if ($description -match '(?i)cat|kitten') { $title = "Cat Adventure" }
        elseif ($description -match '(?i)robot') { $title = "Robot Adventure" }
        elseif ($description -match '(?i)space|spaceship|planet|astronaut') { $title = "Space Adventure" }
        elseif ($description -match '(?i)haunted|ghost') { $title = "Haunted Adventure" }
        elseif ($description -match '(?i)dinosaur|dino') { $title = "Dinosaur Adventure" }
        elseif ($description -match '(?i)forest|woods') { $title = "Forest Adventure" }
        $titleJson = ConvertTo-Json -InputObject $title -Compress
        $modeJson = ConvertTo-Json -InputObject $mode -Compress
        $html = @'
<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>SPE Game</title>
<style>html,body{margin:0;width:100%;height:100%;overflow:hidden;background:#101827;color:white;font-family:Segoe UI,Arial}canvas{display:block;width:100%;height:100%}#hud{position:fixed;top:14px;left:14px;padding:12px 16px;background:#101827dd;border:1px solid #ffffff55;border-radius:10px}#help{position:fixed;bottom:14px;left:50%;transform:translateX(-50%);padding:9px 14px;background:#101827dd;border-radius:8px}#win{display:none;position:fixed;inset:0;align-items:center;justify-content:center;background:#07101dcc;font-size:36px;font-weight:bold}</style></head>
<body><canvas id="game"></canvas><div id="hud"><b id="title"></b><div id="mode"></div><div id="score">Stars: 0/8</div></div><div id="help">Move: WASD / arrows · Collect 8 stars</div><div id="win">YOU WIN!</div>
<script>
const TITLE=__TITLE__,MODE=__MODE__;document.title=TITLE+" - SPE";document.getElementById("title").textContent=TITLE;document.getElementById("mode").textContent=MODE+" game";
const c=document.getElementById("game"),g=c.getContext("2d");let w=0,h=0,keys={},score=0,won=false;const p={x:100,y:100};let stars=[];
function size(){w=c.width=innerWidth;h=c.height=innerHeight}addEventListener("resize",size);size();
function reset(){score=0;won=false;p.x=w/2;p.y=h/2;stars=[];for(let i=0;i<8;i++)stars.push({x:30+Math.random()*Math.max(1,w-60),y:60+Math.random()*Math.max(1,h-100),got:false})}
addEventListener("keydown",e=>{keys[e.key.toLowerCase()]=true;if(e.key.startsWith("Arrow"))e.preventDefault()});addEventListener("keyup",e=>keys[e.key.toLowerCase()]=false);
function circle(x,y,r,color){g.beginPath();g.arc(x,y,r,0,Math.PI*2);g.fillStyle=color;g.fill()}
function frame(){g.fillStyle=MODE==="2.5D"?"#24434d":"#183b2b";g.fillRect(0,0,w,h);g.strokeStyle="#ffffff18";for(let x=0;x<w;x+=50){g.beginPath();g.moveTo(x,0);g.lineTo(x,h);g.stroke()}for(let y=0;y<h;y+=50){g.beginPath();g.moveTo(0,y);g.lineTo(w,y);g.stroke()}
if(!won){let dx=(keys.d||keys.arrowright?1:0)-(keys.a||keys.arrowleft?1:0),dy=(keys.s||keys.arrowdown?1:0)-(keys.w||keys.arrowup?1:0),m=Math.hypot(dx,dy)||1;p.x=Math.max(12,Math.min(w-12,p.x+dx/m*3));p.y=Math.max(12,Math.min(h-12,p.y+dy/m*3));stars.forEach(s=>{if(!s.got&&Math.hypot(s.x-p.x,s.y-p.y)<20){s.got=true;score++;document.getElementById("score").textContent="Stars: "+score+"/8";if(score===8){won=true;document.getElementById("win").style.display="flex"}}})}
stars.forEach(s=>{if(!s.got)circle(s.x,s.y,8,"#ffe58a")});circle(p.x,p.y+4,14,"#0008");circle(p.x,p.y,12,"#54d9e8");circle(p.x,p.y-3,5,"#e5fbff");requestAnimationFrame(frame)}
reset();requestAnimationFrame(frame);
</script></body></html>
'@
        $html = $html.Replace("__TITLE__", $titleJson).Replace("__MODE__", $modeJson)
        $safeTitle = $title -replace '[\\/:*?"<>|]', ''
        $path = Join-Path (Get-Location).Path ($safeTitle + ".spe")
        $number = 2
        while (Test-Path -LiteralPath $path) { $path = Join-Path (Get-Location).Path ($safeTitle + "-" + $number + ".spe"); $number++ }
        $spe = [ordered]@{format="SPE";formatVersion=1;title=$title;mode=$mode;description=$description;html=$html}
        [IO.File]::WriteAllText($path,(ConvertTo-Json -InputObject $spe -Depth 5),(New-Object System.Text.UTF8Encoding($false)))
        Write-Host "SPE game created!" -ForegroundColor Green
        Write-Host ("Title: " + $title)
        Write-Host ("Mode: " + $mode)
        Write-Host ("File: " + $path)
        Write-Host ('Run it with: simple run "' + $path + '"')
        return
    }

    # Native PowerShell versions of the Android profile features.
    $simpleDataFolder = Join-Path $env:LOCALAPPDATA "Simple"
    $browserSessionPath = Join-Path $simpleDataFolder "browser-session.json"
    if ($english -match '^(?i)(show simple version|simple version)$') {
        $versionText = [IO.File]::ReadAllText($profilePath)
        $versionMatch = [regex]::Match($versionText, '(?m)^#\s*VERSION\s+(.+?)\s*$')
        $version = if ($versionMatch.Success) { $versionMatch.Groups[1].Value.Trim() } else { "unknown" }
        Write-Host "Simple PowerShell $version"
        Write-Host "Profile: $profilePath"
        return
    }
    if ($english -match '^(?i)browser restore (on|off)$') {
        if (!(Test-Path -LiteralPath $simpleDataFolder)) { New-Item -ItemType Directory -Path $simpleDataFolder -Force | Out-Null }
        $enabled = $matches[1].ToLowerInvariant() -eq "on"
        $lastUrl = $null
        if (Test-Path -LiteralPath $browserSessionPath) { try { $lastUrl = (Get-Content -LiteralPath $browserSessionPath -Raw | ConvertFrom-Json).lastUrl } catch {} }
        [ordered]@{ restore = $enabled; lastUrl = $lastUrl; updated = (Get-Date).ToString("o") } | ConvertTo-Json | Set-Content -LiteralPath $browserSessionPath -Encoding UTF8
        Write-Host ("Simple browser restore is " + $(if ($enabled) { "ON" } else { "OFF" }))
        return
    }
    if ($english -match '^(?i)(forget last tab|clear browser session)$') {
        if (Test-Path -LiteralPath $browserSessionPath) { Remove-Item -LiteralPath $browserSessionPath -Force }
        Write-Host "Simple browser session cleared."
        return
    }
    if ($english -match '^(?i)(show browser session status|browser session status)$') {
        if (!(Test-Path -LiteralPath $browserSessionPath)) { Write-Host "No saved browser session."; return }
        try { $session = Get-Content -LiteralPath $browserSessionPath -Raw | ConvertFrom-Json; Write-Host ("Restore: " + $(if ($session.restore) { "ON" } else { "OFF" })); Write-Host ("Last URL: " + $(if ($session.lastUrl) { $session.lastUrl } else { "(none)" })) }
        catch { Write-Host "Saved browser session is unreadable." }
        return
    }
    if ($english -match '^(?i)open browser(?:\s+(.+))?$') {
        $browserTarget = $matches[1]
        if ([string]::IsNullOrWhiteSpace($browserTarget)) { if (Test-Path -LiteralPath $browserSessionPath) { try { $saved = Get-Content -LiteralPath $browserSessionPath -Raw | ConvertFrom-Json; if ($saved.restore) { $browserTarget = [string]$saved.lastUrl } } catch {} } }
        if ([string]::IsNullOrWhiteSpace($browserTarget)) { $browserTarget = "https://www.google.com/" }
        $browserTarget = $browserTarget.Trim().Trim('"')
        if (Test-Path -LiteralPath $browserTarget -PathType Leaf) { $browserTarget = ([Uri](Resolve-Path -LiteralPath $browserTarget).Path).AbsoluteUri }
        elseif ($browserTarget -notmatch '^(?i)https?://') { $browserTarget = "https://www.google.com/search?q=" + [Uri]::EscapeDataString($browserTarget) }
        $uri = $null
        if (![Uri]::TryCreate($browserTarget, [UriKind]::Absolute, [ref]$uri) -or $uri.Scheme -notin @("http","https","file")) { Write-Host "Please provide a valid web address or local HTML file."; return }
        try {
            if (!(Test-Path -LiteralPath $simpleDataFolder)) { New-Item -ItemType Directory -Path $simpleDataFolder -Force | Out-Null }
            $restore = $false
            if (Test-Path -LiteralPath $browserSessionPath) { try { $restore = [bool](Get-Content -LiteralPath $browserSessionPath -Raw | ConvertFrom-Json).restore } catch {} }
            [ordered]@{ restore = $restore; lastUrl = $uri.AbsoluteUri; updated = (Get-Date).ToString("o") } | ConvertTo-Json | Set-Content -LiteralPath $browserSessionPath -Encoding UTF8
            Start-Process $uri.AbsoluteUri
        } catch { Write-Host "Could not open browser: $($_.Exception.Message)" -ForegroundColor Red }
        return
    }
    if ($english -match '(?i)^timeline 100$') { simple update timeline; return }
    if ($english -match '(?i)^Artist Block$') { simple open browser 'Artist Block'; return }
    if ($english -match '(?i)^fried peanut butter banana sandwich$') { simple open browser 'ALF fried peanut butter banana sandwich'; return }
    if ($english -match '(?i)^why are you eating a deep fried peanut butter banana sandwich$') { simple open browser 'Uzi N sandwich question'; return }
    if ($english -match '^(?i)create html page (.+?) with (.+)$') {
        $pageTitle = [System.Net.WebUtility]::HtmlEncode($matches[1].Trim())
        $pageBody = [System.Net.WebUtility]::HtmlEncode($matches[2].Trim())
        $html = "<!doctype html><html><head><meta charset='utf-8'><meta name='viewport' content='width=device-width,initial-scale=1'><title>$pageTitle</title></head><body style='font-family:Segoe UI,Arial;background:#101827;color:#f5f7fb;padding:40px'><main style='max-width:800px;margin:auto;padding:28px;background:#1c293b;border-radius:14px'><h1 style='color:#8ee6b2'>$pageTitle</h1><p>$pageBody</p></main></body></html>"
        $folder = Join-Path $env:USERPROFILE "Documents\Simple Pages"
        New-Item -ItemType Directory -Path $folder -Force | Out-Null
        $fileName = ([System.Net.WebUtility]::HtmlDecode($pageTitle) -replace '[\\/:*?"<>|]', '').Trim()
        if (!$fileName) { $fileName = "Simple Page" }
        $pagePath = Join-Path $folder ($fileName + ".html")
        $number = 2
        while (Test-Path -LiteralPath $pagePath) { $pagePath = Join-Path $folder ($fileName + "-$number.html"); $number++ }
        [IO.File]::WriteAllText($pagePath, $html, (New-Object System.Text.UTF8Encoding($false)))
        Write-Host "HTML page created: $pagePath" -ForegroundColor Green
        simple open browser $pagePath
        return
    }
    if ($english -match '^(?i)(help|show commands)$') {
        Write-Host ''
        Write-Host '================ SIMPLE COMMANDS 3.7.3 ================' -ForegroundColor Cyan
        Write-Host 'BASIC'
        Write-Host 'simple print [text] | simple say [text] | simple clear screen'
        Write-Host 'FILES'
        Write-Host 'simple show my files | simple show my folders | simple show my drives'
        Write-Host 'simple show files in [drive]: | simple show folders in [drive]:'
        Write-Host 'simple find a file called [name] in [drive]:'
        Write-Host 'simple create a folder called [name] in [drive]:'
        Write-Host 'simple open [drive]: | simple go to [drive]:'
        Write-Host 'simple open in simple [text file]'
        Write-Host 'simple make a game where [description]'
        Write-Host 'simple make a 2.5d game where [description]'
        Write-Host 'SYSTEM'
        Write-Host 'simple show running programs | simple show my computer info'
        Write-Host 'simple show wifi status | simple open notepad | simple open calculator'
        Write-Host 'VECTOR AND WINDOWS'
        Write-Host 'simple vector ip [address] | simple open window [HTML file path]'
        Write-Host 'LOCALHOST'
        Write-Host 'simple localhost start [port] | simple localhost stop [port] | simple localhost status [port]'
        Write-Host 'UPDATES'
        Write-Host 'simple offline | simple online | simple update | simple update timeline'
        Write-Host 'simple version | simple open browser [URL or search]'
        Write-Host 'simple browser restore on/off | simple browser session status'
        Write-Host 'simple forget last tab | simple create html page [title] with [text]'
        Write-Host 'SCRIPTS'
        Write-Host 'simple run [path to .smp file]'
        Write-Host '=======================================================' -ForegroundColor Cyan
        return
    }
    if ($english -match '^(?i)(show my drives|show drives)$') {
        Get-PSDrive -PSProvider FileSystem | Select-Object Name,Root,Used,Free | Format-Table -AutoSize
        return
    }
    if ($english -match '^(?i)(show my files|show files)$') {
        Get-ChildItem -LiteralPath (Get-Location).Path -Force -ErrorAction SilentlyContinue | Select-Object Mode,Length,Name | Format-Table -AutoSize
        return
    }
    if ($english -match '^(?i)show files in ([A-Za-z]:)$') {
        $driveRoot = $matches[1] + "\"
        if (Test-Path -LiteralPath $driveRoot -PathType Container) {
            Get-ChildItem -LiteralPath $driveRoot -Force -ErrorAction SilentlyContinue | Select-Object Mode,Length,Name | Format-Table -AutoSize
        } else { Write-Host "Drive unavailable: $driveRoot" }
        return
    }
    if ($english -match '^(?i)show folders in ([A-Za-z]:)$') {
        $driveRoot = $matches[1] + "\"
        if (Test-Path -LiteralPath $driveRoot -PathType Container) {
            Get-ChildItem -LiteralPath $driveRoot -Directory -Force -ErrorAction SilentlyContinue | Select-Object Name,FullName | Format-Table -AutoSize
        } else { Write-Host "Drive unavailable: $driveRoot" }
        return
    }
    if ($english -match '^(?i)(show my folders|show folders)$') {
        Get-ChildItem -LiteralPath (Get-Location).Path -Directory -Force -ErrorAction SilentlyContinue | Select-Object Name,FullName | Format-Table -AutoSize
        return
    }
    if ($english -match '^(?i)(show running programs|show my programs)$') {
        Get-Process | Sort-Object ProcessName | Select-Object ProcessName,Id | Format-Table -AutoSize
        return
    }
    if ($english -match '^(?i)open in simple (.+)$') {
        $textPath = $matches[1].Trim().Trim('"')
        if ([IO.Path]::GetExtension($textPath).ToLowerInvariant() -ne ".txt") {
            Write-Host "SIMPLE viewer opens .txt files only."
        } elseif (!(Test-Path -LiteralPath $textPath -PathType Leaf)) {
            Write-Host "Text file not found: $textPath"
        } else {
            try {
                $resolvedTextPath = (Resolve-Path -LiteralPath $textPath -ErrorAction Stop).Path
                $textContent = [IO.File]::ReadAllText($resolvedTextPath)
                Write-Host ""
                Write-Host ("--- " + [IO.Path]::GetFileName($resolvedTextPath) + " ---")
                if ([string]::IsNullOrEmpty($textContent)) { Write-Host "(This file is empty.)" }
                else { Write-Host $textContent }
                Write-Host ("--- End of file ---")
            } catch { Write-Host "Could not open text file: $($_.Exception.Message)" }
        }
        return
    }
    if ($english -match '^(?i)open ([A-Za-z]:)$') {
        $driveRoot = $matches[1] + "\"
        if (Test-Path -LiteralPath $driveRoot -PathType Container) { Start-Process -FilePath explorer.exe -ArgumentList $driveRoot }
        else { Write-Host "Drive unavailable: $driveRoot" }
        return
    }
    if ($english -match '^(?i)go to ([A-Za-z]:)$') {
        $driveRoot = $matches[1] + "\"
        if (Test-Path -LiteralPath $driveRoot -PathType Container) {
            Set-Location -LiteralPath $driveRoot
            Write-Host ("Current folder: " + (Get-Location).Path)
        } else { Write-Host "Drive unavailable: $driveRoot" }
        return
    }
    if ($english -match '^(?i)create a folder called (.+?)(?: in ([A-Za-z]:))?$') {
        $folderName = $matches[1].Trim().Trim('"')
        $targetRoot = if ($matches[2]) { $matches[2] + "\" } else { (Get-Location).Path }
        if ([string]::IsNullOrWhiteSpace($folderName) -or $folderName -match '[\\/:*?"<>|]') {
            Write-Host "Invalid folder name."
        } elseif (!(Test-Path -LiteralPath $targetRoot -PathType Container)) {
            Write-Host "Location unavailable: $targetRoot"
        } else {
            $targetPath = Join-Path -Path $targetRoot -ChildPath $folderName
            if (Test-Path -LiteralPath $targetPath) { Write-Host "Already exists: $targetPath" }
            else {
                try {
                    New-Item -ItemType Directory -Path $targetPath -ErrorAction Stop | Out-Null
                    Write-Host "Created: $targetPath"
                } catch { Write-Host "Could not create folder: $($_.Exception.Message)" }
            }
        }
        return
    }
    if ($english -match '^(?i)find a file called (.+?) in ([A-Za-z]:)$') {
        $fileName = $matches[1].Trim().Trim('"')
        $searchRoot = $matches[2] + "\"
        if (!(Test-Path -LiteralPath $searchRoot -PathType Container)) { Write-Host "Drive unavailable: $searchRoot" }
        elseif ([string]::IsNullOrWhiteSpace($fileName) -or $fileName -match '[\\/:*?"<>|]') { Write-Host "Invalid file name." }
        else {
            Get-ChildItem -LiteralPath $searchRoot -File -Filter $fileName -Recurse -ErrorAction SilentlyContinue |
                Select-Object -First 100 FullName
        }
        return
    }
    if ($english -match '^(?i)open notepad$') { Start-Process -FilePath notepad.exe; return }
    if ($english -match '^(?i)open calculator$') { Start-Process -FilePath calc.exe; return }
    if ($english -match '^(?i)(what time is it|show the time)$') { Get-Date; return }
    if ($english -match '^(?i)show my computer info$') {
        try { Get-CimInstance Win32_OperatingSystem | Select-Object Caption,Version,OSArchitecture | Format-List } catch { Write-Host "Could not read Windows information." }
        try { Get-CimInstance Win32_Processor | Select-Object Name,NumberOfCores | Format-List } catch { Write-Host "Could not read processor information." }
        return
    }
    if ($english -match '^(?i)show wifi status$') {
        if (Get-Command Get-NetAdapter -ErrorAction SilentlyContinue) {
            Get-NetAdapter | Where-Object { $_.Name -match "Wi-?Fi|Wireless" } | Select-Object Name,Status,LinkSpeed | Format-Table -AutoSize
        } else { netsh wlan show interfaces }
        return
    }
    if ($english -match '^(?i)say (.*)$') { Write-Host $matches[1]; return }
    if ($english -match '^(?i)clear screen$') { Clear-Host; return }
    if (!$SimpleArgs) {
        Write-Host ''
        Write-Host '================ SIMPLE COMMANDS 3.7.3 ================' -ForegroundColor Cyan
        Write-Host 'BASIC'
        Write-Host 'simple print [text] | simple say [text] | simple clear screen'
        Write-Host 'FILES'
        Write-Host 'simple show my files | simple show my folders | simple show my drives'
        Write-Host 'simple show files in [drive]: | simple show folders in [drive]:'
        Write-Host 'simple find a file called [name] in [drive]:'
        Write-Host 'simple create a folder called [name] in [drive]:'
        Write-Host 'simple open [drive]: | simple go to [drive]:'
        Write-Host 'simple open in simple [text file]'
        Write-Host 'SYSTEM'
        Write-Host 'simple show running programs | simple show my computer info'
        Write-Host 'simple show wifi status | simple open notepad | simple open calculator'
        Write-Host 'VECTOR AND WINDOWS'
        Write-Host 'simple vector ip [address] | simple open window [HTML file path]'
        Write-Host 'LOCALHOST'
        Write-Host 'simple localhost start [port] | simple localhost stop [port] | simple localhost status [port]'
        Write-Host 'UPDATES'
        Write-Host 'simple update | simple update timeline | simple offline | simple online'
        Write-Host 'SCRIPTS'
        Write-Host 'simple run [path to .smp file]'
        Write-Host '=======================================================' -ForegroundColor Cyan
        return
    }

    switch ($SimpleArgs[0].ToLower()) {

        "print" {
            if ($SimpleArgs.Count -gt 1) {
                $SimpleArgs[1..($SimpleArgs.Count - 1)] -join " "
            }
        }

        "vector" {
            if ($SimpleArgs.Count -ge 3 -and $SimpleArgs[1] -eq "ip") {
                $global:SimpleVectorIP = $SimpleArgs[2]
                Write-Host "Vector IP: $global:SimpleVectorIP"
            }
            else {
                Write-Host "Usage: simple vector ip <address>"
            }
        }

        "open" {
            if ($SimpleArgs.Count -lt 3 -or $SimpleArgs[1].ToLower() -ne "window") {
                Write-Host "Usage: simple open window <HTML file path or localhost URL>"
                return
            }

            $windowTarget = ($SimpleArgs[2..($SimpleArgs.Count - 1)] -join " ").Trim().Trim('"')
            $navigateTarget = $null
            $targetUri = $null

            if ([Uri]::TryCreate($windowTarget, [UriKind]::Absolute, [ref]$targetUri) -and $targetUri.Scheme -match '^https?$') {
                if ($targetUri.IsLoopback) {
                    $navigateTarget = $targetUri.AbsoluteUri
                } else {
                    Write-Host "SIMPLE windows only open local files or localhost addresses."
                    return
                }
            } else {
                if (!(Test-Path -LiteralPath $windowTarget -PathType Leaf)) {
                    Write-Host "HTML file not found: $windowTarget"
                    return
                }
                $resolvedPath = (Resolve-Path -LiteralPath $windowTarget).Path
                if ([IO.Path]::GetExtension($resolvedPath).ToLower() -notin @(".html", ".htm")) {
                    Write-Host "Please select an .html or .htm file."
                    return
                }
                $navigateTarget = ([Uri]$resolvedPath).AbsoluteUri
            }

            try {
                Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
                Add-Type -AssemblyName System.Drawing -ErrorAction Stop
                [System.Windows.Forms.Application]::EnableVisualStyles()
                $window = New-Object System.Windows.Forms.Form
                $window.Text = "SIMPLE - Localhost"
                $window.StartPosition = "CenterScreen"
                $window.Size = New-Object System.Drawing.Size(1100, 760)
                $window.MinimumSize = New-Object System.Drawing.Size(500, 350)
                $viewer = New-Object System.Windows.Forms.WebBrowser
                $viewer.Dock = [System.Windows.Forms.DockStyle]::Fill
                $viewer.ScriptErrorsSuppressed = $true
                $viewer.IsWebBrowserContextMenuEnabled = $true
                $viewer.WebBrowserShortcutsEnabled = $true
                $window.Controls.Add($viewer)
                # Navigate after the form is shown so the WebBrowser control has a valid window handle.
                $window.Add_Shown({ $viewer.Navigate($navigateTarget) })
                [void]$window.ShowDialog()
                $window.Dispose()
                $viewer.Dispose()
            } catch {
                Write-Host "Could not open the SIMPLE window: $($_.Exception.Message)"
            }
        }

        "update" {
            if ($global:SimpleOfflineMode) {
                Write-Host "SIMPLE is OFFLINE. The update command is unavailable in offline mode." -ForegroundColor Yellow
                Write-Host "Connect to the internet, then type: simple online"
                return
            }
            if ($SimpleArgs.Count -ge 2 -and $SimpleArgs[1].ToLower() -eq "timeline") {
                Write-Host "Loading SIMPLE version timeline..."
                try {
                    $historyUrl = "https://api.github.com/repos/kennymonster454/simple/commits?path=Microsoft.PowerShell_profile.ps1&per_page=100"
                    $history = Invoke-RestMethod -Uri $historyUrl -Headers @{
                        "User-Agent" = "SIMPLE-Updater"
                        "Accept" = "application/vnd.github+json"
                    } -ErrorAction Stop

                    if (!$history -or $history.Count -eq 0) {
                        throw "GitHub returned no version history."
                    }

                    $choices = @()
                    foreach ($entry in $history) {
                        if (!$entry.sha) { continue }
                        $shortSha = ([string]$entry.sha).Substring(0, 7)
                        $message = [string]$entry.commit.message
                        $message = ($message -split "`n", 2)[0]
                        $date = ([DateTime]$entry.commit.author.date).ToLocalTime().ToString("yyyy-MM-dd HH:mm")
                        $choices += [PSCustomObject]@{
                            Sha = [string]$entry.sha
                            ShortSha = $shortSha
                            Message = $message
                            Date = $date
                        }
                    }

                    Write-Host ""
                    Write-Host "SIMPLE VERSION TIMELINE"
                    for ($i = 0; $i -lt $choices.Count; $i++) {
                        Write-Host ("[{0}] {1} | {2} | {3}" -f ($i + 1), $choices[$i].Date, $choices[$i].ShortSha, $choices[$i].Message)
                    }
                    Write-Host "[0] Cancel"
                    $selection = Read-Host "Choose a version"

                    if ($selection -eq "100") {
                        Write-Host ""
                        Write-Host "SIMPLE TIMELINE 100 - THE DATABASE PRANK" -ForegroundColor Green
                        try {
                            Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
                            Add-Type -AssemblyName System.Drawing -ErrorAction Stop
                            [System.Windows.Forms.Application]::EnableVisualStyles()

                            # One contained window; fictional names only, no personal files are scanned.
                            $prank = New-Object System.Windows.Forms.Form
                            $prank.Text = "SIMPLE DATABASE TRANSFER"
                            $prank.StartPosition = "CenterScreen"
                            $prank.Size = New-Object System.Drawing.Size(760, 680)
                            $prank.MinimumSize = New-Object System.Drawing.Size(560, 420)
                            $prank.BackColor = [System.Drawing.Color]::FromArgb(5, 22, 12)
                            $heading = New-Object System.Windows.Forms.Label
                            $heading.Text = "100 FILES DETECTED - SENDING TO SIMPLE DATABASE..."
                            $heading.Location = New-Object System.Drawing.Point(16, 14)
                            $heading.Size = New-Object System.Drawing.Size(710, 34)
                            $heading.Font = New-Object System.Drawing.Font("Consolas", 13, [System.Drawing.FontStyle]::Bold)
                            $heading.ForeColor = [System.Drawing.Color]::Lime
                            $prank.Controls.Add($heading)

                            $list = New-Object System.Windows.Forms.Panel
                            $list.Location = New-Object System.Drawing.Point(16, 58)
                            $list.Size = New-Object System.Drawing.Size(710, 520)
                            $list.Anchor = "Top, Bottom, Left, Right"
                            $list.AutoScroll = $true
                            $list.BackColor = [System.Drawing.Color]::FromArgb(8, 32, 18)
                            $prank.Controls.Add($list)

                            $help = New-Object System.Windows.Forms.Form
                            $help.Text = "SIMPLE"
                            $help.StartPosition = "CenterScreen"
                            $help.Size = New-Object System.Drawing.Size(700, 520)
                            $help.BackColor = [System.Drawing.Color]::Black

                            $helpTitle = New-Object System.Windows.Forms.Label
                            $helpTitle.Text = "UH OH!" + [Environment]::NewLine + "HELP! HELP! HELP!" + [Environment]::NewLine + "SIMPLE IS LOSING CONTROL!"
                            $helpTitle.Location = New-Object System.Drawing.Point(18, 18)
                            $helpTitle.Size = New-Object System.Drawing.Size(650, 115)
                            $helpTitle.Font = New-Object System.Drawing.Font("Consolas", 22, [System.Drawing.FontStyle]::Bold)
                            $helpTitle.ForeColor = [System.Drawing.Color]::Red
                            $help.Controls.Add($helpTitle)

                            $helpText = New-Object System.Windows.Forms.Label
                            $helpText.Text = "JUST KIDDING. THE 100 FILES WERE FAKE." + [Environment]::NewLine + "NO PERSONAL FILES WERE READ OR CHANGED."
                            $helpText.Location = New-Object System.Drawing.Point(22, 155)
                            $helpText.Size = New-Object System.Drawing.Size(630, 100)
                            $helpText.Font = New-Object System.Drawing.Font("Consolas", 13, [System.Drawing.FontStyle]::Bold)
                            $helpText.ForeColor = [System.Drawing.Color]::Lime
                            $help.Controls.Add($helpText)

                            $done = New-Object System.Windows.Forms.Button
                            $done.Text = "OK, YOU GOT ME"
                            $done.Location = New-Object System.Drawing.Point(22, 390)
                            $done.Size = New-Object System.Drawing.Size(180, 42)
                            $done.Add_Click({ $help.Close() })
                            $help.Controls.Add($done)

                            for ($p = 1; $p -le 100; $p++) {
                                $row = New-Object System.Windows.Forms.Panel
                                $row.Location = New-Object System.Drawing.Point(8, (8 + (($p - 1) * 43)))
                                $row.Size = New-Object System.Drawing.Size(665, 38)
                                $row.BackColor = [System.Drawing.Color]::FromArgb(14, 48, 26)
                                $fileLabel = New-Object System.Windows.Forms.Label
                                $fileLabel.Text = ("FILE DETECTED: SIMPLE_FILE_{0:D3}.DAT  |  SENDING..." -f $p)
                                $fileLabel.Location = New-Object System.Drawing.Point(8, 5)
                                $fileLabel.Size = New-Object System.Drawing.Size(535, 28)
                                $fileLabel.Font = New-Object System.Drawing.Font("Consolas", 9, [System.Drawing.FontStyle]::Bold)
                                $fileLabel.ForeColor = [System.Drawing.Color]::Lime
                                $row.Controls.Add($fileLabel)

                                $closeButton = New-Object System.Windows.Forms.Button
                                $closeButton.Text = "X"
                                $closeButton.Location = New-Object System.Drawing.Point(575, 3)
                                $closeButton.Size = New-Object System.Drawing.Size(70, 30)
                                $closeAction = { $prank.Close(); [void]$help.ShowDialog() }.GetNewClosure()
                                $closeButton.Add_Click($closeAction)
                                $row.Controls.Add($closeButton)
                                $list.Controls.Add($row)
                            }

                            $closePrank = New-Object System.Windows.Forms.Button
                            $closePrank.Text = "CLOSE PRANK"
                            $closePrank.Location = New-Object System.Drawing.Point(16, 590)
                            $closePrank.Size = New-Object System.Drawing.Size(150, 38)
                            $closePrank.Anchor = "Bottom, Left"
                            $closePrank.Add_Click({ $prank.Close() })
                            $prank.Controls.Add($closePrank)

                            [void]$prank.ShowDialog()
                            $prank.Dispose()
                            $help.Dispose()
                        }
                        catch {
                            Write-Host "Timeline 100 prank could not open: $($_.Exception.Message)" -ForegroundColor Red
                        }
                        Write-Host "SIMPLE TIMELINE COMPLETE."
                        return
                    }
                    if ($selection -eq "0" -or [string]::IsNullOrWhiteSpace($selection)) {
                        Write-Host "Cancelled."
                        return
                    }

                    $number = 0
                    if (![int]::TryParse($selection, [ref]$number) -or $number -lt 1 -or $number -gt $choices.Count) {
                        throw "That is not a valid timeline number."
                    }

                    $chosen = $choices[$number - 1]
                    $historicalUrl = "https://raw.githubusercontent.com/kennymonster454/simple/$($chosen.Sha)/Microsoft.PowerShell_profile.ps1"
                    $historicalResponse = Invoke-WebRequest -Uri $historicalUrl -UseBasicParsing -ErrorAction Stop
                    $historicalCode = [string]$historicalResponse.Content

                    if ([string]::IsNullOrWhiteSpace($historicalCode) -or
                        $historicalCode -notmatch '(?m)^#\s*VERSION\s+\S+' -or
                        $historicalCode -notmatch '(?im)^function\s+simple\b') {
                        throw "That commit is not a SIMPLE profile."
                    }

                    $tokens = $null
                    $parseErrors = $null
                    [void][System.Management.Automation.Language.Parser]::ParseInput($historicalCode, [ref]$tokens, [ref]$parseErrors)
                    if ($parseErrors.Count -gt 0) {
                        throw "That saved version has a PowerShell syntax error: $($parseErrors[0].Message)"
                    }

                    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
                    $timelineBackup = "$profilePath.timeline-$stamp.backup"
                    $timelineTemp = "$profilePath.timeline-$stamp.tmp"
                    Copy-Item -LiteralPath $profilePath -Destination $timelineBackup -Force -ErrorAction Stop
                    [System.IO.File]::WriteAllText($timelineTemp, $historicalCode, (New-Object System.Text.UTF8Encoding($true)))

                    try {
                        [System.IO.File]::Copy($timelineTemp, $profilePath, $true)
                        . $profilePath
                    }
                    catch {
                        [System.IO.File]::Copy($timelineBackup, $profilePath, $true)
                        throw
                    }
                    finally {
                        Remove-Item -LiteralPath $timelineTemp -Force -ErrorAction SilentlyContinue
                    }

                    Write-Host "Restored SIMPLE version $($chosen.ShortSha)."
                    Write-Host "Backup: $timelineBackup"
                    Write-Host "Use 'simple update' to return to the latest version."
                }
                catch {
                    Write-Host "Timeline failed: $($_.Exception.Message)" -ForegroundColor Red
                }
                return
            }

            $startLocalhost = $false
            $startPort = 0

            if ($SimpleArgs.Count -ge 3 -and $SimpleArgs[1].ToLower() -eq "localhost") {
                if (![int]::TryParse($SimpleArgs[2], [ref]$startPort) -or $startPort -lt 1 -or $startPort -gt 65535) {
                    Write-Host "Usage: simple update localhost <port>"
                    return
                }
                $startLocalhost = $true
            }

            Write-Host "Checking for Simple updates..."

            $tempPath = "$profilePath.simple-update.tmp"
            $updateSucceeded = $false

            try {
                # Fetch the current main-branch file through GitHub's Contents API.
                # This avoids stale raw.githubusercontent.com cache responses.
                $apiUrl = "https://api.github.com/repos/$repository/contents/Microsoft.PowerShell_profile.ps1?ref=main"
                $apiResponse = Invoke-RestMethod -Uri $apiUrl -Headers @{
                    "User-Agent" = "SIMPLE-Updater"
                    "Accept" = "application/vnd.github+json"
                    "Cache-Control" = "no-cache"
                } -ErrorAction Stop

                if (!$apiResponse.content -or $apiResponse.encoding -ne "base64") {
                    throw "GitHub did not return the profile as base64 content."
                }
                $encodedContent = ([string]$apiResponse.content) -replace '\s', ''
                $newCode = [System.Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($encodedContent))
                if ([string]::IsNullOrWhiteSpace($newCode)) {
                    throw "GitHub returned an empty file."
                }

                # Check that the download is actually a SIMPLE profile.
                if ($newCode -notmatch '(?m)^#\s*VERSION\s+\S+' -or $newCode -notmatch '(?im)^function\s+simple\b') {
                    throw "The downloaded file is not a valid SIMPLE profile."
                }

                $onlineMatch = [regex]::Match($newCode, '(?m)^#\s*VERSION\s+(.+?)\s*$')
                $onlineVersion = $onlineMatch.Groups[1].Value.Trim()

                # Parse the entire download before touching the installed profile.
                $tokens = $null
                $parseErrors = $null
                [void][System.Management.Automation.Language.Parser]::ParseInput($newCode, [ref]$tokens, [ref]$parseErrors)
                if ($parseErrors.Count -gt 0) {
                    throw "The GitHub profile has a PowerShell syntax error: $($parseErrors[0].Message)"
                }

                if (!(Test-Path -LiteralPath $profilePath -PathType Leaf)) {
                    throw "The installed PowerShell profile was not found: $profilePath"
                }

                $installedCode = [System.IO.File]::ReadAllText($profilePath)
                $installedMatch = [regex]::Match($installedCode, '(?m)^#\s*VERSION\s+(.+?)\s*$')
                $installedVersion = if ($installedMatch.Success) { $installedMatch.Groups[1].Value.Trim() } else { "unknown" }

                # Compare the complete contents, not just the version label.
                $installedCompare = $installedCode.Replace("`r`n", "`n").TrimEnd()
                $downloadCompare = $newCode.Replace("`r`n", "`n").TrimEnd()

                if ($installedCompare -ceq $downloadCompare) {
                    Write-Host "Simple $installedVersion is already up to date."
                    $updateSucceeded = $true
                }
                else {
                    # Write and verify a temporary copy first.
                    [System.IO.File]::WriteAllText($tempPath, $newCode, (New-Object System.Text.UTF8Encoding($true)))
                    $tempCode = [System.IO.File]::ReadAllText($tempPath)
                    if ($tempCode.Replace("`r`n", "`n").TrimEnd() -cne $downloadCompare) {
                        throw "The temporary update file did not pass verification."
                    }

                    $tempTokens = $null
                    $tempErrors = $null
                    [void][System.Management.Automation.Language.Parser]::ParseInput($tempCode, [ref]$tempTokens, [ref]$tempErrors)
                    if ($tempErrors.Count -gt 0) {
                        throw "The temporary update file failed its syntax check."
                    }

                    # Back up the current profile before installing the verified update.
                    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
                    $updateBackup = "$profilePath.backup-$stamp"
                    Copy-Item -LiteralPath $profilePath -Destination $updateBackup -Force -ErrorAction Stop
                    try {
                        [System.IO.File]::Copy($tempPath, $profilePath, $true)
                        $finalCode = [System.IO.File]::ReadAllText($profilePath)
                        if ($finalCode.Replace("`r`n", "`n").TrimEnd() -cne $downloadCompare) { throw "The installed profile did not match the verified download." }
                    } catch {
                        [System.IO.File]::Copy($updateBackup, $profilePath, $true)
                        throw
                    }
                    Write-Host "Simple updated from $installedVersion to $onlineVersion!"
                    Write-Host "Backup: $updateBackup"
                    $updateSucceeded = $true
                }

                # Reload the profile in this function scope, then promote the new
                # SIMPLE function into global scope so it survives this call.
                . $profilePath
                $reloadedSimple = Get-Item -Path Function:\simple -ErrorAction Stop
                Set-Item -Path Function:\global:simple -Value $reloadedSimple.ScriptBlock -ErrorAction Stop
            }
            catch {
                Write-Host "Update failed: $($_.Exception.Message)" -ForegroundColor Red
                Write-Host "Your previous profile was kept."
            }
            finally {
                Remove-Item -LiteralPath $tempPath -Force -ErrorAction SilentlyContinue
            }

            if ($updateSucceeded -and $startLocalhost) {
                simple localhost start $startPort
            }
        }
        "localhost" {
            if ($SimpleArgs.Count -lt 3) {
                Write-Host "Usage: simple localhost start/stop/status <port>"
                return
            }

            $action = $SimpleArgs[1].ToLower()
            $port = 0
            if (![int]::TryParse($SimpleArgs[2], [ref]$port) -or $port -lt 1 -or $port -gt 65535) {
                Write-Host "Invalid port."
                return
            }

            if ($action -eq "start") {
                Write-Host ""
                Write-Host "Do you want to add an HTML file or keep the default?"
                Write-Host "Type 1 for HTML"
                Write-Host "Type 2 for default"
                $choice = Read-Host "SIMPLE"

                if ($choice -eq "1") {
                    Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
                    $dialog = New-Object System.Windows.Forms.OpenFileDialog
                    $dialog.Filter = "HTML files (*.html;*.htm)|*.html;*.htm"
                    $dialog.Title = "Select HTML file"
                    if ($dialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) {
                        Write-Host "Selection cancelled."
                        return
                    }
                    $localHtmlPath = $dialog.FileName
                }
                elseif ($choice -eq "2") {
                    $localFolder = Join-Path $env:LOCALAPPDATA "Simple\Localhost"
                    New-Item -ItemType Directory -Path $localFolder -Force -ErrorAction Stop | Out-Null
                    $localHtmlPath = Join-Path $localFolder "index.html"
                    $defaultHtml = @'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>SIMPLE</title>
<style>
*{box-sizing:border-box}
body{margin:0;background:#071b12;color:#eaffef;font-family:Segoe UI,Arial,sans-serif;line-height:1.55}
.top{background:linear-gradient(135deg,#087a3d,#16a34a);padding:34px 26px 30px;border-bottom:4px solid #5ee58b}
.wrap{max-width:980px;margin:0 auto;padding:26px 22px}
.brand{font-size:38px;font-weight:800;letter-spacing:2px;margin:0;color:white}
.tag{margin:5px 0 0;color:#d8ffe4;font-size:16px}
h2{color:#86efac;margin:0 0 14px;font-size:22px}
.panel{background:#102b1d;border:1px solid #236b43;border-radius:12px;padding:20px;margin:0 0 20px}
.grid{display:flex;flex-wrap:wrap;gap:12px}
.item{flex:1 1 260px;background:#0a2116;border:1px solid #205b39;border-radius:9px;padding:13px}
code{color:#a7f3c0;background:#153c27;padding:3px 6px;border-radius:5px;font-family:Consolas,monospace}
p{margin:7px 0;color:#d5eadd}
.foot{color:#8db69a;font-size:13px;text-align:center;padding:8px}
</style>
</head>
<body>
<header class="top"><div class="wrap"><h1 class="brand">SIMPLE</h1><p class="tag">Your local SIMPLE command center</p></div></header>
<main class="wrap">
<section class="panel"><h2>Welcome</h2><p>SIMPLE is a small command language created by Kenny. This page is stored and opened directly on your PC.</p><p><strong style="color:#86efac">Local window: running</strong></p></section>
<section class="panel"><h2>Commands</h2><div class="grid">
<div class="item"><code>simple print &lt;text&gt;</code><p>Prints text in PowerShell.</p></div>
<div class="item"><code>simple vector ip &lt;address&gt;</code><p>Stores your Vector's IP address.</p></div>
<div class="item"><code>simple open window &lt;HTML path&gt;</code><p>Opens a local HTML page in a SIMPLE desktop window.</p></div>
<div class="item"><code>simple localhost start &lt;port&gt;</code><p>Opens this local page in a desktop window. No web server or internet is used.</p></div>
<div class="item"><code>simple offline</code><p>Switches SIMPLE to offline mode. Local commands keep working.</p></div>
<div class="item"><code>simple online</code><p>Restores internet-dependent commands such as updates.</p></div>
<div class="item"><code>simple update</code><p>Checks GitHub and updates SIMPLE. Internet required.</p></div>
</div></section>
<section class="panel"><h2>SIMPLE Updates</h2><p>To view the version history, run <code>simple update timeline</code> in PowerShell while online.</p></section>
<div class="foot">SIMPLE &bull; Local desktop interface &bull; Runs directly from your PC</div>
</main>
</body>
</html>
'@
                    [System.IO.File]::WriteAllText($localHtmlPath, $defaultHtml, [System.Text.UTF8Encoding]::new($false))
                }
                else {
                    Write-Host "Invalid choice."
                    return
                }

                if (!(Test-Path -LiteralPath $localHtmlPath -PathType Leaf)) {
                    Write-Host "HTML file not found: $localHtmlPath"
                    return
                }

                Write-Host "Opening SIMPLE's local desktop window..."
                Write-Host "No localhost server is started. No internet is required."
                simple open window $localHtmlPath
            }
            elseif ($action -eq "stop") {
                Write-Host "SIMPLE localhost is a local desktop window, not a server."
                Write-Host "Close the SIMPLE window to finish it."
            }
            elseif ($action -eq "status") {
                Write-Host "SIMPLE localhost uses a local HTML file and desktop window."
                Write-Host "No TCP server or internet connection is used."
            }
            else {
                Write-Host "Unknown localhost command."
            }
        }

        default {
            if (!$global:SimpleCorrectionDeclined) {
                $validCommands = @("print","vector","open","show","go","create","find","say","clear","update","localhost","offline","online","run","help")
                $typed = $SimpleArgs[0].ToLowerInvariant()
                $best = $null
                $bestDistance = 99
                foreach ($candidate in $validCommands) {
                    $previous = 0..$candidate.Length | ForEach-Object { $_ }
                    for ($i = 1; $i -le $typed.Length; $i++) {
                        $current = New-Object int[] ($candidate.Length + 1)
                        $current[0] = $i
                        for ($j = 1; $j -le $candidate.Length; $j++) {
                            $cost = if ($typed[$i - 1] -eq $candidate[$j - 1]) { 0 } else { 1 }
                            $current[$j] = [Math]::Min([Math]::Min($current[$j - 1] + 1, $previous[$j] + 1), $previous[$j - 1] + $cost)
                        }
                        $previous = $current
                    }
                    $distance = $previous[$candidate.Length]
                    if ($distance -lt $bestDistance) { $bestDistance = $distance; $best = $candidate }
                }
                if ($best -and $bestDistance -le 2) {
                    $answer = Read-Host ("Unknown command '" + $typed + "'. Did you mean '" + $best + "'? (Y/N)")
                    if ($answer -match '^(?i)y(es)?$') {
                        $correctedArgs = @($best)
                        if ($SimpleArgs.Count -gt 1) { $correctedArgs += $SimpleArgs[1..($SimpleArgs.Count - 1)] }
                        simple @correctedArgs
                        return
                    }
                }
            }
            Write-Host "Unknown command: $($SimpleArgs[0])"
        }
    }
}
