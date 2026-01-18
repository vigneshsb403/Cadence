# Cadence

A lightweight macOS menu bar application that monitors your Claude API usage in real-time. Stay aware of your rate limits across 5-hour session windows and 7-day usage periods without leaving your workflow.

![Cadence Demo](assets/demo.gif)

## Features

- **Real-time Usage Monitoring**: View your Claude API usage directly from the macOS menu bar
- **5-Hour Session Tracking**: Monitor your current 5-hour rate window usage
- **7-Day Weekly Usage**: Track your weekly usage across all Claude models
- **Multiple Authentication Methods**: Support for OAuth, Web API tokens, and Claude CLI credentials
- **Secure Credential Storage**: Credentials are securely stored in the macOS Keychain
- **Intelligent Caching**: Minimizes API calls with smart memory caching
- **Error Handling**: Graceful error reporting if authentication or API calls fail
- **Account Detection**: Displays your Claude account email when available
- **Menu Bar Integration**: Lightweight, always-available status bar interface

## Requirements

- macOS 14.0 (Sonoma) or later
- Apple Silicon (arm64) or Intel (x86_64) processor
- Claude API credentials (available at https://console.anthropic.com)

## Installation

### Via Homebrew (Recommended)

First, add the Cadence tap:

```bash
brew tap vigneshsb403/cadence
brew install cadence
```

Then launch Cadence:

```bash
open -a Cadence
```

The app will appear in your menu bar as a status icon.

### Manual Installation

1. Download the latest release from [GitHub Releases](https://github.com/vigneshsb403/Cadence/releases)
2. Extract the `Cadence.app` from the zip file
3. Move `Cadence.app` to your `/Applications` folder
4. Launch it from Spotlight or Finder

### Build from Source

**Requirements:**
- Swift 6.0 or later
- Xcode Command Line Tools

```bash
git clone https://github.com/vigneshsb403/Cadence.git
cd Cadence
./Scripts/build.sh
```

The compiled app will be available at `build/Cadence.app`.

## Usage

### First Launch

When you first launch Cadence, it will prompt you to authenticate. You have three options:

#### 1. OAuth Authentication (Recommended)
- Select "OAuth" from the menu
- Your browser will open to authenticate with your Claude account
- Credentials are securely stored and automatically renewed

#### 2. Web API Key
- Get your API key from https://console.anthropic.com/account/keys
- Paste it when prompted
- The app will validate the key and display your usage

#### 3. Claude CLI Credentials
- If you have Claude CLI installed and configured, Cadence can automatically detect your credentials
- No additional setup needed

### Menu Bar Display

Once authenticated, Cadence displays your current usage:

- **5-Hour Session**: Shows percentage used (e.g., "45% / 5h")
- **Weekly Usage**: Shows 7-day usage if available (e.g., "120K / 7d")
- **Account Email**: Your Claude account email (if detected)

Click the menu bar icon to refresh the data or access settings.

## Configuration

### Updating Credentials

To switch accounts or authentication methods:

1. Click the Cadence menu bar icon
2. Select "Settings"
3. Choose "Update Credentials"
4. Select your preferred authentication method
5. Follow the prompts to authenticate

### Refresh Interval

By default, Cadence refreshes usage data every 5 minutes. This can be adjusted in settings:

1. Click the menu bar icon
2. Select "Settings"
3. Adjust the "Refresh Interval" slider
4. Save your changes

### Removing Credentials

To remove stored credentials:

1. Click the menu bar icon
2. Select "Settings"
3. Click "Remove Credentials"
4. Confirm the action

This will also remove the app from your Keychain.

## Troubleshooting

### "Authentication Failed" Error

**Problem**: The app shows an authentication error

**Solutions**:
1. Verify your API key or OAuth credentials are correct
2. Check your internet connection
3. Try updating your credentials:
   - Click the menu bar icon → Settings → Update Credentials
4. If using OAuth, ensure cookies are enabled in your browser
5. Restart Cadence and try again

### "Unable to Fetch Usage" Error

**Problem**: The app cannot retrieve usage data

**Solutions**:
1. Check your internet connection
2. Verify your API credentials are still valid
3. Ensure your Claude account has access to usage data
4. Try refreshing manually (click menu icon → Refresh)
5. Restart the application

### App Doesn't Appear in Menu Bar

**Problem**: Cadence installed but doesn't show in menu bar

**Solutions**:
1. Verify the app launched: Check Activity Monitor for "Cadence"
2. Check System Preferences → General → Login Items - Cadence should be there
3. Try relaunching the application
4. Reinstall: Remove the app and reinstall via Homebrew or manually

### High Memory Usage

**Problem**: Cadence is using excessive memory

**Solutions**:
1. This is usually due to a stuck network request
2. Quit the app and relaunch
3. Check your internet connection
4. Try clearing stored credentials and re-authenticating

### Credentials Not Persisting

**Problem**: Credentials are lost after restart

**Solutions**:
1. This could indicate a Keychain permission issue
2. Check System Preferences → Security & Privacy
3. Ensure Cadence is allowed to access Keychain
4. Try re-authenticating and granting Keychain access when prompted

## Privacy & Security

- **Local Storage Only**: All credentials are stored exclusively in your macOS Keychain
- **No Data Collection**: Cadence does not collect any usage data or personal information
- **Open Source**: Full source code is available for security review
- **No Tracking**: The application contains no analytics or telemetry

## Advanced

### CLI Usage

Cadence includes a CLI binary for automation:

```bash
# Check current usage
cadence usage

# Get usage in JSON format
cadence usage --json

# Refresh cached usage
cadence refresh

# View configuration
cadence config
```

### Logging

Debug logs are written to:

```
~/Library/Logs/Cadence/
```

To enable verbose logging, set the environment variable:

```bash
CADENCE_LOG_LEVEL=debug open -a Cadence
```

## Building for Distribution

### Create a Release

```bash
./Scripts/release.sh v1.0.0
```

This will:
1. Build a universal binary (arm64 + x86_64)
2. Create a distributable `.zip` file
3. Generate SHA-256 checksum for Homebrew

## Contributing

Contributions are welcome! Please feel free to submit issues and pull requests to improve Cadence.

## License

Cadence is released under the MIT License. See the [LICENSE](LICENSE) file for details.

## Support

- **Issues**: Report bugs on [GitHub Issues](https://github.com/vigneshsb403/Cadence/issues)
- **Discussions**: Ask questions on [GitHub Discussions](https://github.com/vigneshsb403/Cadence/discussions)
- **Security**: For security vulnerabilities, see [SECURITY.md](SECURITY.md)

## Acknowledgments

Built with:
- Swift 6.0
- SwiftUI
- Anthropic's Claude API
- macOS Keychain for secure credential storage

---

**Made with ❤️ for Claude API developers**
