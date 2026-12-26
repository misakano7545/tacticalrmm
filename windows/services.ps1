#requires -Version 5
<#
.SYNOPSIS
    Start, stop or inspect the native Windows Tactical RMM server stack.

.DESCRIPTION
    Runs every component of the server natively (no Docker/WSL):
    PostgreSQL, Redis, NATS, nats-api, MeshCentral, uvicorn, Celery worker/beat and nginx.

    Layout expected under $env:TRMM_ROOT (default D:\tactical):
      pg\pgsql\bin          PostgreSQL 18 binaries
      data\pg               PostgreSQL data dir
      redis\redis-server.exe
      bin\nats-server.exe   NATS server
      bin\nats-api.exe      Go API built from natsapi/ (go build -o nats-api.exe .)
      gtk3\bin              GTK3 runtime (WeasyPrint reporting PDF)
      meshcentral\          npm install of meshcentral 1.3.1
      nginx\nginx-1.28.0    nginx for Windows
      certs\                fullchain.pem / privkey.pem
      www\rmm\dist          frontend build (trmm-web release tarball)
      venv                  Python 3.12 virtualenv with requirements.txt
      logs, pids            runtime files
#>
param(
    [ValidateSet("start", "stop", "status")]
    [string]$Action = "status"
)

$ErrorActionPreference = "Stop"
$Root = if ($env:TRMM_ROOT) { $env:TRMM_ROOT } else { "D:\tactical" }
$Repo = if ($env:TRMM_REPO) { $env:TRMM_REPO } else { (Resolve-Path (Join-Path $PSScriptRoot "..")).Path }
$Api = Join-Path $Repo "api\tacticalrmm"
$Python = Join-Path $Root "venv\Scripts\python.exe"
$Logs = Join-Path $Root "logs"
$Pids = Join-Path $Root "pids"
$Nginx = Join-Path $Root "nginx\nginx-1.28.0"

New-Item -ItemType Directory -Force -Path $Logs, $Pids | Out-Null

function Start-Daemon([string]$name, [string]$file, [string[]]$argList, [string]$workdir) {
    if (Test-Path (Join-Path $Pids "$name.pid")) {
        $old = Get-Content (Join-Path $Pids "$name.pid")
        if (Get-Process -Id $old -ErrorAction SilentlyContinue) {
            Write-Host "running  $name (pid $old)"
            return
        }
    }
    Start-Process -FilePath $file -ArgumentList $argList -WorkingDirectory $workdir -WindowStyle Hidden -PassThru `
        -RedirectStandardOutput (Join-Path $Logs "$name.out.log") `
        -RedirectStandardError (Join-Path $Logs "$name.err.log") | ForEach-Object {
        Set-Content -Path (Join-Path $Pids "$name.pid") -Value $_.Id
        Write-Host "started  $name (pid $($_.Id))"
    }
}

function Stop-Daemon([string]$name) {
    $file = Join-Path $Pids "$name.pid"
    if (Test-Path $file) {
        $procId = Get-Content $file
        Stop-Process -Id $procId -Force -ErrorAction SilentlyContinue
        Remove-Item $file -ErrorAction SilentlyContinue
        Write-Host "stopped  $name (pid $procId)"
    }
}

function Get-Status([string]$name) {
    $file = Join-Path $Pids "$name.pid"
    if (Test-Path $file) {
        $procId = Get-Content $file
        if (Get-Process -Id $procId -ErrorAction SilentlyContinue) {
            return "running  $name (pid $procId)"
        }
    }
    return "stopped  $name"
}

function Render-Nginx {
    $vars = @{
        "@ROOT@"      = ($Root -replace '\\', '/')
        "@REPO@"      = ($Repo -replace '\\', '/')
        "@API_HOST@"  = $(if ($env:TRMM_API_HOST) { $env:TRMM_API_HOST } else { "api.localhost" })
        "@APP_HOST@"  = $(if ($env:TRMM_APP_HOST) { $env:TRMM_APP_HOST } else { "rmm.localhost" })
        "@MESH_HOST@" = $(if ($env:TRMM_MESH_HOST) { $env:TRMM_MESH_HOST } else { "mesh.localhost" })
    }
    if ($env:TRMM_LAN) {
        $tpl = Join-Path $PSScriptRoot "nginx.ip.conf.template"
        $vars["@LAN_IP@"]    = $env:TRMM_LAN
        $vars["@APP_PORT@"]  = $(if ($env:TRMM_LAN_APP_PORT) { $env:TRMM_LAN_APP_PORT } else { "80" })
        $vars["@API_PORT@"]  = $(if ($env:TRMM_LAN_API_PORT) { $env:TRMM_LAN_API_PORT } else { "8001" })
        $vars["@MESH_PORT@"] = $(if ($env:TRMM_LAN_MESH_PORT) { $env:TRMM_LAN_MESH_PORT } else { "8002" })
    } else {
        $tpl = Join-Path $PSScriptRoot "nginx.conf.template"
    }
    $conf = Get-Content $tpl -Raw
    foreach ($k in $vars.Keys) { $conf = $conf.Replace($k, $vars[$k]) }
    Set-Content -Path (Join-Path $Nginx "conf\nginx.conf") -Value $conf -NoNewline -Encoding Ascii
}

$Daemons = @(
    @{ Name = "redis";       File = (Join-Path $Root "redis\redis-server.exe"); Args = @("--port", "6379", "--bind", "127.0.0.1", "--dir", (Join-Path $Root "data")); Dir = $Root },
    @{ Name = "nats";        File = (Join-Path $Root "bin\nats-server.exe");    Args = @("-c", (Join-Path $Api "nats-rmm.conf")); Dir = $Root },
    @{ Name = "nats-api";    File = (Join-Path $Root "bin\nats-api.exe");       Args = @("-config", (Join-Path $Api "nats-api.conf")); Dir = $Root },
    @{ Name = "meshcentral"; File = "node";                                     Args = @("node_modules/meshcentral"); Dir = (Join-Path $Root "meshcentral") },
    @{ Name = "uvicorn";     File = $Python; Args = @("-m", "uvicorn", "tacticalrmm.asgi:application", "--host", "127.0.0.1", "--port", "8383"); Dir = $Api },
    @{ Name = "celery";      File = $Python; Args = @("-m", "celery", "-A", "tacticalrmm", "worker", "--pool=solo", "-l", "info"); Dir = $Api },
    @{ Name = "celerybeat";  File = $Python; Args = @("-m", "celery", "-A", "tacticalrmm", "beat", "-l", "info"); Dir = $Api }
)

$PgCtl = Join-Path $Root "pg\pgsql\bin\pg_ctl.exe"
$PgData = Join-Path $Root "data\pg"

switch ($Action) {
    "start" {
        Render-Nginx
        # pg_ctl detaches postgres; Start-Process keeps it out of this console
        Start-Process -FilePath $PgCtl -ArgumentList @("-D", $PgData, "-l", (Join-Path $Logs "postgres.log"), "start") -WindowStyle Hidden `
            -RedirectStandardOutput (Join-Path $Logs "pg_ctl.out.log") -RedirectStandardError (Join-Path $Logs "pg_ctl.err.log")
        Write-Host "started  postgres"
        foreach ($d in $Daemons) {
            Start-Daemon $d.Name $d.File $d.Args $d.Dir
            Start-Sleep -Milliseconds 800
        }
        Start-Process -FilePath (Join-Path $Nginx "nginx.exe") -ArgumentList @("-p", "$Nginx\") -WorkingDirectory $Nginx -WindowStyle Hidden `
            -RedirectStandardOutput (Join-Path $Logs "nginx.out.log") -RedirectStandardError (Join-Path $Logs "nginx.err.log")
        Write-Host "started  nginx"
    }
    "stop" {
        Render-Nginx
        Start-Process -FilePath (Join-Path $Nginx "nginx.exe") -ArgumentList @("-s", "quit", "-p", "$Nginx\") -WorkingDirectory $Nginx -WindowStyle Hidden -Wait
        Write-Host "stopped  nginx"
        foreach ($d in ($Daemons | Sort-Object { $_.Name } -Descending)) {
            Stop-Daemon $d.Name
        }
        Start-Process -FilePath $PgCtl -ArgumentList @("-D", $PgData, "-m", "fast", "stop") -WindowStyle Hidden -Wait
        Write-Host "stopped  postgres"
    }
    "status" {
        $pgRunning = [bool](Get-NetTCPConnection -LocalPort 5432 -State Listen -ErrorAction SilentlyContinue)
        if ($pgRunning) { Write-Host "running  postgres" } else { Write-Host "stopped  postgres" }
        foreach ($d in $Daemons) { Write-Host (Get-Status $d.Name) }
        $nginxPid = Get-Content (Join-Path $Root "nginx\nginx.pid") -ErrorAction SilentlyContinue
        if ($nginxPid -and (Get-Process -Id $nginxPid -ErrorAction SilentlyContinue)) { Write-Host "running  nginx (pid $nginxPid)" } else { Write-Host "stopped  nginx" }
    }
}
