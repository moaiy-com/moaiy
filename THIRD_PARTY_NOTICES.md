# Third-Party Notices

Moaiy itself is source-available under the Elastic License 2.0 (ELv2). The components listed below are **not** relicensed under ELv2. Each component remains governed strictly by its own original license. ELv2 does not add restrictions to those third-party components.

Full license texts shipped with this repository:

- [`LICENSES/GPL-3.0.txt`](./LICENSES/GPL-3.0.txt)
- [`LICENSES/GPL-2.0.txt`](./LICENSES/GPL-2.0.txt)
- [`LICENSES/LGPL-2.1.txt`](./LICENSES/LGPL-2.1.txt)
- [`LICENSES/LGPL-3.0.txt`](./LICENSES/LGPL-3.0.txt)
- [`LICENSES/OFL-1.1.txt`](./LICENSES/OFL-1.1.txt)

## App Icon Attribution

- Asset: Moai Statue
- Author: ProSymbols
- Source: [Noun Project](https://thenounproject.com/browse/icons/term/moai-statue/)
- License: CC BY 3.0
- Attribution text:
  `Moai Statue by ProSymbols from Noun Project (CC BY 3.0)`
- Original attribution (HTML):
  `Moai Statue by ProSymbols from <a href="https://thenounproject.com/browse/icons/term/moai-statue/" target="_blank" title="Moai Statue Icons">Noun Project</a> (CC BY 3.0)`

## Bundled Font (`Moaiy/Resources/ScopeOne-Regular.ttf`)

- Font: Scope One Regular
- File: `Moaiy/Resources/ScopeOne-Regular.ttf`
- Copyright: Copyright 2015 Dalton Maag Ltd (`info@daltonmaag.com`)
- License: SIL Open Font License, Version 1.1
- License text: [`LICENSES/OFL-1.1.txt`](./LICENSES/OFL-1.1.txt)
- Reserved Font Name: none declared in the bundled font metadata
- Notes: The font is bundled unmodified as an app resource. The OFL copyright notice and license are also present in the font's own metadata. Dalton Maag and DaMa are trademarks of Dalton Maag Ltd.

## Bundled GnuPG Runtime (`Moaiy/Resources/gpg.bundle`)

Moaiy bundles command-line executables and shared libraries from the GnuPG project inside `gpg.bundle` to provide zero-configuration OpenPGP key management and encryption on macOS (Apple Silicon `arm64`). The binaries in the current bundle were assembled from Homebrew bottles, as recorded in `CHANGELOG.md` for `v1.0.7` (GnuPG bottle `2.5.24_1`).

### Architectural & Licensing Boundary

Moaiy (`com.moaiy.app`) is an independent macOS graphical frontend written in Swift. Moaiy **does not** statically or dynamically link against GnuPG, GPGME, or any GPL/LGPL C libraries. All cryptographic operations are performed at arm's length by spawning the standalone `gpg`, `gpg-agent`, `gpgconf`, `gpg-connect-agent`, and `scdaemon` executables via standard POSIX pipes (`Foundation.Process`) and parsing status-fd/colon-delimited output. `bin/pinentry` is a small Moaiy-owned helper (source in `scripts/moaiy-pinentry.c`) that answers GnuPG `CONFIRM` and supplies the User PIN from a mode `0600` token file. It is not a GnuPG binary.

Moaiy's own ELv2 terms apply only to Moaiy. They do not replace, narrow, or add conditions to the GPL, LGPL, or OFL terms that govern the bundled third-party components.

### Runtime policy (GnuPG 2.5.24)

Default key generation stays LibrePGP `--quick-gen-key … pqc`. On GnuPG 2.5.24 that preset is a Brainpool P-384 signing primary plus an encryption subkey `ky768_bp256` (ML-KEM-768 with Brainpool P-256, public-key algorithm id `8`). The user-facing name is ML-KEM-768 + Brainpool. Moaiy does not switch default generation to RFC 9980.

GnuPG 2.5.23 added `--allow-9980` so `gpg` can read RFC 9980 structures when an external policy requires it. Moaiy passes that option on commands that consume existing OpenPGP data (import, list, export, encrypt, decrypt, verify, and related key maintenance). It is not passed to key generation or to `--list-config`. Encrypting to an existing LibrePGP Kyber key still produces algorithm id `8` packets. This read path is not a claim that Moaiy is quantum-proof, and it is not a remediation for GPGME CVE-2026-129975 (Moaiy does not ship or link GPGME). Strict IETF-only implementations may still be unable to use LibrePGP Kyber keys created here.

### Included Components & Licenses

| Component | Binary / Library in `gpg.bundle` | Version | License | Upstream Project |
| :--- | :--- | :--- | :--- | :--- |
| **GnuPG** | `bin/gpg`, `bin/gpg-agent`, `bin/gpgconf`, `bin/gpg-connect-agent`, `bin/scdaemon` | 2.5.24 | GPL-3.0-or-later | [gnupg.org](https://gnupg.org/) |
| **libusb** | `lib/libusb-1.0.0.dylib` | 1.0.30 | LGPL-2.1-or-later | [libusb.info](https://libusb.info/) |
| **Libgcrypt** | `lib/libgcrypt.20.dylib` | 1.12.4 | LGPL-2.1-or-later AND GPL-2.0-or-later | [gnupg.org/software/libgcrypt](https://gnupg.org/software/libgcrypt/) |
| **Libgpg-error** | `lib/libgpg-error.0.dylib` | 1.62 | LGPL-2.1-or-later | [gnupg.org/software/libgpg-error](https://gnupg.org/software/libgpg-error/) |
| **Libassuan** | `lib/libassuan.9.dylib` | 3.0.2 | LGPL-2.1-or-later | [gnupg.org/software/libassuan](https://gnupg.org/software/libassuan/) |
| **Libksba** | `lib/libksba.8.dylib` | 1.9.1 | LGPL-3.0-or-later / GPL-2.0-or-later | [gnupg.org/software/libksba](https://gnupg.org/software/libksba/) |
| **nPth** | `lib/libnpth.0.dylib` | 1.8 | LGPL-2.1-or-later | [gnupg.org/software/npth](https://gnupg.org/software/npth/) |
| **GNU Readline** | `lib/libreadline.8.dylib` | 8.3.6 | GPL-3.0-or-later | [tiswww.case.edu/php/chet/readline/rltop.html](https://tiswww.case.edu/php/chet/readline/rltop.html) |
| **GNU gettext (`libintl`)** | `lib/libintl.8.dylib` | 1.0 | LGPL-2.1-or-later | [gnu.org/software/gettext](https://www.gnu.org/software/gettext/) |

Exact file checksums for the bundled binaries are recorded in `Moaiy/Resources/gpg.bundle/manifest.json`.

### Corresponding Source Code

The complete corresponding source for the bundled GnuPG executables and libraries is the upstream release source for the exact versions above, plus any Homebrew formula revisions and patches used to produce the bottles from which `scripts/prepare_gpg_bundle.sh` copies those binaries.

| Component | Exact version in this bundle | Upstream corresponding source | Homebrew formula / bottle notes |
| :--- | :--- | :--- | :--- |
| GnuPG | 2.5.24 (Homebrew bottle `2.5.24_1`) | [gnupg-2.5.24.tar.bz2](https://gnupg.org/ftp/gcrypt/gnupg/gnupg-2.5.24.tar.bz2) | Formula: [`Formula/g/gnupg.rb`](https://github.com/Homebrew/homebrew-core/blob/master/Formula/g/gnupg.rb). Bottle `2.5.24_1` applied the unprotected-ECDH import backports `42386bcf8861f04c1bdec5cbb139a03da83d8ef9` and `5523cec6913bcbd1a374d183899a6f298d2c0e32`. |
| libusb | 1.0.30 | [libusb-1.0.30.tar.bz2](https://github.com/libusb/libusb/releases/download/v1.0.30/libusb-1.0.30.tar.bz2) | Formula: [`Formula/lib/libusb.rb`](https://github.com/Homebrew/homebrew-core/blob/master/Formula/lib/libusb.rb) |
| Libgcrypt | 1.12.4 | [libgcrypt-1.12.4.tar.bz2](https://gnupg.org/ftp/gcrypt/libgcrypt/libgcrypt-1.12.4.tar.bz2) | Formula: [`Formula/lib/libgcrypt.rb`](https://github.com/Homebrew/homebrew-core/blob/master/Formula/lib/libgcrypt.rb) |
| Libgpg-error | 1.62 | [libgpg-error-1.62.tar.bz2](https://gnupg.org/ftp/gcrypt/libgpg-error/libgpg-error-1.62.tar.bz2) | Formula: [`Formula/lib/libgpg-error.rb`](https://github.com/Homebrew/homebrew-core/blob/master/Formula/lib/libgpg-error.rb) |
| Libassuan | 3.0.2 | [libassuan-3.0.2.tar.bz2](https://gnupg.org/ftp/gcrypt/libassuan/libassuan-3.0.2.tar.bz2) | Formula: [`Formula/lib/libassuan.rb`](https://github.com/Homebrew/homebrew-core/blob/master/Formula/lib/libassuan.rb) |
| Libksba | 1.9.1 | [libksba-1.9.1.tar.bz2](https://gnupg.org/ftp/gcrypt/libksba/libksba-1.9.1.tar.bz2) | Formula: [`Formula/lib/libksba.rb`](https://github.com/Homebrew/homebrew-core/blob/master/Formula/lib/libksba.rb) |
| nPth | 1.8 | [npth-1.8.tar.bz2](https://gnupg.org/ftp/gcrypt/npth/npth-1.8.tar.bz2) | Formula: [`Formula/n/npth.rb`](https://github.com/Homebrew/homebrew-core/blob/master/Formula/n/npth.rb) |
| GNU Readline | 8.3.6 | [readline-8.3.tar.gz](https://ftp.gnu.org/gnu/readline/readline-8.3.tar.gz) plus official 8.3 patches that produce 8.3.6 | Formula: [`Formula/r/readline.rb`](https://github.com/Homebrew/homebrew-core/blob/master/Formula/r/readline.rb). Patches: [readline-8.3-patches](https://ftp.gnu.org/gnu/readline/readline-8.3-patches/) |
| GNU gettext (`libintl`) | 1.0 | [gettext-1.0.tar.gz](https://ftp.gnu.org/gnu/gettext/gettext-1.0.tar.gz) | Formula: [`Formula/g/gettext.rb`](https://github.com/Homebrew/homebrew-core/blob/master/Formula/g/gettext.rb) |

Build and bundling scripts used to assemble `gpg.bundle` are included in this repository under `scripts/prepare_gpg_bundle.sh` and `scripts/verify_gpg_bundle.sh`.

If a listed upstream or Homebrew URL is unavailable, Moaiy will provide the complete corresponding source, including the Homebrew formula and patches used for that distributed bundle, on a physical medium or by equivalent download, for at least three years after distribution of the binary. Written requests may be sent to `security@moaiy.com` or opened as a GitHub Issue that asks for corresponding source.

### LGPL Relinking and Replacement

The LGPL libraries in `gpg.bundle/lib/` are distributed as separate dynamic libraries (`.dylib` files). A recipient may replace those libraries with a modified interface-compatible build, subject to the LGPL.

On macOS, those libraries and the Moaiy app are code-signed, and Moaiy runs inside the App Sandbox. After replacing a bundled dylib, the modified app or helper must be re-signed before macOS will load it. Replacement is not supported through the official signed update channel. Official signed binaries are covered by [TRADEMARKS.md](./TRADEMARKS.md).

### Written Offer

This notice, together with the source URLs above and the scripts in this repository, is the corresponding-source information for the bundled GPL and LGPL components. The three-year written offer in the previous section applies if those materials are not otherwise available to a recipient of the binaries.
