# PowerShell 7 profile, matched to linux/bash in this repo.
# Right arrow accepts a suggestion, Ctrl+R searches history, Ctrl+T finds files.

$HistoryLimit = 100000 # Commands kept, same as the Linux setup

function Get-TextColor {
    <# .SYNOPSIS Returns the escape code for a 256-color number, as used by ble-face in bash. #>
    param([int]$Number)
    return "`e[38;5;${Number}m"
}

function prompt {
    <# .SYNOPSIS Shows user@computer:folder$ in the same colors as the Linux prompt. #>
    $folder = $PWD.ProviderPath
    $isInHome = $folder -eq $HOME -or $folder.StartsWith($HOME + [IO.Path]::DirectorySeparatorChar)
    $shownFolder = $isInHome ? '~' + $folder.Substring($HOME.Length) : $folder

    # Tell Windows Terminal the folder, so a split pane opens in the same place
    $report = $env:WT_SESSION -and $PWD.Provider.Name -eq 'FileSystem' ? "`e]9;9;`"$folder`"`e\" : ''

    $green = "`e[32m"
    $lightBlue = "`e[93m" # Bright yellow is light blue in this color scheme
    $reset = "`e[0m"
    $userHost = [Environment]::UserName + '@' + [Environment]::MachineName
    return "$report$green$userHost${reset}:$lightBlue$shownFolder$reset$ "
}

# Folders in lists are bold blue text, without the default blue block
$PSStyle.FileInfo.Directory = "`e[34;1m"

# Typing features need a real terminal, so skip them when output is redirected
if (-not [Console]::IsOutputRedirected) {
    # Use the same editing keys as bash. Set this first, because it resets the keys.
    Set-PSReadLineOption -EditMode Emacs
    Set-PSReadLineOption -PredictionSource History -PredictionViewStyle InlineView
    Set-PSReadLineOption -MaximumHistoryCount $HistoryLimit

    # Save each command right away, so closing a terminal loses nothing
    Set-PSReadLineOption -HistorySaveStyle SaveIncrementally

    # Soft text colors while typing, using the same numbers as zz-history.sh
    Set-PSReadLineOption -Colors @{
        Default          = "`e[39m"         # Same light grey as normal text
        InlinePrediction = Get-TextColor 247 # Grey suggestion
        Error            = Get-TextColor 210 # Light red for mistakes
        Command          = Get-TextColor 151 # Pale green
        Keyword          = Get-TextColor 146 # Pale lavender for if, foreach, etc.
        Parameter        = Get-TextColor 152 # Pale teal for flags like -Force
        Operator         = Get-TextColor 152
        String           = Get-TextColor 187 # Pale tan for text in quotes
        Variable         = Get-TextColor 180
        Member           = Get-TextColor 182
        Type             = Get-TextColor 146
        Number           = Get-TextColor 153
        Comment          = Get-TextColor 247
    }

    # Fuzzy search, once install.ps1 has added fzf and PSFzf
    if ((Get-Command fzf -ErrorAction SilentlyContinue) -and (Get-Module PSFzf -ListAvailable)) {
        Import-Module PSFzf
        Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordReverseHistory 'Ctrl+r'
    }
}
