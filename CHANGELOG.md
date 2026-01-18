# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.0.0] - 2026-01-18

### Added
- Initial release of Cadence
- Real-time Claude API usage monitoring in macOS menu bar
- Support for 5-hour session window tracking
- Support for 7-day weekly usage tracking
- OAuth authentication for Claude accounts
- Web API key authentication
- Claude CLI credentials detection and integration
- Secure credential storage using macOS Keychain
- Account email detection and display
- Intelligent memory caching to minimize API calls
- Graceful error handling and reporting
- Universal binary support (x86_64 + arm64)
- Click-to-refresh usage data
- Automatic periodic refresh of usage metrics
- Comprehensive logging system
- App bundle with icon and Info.plist configuration
- Code signing support (ad-hoc for local use)
- Swift Package Manager configuration for easy building
- Comprehensive documentation and README
- MIT License

### Features
- Menu bar status indicator showing current usage percentage
- Dropdown menu with detailed usage information
- Settings interface for credential management
- Support for multiple authentication methods
- Rate-limited API calls with smart caching
- Error notifications and troubleshooting guidance

### Security
- All credentials stored exclusively in macOS Keychain
- No data collection or analytics
- No tracking or telemetry
- Open source code for security review

### Technical
- Built with Swift 6.0 with strict concurrency enabled
- SwiftUI-based menu bar interface
- Async/await for concurrent operations
- Type-safe Swift Package Manager project
- Comprehensive error handling and recovery
- Structured logging with swift-log

[Unreleased]: https://github.com/vigneshsb403/Cadence/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/vigneshsb403/Cadence/releases/tag/v1.0.0
