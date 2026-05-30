# Handover Specification: Sovereign Analog-to-Digital Bullet Journal Bridge & Local Claude Workspace

## 1. System Architecture Overview
This architecture establishes a high-performance, private, localized data-routing pipeline on an Android device via Termux. It processes physical Bullet Journal notebook entries via OCR, categorizes content using syntactic syntax rules, and distributes structured data across mobile and ecosystem apps. Simultaneously, it provisions a local interface for **Claude Code** to interact directly with the device's storage, clipboard, and GitHub repositories.

## 2. Environment Prerequisites & Local Tooling
The environment depends entirely on binaries compiled for Android's Bionic libc architecture. Execute this configuration payload inside a fresh Termux instance to provision dependencies:
- Core Utilities: nodejs, python, git, build-essential
- Hardware API Hooks: termux-api
- Parsing Toolsets: tesseract, tesseract-eng, imagemagick, jq, curl, fzf, ripgrep, fd

## 3. Claude Code Local Configuration
Claude Code versions 2.1.113 and higher utilize native compiled binaries that require a glibc Linux runtime. Because Termux utilizes Android's native Bionic libc, standard global NPM installations will fail with unexpected ELF flags. This system accommodates execution via two distinct paths:
- Pathway A: Pin to standard JS-entry architecture (version 2.1.112) with `DISABLE_AUTOUPDATER=1`.
- Pathway B: Running rolling upgrades safely inside an isolated `proot-distro` Ubuntu environment container.

## 4. Bullet Journal Syntax Specifications
- Incomplete Tasks (•): Route to Google Tasks API and PurposeOS Sheets.
- Completed Tasks (X): Route directly to Google Tasks API tracking IDs.
- Scheduled Events (○): Route to Google Calendar via QuickAdd API and PurposeOS Sheets.
- Logged Notes / Insights (—): Route directly to internal text storage.
