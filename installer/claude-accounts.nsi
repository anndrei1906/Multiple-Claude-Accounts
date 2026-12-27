; VAL Accounts - Windows installer (NSIS 3). Per-user, no administrator rights.
; Build:  makensis -DVERSION=1.2.0 installer/claude-accounts.nsi
Unicode true
!ifndef VERSION
  !error "Pass the version: makensis -DVERSION=1.2.0 ..."
!endif
!include "MUI2.nsh"

!define APP      "VAL Accounts"
!define UNINST   "Software\Microsoft\Windows\CurrentVersion\Uninstall\ClaudeAccounts"
!define PS       "$WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe"
!define PSARGS   '-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "$INSTDIR\switcher.ps1"'

Name "${APP}"
OutFile "VAL-Accounts-Setup.exe"
; The folder keeps its original name so existing installs update in place
InstallDir "$LOCALAPPDATA\Programs\Claude Accounts"
RequestExecutionLevel user
SetCompressor /SOLID lzma
BrandingText "${APP} ${VERSION}"

VIProductVersion "${VERSION}.0"
VIAddVersionKey /LANG=0 "ProductName" "${APP}"
VIAddVersionKey /LANG=0 "ProductVersion" "${VERSION}"
VIAddVersionKey /LANG=0 "FileVersion" "${VERSION}"
VIAddVersionKey /LANG=0 "FileDescription" "${APP} Setup (unofficial, not affiliated with Anthropic)"
VIAddVersionKey /LANG=0 "LegalCopyright" "(c) 2026 Virtuos Art Lab SRL - MIT License"

!define MUI_ICON "app.ico"
!define MUI_UNICON "app.ico"
!define MUI_WELCOMEFINISHPAGE_BITMAP "welcome.bmp"
!define MUI_UNWELCOMEFINISHPAGE_BITMAP "welcome.bmp"
!define MUI_WELCOMEPAGE_TEXT "$(WelcomeText)"
!define MUI_FINISHPAGE_RUN
!define MUI_FINISHPAGE_RUN_FUNCTION RunApp
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_LICENSE "..\LICENSE"
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"
!insertmacro MUI_LANGUAGE "Romanian"

LangString WelcomeText ${LANG_ENGLISH} "Use several Claude accounts side by side in Claude Desktop.$\r$\nCreated by Virtuos Art Lab. Unofficial tool, not affiliated with Anthropic.$\r$\n$\r$\nWhat it adds to this computer, for your user only:$\r$\n- the program and a Start menu shortcut$\r$\n- a scheduled task that checks GitHub once a day for a new version (you can turn it off in the panel)$\r$\n- a claude-accounts: link, used when you click the notification$\r$\n$\r$\nYour Claude sign-ins are not touched."
LangString WelcomeText ${LANG_ROMANIAN} "Folosește mai multe conturi Claude în paralel în Claude Desktop.$\r$\nCreat de Virtuos Art Lab. Instrument neoficial, fără legătură cu Anthropic.$\r$\n$\r$\nCe adaugă pe acest calculator, doar pentru utilizatorul tău:$\r$\n- programul și o scurtătură în meniul Start$\r$\n- o sarcină programată care verifică pe GitHub, o dată pe zi, dacă există o versiune nouă (o poți opri din panou)$\r$\n- un link claude-accounts:, folosit la click pe notificare$\r$\n$\r$\nLogin-urile tale din Claude nu sunt atinse."
LangString AskProfiles ${LANG_ENGLISH} "Also delete the extra Claude profiles and their sign-ins?$\r$\n$\r$\nChoose No to keep them. Your main Claude account is never touched."
LangString AskProfiles ${LANG_ROMANIAN} "Ștergi și profilurile Claude suplimentare, împreună cu login-urile lor?$\r$\n$\r$\nAlege Nu ca să le păstrezi. Contul principal nu este atins."

Section
  SetOutPath "$INSTDIR"
  File "..\windows\switcher.ps1"
  File "app.ico"
  ; leftovers of the first version of this tool (program files only)
  Delete "$SMPROGRAMS\Conturi Claude.lnk"
  Delete "$SMPROGRAMS\Claude Accounts.lnk"
  Delete "$LOCALAPPDATA\Programs\Conturi Claude\switcher.ps1"
  Delete "$LOCALAPPDATA\Programs\Conturi Claude\claude.ico"
  RMDir "$LOCALAPPDATA\Programs\Conturi Claude"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  WriteRegStr HKCU "${UNINST}" "DisplayName" "${APP}"
  WriteRegStr HKCU "${UNINST}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${UNINST}" "Publisher" "Virtuos Art Lab SRL"
  WriteRegStr HKCU "${UNINST}" "DisplayIcon" "$INSTDIR\app.ico"
  WriteRegStr HKCU "${UNINST}" "URLInfoAbout" "https://github.com/anndrei1906/Multiple-Claude-Accounts"
  WriteRegStr HKCU "${UNINST}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNINST}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegDWORD HKCU "${UNINST}" "NoModify" 1
  WriteRegDWORD HKCU "${UNINST}" "NoRepair" 1
SectionEnd

Function RunApp
  ; The panel creates its own Start menu shortcut on first run.
  Exec '"${PS}" ${PSARGS}'
FunctionEnd

Section "Uninstall"
  nsExec::Exec 'schtasks /delete /tn "VAL Accounts - update check" /f'
  Pop $0
  nsExec::Exec 'schtasks /delete /tn "Claude Accounts - update check" /f'
  Pop $0
  Delete "$SMPROGRAMS\VAL Accounts.lnk"
  DeleteRegKey HKCU "Software\Classes\claude-accounts"
  DeleteRegKey HKCU "Software\Classes\AppUserModelId\ClaudeAccounts.Switcher"
  DeleteRegKey HKCU "${UNINST}"
  Delete "$SMPROGRAMS\Conturi Claude.lnk"
  Delete "$SMPROGRAMS\Claude Accounts.lnk"
  Delete "$INSTDIR\switcher.ps1"
  Delete "$INSTDIR\switcher.ps1.bak"
  Delete "$INSTDIR\switcher.ps1.new"
  Delete "$INSTDIR\claude.ico"
  Delete "$INSTDIR\app.ico"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
  Delete "$APPDATA\Claude-Accounts-updates.json"
  MessageBox MB_YESNO|MB_ICONQUESTION|MB_DEFBUTTON2 "$(AskProfiles)" /SD IDNO IDNO keep
    FindFirst $1 $2 "$APPDATA\Claude-Cont*"
    loop:
      StrCmp $2 "" done
      ; only Claude-Cont<number>, never the main "Claude" folder
      StrCpy $3 $2 "" 11
      IntOp $4 $3 + 0
      StrCmp $4 $3 0 next
      RMDir /r "$APPDATA\$2"
      next:
      FindNext $1 $2
      Goto loop
    done:
    FindClose $1
    ; Claude Code folders of the extra accounts (never the main .claude)
    FindFirst $1 $2 "$PROFILE\.claude-cont*"
    loop2:
      StrCmp $2 "" done2
      StrCpy $3 $2 "" 12
      IntOp $4 $3 + 0
      StrCmp $4 $3 0 next2
      RMDir /r "$PROFILE\$2"
      next2:
      FindNext $1 $2
      Goto loop2
    done2:
    FindClose $1
    Delete "$APPDATA\Claude-Accounts.json"
    Delete "$APPDATA\Claude-Conturi.json"
  keep:
SectionEnd
