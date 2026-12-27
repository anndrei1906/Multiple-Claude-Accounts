# Code signing policy

**Status:** the Windows installer is not code-signed yet. We plan to apply to the SignPath Foundation open source program. This page will be updated if the project is accepted.

- **What is built:** `Claude-Accounts-Setup.exe`, built only by the GitHub Actions workflow [`installer.yml`](.github/workflows/installer.yml) from the source in this repository, when a version tag is pushed.
- **Publisher:** Virtuos Art Lab SRL.
- **Author, reviewer and approver:** [anndrei1906](https://github.com/anndrei1906). Changes from other contributors are reviewed before merging, and each release is approved manually.
- **Updates inside the app** are signed separately with the author's RSA-3072 key. See [Updates and notifications](README.md#updates-and-notifications).
- **Privacy:** see [Privacy](README.md#privacy).

Claude is a trademark of Anthropic. This project is unofficial and not affiliated with Anthropic.
