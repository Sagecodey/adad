# Check for Admin rights and elevate if necessary
if (!([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "Not running as admin. Restarting as Admin..."
    Start-Process powershell.exe "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    exit
}

function Show-Header {
    Clear-Host
    Write-Host "Running as Admin. Script by https://github.com/Jettcodey"
    Write-Host ""
    Write-Host "!WARNING! This Script Modifies Your Windows Registry! Use at your own Risk!"
    Write-Host "THIS SCRIPT WONT UNINSTALL ANYTHING, IT ONLY DISABLES/ENABLES CERTAIN FEATURES."
    Write-Host "YOU'RE IN CONTROL OF WHAT YOU WANT TO ENABLE/DISABLE."
    Write-Host ""
}

Show-Header
Write-Host "Choose an option:"
Write-Host "1: Fix Windows 11 Explorer"
Write-Host "2: Un-Fix Windows 11 Explorer"
Write-Host ""
$choice = Read-Host "Enter your choice (1 or 2)"

switch ($choice) {
    "1" {
        Write-Host "Fixing Windows 11 Explorer..."

        # Remove Home and Gallery
        $removeHome = Read-Host "Do you want to remove the 'Home' and 'Gallery' entries from File Explorer? (y/n)"
        if ($removeHome -eq 'y') {
            $guids = @("{F874310E-B6B7-47DC-BC84-B9E6B38F5903}", "{E88865EA-0E1C-4E20-9AA6-EDCD0212C87C}")
            $root = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Desktop"
            Get-ChildItem $root -Recurse -ErrorAction SilentlyContinue | Where-Object { $guids -contains $_.PSChildName } | ForEach-Object {
                Remove-Item $_.PSPath -Recurse -Force
                Write-Host "Registry key $($_.PSChildName) deleted."
            }
        } else {
            Write-Host "Keeping 'Home' and 'Gallery' entries."
        }

        # Change Start Page to This PC
        $launchTo = Read-Host "Do you want to change the Explorer Start Page to 'This PC'? (y/n)"
        if ($launchTo -eq 'y') {
            $path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
            New-Item -Path $path -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path $path -Name "LaunchTo" -Value 1 -Type DWord
            Write-Host "Changed Explorer Start Page to 'This PC'."
        }

        # Enable Classic Context Menu
        $contextMenu = Read-Host "Do you want to Enable the Windows 10 Context Menu? (y/n)"
        if ($contextMenu -eq 'y') {
            $key = "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32"
            New-Item -Path $key -Force | Out-Null
            Set-Item -Path $key -Value "" 
            Write-Host "Fix applied to Enable the Classic Context Menu."
        }

        # Remove OneDrive
        $delOneDrive = Read-Host "Do you want to Remove the OneDrive entry? (y/n)"
        if ($delOneDrive -eq 'y') {
            $path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Desktop\NameSpace\{018D5C66-4533-4307-9B53-224DE2ED1FE6}"
            if (Test-Path $path) {
                Remove-Item -Path $path -Force
                Write-Host "OneDrive registry key deleted."
            }
        }

        # Disable USB Notifications
        $usb = Read-Host "Do you want to disable annoying USB notifications? (y/n)"
        if ($usb -eq 'y') {
            $path = "HKCU:\Software\Microsoft\Shell\USB"
            New-Item -Path $path -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path $path -Name "NotifyOnUsbErrors" -Value 0 -Type DWord
            Write-Host "USB notifications disabled."
        }

        # Disable AutoPlay
        $autoPlay = Read-Host "Do you want to disable AutoPlay? (y/n)"
        if ($autoPlay -eq 'y') {
            $path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer"
            New-Item -Path $path -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path $path -Name "NoDriveTypeAutoRun" -Value 255 -Type DWord
            Write-Host "AutoPlay disabled."
        }

        # Disable Store Popup
        $store = Read-Host "Do you want to disable the 'Look for an app in the Store' popup? (y/n)"
        if ($store -eq 'y') {
            $path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer"
            New-Item -Path $path -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path $path -Name "NoUseStoreOpenWith" -Value 1 -Type DWord
            Write-Host "Store popup disabled."
        }

        # Hide Recommended Section
        $hideRec = Read-Host "Do you want to hide the Recommended section in Start Menu? (y/n)"
        if ($hideRec -eq 'y') {
            $p1 = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer"
            $p2 = "HKLM:\SOFTWARE\Microsoft\PolicyManager\current\device\Start"
            $p3 = "HKLM:\SOFTWARE\Microsoft\PolicyManager\current\device\Education"
            
            New-Item -Path $p1 -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path $p1 -Name "HideRecommendedSection" -Value 1 -Type DWord
            
            New-Item -Path $p2 -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path $p2 -Name "HideRecommendedSection" -Value 1 -Type DWord
            
            New-Item -Path $p3 -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path $p3 -Name "IsEducationEnvironment" -Value 1 -Type DWord
            
            Write-Host "Hide Recommended section keys applied."
        }

        # Xbox Overlay Check
        $xbox = Read-Host "Do you have Xbox Game Bar/Gaming Overlay installed? (y/n)"
        if ($xbox -ne 'y') {
            $disableOverlay = Read-Host "Do you want to disable the 'you'll need a new app...' popup? (y/n)"
            if ($disableOverlay -eq 'y') {
                $p1 = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR"
                $p2 = "HKCU:\System\GameConfigStore"
                New-Item -Path $p1 -Force -ErrorAction SilentlyContinue | Out-Null
                Set-ItemProperty -Path $p1 -Name "AppCaptureEnabled" -Value 0 -Type DWord
                New-Item -Path $p2 -Force -ErrorAction SilentlyContinue | Out-Null
                Set-ItemProperty -Path $p2 -Name "GameDVR_Enabled" -Value 0 -Type DWord
                Write-Host "Xbox Game Bar popup disabled."
            }
        }
    }
    "2" {
        Write-Host "Un-Fixing Windows 11 Explorer..."

        # Restore Home/Gallery
        $restoreHome = Read-Host "Do you want to restore 'Home' and 'Gallery' entries? (y/n)"
        if ($restoreHome -eq 'y') {
            $guids = @("{F874310E-B6B7-47DC-BC84-B9E6B38F5903}", "{E88865EA-0E1C-4E20-9AA6-EDCD0212C87C}")
            foreach ($guid in $guids) {
                $path = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Desktop\NameSpace\$guid"
                New-Item -Path $path -Force | Out-Null
                Write-Host "Registry key $guid added."
            }
        }

        # Reset LaunchTo
        $resetLaunch = Read-Host "Do you want to reset the Explorer Start Page to 'Home'? (y/n)"
        if ($resetLaunch -eq 'y') {
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "LaunchTo" -Value 0 -Type DWord
            Write-Host "Explorer start page reset to Home."
        }

        # Restore Win11 Context Menu
        $restoreContext = Read-Host "Restore Windows 11 Context Menu? (y/n)"
        if ($restoreContext -eq 'y') {
            $path = "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}"
            if (Test-Path $path) {
                Remove-Item -Path $path -Recurse -Force
                Write-Host "Windows 11 Context Menu restored."
            }
        }

        # Restore OneDrive
        $restoreOD = Read-Host "Do you want to restore the OneDrive entry? (y/n)"
        if ($restoreOD -eq 'y') {
            $path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Desktop\NameSpace\{018D5C66-4533-4307-9B53-224DE2ED1FE6}"
            New-Item -Path $path -Force | Out-Null
            Set-Item -Path $path -Value "OneDrive"
            Write-Host "OneDrive entry restored."
        }

        # Restore USB Notifications
        $resUsb = Read-Host "Restore annoying USB notifications? (y/n)"
        if ($resUsb -eq 'y') {
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Shell\USB" -Name "NotifyOnUsbErrors" -Value 1 -Type DWord
            Write-Host "USB notifications restored."
        }

        # Restore AutoPlay
        $resAuto = Read-Host "Restore AutoPlay? (y/n)"
        if ($resAuto -eq 'y') {
            Remove-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" -Name "NoDriveTypeAutoRun" -ErrorAction SilentlyContinue
            Write-Host "AutoPlay restored."
        }

        # Restore Store Popup
        $resStore = Read-Host "Restore 'Look for an app in the Store' popup? (y/n)"
        if ($resStore -eq 'y') {
            Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer" -Name "NoUseStoreOpenWith" -ErrorAction SilentlyContinue
            Write-Host "Store popup restored."
        }

        # Unhide Recommended
        $unhideRec = Read-Host "Restore Recommended section in Start Menu? (y/n)"
        if ($unhideRec -eq 'y') {
            Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer" -Name "HideRecommendedSection" -ErrorAction SilentlyContinue
            Remove-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\PolicyManager\current\device\Start" -Name "HideRecommendedSection" -ErrorAction SilentlyContinue
            Remove-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\PolicyManager\current\device\Education" -Name "IsEducationEnvironment" -ErrorAction SilentlyContinue
            Write-Host "Start Menu Recommended section restored."
        }

        # Xbox Overlay Restore
        $xboxRev = Read-Host "Did you previously disable the Xbox Game Bar popup because you didn't have it installed? (y/n)"
        if ($xboxRev -eq 'y') {
             $enableOverlay = Read-Host "Restore the 'you'll need a new app...' popup? (y/n)"
             if ($enableOverlay -eq 'y') {
                $p1 = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR"
                $p2 = "HKCU:\System\GameConfigStore"
                Set-ItemProperty -Path $p1 -Name "AppCaptureEnabled" -Value 1 -Type DWord
                Set-ItemProperty -Path $p2 -Name "GameDVR_Enabled" -Value 1 -Type DWord
                Write-Host "Xbox Game Bar popup enabled."
             }
        }
    }
    Default {
        Write-Host "Invalid choice. Exiting..."
        exit
    }
}

# Restart Explorer
Write-Host "Restarting explorer.exe..."
Stop-Process -Name explorer -Force
Start-Sleep -Seconds 2
Start-Process explorer.exe
Write-Host "Explorer.exe restarted."
