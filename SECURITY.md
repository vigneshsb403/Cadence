# Security Policy

## Reporting a Vulnerability

If you discover a security vulnerability in Cadence, please **do not** open a public issue. Instead, please report it responsibly by emailing us at vigneshsb403@gmail.com or through GitHub's private vulnerability reporting feature.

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

Thank you for helping keep Cadence and our users secure! 🔒
