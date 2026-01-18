import Foundation
import Logging

/// Fetches Claude usage by parsing CLI output
public actor CLIFetcher {
    private let logger: Logger
    private let claudeBinary: String
    private let timeout: TimeInterval

    public init(
        logger: Logger,
        claudeBinary: String = "claude",
        timeout: TimeInterval = 20
    ) {
        self.logger = logger
        self.claudeBinary = claudeBinary
        self.timeout = timeout
    }

    /// Fetch usage by running claude /usage command
    public func fetchUsage() async throws -> UsageSnapshot {
        logger.info("Fetching usage via Claude CLI")

        // 1. Find Claude binary
        guard let binaryPath = findClaudeBinary() else {
            throw FetchError.cliNotInstalled
        }

        logger.info("Found Claude CLI at: \(binaryPath)")

        // 2. Execute /usage command
        let output = try await executeCommand(binary: binaryPath, argument: "/usage")

        // 3. Parse the output
        return try parseOutput(output)
    }

    private func findClaudeBinary() -> String? {
        // Check common locations
        let possiblePaths = [
            "/usr/local/bin/claude",
            "/opt/homebrew/bin/claude",
            NSHomeDirectory() + "/.npm-global/bin/claude",
            NSHomeDirectory() + "/.local/bin/claude",
        ]

        for path in possiblePaths {
            if FileManager.default.isExecutableFile(atPath: path) {
                return path
            }
        }

        // Try which command
        if let whichResult = runWhich(claudeBinary) {
            return whichResult
        }

        return nil
    }

    private func runWhich(_ binary: String) -> String? {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/which")
        process.arguments = [binary]

        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = FileHandle.nullDevice

        do {
            try process.run()
            process.waitUntilExit()

            if process.terminationStatus == 0 {
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                if let result = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines),
                   !result.isEmpty {
                    return result
                }
            }
        } catch {
            // Ignore
        }

        return nil
    }

    private func executeCommand(binary: String, argument: String) async throws -> String {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: binary)
        process.arguments = [argument]

        // Set up pipes
        let stdoutPipe = Pipe()
        let stderrPipe = Pipe()
        process.standardOutput = stdoutPipe
        process.standardError = stderrPipe

        // Set environment to avoid interactive prompts
        var env = ProcessInfo.processInfo.environment
        env["CI"] = "true"
        env["TERM"] = "dumb"
        process.environment = env

        do {
            try process.run()
        } catch {
            throw FetchError.cliParseFailed("Failed to start: \(error.localizedDescription)")
        }

        // Wait with timeout
        let deadline = Date().addingTimeInterval(timeout)

        while process.isRunning && Date() < deadline {
            try await Task.sleep(nanoseconds: 100_000_000) // 0.1s
        }

        if process.isRunning {
            process.terminate()
            throw FetchError.cliTimeout
        }

        // Read output
        let stdoutData = stdoutPipe.fileHandleForReading.readDataToEndOfFile()
        let stderrData = stderrPipe.fileHandleForReading.readDataToEndOfFile()

        let stdout = String(data: stdoutData, encoding: .utf8) ?? ""
        let stderr = String(data: stderrData, encoding: .utf8) ?? ""

        if process.terminationStatus != 0 && stdout.isEmpty {
            let errorMsg = stderr.isEmpty ? "Exit code \(process.terminationStatus)" : stderr
            throw FetchError.cliParseFailed(errorMsg.trimmingCharacters(in: .whitespacesAndNewlines))
        }

        logger.info("CLI output received (\(stdout.count) chars)")
        return stdout + stderr
    }

    private func parseOutput(_ output: String) throws -> UsageSnapshot {
        // Strip ANSI escape codes
        let clean = stripANSICodes(output)

        // Extract percentages
        let percentages = extractPercentages(from: clean)

        guard !percentages.isEmpty else {
            // Check for error messages
            if clean.contains("not logged in") || clean.contains("please log in") {
                throw FetchError.cliParseFailed("Not logged in to Claude CLI")
            }
            throw FetchError.cliParseFailed("No usage data found in output")
        }

        // First percentage is session usage
        let sessionPercent = percentages[0]

        // Second percentage (if exists) is weekly usage
        let weeklyPercent = percentages.count > 1 ? percentages[1] : nil

        // Try to extract reset times
        let sessionReset = extractResetTime(from: clean, label: "session")
        let weeklyReset = extractResetTime(from: clean, label: "week")

        let session = RateWindow(
            usedPercent: sessionPercent,
            resetsAt: nil,
            resetDescription: sessionReset
        )

        let weekly = weeklyPercent.map { percent in
            RateWindow(
                usedPercent: percent,
                resetsAt: nil,
                resetDescription: weeklyReset
            )
        }

        logger.info("CLI parse successful: \(Int(sessionPercent))% session used")

        return UsageSnapshot(
            session5Hour: session,
            weeklyAllModels: weekly
        )
    }

    private func stripANSICodes(_ text: String) -> String {
        // Remove ANSI escape sequences
        let pattern = "\u{001B}\\[[0-9;]*[a-zA-Z]"
        guard let regex = try? NSRegularExpression(pattern: pattern, options: []) else {
            return text
        }
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        return regex.stringByReplacingMatches(in: text, options: [], range: range, withTemplate: "")
    }

    private func extractPercentages(from text: String) -> [Double] {
        // Match patterns like "45%" or "45 %" with optional "used" or "left"
        let pattern = #"(\d{1,3})\s*%\s*(used|left)?"#

        guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) else {
            return []
        }

        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        let matches = regex.matches(in: text, options: [], range: range)

        return matches.compactMap { match -> Double? in
            guard match.numberOfRanges >= 2,
                  let valueRange = Range(match.range(at: 1), in: text),
                  let value = Double(text[valueRange]) else {
                return nil
            }

            // Check if it's "left" (need to invert)
            if match.numberOfRanges >= 3,
               let kindRange = Range(match.range(at: 2), in: text) {
                let kind = String(text[kindRange]).lowercased()
                if kind.contains("left") {
                    return 100 - value
                }
            }

            return value
        }
    }

    private func extractResetTime(from text: String, label: String) -> String? {
        // Look for patterns like "Resets in 2h 34m" near the label
        let lines = text.components(separatedBy: .newlines)

        for (index, line) in lines.enumerated() {
            let lowercased = line.lowercased()
            if lowercased.contains(label) {
                // Check this line and next few lines for reset info
                for offset in 0..<3 where index + offset < lines.count {
                    let checkLine = lines[index + offset]
                    if let resetMatch = checkLine.range(of: #"[Rr]esets?\s+(in\s+)?[\d\w\s]+"#, options: .regularExpression) {
                        return String(checkLine[resetMatch]).trimmingCharacters(in: .whitespaces)
                    }
                }
            }
        }

        return nil
    }
}
