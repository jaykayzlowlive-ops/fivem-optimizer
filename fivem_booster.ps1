Clear-Host

$banner = @"
███████╗██╗███╗   ███╗
██╔════╝██║████╗ ████║
█████╗  ██║██╔████╔██║
██╔══╝  ██║██║╚██╔╝██║
██║     ██║██║ ╚═╝ ██║
╚═╝     ╚═╝╚═╝     ╚═╝

      ULTRA FIVEM OPTIMIZER
"@

Write-Host $banner -ForegroundColor Green

# -----------------------
# CLEAN CACHE
# -----------------------

function Clean-Cache {

    Write-Host "Cleaning cache..." -ForegroundColor Cyan

    $paths = @(
        $env:TEMP,
        "C:\Windows\Temp",
        "$env:LOCALAPPDATA\Temp",
        "$env:LOCALAPPDATA\D3DSCache",
        "$env:LOCALAPPDATA\NVIDIA\DXCache",
        "$env:LOCALAPPDATA\FiveM\FiveM.app\data\cache"
    )

    foreach ($p in $paths) {

        if (Test-Path $p) {

            Remove-Item $p -Recurse -Force -ErrorAction SilentlyContinue
            Write-Host "Removed $p" -ForegroundColor Yellow

        }

    }

    Clear-RecycleBin -Force -ErrorAction SilentlyContinue

}

# -----------------------
# POWER PLAN
# -----------------------

function Set-PowerPlan {

    Write-Host "Setting High Performance Power Plan" -ForegroundColor Green

    powercfg -setactive SCHEME_MIN

}

# -----------------------
# TIMER RESOLUTION
# -----------------------

function Set-Timer {

    Write-Host "Optimizing timer..." -ForegroundColor Green

    $signature = @"
using System;
using System.Runtime.InteropServices;
public class WinMM {
    [DllImport("winmm.dll")]
    public static extern uint timeBeginPeriod(uint uMilliseconds);
}
"@

    Add-Type $signature
    [WinMM]::timeBeginPeriod(1)

}

# -----------------------
# REDUCE BACKGROUND
# -----------------------

function Reduce-Background {

    $heavy = "chrome","discord","msedge","opera","steamwebhelper"

    Get-Process | ForEach-Object {

        foreach ($h in $heavy) {

            if ($_.ProcessName.ToLower().Contains($h)) {

                $_.PriorityClass = "Idle"
                Write-Host "Reduced $($_.ProcessName)" -ForegroundColor Red

            }

        }

    }

}

# -----------------------
# BOOST FIVEM
# -----------------------

function Boost-FiveM {

    Get-Process | Where-Object { $_.ProcessName -like "*FiveM*" } | ForEach-Object {

        $_.PriorityClass = "High"
        Write-Host "FiveM Boosted" -ForegroundColor Green

    }

}

# -----------------------
# DETECT HEAVY PROCESS
# -----------------------

function Detect-Heavy {

    Get-Process | Where-Object { $_.CPU -gt 100 -and $_.ProcessName -notlike "*FiveM*" } | ForEach-Object {

        $_.PriorityClass = "BelowNormal"
        Write-Host "Limited $($_.ProcessName)" -ForegroundColor Red

    }

}

# -----------------------
# MONITOR
# -----------------------

function Monitor-System {

    while ($true) {

        $cpu = (Get-Counter '\Processor(_Total)\% Processor Time').CounterSamples.CookedValue
        $ram = (Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory

        Write-Host "CPU $([int]$cpu)% | RAM Free $ram KB" -ForegroundColor Cyan

        Start-Sleep 2

    }

}

Write-Host ""
Write-Host "1 FULL OPTIMIZE"
Write-Host "2 BOOST FIVEM"
Write-Host "3 CLEAN CACHE"
Write-Host "4 MONITOR"

$choice = Read-Host ">"

if ($choice -eq "1") {

    Clean-Cache
    Set-PowerPlan
    Set-Timer
    Reduce-Background

    while ($true) {

        Detect-Heavy
        Boost-FiveM
        Start-Sleep 5

    }

}

elseif ($choice -eq "2") {

    Set-Timer

    while ($true) {

        Boost-FiveM
        Start-Sleep 5

    }

}

elseif ($choice -eq "3") {

    Clean-Cache

}

elseif ($choice -eq "4") {

    Monitor-System

}