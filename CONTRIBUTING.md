# Source Review and Feedback

Moaiy publishes its source so that anyone can inspect and review the code. The public repository is for security review and code review.

**External pull requests are not accepted.** Please do not fork this repository in order to submit a pull request. Unsolicited pull requests from outside the maintainer allowlist are closed automatically.

## How to send feedback

- **Bugs, usability problems, and feature requests:** open a [GitHub Issue](https://github.com/moaiy-com/moaiy/issues) using the issue templates.
- **Security vulnerabilities:** do **not** file a public issue. Follow [SECURITY.md](./SECURITY.md) and write to `security@moaiy.com`.
- **Code-review findings:** open a GitHub Issue that describes the file, the observed behavior, and the risk. Do not attach secrets, private keys, or passphrases.

Security reports and review comments are feedback. They are not code contributions, and they do not change the license of Moaiy.

## License

Moaiy itself is source-available under the [Elastic License 2.0](./LICENSE). Historical releases through `v1.0.7` remain under the original MIT License. Bundled third-party components keep their own original licenses. See [THIRD_PARTY_NOTICES.md](./THIRD_PARTY_NOTICES.md).

## Maintainer notes

The rest of this document is for repository maintainers and authorized automation. It is not an invitation for external pull requests.

### Development setup

- macOS 14.0 or later
- Xcode with macOS 14+ SDK support
- Swift 6.2 or later

Build and test commands are listed in [AGENTS.md](./AGENTS.md) and [README.md](./README.md).

### Coding standards

- Use Swift 6.2 or later and Swift concurrency (`async`/`await`).
- Keep ViewModels `@MainActor`. Views talk to ViewModels, not directly to services.
- Route user-facing strings through `Moaiy/Resources/Localizable.xcstrings`.
- Follow the architecture and sandbox invariants in [`.cursorrules`](./.cursorrules) and [AGENTS.md](./AGENTS.md).
- Run `./scripts/check_architecture_guards.py` and `./scripts/test_guards.sh` before opening an internal pull request.

### Internal pull requests

Authorized maintainers and allowlisted automation may open pull requests. Those pull requests should use [`.github/pull_request_template.md`](./.github/pull_request_template.md) and follow [REVIEW.md](./REVIEW.md). Humans merge.

Commit messages follow [Conventional Commits](https://www.conventionalcommits.org/):

```
<type>[optional scope]: <description>
```

### Getting help

- Issues: [GitHub Issues](https://github.com/moaiy-com/moaiy/issues)
- Security: `security@moaiy.com` and [SECURITY.md](./SECURITY.md)
- Documentation: [`doc/`](./doc/)
