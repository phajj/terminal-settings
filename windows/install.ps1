<#
.SYNOPSIS
    Installs PowerShell 7 and this repo's PowerShell profile.
.DESCRIPTION
    Works from Windows PowerShell 5.1, which every Windows PC has. Run from the repo root:
    powershell -ExecutionPolicy Bypass -File .\windows\install.ps1
    Safe to run again: it skips finished steps and backs up a different profile.
#>

$ErrorActionPreference = 'Stop'

$PackageId = 'Microsoft.PowerShell' # PowerShell 7 in winget
$ProfileSource = Join-Path $PSScriptRoot 'powershell/profile.ps1'

function Test-PowerShell7 {
    <# .SYNOPSIS Returns true when pwsh can be run. #>
    return [bool](Get-Command pwsh -ErrorAction SilentlyContinue)
}

function Update-SessionPath {
    <# .SYNOPSIS Adds newly installed programs to this window's PATH. #>
    $machinePath = [Environment]::GetEnvironmentVariable('Path', 'Machine')
    $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    $env:PATH = @($env:PATH, $machinePath, $userPath) -join [IO.Path]::PathSeparator
}

function Install-PowerShell7 {
    <# .SYNOPSIS Installs PowerShell 7 with winget, if it is missing. #>
    if (Test-PowerShell7) {
        Write-Host 'PowerShell 7 is already installed.'
        return
    }
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        throw 'Missing winget. Install "App Installer" from the Microsoft Store, then run this again.'
    }

    Write-Host 'Installing PowerShell 7...'
    winget install --id $PackageId --exact --source winget --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE -ne 0) {
        throw "winget could not install PowerShell 7 (exit code $LASTEXITCODE). See its message above."
    }

    Update-SessionPath
    if (-not (Test-PowerShell7)) {
        throw 'PowerShell 7 was installed but pwsh was not found. Open a new terminal and run this again.'
    }
}

function Install-Profile {
    <# .SYNOPSIS Copies the profile to where PowerShell 7 loads it from. #>
    # Ask PowerShell 7 itself, because OneDrive can move the Documents folder
    $target = pwsh -NoProfile -Command '$PROFILE'
    if (-not $target) {
        throw 'PowerShell 7 did not report a profile path. Run "pwsh" to check that it starts.'
    }

    if (Test-Path -LiteralPath $target) {
        $isCurrent = (Get-FileHash -LiteralPath $target).Hash -eq (Get-FileHash -LiteralPath $ProfileSource).Hash
        if ($isCurrent) {
            Write-Host 'Profile is already up to date.'
            return
        }

        # Keep the old profile instead of overwriting it
        $backup = "$target.bak.$(Get-Date -Format 'yyyyMMdd-HHmmss')"
        Copy-Item -LiteralPath $target -Destination $backup
        Write-Host "Backed up the old profile to $backup"
    }

    New-Item -ItemType Directory -Path (Split-Path $target) -Force | Out-Null
    Copy-Item -LiteralPath $ProfileSource -Destination $target
    Write-Host "Installed the profile to $target"
}

Install-PowerShell7
Install-Profile
Write-Host 'Done. Open a new PowerShell 7 tab to use it.'
