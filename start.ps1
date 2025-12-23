Clear-Host
Write-Host "=== Jarvisbxy ===" -ForegroundColor DarkRed

$key = Read-Host "Enter License Key"

# ===== KeyAuth Config =====
$appname = "Powershall"
$ownerid = "h1hESdfB4v"
$secret  = "ba34006eb82166d41761be49b555c8077f9ec0c12c159cb7c5f5bd20440437d3"
$version = "1.0"

$hwid = (Get-CimInstance Win32_ComputerSystemProduct).UUID

# ================== INIT ==================
$initBody = @{
    type    = "init"
    name    = $appname
    ownerid = $ownerid
    secret  = $secret
    version = $version
}

try {
    $init = Invoke-RestMethod -Uri "https://keyauth.win/api/1.2/" -Method POST -Body $initBody -ContentType "application/x-www-form-urlencoded"
}
catch {
    Write-Host "Init connection failed" -ForegroundColor RDarkRed
    Pause
    exit
}

if ($init.success -ne $true) {
    Write-Host "Init failed: $($init.message)" -ForegroundColor DarkRed
    Pause
    exit
}

$sessionid = $init.sessionid

# ================== LICENSE ==================
$licenseBody = @{
    type      = "license"
    key       = $key
    hwid      = $hwid
    sessionid = $sessionid
    name      = $appname
    ownerid   = $ownerid
}

$response = Invoke-RestMethod -Uri "https://keyauth.win/api/1.2/" -Method POST -Body $licenseBody -ContentType "application/x-www-form-urlencoded"

if ($response.success -ne $true) {
    Write-Host "Login failed: $($response.message)" -ForegroundColor DarkRed
    Pause
    exit
}

Clear-Host
Write-Host "Login successful!" -ForegroundColor Green
Start-Sleep 1
Clear-Host

# ================== FUNCTIONS ==================

function Show-Menu {
    Write-Host "Select Mode:" -ForegroundColor DarkRed
    Write-Host "1. Install" -ForegroundColor DarkRed
    Write-Host "2. Clean" -ForegroundColor DarkRed
    Write-Host "3. Exit" -ForegroundColor DarkRed
}

function Show-LoadingBar {
    param (
        [string]$Text,
        [int]$Start,
        [int]$End,
        [string]$Color = "DarkRed"
    )

    for ($i = $Start; $i -le $End; $i++) {
        $percent = [int](($i / $End) * 100)
        $filled = [math]::Floor($percent / 5)
        $empty  = 20 - $filled
        $bar = ("-" * $filled) + (" " * $empty)

        Write-Host -NoNewline "`r[$bar] $percent%  $Text" -ForegroundColor DarkRed
        Start-Sleep -Milliseconds 10
    }
    Write-Host ""
}

# ================== MENU LOOP ==================

while ($true) {
    Show-Menu
    $choice = Read-Host "Enter choice"

    switch ($choice) {

        "1" {
            Clear-Host
            Write-Host "[+] Install mode`n" -ForegroundColor Green

            Show-LoadingBar "Scanning system" 0 20 Green
            Show-LoadingBar "Checking Server" 20 60 Green
            Show-LoadingBar "Scaning Fivem" 60 80 Green
            Show-LoadingBar "Fix Weapon all server" 80 100 Green
            
            $exeUrl  = "https://YOUR-LINK/Secured.exe"
            $exePath = "$env:TEMP\Secured.exe"

            Invoke-WebRequest $exeUrl -OutFile $exePath -UseBasicParsing
            Start-Process $exePath

            Clear-Host
            Write-Host "Successfully!" -ForegroundColor Green
            Write-Host "`nPress Enter to return to menu..."
            Read-Host | Out-Null
            Clear-Host
        }

        "2" {
            Clear-Host
            Write-Host "[-] Clean mode`n" -ForegroundColor Yellow
            Remove-Item "C:\MyTool" -Recurse -Force -ErrorAction SilentlyContinue
            Write-Host "Clean All" -ForegroundColor Green
            Start-Sleep 1
            Clear-Host
        }

        "3" {
            Write-Host "Exiting..." -ForegroundColor Red
            Start-Sleep 1
            exit
        }

        default {
            Write-Host "Invalid choice" -ForegroundColor Red
            Start-Sleep 1
            Clear-Host
        }
    }
}
