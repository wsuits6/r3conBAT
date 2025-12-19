@echo off
setlocal EnableDelayedExpansion

:: Set USB Label
set "usbLabel=Hsociety"
set "mainFolder=ReconData"

:: Detect USB drive letter by label
for /f "tokens=1,2*" %%A in ('wmic logicaldisk get name^, volumename ^| findstr /I "%usbLabel%"') do (
    set "usbDrive=%%A"
)

:: Check if USB was found
if not defined usbDrive (
    echo [ERROR] USB drive with label '%usbLabel%' not found.
    pause
    exit /b
)

:: Create a unique subfolder using computer name and date-time
for /f %%C in ('hostname') do set "pcName=%%C"
for /f %%D in ('wmic os get localdatetime ^| find "."') do set "datetime=%%D"
set "datetime=!datetime:~0,4!-!datetime:~4,2!-!datetime:~6,2!_!datetime:~8,2!-!datetime:~10,2!-!datetime:~12,2!"

set "outputDir=%usbDrive%\%mainFolder%\%pcName%_%datetime%"
mkdir "%outputDir%"

echo [+] USB found at %usbDrive%
echo [+] Storing recon data in %outputDir%

:: Recon Commands
echo [*] Gathering system info...
systeminfo > "%outputDir%\systeminfo.txt"

echo [*] Getting user accounts...
net user > "%outputDir%\users.txt"

echo [*] Collecting network configuration...
ipconfig /all > "%outputDir%\network.txt"

echo [*] Listing running processes...
tasklist > "%outputDir%\processes.txt"

echo [*] Listing scheduled tasks...
schtasks /query /fo LIST /v > "%outputDir%\scheduled_tasks.txt"

echo [*] Recon complete. Data saved in:
echo     %outputDir%
pause
exit
