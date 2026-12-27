@echo off
rem VAL Accounts - uninstaller. Removes the app and its Start menu shortcut.
rem Your extra Claude profiles (%APPDATA%\Claude-ContN) and the account list are kept unless you choose to delete them.
setlocal
del /q "%APPDATA%\Microsoft\Windows\Start Menu\Programs\Claude Accounts.lnk" 2>nul
del /q "%APPDATA%\Microsoft\Windows\Start Menu\Programs\Conturi Claude.lnk" 2>nul
schtasks /delete /tn "VAL Accounts - update check" /f >nul 2>&1
del /q "%APPDATA%\Microsoft\Windows\Start Menu\Programs\VAL Accounts.lnk" 2>nul
schtasks /delete /tn "Claude Accounts - update check" /f >nul 2>&1
reg delete "HKCU\Software\Classes\claude-accounts" /f >nul 2>&1
reg delete "HKCU\Software\Classes\AppUserModelId\ClaudeAccounts.Switcher" /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\ClaudeAccounts" /f >nul 2>&1
del /q "%APPDATA%\Claude-Accounts-updates.json" 2>nul
rmdir /s /q "%LOCALAPPDATA%\Programs\Claude Accounts" 2>nul
echo.
echo VAL Accounts was removed. / VAL Accounts a fost dezinstalat.
echo.
choice /c YN /m "Also delete the extra Claude profiles and their sign-ins? / Stergi si profilurile suplimentare si login-urile lor?"
if errorlevel 2 goto done
for /d %%d in ("%APPDATA%\Claude-Cont*") do rmdir /s /q "%%d"
for /d %%d in ("%USERPROFILE%\.claude-cont*") do rmdir /s /q "%%d"
del /q "%APPDATA%\Claude-Accounts.json" "%APPDATA%\Claude-Conturi.json" 2>nul
echo Profiles deleted. / Profilurile au fost sterse.
:done
echo.
pause
