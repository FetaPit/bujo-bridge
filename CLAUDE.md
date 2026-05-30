# CLAUDE.md - Android Workstation Guidelines

## System Constraints
- Operating Environment: Termux (Android aarch64, Bionic libc).
- Execution Restrictions: No systemd, no native glibc binaries outside PRoot container blocks.
- Hardware Interface: Execute all device interactions strictly through native `termux-api` commands.

## Code Standards
- Shell Scripting: Pure Bash. Use explicit headers (`#!/data/data/com.termux/files/usr/bin/bash`).
- Data Formats: Validate all JSON outputs with strict `jq` syntax structures before piping to API requests.
