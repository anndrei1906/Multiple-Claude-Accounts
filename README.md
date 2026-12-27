# VAL Accounts for Claude Desktop

Created by **Virtuos Art Lab SRL** (VAL). Called "Claude Accounts" up to version 1.4.0; existing installs update by themselves and keep all accounts.

Use several Claude accounts side by side in the **Claude Desktop** app, on Windows, macOS and Linux.
A small panel lists your accounts with their name and email, shows which ones are running, and opens or brings any of them to the front with one click.

> Unofficial tool. Not affiliated with, endorsed by or supported by Anthropic. It may stop working after a Claude Desktop update.

[Română mai jos](#română) · Download: [VAL-Accounts.zip](https://github.com/anndrei1906/Multiple-Claude-Accounts/raw/main/release/VAL-Accounts.zip)

## How it works

Claude Desktop keeps one sign-in per profile folder. For every extra account, this tool starts Claude Desktop with its own folder (`--user-data-dir`), so each account keeps its own sign-in, chats and settings. Your main account stays exactly as it is.

Nothing is sent anywhere. The tool never reads passwords, cookies or tokens. Claude does not store the account email locally in plain text, so you type it once per account; the list is saved only on your computer.

## Install

**Easiest:** open the [download page](https://anndrei1906.github.io/Multiple-Claude-Accounts/). It recognizes Windows, macOS or Linux and shows the right installer.

On macOS and Linux, the same command works on both and detects the system:
```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/anndrei1906/Multiple-Claude-Accounts/main/install.sh)"
```

Or install by hand:

Download the ZIP and extract it first.

### Windows 10 / 11
**Installer:** download `VAL-Accounts-Setup.exe` from [Releases](https://github.com/anndrei1906/Multiple-Claude-Accounts/releases/latest) and run it. It is built by GitHub Actions from this repository. It is not code-signed yet, so Windows SmartScreen may show a warning.

**Or from the ZIP:**
1. Open the `windows` folder and double-click **Install.cmd**.
2. The panel opens and adds **VAL Accounts** to the Start menu. Right-click it there and choose **Pin to taskbar**.

Works with Claude installed from the Microsoft Store or with the classic installer. Installed to `%LOCALAPPDATA%\Programs\Claude Accounts`.

### macOS
1. In the `mac-linux` folder, right-click **install-mac.command** and choose **Open** (needed the first time because the file came from the internet).
2. It creates **VAL Accounts** in your `Applications` folder (inside your home folder) and opens it. Drag it to the Dock to keep it there.

Needs Python 3 with Tk: if it is missing, the installer tells you to run `xcode-select --install`. While the panel is open, the Dock may show a Python icon; that is normal.

### Linux (Ubuntu, Debian and others)
Requires the official Claude Desktop for Linux (`claude-desktop`).
```bash
cd mac-linux
bash install-linux.sh
```
It installs `python3-tk` if needed (asks for your password), then adds **VAL Accounts** to your applications menu.

## Use
- **Open / Switch**: starts the account, or brings its window to the front if it is already running.
- **Terminal icon**: opens Claude Code with that account, in its own config folder (`~/.claude-cont2` and so on). The first time, sign in there with `/login`. The main account uses your normal `~/.claude`. On Windows it uses Windows Terminal if you have it, which shows all symbols correctly; the classic console shows some as small boxes.
- **Keys 1-9** open the account at that position; **Ctrl+1-9** open it in a terminal.
- **✎**: set the account's name and email.
- **+ Add account**: creates a new profile and opens it so you can sign in with another account.
- If a profile later signs in to a different account, its email turns yellow so you know to update it.

Tip: when you sign in to a new profile, finish the browser sign-in while only that Claude window is waiting for it. If the browser opens the wrong Claude window, cancel and choose **Log in with code**, then type the code in the window you started from.

## Updates and notifications
The panel checks for a new version each time it opens. It also checks once a day in the background and shows a system notification when one is available (at most once a week for the same version). Turn the background check off with **Notify me about new versions** at the bottom of the panel.

What this adds to your computer, for your user only:
- Windows: the scheduled task `VAL Accounts - update check` and the `claude-accounts:` link that opens the panel when you click the notification
- macOS: the LaunchAgent `io.github.claude-accounts.updates`
- Linux: the systemd user timer `claude-accounts-update` (or an autostart entry where systemd is not available)

Every update is signed by the author (RSA-3072). The app refuses anything that is not signed with the author's key or whose file does not match its published SHA-256, so a compromised download location cannot push modified code.

## Privacy
The app has no accounts, analytics or telemetry. The only connection it makes is to `raw.githubusercontent.com`, to check for and download updates from this repository; GitHub sees your IP address and the app version, as with any download. Account names and emails you type stay on your computer.

## Uninstall
- Windows: **Settings > Apps > VAL Accounts** if you used the installer, or `windows\Uninstall.cmd`
- macOS: `mac-linux/uninstall-mac.command`
- Linux: `bash mac-linux/uninstall-linux.sh`

Each one asks whether to also delete the extra profiles. Your main Claude account is never touched.

## Where things are stored
| | Extra profiles | Account list |
|---|---|---|
| Windows | `%APPDATA%\Claude-Cont2`, `Claude-Cont3`… | `%APPDATA%\Claude-Accounts.json` |
| macOS | `~/Library/Application Support/Claude-Cont2`… | `~/Library/Application Support/Claude-Accounts.json` |
| Linux | `~/.config/Claude-Cont2`… | `~/.config/Claude-Accounts.json` |

See also: [Code signing policy](CODE_SIGNING_POLICY.md)

---

## Română

Folosește mai multe conturi Claude în paralel în aplicația **Claude Desktop**, pe Windows, macOS și Linux. Un panou mic îți arată conturile cu nume și email, care sunt deschise, și le deschide sau le aduce în față cu un click.

> Instrument neoficial, fără legătură cu Anthropic. Poate înceta să funcționeze după un update al Claude Desktop.

**Cum funcționează:** pentru fiecare cont suplimentar, Claude Desktop pornește cu propriul folder de profil, deci fiecare cont își păstrează login-ul, conversațiile și setările. Contul principal rămâne neatins. Nu se trimite nimic nicăieri și nu se citesc parole, cookie-uri sau token-uri. Email-ul îl scrii o singură dată pentru fiecare cont.

**Instalare:** deschide [pagina de descărcare](https://anndrei1906.github.io/Multiple-Claude-Accounts/). Recunoaște singură Windows, macOS sau Linux. Manual (dezarhivează ZIP-ul mai întâi):
- **Windows:** rulează `VAL-Accounts-Setup.exe` din [Releases](https://github.com/anndrei1906/Multiple-Claude-Accounts/releases/latest) sau, din ZIP, dublu-click pe `windows\Install.cmd`. Apoi în Start: click dreapta pe **VAL Accounts** > **Pin to taskbar**.
- **macOS:** click dreapta pe `mac-linux/install-mac.command` > **Open**. Aplicația apare în `Applications` din folderul tău; trage-o în Dock.
- **Linux:** `cd mac-linux && bash install-linux.sh`, apoi caută **VAL Accounts** în meniul de aplicații.

**Folosire:** **Deschide / Comută** pornește contul sau îi aduce fereastra în față, iconița de terminal pornește Claude Code cu acel cont (prima dată te loghezi cu `/login`), tastele **1-9** deschid conturile, **✎** setează numele și email-ul, **+ Adaugă cont** creează un profil nou în care te loghezi cu alt cont.

**Actualizări:** panoul verifică la fiecare deschidere și, o dată pe zi, în fundal. Când apare o versiune nouă primești o notificare. Verificarea din fundal se oprește din panou: **Anunță-mă când apare o versiune nouă**. Fiecare actualizare e semnată digital de autor; aplicația refuză orice fișier nesemnat sau modificat.

**Confidențialitate:** fără telemetrie. Aplicația se conectează doar la `raw.githubusercontent.com`, pentru actualizări. Numele și email-urile rămân pe calculatorul tău.

**Dezinstalare:** `Uninstall.cmd` (Windows), `uninstall-mac.command` (macOS) sau `uninstall-linux.sh` (Linux). Te întreabă dacă vrei să ștergi și profilurile suplimentare.

Interfața apare automat în română dacă sistemul e setat în română, altfel în engleză.
