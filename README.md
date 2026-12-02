<div align="center">

# After Effects CEP Extension Skeleton

**A clean, copy-pasteable starter template for building Adobe After Effects CEP extensions — complete with a PowerShell CLI for setup, live debugging, CEP switching, and signed `.zxp` packaging.**

*Created by **Jhon** · Maintained by **SYT Team**.*

[![Adobe After Effects](https://img.shields.io/badge/Adobe-After%20Effects-9999FF?style=for-the-badge&logo=adobeaftereffects&logoColor=white)](https://www.adobe.com/products/aftereffects.html)
[![Adobe CEP](https://img.shields.io/badge/Adobe-CEP%204.x--12.x-FF0000?style=for-the-badge&logo=adobe&logoColor=white)](https://github.com/Adobe-CEP/CEP-Resources)
[![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-5391FE?style=for-the-badge&logo=powershell&logoColor=white)](https://learn.microsoft.com/powershell/)
[![SYT Team](https://img.shields.io/badge/Maintained%20by-SYT%20Team-2EA043?style=for-the-badge)](#-cep-resource-attribution)

</div>

---

## Overview

Instead of rebuilding `CSXS/manifest.xml`, `.debug`, `CSInterface.js`, ExtendScript JSON bridges, and `ZXPSignCmd` packaging for every new extension, duplicate the [`extension/`](./extension) folder and use `.\start.ps1` to initialize, debug, and package your project in minutes.

### Key Features
- **Copy-Paste Template:** Self-contained `extension/` directory modeled after an SDK skeleton workflow.
- **Interactive PowerShell CLI:** Single `.\start.ps1` launcher for initialization, live AE linking, CEP version switching, `.zxp` signing, and cleanup.
- **Plain, Responsive Panel UI:** Native-feeling After Effects dark theme designed to resize cleanly even on older CEF versions (including AE CC 2018).
- **Promise-Based ExtendScript Bridge:** `CEPBridge.callHost()` with automatic JSON serialization and a browser-preview fallback.
- **Automatic Operation Logs:** Every CLI run writes a full transcript to `./logs/*.log.txt`.

---

## Requirements

| Requirement | Details |
| :--- | :--- |
| **OS & Shell** | Windows with PowerShell 5.1+ |
| **Host App** | Adobe After Effects (CC / CC 2018 / 2020–2026+) |
| **Signing Tool** | `ZXPSignCmd.exe` (included in `extension/tools/`) |
| **Remote Debugging** | Chrome or Microsoft Edge *(optional)* |

---

## Folder Structure

```text
Script-SDK/
├── .gitignore                  # Ignores dist/, logs/, *.zxp, *.p12, node_modules/, OS files
├── README.md                   # Repository documentation
└── extension/                  # Copy-paste this folder to start a new extension
    ├── .debug                  # Chrome DevTools remote debugging port (default: 8088)
    ├── .gitignore              # Template-level gitignore
    ├── README.md               # Template quick reference
    ├── start.ps1               # Main CLI launcher (interactive menu or .\start.ps1 <command>)
    ├── cli/
    │   ├── _logger.ps1         # Transcript logger (saves to ./logs/*.log.txt)
    │   ├── build-zxp.ps1       # Packages & signs runtime files into ./dist/<Name>.zxp
    │   ├── clean.ps1           # Removes PlayerDebugMode and unlinks extension from AE
    │   ├── debug.ps1           # Links this folder into Adobe CEP extensions for live dev
    │   ├── init-extension.ps1  # Prompts for Name/Author/Port and updates manifest + HTML
    │   └── set-cep.ps1         # Switches bundled CEP SDK folder (e.g. CEP_4.x -> CEP_12.x)
    ├── CEP_4.x/                # Unmodified Adobe CEP SDK files (CSInterface.js, Vulcan.js, XSD)
    ├── CSXS/
    │   └── manifest.xml        # Extension metadata, host versions, panel geometry, Node flags
    ├── components/
    │   ├── app.js              # Panel UI controller
    │   ├── cepBridge.js        # Promise-based CEP <-> ExtendScript bridge + browser preview mock
    │   └── styles.css          # Plain, responsive After Effects panel styles
    ├── dist/                   # Generated .zxp, certificate, and end-user installers
    ├── jsx/
    │   └── hostscript.jsx      # ExtendScript (ES3) functions running inside After Effects
    ├── logs/                   # Generated CLI operation logs (*.log.txt)
    ├── pages/
    │   └── index.html          # Panel entry HTML
    └── tools/
        └── ZXPSignCmd.exe      # Adobe ZXP signing CLI
```

---

## Quick Start

### 1. Copy the `extension` folder
Duplicate `extension/` and rename the copy to your project name (for example, `MyNewExtension/`), then open PowerShell inside it:

```powershell
cd MyNewExtension
```

### 2. Initialize your extension identity
```powershell
.\start.ps1 init-extension
```
You will be prompted for:
- **Extension Name** *(e.g. `My New Extension`)*
- **Author Name** *(press Enter for `Your Name`)*
- **Debug Port** *(press Enter for `8088`)*

A valid reverse-domain bundle ID (e.g. `com.yourname.mynewextension`) is auto-generated and written to `CSXS/manifest.xml`, `.debug`, and `pages/index.html`. You can edit these anytime in `CSXS/manifest.xml` and `.debug`.

### 3. Link for live development
```powershell
.\start.ps1 debug
```
This enables `PlayerDebugMode` (`CSXS.4`–`CSXS.12`) in the Windows Registry and creates a directory junction at `%APPDATA%\Adobe\CEP\extensions\<ExtensionName>` so edits sync live.

### 4. Open in After Effects
Launch (or restart) After Effects and open:
**`Window -> Extensions -> <Your Extension Name>`**

> [!TIP]
> After editing HTML, CSS, JS, or JSX files, simply close and reopen the panel in After Effects to load your changes.

### 5. Build for distribution
```powershell
.\start.ps1 build-zxp
```
Outputs ready-to-share files into `./dist/`:
- `<ExtensionName>.zxp`
- `<ExtensionName>-cert.p12` *(auto-generated self-signed certificate)*
- `Install-<ExtensionName>.bat` & `Install-<ExtensionName>.ps1` *(one-click Windows installer)*

> [!NOTE]
> End users do **not** need `.debug`, `cli/`, or `tools/`. They only need the `.zxp` (or the `Install-*.bat` / `.ps1` from `dist/`).

---

## CLI Commands Reference

Run `.\start.ps1` with no arguments for an interactive menu, or pass a command directly:

| Command | Description |
| :--- | :--- |
| `.\start.ps1 init-extension` | Interactive setup for Extension Name, Author, Debug Port, and auto-generated Bundle ID |
| `.\start.ps1 debug` | Enables `PlayerDebugMode` and links the folder into `%APPDATA%\Adobe\CEP\extensions` |
| `.\start.ps1 set-cep` | Scans for `CEP_*` folders and prompts you to select one by number |
| `.\start.ps1 build-zxp` | Stages runtime files, signs `.zxp`, and generates installers inside `./dist/` |
| `.\start.ps1 clean` | Unlinks the extension from After Effects and clears `PlayerDebugMode` from registry |

Every CLI execution automatically saves a full transcript log to `./logs/<command>-<timestamp>.log.txt`.

---

## Where to Write Your Code

| File | Purpose |
| :--- | :--- |
| `pages/index.html` & `components/styles.css` | Panel markup and plain, responsive dark-mode styles |
| `components/app.js` | UI event handlers and DOM updates |
| `components/cepBridge.js` | `CEPBridge.callHost(fnName, ...args)` wrapper + browser preview mock |
| `jsx/hostscript.jsx` | ES3 ExtendScript running inside After Effects (`app.beginUndoGroup` / `_aeToJson`) |
| `CSXS/manifest.xml` | Panel dimensions, supported AE versions (`[12.0,99.9]`), and Node.js flags |

---

## Upgrading the CEP SDK

> [!IMPORTANT]
> **CEP Resource Attribution:** The `CEP_4.x/` folder included in this project originates from Adobe's official GitHub repository, **[Adobe CEP Resources](https://github.com/Adobe-CEP/CEP-Resources)** (`https://github.com/Adobe-CEP/CEP-Resources`). The contents inside the CEP folder remain **untouched and unmodified** by SYT Team, and all rights and ownership of the original CEP resources remain with Adobe.

1. Download a newer CEP folder (e.g. `CEP_12.x`) from **[https://github.com/Adobe-CEP/CEP-Resources](https://github.com/Adobe-CEP/CEP-Resources)** and place it inside your extension folder.
2. Run:
   ```powershell
   .\start.ps1 set-cep
   ```
3. Pick `CEP_12.x` from the numbered list.

This updates `pages/index.html` and `cli/build-zxp.ps1` while keeping `<RequiredRuntime Name="CSXS" Version="4.0" />` in `CSXS/manifest.xml` for broad After Effects compatibility. To require a minimum CSXS runtime version, pass `-RuntimeVersion`:

```powershell
.\start.ps1 set-cep -RuntimeVersion "12.0"
```

---

## Remote Debugging (Chrome DevTools)

With your panel open in After Effects:

1. Open Chrome and go to:
   ```text
   chrome://inspect/#devices
   ```
2. Check **Discover network targets**, click **Configure...**, add `localhost:8088`, and click **Done**.
3. Under **Remote Target**, locate your extension and click **inspect** to open Chrome DevTools (`Console`, `Elements`, `Network`).

> [!NOTE]
> **AE CC 2018 / older CEP:** Opening `http://localhost:8088` directly in modern Chrome displays a blank page (`document.registerElement is not a function` in the legacy CEF frontend). Using `chrome://inspect/#devices` uses Chrome's built-in DevTools instead and works reliably.

---

## Terms of Use

**Effective Date:** December 3, 2026  
**Maintainer:** Jhon (SYT Team)

By using, copying, modifying, or distributing this repository (**After Effects CEP Extension Skeleton**), you agree to the following terms:

### 1. Permitted Use
SYT Team permits you to:
- Use this template and its PowerShell automation scripts for personal or commercial After Effects CEP extension development.
- Modify and customize the template UI, JavaScript/ExtendScript code, and PowerShell commands/functions.
- Distribute and redistribute modified versions and compiled `.zxp` extensions built from this template.

### 2. Notice & Attribution Requirements
- **SYT Team Notice:** Retaining the original SYT Team copyright notice in the PowerShell scripts is required.
- **Adobe CEP Resources:** The `CEP_4.x/` folder included in this project originates from Adobe's official GitHub repository, [Adobe CEP Resources](https://github.com/Adobe-CEP/CEP-Resources). Its contents remain untouched and unmodified by SYT Team, and all rights and ownership of the original CEP resources remain with Adobe.

### 3. Disclaimer of Warranty
This template and its scripts are provided **"AS IS"**, without warranty of any kind, express or implied. SYT Team is not liable for any damages, data loss, or After Effects project issues arising from the use or modification of this template.

---

## Privacy Policy

**Effective Date:** December 3, 2026  
**Maintainer:** Jhon (SYT Team)

### 1. No Data Collection
The **After Effects CEP Extension Skeleton** does **not** collect, store, transmit, or share any personal data, telemetry, analytics, or usage tracking. Everything in this template runs locally on your machine.

### 2. Local Files & Registry
During normal development and packaging, the CLI tools generate local files on your computer only:
- **`extension/logs/*.log.txt`**: PowerShell transcript logs of local CLI commands.
- **`extension/dist/`**: Packaged `.zxp` extensions, installer scripts, and locally generated self-signed `.p12` certificates.
- **Windows Registry (`HKCU:\Software\Adobe\CSXS.*`)**: `PlayerDebugMode` is toggled locally only when you run `.\start.ps1 debug` and removed when you run `.\start.ps1 clean`.

All generated build artifacts and logs are excluded from Git by `.gitignore`.

### 3. Extensions You Build
If you use this skeleton to build an extension that connects to external APIs, servers, or third-party services, you are responsible for providing your own privacy policy covering how your extension handles user data.
