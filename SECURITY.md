# Security Policy

## Reporting a Vulnerability

If you discover a security vulnerability in Cadence, please **do not** open a public issue. Instead, please report it responsibly by emailing us at security@example.com or through GitHub's private vulnerability reporting feature.

### How to Report

1. **GitHub Security Advisory** (Recommended):
   - Go to the [Cadence repository](https://github.com/vigneshsb403/Cadence)
   - Click the "Security" tab
   - Click "Report a vulnerability"
   - Fill in the security vulnerability form

2. **Email** (Alternative):
   - Send details to: vigneshsb403@gmail.com
   - Include: vulnerability description, affected versions, and reproduction steps
   - Please allow 48 hours for an initial response

### Information to Include

When reporting a vulnerability, please provide:

- **Description**: What is the vulnerability?
- **Affected Versions**: Which versions of Cadence are affected?
- **Reproduction Steps**: How can we reproduce the issue?
- **Impact**: What could an attacker do with this vulnerability?
- **Fix (optional)**: Do you have a suggested fix?

## Security Considerations

### Credential Storage
- Cadence stores all API credentials in the macOS Keychain
- Keychain access is protected by your system's security settings
- Never store credentials in plain text files or environment variables
- Consider using a strong macOS password to protect Keychain access

### API Communication
- All communication with Anthropic's API uses HTTPS/TLS encryption
- Credentials are transmitted securely and never logged
- No API credentials are stored in logs or configuration files

### Code Signing
- Released app bundles are code-signed (ad-hoc signature for local builds)
- Download Cadence from trusted sources (GitHub releases or Homebrew)
- Verify the SHA-256 checksum when downloading manually

### Permissions
- Cadence requests Keychain access to store credentials securely
- Grant Keychain access when prompted during first launch
- Deny access to revoke Cadence's credential access

## Security Best Practices for Users

1. **Keep Cadence Updated**: Always use the latest version for the latest security patches
   ```bash
   brew upgrade cadence
   ```

2. **Rotate API Keys**: Periodically rotate your Claude API keys
   - Visit https://console.anthropic.com/account/keys
   - Generate a new key and remove the old one

3. **Monitor Account Activity**: Check your usage dashboard for suspicious activity
   - Visit https://console.anthropic.com/account/billing/overview

4. **Secure Your Mac**: Use strong passwords and enable FileVault encryption
   - System Preferences → Security & Privacy → FileVault
   - Use a strong macOS password

5. **Report Suspicious Activity**: If you notice unusual usage patterns, contact Anthropic immediately

## Vulnerability Disclosure Timeline

We follow responsible disclosure practices:

1. **Vulnerability Report Received**: We acknowledge receipt within 48 hours
2. **Investigation**: We investigate and assess the severity (72 hours)
3. **Fix Development**: We develop and test a fix (varies by severity)
4. **Pre-Release Notification**: We notify major users before public release
5. **Public Release**: We release the patched version with security advisory
6. **Public Disclosure**: We publish details about the vulnerability

For critical vulnerabilities, we aim to have a fix within 7 days.

## Supported Versions

| Version | Supported          | End of Support |
|---------|------------------|-----------------|
| 1.0.x   | ✅ Yes           | TBD            |
| < 1.0.0 | ❌ No            | N/A            |

Only the latest version receives security updates. We recommend upgrading to the latest version promptly.

## Known Security Limitations

1. **No OAuth Token Refresh**: OAuth tokens are cached and not automatically refreshed. Re-authenticate periodically (monthly recommended).

2. **No End-to-End Encryption**: API communication is encrypted in transit but Anthropic's servers handle decryption.

3. **Local Keychain Access**: Any process on your Mac with Keychain access could potentially read stored credentials. Ensure your Mac is secure.

4. **Ad-hoc Code Signing**: Local builds use ad-hoc code signing. Deployed Cadence from Homebrew or GitHub releases should use proper signatures.

## Security Audit

Cadence is open source and available for security review:
- All source code is publicly available on GitHub
- No proprietary or closed-source components
- Security review and contributions are welcome
- Please follow responsible disclosure practices when reporting issues

## Dependencies

Cadence depends on:
- **swift-log**: Logging framework (https://github.com/apple/swift-log)
- **macOS APIs**: Native macOS Keychain and SwiftUI frameworks

For information about dependency security:
1. Check the `Package.swift` file for all dependencies
2. Review dependency changelogs for security updates
3. Keep your Swift toolchain and macOS updated

## Contact

- **Security Issues**: See reporting instructions above
- **Questions**: Open an issue on GitHub (non-sensitive questions only)
- **Discussions**: GitHub Discussions tab

---

**Last Updated**: 2026-01-18

Thank you for helping keep Cadence and our users secure! 🔒
