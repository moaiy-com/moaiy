# Third-Party Notices

## App Icon Attribution

- Asset: Moai Statue
- Author: ProSymbols
- Source: [Noun Project](https://thenounproject.com/browse/icons/term/moai-statue/)
- License: CC BY 3.0
- Attribution text:
  `Moai Statue by ProSymbols from Noun Project (CC BY 3.0)`
- Original attribution (HTML):
  `Moai Statue by ProSymbols from <a href="https://thenounproject.com/browse/icons/term/moai-statue/" target="_blank" title="Moai Statue Icons">Noun Project</a> (CC BY 3.0)`

## Bundled GnuPG Runtime (`Moaiy/Resources/gpg.bundle`)

Moaiy bundles unmodified command-line executables and shared libraries from the GnuPG project inside `gpg.bundle` to provide zero-configuration OpenPGP key management and encryption on macOS (Apple Silicon `arm64`).

### Architectural & Licensing Boundary

Moaiy (`com.moaiy.app`) is an independent macOS graphical frontend written in Swift. Moaiy **does not** statically or dynamically link against GnuPG, GPGME, or any GPL/LGPL C libraries. All cryptographic operations are performed at arm's length by spawning the standalone `gpg`, `gpg-agent`, `gpgconf`, `gpg-connect-agent`, and `scdaemon` executables via standard POSIX pipes (`Foundation.Process`) and parsing status-fd/colon-delimited output. `bin/pinentry` is a small Moaiy-owned helper (source in `scripts/moaiy-pinentry.c`) that answers GnuPG `CONFIRM` and supplies the User PIN from a mode `0600` token file. It is not a GnuPG binary.

### Runtime policy (GnuPG 2.5.24)

Default key generation stays LibrePGP `--quick-gen-key … pqc`. On GnuPG 2.5.24 that preset is a Brainpool P-384 signing primary plus an encryption subkey `ky768_bp256` (ML-KEM-768 with Brainpool P-256, public-key algorithm id `8`). The user-facing name is ML-KEM-768 + Brainpool. Moaiy does not switch default generation to RFC 9980.

GnuPG 2.5.23 added `--allow-9980` so `gpg` can read RFC 9980 structures when an external policy requires it. Moaiy passes that option on commands that consume existing OpenPGP data (import, list, export, encrypt, decrypt, verify, and related key maintenance). It is not passed to key generation or to `--list-config`. Encrypting to an existing LibrePGP Kyber key still produces algorithm id `8` packets. This read path is not a claim that Moaiy is quantum-proof, and it is not a remediation for GPGME CVE-2026-129975 (Moaiy does not ship or link GPGME). Strict IETF-only implementations may still be unable to use LibrePGP Kyber keys created here.

### Included Components & Licenses

| Component | Binary / Library in `gpg.bundle` | Version | License | Upstream Project |
| :--- | :--- | :--- | :--- | :--- |
| **GnuPG** | `bin/gpg`, `bin/gpg-agent`, `bin/gpgconf`, `bin/gpg-connect-agent`, `bin/scdaemon` | 2.5.24 | GPL-3.0-or-later | [gnupg.org](https://gnupg.org/) |
| **libusb** | `lib/libusb-1.0.0.dylib` | 1.0.30 | LGPL-2.1-or-later | [libusb.info](https://libusb.info/) |
| **Libgcrypt** | `lib/libgcrypt.20.dylib` | 1.12.4 | LGPL-2.1-or-later | [gnupg.org/software/libgcrypt](https://gnupg.org/software/libgcrypt/) |
| **Libgpg-error** | `lib/libgpg-error.0.dylib` | 1.62 | LGPL-2.1-or-later | [gnupg.org/software/libgpg-error](https://gnupg.org/software/libgpg-error/) |
| **Libassuan** | `lib/libassuan.9.dylib` | 3.0.2 | LGPL-2.1-or-later | [gnupg.org/software/libassuan](https://gnupg.org/software/libassuan/) |
| **Libksba** | `lib/libksba.8.dylib` | 1.9.1 | LGPL-3.0-or-later / GPL-2.0-or-later | [gnupg.org/software/libksba](https://gnupg.org/software/libksba/) |
| **nPth** | `lib/libnpth.0.dylib` | 1.8 | LGPL-2.1-or-later | [gnupg.org/software/npth](https://gnupg.org/software/npth/) |
| **GNU Readline** | `lib/libreadline.8.dylib` | 8.3.6 | GPL-3.0-or-later | [tiswww.case.edu/php/chet/readline/rltop.html](https://tiswww.case.edu/php/chet/readline/rltop.html) |
| **GNU gettext (`libintl`)** | `lib/libintl.8.dylib` | 1.0 | LGPL-2.1-or-later | [gnu.org/software/gettext](https://www.gnu.org/software/gettext/) |

### Source Code Availability

Complete corresponding source code for the bundled GnuPG executables and libraries is available from the official GnuPG FTP mirrors ([https://gnupg.org/download/](https://gnupg.org/download/)) and GNU FTP mirrors ([https://ftp.gnu.org/gnu/](https://ftp.gnu.org/gnu/)). Build and bundling scripts used to assemble `gpg.bundle` are included in this repository under `scripts/prepare_gpg_bundle.sh` and `scripts/verify_gpg_bundle.sh`.
