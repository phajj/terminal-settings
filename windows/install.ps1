<#
.SYNOPSIS
    Installs PowerShell 7, fzf and this repo's PowerShell profile.
.DESCRIPTION
    Works from Windows PowerShell 5.1, which every Windows PC has. Run from the repo root:
    powershell -ExecutionPolicy Bypass -File .\windows\install.ps1
    Safe to run again: it skips finished steps and backs up a different profile.
#>

$ErrorActionPreference = 'Stop'

$ProfileSource = Join-Path $PSScriptRoot 'powershell/profile.ps1'

function Test-Program {
    <# .SYNOPSIS Returns true when a program can be run. #>
    param([string]$Command)
    return [bool](Get-Command $Command -ErrorAction SilentlyContinue)
}

function Update-SessionPath {
    <# .SYNOPSIS Adds newly installed programs to this window's PATH. #>
    $machinePath = [Environment]::GetEnvironmentVariable('Path', 'Machine')
    $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    $env:PATH = @($env:PATH, $machinePath, $userPath) -join [IO.Path]::PathSeparator
}

function Install-Program {
    <# .SYNOPSIS Installs a program with winget, if it is missing. #>
    param([string]$Name, [string]$Command, [string]$PackageId)

    if (Test-Program $Command) {
        Write-Host "$Name is already installed."
        return
    }
    if (-not (Test-Program 'winget')) {
        throw 'Missing winget. Install "App Installer" from the Microsoft Store, then run this again.'
    }

    Write-Host "Installing $Name..."
    winget install --id $PackageId --exact --source winget --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE -ne 0) {
        throw "winget could not install $Name (exit code $LASTEXITCODE). See its message above."
    }

    Update-SessionPath
    if (-not (Test-Program $Command)) {
        throw "$Name was installed but $Command was not found. Open a new terminal and run this again."
    }
}

function Install-FzfModule {
    <# .SYNOPSIS Installs PSFzf, which connects fzf to Ctrl+R and Ctrl+T. #>
    # Run in PowerShell 7, because Windows PowerShell keeps its modules elsewhere
    $script = 'if (-not (Get-Module PSFzf -ListAvailable)) { Install-PSResource PSFzf -Repository PSGallery -TrustRepository -ErrorAction Stop }'
    pwsh -NoProfile -Command $script
    if ($LASTEXITCODE -ne 0) {
        throw 'Could not install PSFzf. Check your internet connection, then run this again.'
    }
    Write-Host 'PSFzf is installed.'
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

Install-Program -Name 'PowerShell 7' -Command 'pwsh' -PackageId 'Microsoft.PowerShell'
Install-Program -Name 'fzf' -Command 'fzf' -PackageId 'junegunn.fzf'
Install-FzfModule
Install-Profile
Write-Host 'Done. Open a new PowerShell 7 tab to use it.'
