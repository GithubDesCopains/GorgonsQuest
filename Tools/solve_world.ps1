# Solves one world level by level, each in its own Godot process with a time limit.
# Usage: powershell -File Tools/solve_world.ps1 -World 3 -First 1 -Last 19 [-Limit 120]
param([int]$World = 1, [int]$First = 1, [int]$Last = 19, [int]$Limit = 120)
$godot = 'D:\Godot\Godot_v4.5.1-stable_win64_console.exe'
$project = Split-Path -Parent $PSScriptRoot
foreach ($n in $First..$Last) {
    $job = Start-Job -ArgumentList $godot, $project, $World, $n -ScriptBlock {
        param($godot, $project, $world, $n)
        & $godot --headless --path $project --script res://Tools/solve_levels.gd -- $world $n $n 2>&1 |
            Select-String -Pattern '^\s*\d+ |warning|note|MISSING'
    }
    if (Wait-Job $job -Timeout $Limit) {
        Receive-Job $job | ForEach-Object { $_.Line }
    } else {
        Write-Output ("{0,2}  TIMEOUT (> {1} s): shrink the level" -f $n, $Limit)
        Stop-Job $job
        Get-Process | Where-Object { $_.ProcessName -like 'Godot*' } | Stop-Process -Force
    }
    Remove-Job $job -Force
}
