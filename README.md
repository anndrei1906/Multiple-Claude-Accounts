# Claude Accounts (Conturi Claude)

Use several Claude accounts side by side in the **Claude Desktop** app, on Windows, macOS and Linux.
A small panel lists your accounts with their name and email, shows which ones are running, and opens or brings any of them to the front with one click.

> Unofficial tool. Not affiliated with, endorsed by or supported by Anthropic. It may stop working after a Claude Desktop update.

[Română mai jos](#română) · Download: [Claude-Accounts.zip](https://github.com/anndrei1906/Multiple-Claude-Accounts/raw/main/release/Claude-Accounts.zip)

## How it works

Claude Desktop keeps one sign-in per profile folder. For every extra account, this tool starts Claude Desktop with its own folder (`--user-data-dir`), so each account keeps its own sign-in, chats and settings. Your main account stays exactly as it is.

Nothing is sent anywhere. The tool never reads passwords, cookies or tokens. Claude does not store the account email locally in plain text, so you type it once per account; the list is saved only on your computer.

## Install

Download the ZIP and extract it first.

### Windows 10 / 11
1. Open the `windows` folder and double-click **Install.cmd**.
2. The panel opens and adds **Claude Accounts** to the Start menu. Right-click it there and choose **Pin to taskbar**.

Works with Claude installed from the Microsoft Store or with the classic installer. Installed to `%LOCALAPPDATA%\Programs\Claude Accounts`.

### macOS
1. In the `mac-linux` folder, right-click **install-mac.command** and choose **Open** (needed the first time because the file came from the internet).
2. It creates **Claude Accounts** in your `Applications` folder (inside your home folder) and opens it. Drag it to the Dock to keep it there.

Needs Python 3 with Tk: if it is missing, the installer tells you to run `xcode-select --install`. While the panel is open, the Dock may show a Python icon; that is normal.

### Linux (Ubuntu, Debian and others)
Requires the official Claude Desktop for Linux (`claude-desktop`).
```bash
cd mac-linux
bash install-linux.sh
```
It installs `python3-tk` if needed (asks for your password), then adds **Claude Accounts** to your applications menu.

## Use
- **Open / Switch**: starts the account, or brings its window to the front if it is already running.
- **✎**: set the account's name and email.
- **+ Add account**: creates a new profile and opens it so you can sign in with another account.
- If a profile later signs in to a different account, its email turns yellow so you know to update it.

Tip: when you sign in to a new profile, finish the browser sign-in while only that Claude window is waiting for it. If the sign-in seems stuck, close the other Claude windows for a moment.

## Updates
The panel checks for a new version each time it opens. When one is available it shows **New version available** with an **Update** button; the update installs in a few seconds and keeps all your accounts.
Every update is signed by the author (RSA-3072). The app refuses anything that is not signed with the author's key or whose file does not match its published SHA-256, so a compromised download location cannot push modified code.

## Uninstall
- Windows: `windows\Uninstall.cmd`
- macOS: `mac-linux/uninstall-mac.command`
- Linux: `bash mac-linux/uninstall-linux.sh`

Each one asks whether to also delete the extra profiles. Your main Claude account is never touched.

## Where things are stored
| | Extra profiles | Account list |
|---|---|---|
| Windows | `%APPDATA%\Claude-Cont2`, `Claude-Cont3`… | `%APPDATA%\Claude-Accounts.json` |
| macOS | `~/Library/Application Support/Claude-Cont2`… | `~/Library/Application Support/Claude-Accounts.json` |
| Linux | `~/.config/Claude-Cont2`… | `~/.config/Claude-Accounts.json` |

---

## Română

Folosește mai multe conturi Claude în paralel în aplicația **Claude Desktop**, pe Windows, macOS și Linux. Un panou mic îți arată conturile cu nume și email, care sunt deschise, și le deschide sau le aduce în față cu un click.

> Instrument neoficial, fără legătură cu Anthropic. Poate înceta să funcționeze după un update al Claude Desktop.

**Cum funcționează:** pentru fiecare cont suplimentar, Claude Desktop pornește cu propriul folder de profil, deci fiecare cont își păstrează login-ul, conversațiile și setările. Contul principal rămâne neatins. Nu se trimite nimic nicăieri și nu se citesc parole, cookie-uri sau token-uri. Email-ul îl scrii o singură dată pentru fiecare cont.

**Instalare** (dezarhivează ZIP-ul mai întâi):
- **Windows:** dublu-click pe `windows\Install.cmd`. Apoi în Start: click dreapta pe **Conturi Claude** > **Pin to taskbar**.
- **macOS:** click dreapta pe `mac-linux/install-mac.command` > **Open**. Aplicația apare în `Applications` din folderul tău; trage-o în Dock.
- **Linux:** `cd mac-linux && bash install-linux.sh`, apoi caută **Conturi Claude** în meniul de aplicații.

**Folosire:** **Deschide / Comută** pornește contul sau îi aduce fereastra în față, **✎** setează numele și email-ul, **+ Adaugă cont** creează un profil nou în care te loghezi cu alt cont.

**Actualizări:** panoul verifică la fiecare deschidere dacă există o versiune nouă și afișează **Actualizează**. Fiecare actualizare e semnată digital de autor; aplicația refuză orice fișier nesemnat sau modificat.

**Dezinstalare:** `Uninstall.cmd` (Windows), `uninstall-mac.command` (macOS) sau `uninstall-linux.sh` (Linux). Te întreabă dacă vrei să ștergi și profilurile suplimentare.

Interfața apare automat în română dacă sistemul e setat în română, altfel în engleză.
