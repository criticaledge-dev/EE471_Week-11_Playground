param(
    [string]$DeployRoot = (Join-Path $env:LOCALAPPDATA 'EE471_Week-11_Playground'),
    [ValidateRange(1, 65535)][int]$Port = 8000
)

$ErrorActionPreference = 'Stop'
$source = Split-Path -Parent $PSScriptRoot
$DeployRoot = [IO.Path]::GetFullPath($DeployRoot)
New-Item -ItemType Directory -Path $DeployRoot -Force | Out-Null
$lock = [IO.File]::Open((Join-Path $DeployRoot 'deploy.lock'), 'OpenOrCreate', 'ReadWrite', 'None')

function Invoke-Checked($Program, [string[]]$Arguments) {
    & $Program @Arguments
    if ($LASTEXITCODE -ne 0) { throw "$Program failed with exit code $LASTEXITCODE." }
}

function Get-Listeners {
    [Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpListeners() |
        Where-Object { $_.Port -eq $Port }
}

function Get-ListeningProcessIds {
    Get-NetTCPConnection -State Listen -LocalPort $Port -ErrorAction SilentlyContinue |
        Select-Object -ExpandProperty OwningProcess -Unique
}

try {
    $old = $null
    $statePath = Join-Path $DeployRoot "server-$Port.json"
    if (Test-Path -LiteralPath $statePath -PathType Leaf) {
        $state = Get-Content -LiteralPath $statePath -Raw | ConvertFrom-Json
        $old = Get-Process -Id $state.id -ErrorAction SilentlyContinue
        if ($old -and $old.StartTime.ToUniversalTime().Ticks.ToString() -eq $state.started) {
            $identity = Get-CimInstance Win32_Process -Filter "ProcessId = $($old.Id)"
            if ($identity.Name -ne 'python.exe' -or $identity.CommandLine -cne $state.command) {
                throw 'The previous server identity could not be verified.'
            }
        } else {
            $old = $null
        }
    }

    $listeners = @(Get-Listeners)
    if ($listeners.Count) {
        $owners = @(Get-ListeningProcessIds)
        if (-not $old -or $owners.Count -ne 1 -or $owners[0] -ne $old.Id) {
            throw "Port $Port is in use by a process not owned by this deployment."
        }
    }

    $venv = Join-Path $DeployRoot '.venv'
    $python = Join-Path $venv 'Scripts\python.exe'
    if (-not (Test-Path -LiteralPath $python -PathType Leaf)) {
        Invoke-Checked py @('-3.13', '-m', 'venv', $venv)
    }
    Invoke-Checked $python @('-c', 'import sys; assert sys.version_info[:2] == (3, 13)')
    $release = Join-Path $DeployRoot ([guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $release | Out-Null
    $archive = Join-Path $release 'source.tar'
    Invoke-Checked git @('-C', $source, 'archive', '--format=tar', '-o', $archive, 'HEAD', 'manage.py', 'mysite', 'polls', 'templates', 'requirements.txt', 'VERSION', 'CHANGELOG.md')
    Invoke-Checked tar.exe @('-xf', $archive, '-C', $release)
    Remove-Item -LiteralPath $archive
    @'
from pathlib import Path

from mysite import settings

globals().update({name: getattr(settings, name) for name in dir(settings) if name.isupper()})
DATABASES = {"default": {**DATABASES["default"], "NAME": Path(__file__).resolve().parent.parent / "db.sqlite3"}}
'@ | Set-Content -LiteralPath (Join-Path $release 'deployment_settings.py') -Encoding ASCII

    Push-Location -LiteralPath $release
    try {
        Invoke-Checked $python @('-m', 'pip', 'install', '-r', 'requirements.txt')
        Invoke-Checked $python @('manage.py', 'check', '--settings=deployment_settings')
        if ($old) {
            $old.Kill()
            if (-not $old.WaitForExit(10000)) { throw 'The previous server did not stop.' }
        }
        if (@(Get-Listeners).Count) { throw "Port $Port is still in use." }
        Invoke-Checked $python @('manage.py', 'migrate', '--noinput', '--settings=deployment_settings')

        $manage = Join-Path $release 'manage.py'
        $trackingId = $env:RUNNER_TRACKING_ID
        try {
            # Keep the deployed server independent of the Actions job and its pipes.
            Remove-Item Env:RUNNER_TRACKING_ID -ErrorAction SilentlyContinue
            $launcherId = @'
import subprocess
import sys
from pathlib import Path

manage, port = sys.argv[1:]
directory = Path(manage).parent
with (directory / "stdout.log").open("ab") as stdout, (directory / "stderr.log").open("ab") as stderr:
    server = subprocess.Popen(
        [sys.executable, "-u", manage, "runserver", f"127.0.0.1:{port}", "--noreload", "--settings=deployment_settings"],
        cwd=directory,
        stdin=subprocess.DEVNULL,
        stdout=stdout,
        stderr=stderr,
        close_fds=True,
        creationflags=subprocess.DETACHED_PROCESS | subprocess.CREATE_NEW_PROCESS_GROUP,
    )
print(server.pid)
'@ | & $python - $manage $Port
            if ($LASTEXITCODE -ne 0 -or $launcherId -notmatch '^\d+$') { throw 'Django launcher failed.' }
            $launcher = Get-Process -Id ([int]$launcherId)
        } finally {
            $env:RUNNER_TRACKING_ID = $trackingId
        }

        $healthy = $false
        try {
            for ($attempt = 0; $attempt -lt 30 -and -not $launcher.HasExited; $attempt++) {
                $owners = @(Get-ListeningProcessIds)
                if ($owners.Count -eq 1) {
                    $identity = Get-CimInstance Win32_Process -Filter "ProcessId = $($owners[0])"
                    if ($identity -and ($identity.ProcessId -eq $launcher.Id -or $identity.ParentProcessId -eq $launcher.Id) -and $identity.CommandLine.Contains($manage)) {
                        $server = Get-Process -Id $identity.ProcessId
                        @{ id = $server.Id; started = $server.StartTime.ToUniversalTime().Ticks.ToString(); command = $identity.CommandLine } |
                            ConvertTo-Json -Compress | Set-Content -LiteralPath $statePath -Encoding UTF8
                        $status = & curl.exe --noproxy '*' --silent --max-time 2 --output NUL --write-out '%{http_code}' "http://127.0.0.1:$Port/polls/"
                        if ($LASTEXITCODE -eq 0 -and $status -eq '200' -and -not $server.HasExited) {
                            $healthy = $true
                            break
                        }
                    }
                }
                Start-Sleep -Milliseconds 500
            }
            if (-not $healthy) { throw "Django did not return HTTP 200. See $release\stderr.log." }
            Write-Output "Deployed $(& git -C $source rev-parse HEAD) to http://127.0.0.1:$Port/polls/"
        } finally {
            if (-not $healthy) {
                Get-CimInstance Win32_Process -Filter "ParentProcessId = $($launcher.Id)" |
                    Where-Object { $_.Name -eq 'python.exe' -and $_.CommandLine -and $_.CommandLine.Contains($manage) } |
                    ForEach-Object { Stop-Process -Id $_.ProcessId -ErrorAction SilentlyContinue }
                if (-not $launcher.HasExited) { $launcher.Kill() }
            }
        }
    } finally {
        Pop-Location
    }
} finally {
    $lock.Dispose()
}
