# PowerShell 7 profile: history suggestions as you type.
# Right arrow accepts, Ctrl+R searches history, F2 switches to a list view.

$HistoryLimit = 100000 # Commands kept, same as the Linux setup

# Suggestions need a real terminal, so skip them when output is redirected
if (-not [Console]::IsOutputRedirected) {
    Set-PSReadLineOption -PredictionSource History -PredictionViewStyle InlineView
    Set-PSReadLineOption -MaximumHistoryCount $HistoryLimit

    # Save each command right away, so closing a terminal loses nothing
    Set-PSReadLineOption -HistorySaveStyle SaveIncrementally
}
