# Publicarea unei versiuni noi (doar pentru autor)

Aplicațiile instalate verifică la fiecare pornire `release/version.json` din acest repository.
Acceptă o versiune nouă doar dacă `version.json` e semnat cu cheia privată RSA-3072 a autorului
și dacă fișierul descărcat are exact SHA-256-ul din manifest. Cheia publică e inclusă în aplicații.

## Cheia privată
- Se află pe calculatorul autorului: `Documents\Claude Accounts - cheie semnare (PRIVAT)\release-key-PRIVATE.json`.
- **Nu o urca niciodată** pe GitHub sau altundeva (e exclusă și prin `.gitignore`). Fă-i o copie de rezervă offline.
- Dacă se pierde, actualizările semnate nu mai sunt posibile: utilizatorii ar trebui să reinstaleze manual o versiune cu o cheie nouă.
- Dacă e compromisă, generează alta (`python tools/rsa_tool.py keygen <folder>`), pune cheia publică nouă în ambele aplicații și cere utilizatorilor o reinstalare manuală.

## Pașii pentru o versiune nouă
1. Fă modificările în `windows/switcher.ps1` și/sau `mac-linux/claude_accounts.py`.
2. Din folderul repository-ului rulează:
   ```
   python tools/release.py --key "<calea>\release-key-PRIVATE.json" --version 1.2.0 --notes-ro "Ce e nou" --notes-en "What's new"
   ```
3. Fă commit și push (sau încarcă fișierele modificate pe github.com). Include tot folderul `release/`.
4. La următoarea deschidere, panoul utilizatorilor arată „Versiune nouă disponibilă” și butonul **Actualizează**.

Numărul versiunii trebuie să fie mai mare decât cel publicat; scriptul refuză altfel.

## Instalatorul .exe
După push, publică un tag cu același număr. GitHub Actions verifică semnătura, construiește `Claude-Accounts-Setup.exe` din sursă și îl pune la Releases:
```
git tag v1.3.0
git push origin v1.3.0
```
Dacă tag-ul nu corespunde cu `release/version.json`, build-ul se oprește.
