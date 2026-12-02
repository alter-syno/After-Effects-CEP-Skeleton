<div align="center">

# After Effects CEP Extension Skeleton

**Self-contained starter template for Adobe After Effects CEP extensions.**

*Created by **Jhon** · Maintained by **SYT Team**.*

[![Adobe After Effects](https://img.shields.io/badge/Adobe-After%20Effects-9999FF?style=for-the-badge&logo=adobeaftereffects&logoColor=white)](https://www.adobe.com/products/aftereffects.html)
[![Adobe CEP](https://img.shields.io/badge/Adobe-CEP%204.x--12.x-FF0000?style=for-the-badge&logo=adobe&logoColor=white)](https://github.com/Adobe-CEP/CEP-Resources)
[![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-5391FE?style=for-the-badge&logo=powershell&logoColor=white)](https://learn.microsoft.com/powershell/)

</div>

---

## Folder Structure

```text
extension/
├── .debug                  # Chrome DevTools remote debugging port (default: 8088)
├── .gitignore              # Ignores dist/, logs/, *.zxp, *.p12, node_modules/, OS files
├── start.ps1               # Main CLI launcher (interactive menu or .\start.ps1 <command>)
├── cli/
│   ├── _logger.ps1         # Transcript logger (saves to ./logs/*.log.txt)
│   ├── build-zxp.ps1       # Packages & signs the extension into ./dist/<Name>.zxp
│   ├── clean.ps1           # Removes PlayerDebugMode and unlinks extension from AE
│   ├── debug.ps1           # Links this folder to %APPDATA%\Adobe\CEP\extensions for live dev
│   ├── init-extension.ps1  # Prompts for Name/Author/Port and updates manifest + HTML
│   └── set-cep.ps1         # Switches the bundled CEP SDK folder (e.g. CEP_4.x -> CEP_12.x)
├── CEP_4.x/                # Unmodified Adobe CEP SDK files (CSInterface.js, Vulcan.js, XSD)
├── CSXS/
│   └── manifest.xml        # Extension metadata, host versions, panel geometry, Node flags
├── components/
│   ├── app.js              # Panel UI controller
│   ├── cepBridge.js        # Promise-based CEP <-> ExtendScript bridge + browser preview mock
│   └── styles.css          # Plain, responsive After Effects panel styles
├── dist/                   # Generated ZXP package, certificate, and end-user installers
├── jsx/
│   └── hostscript.jsx      # ExtendScript (ES3) host functions running inside After Effects
├── logs/                   # Generated CLI operation logs (*.log.txt, gitignored)
├── pages/
│   └── index.html          # Panel entry HTML
└── tools/
    └── ZXPSignCmd.exe      # Adobe ZXP signing CLI
```

---

## Quick Start

Run `.\start.ps1` for an interactive menu, or pass a command directly:

1. **Copy this folder** and rename it (e.g., `MyNewExtension/`).
2. **Initialize your extension identity** *(prompts for Name, Author, and Debug Port; auto-generates a valid bundle ID)*:
   ```powershell
   .\start.ps1 init-extension
   ```
3. **Link for local development** *(enables `PlayerDebugMode` and creates a junction in Adobe CEP extensions)*:
   ```powershell
   .\start.ps1 debug
   ```
4. **Open After Effects** -> `Window -> Extensions -> <Your Extension Name>`.
   - Close and reopen the panel after editing files to reload changes.
5. **Build for distribution** *(outputs `.zxp` and installer scripts into `.\dist\`)*:
   ```powershell
   .\start.ps1 build-zxp
   ```
6. **Clean up debug mode & AE link** *(removes `PlayerDebugMode` and unlinks the extension)*:
   ```powershell
   .\start.ps1 clean
   ```

---

## Switching CEP Version (e.g. `CEP_12.x`)

> [!IMPORTANT]
> **CEP Resource Attribution:** The `CEP_4.x/` folder included in this project originates from Adobe's official GitHub repository, **[Adobe CEP Resources](https://github.com/Adobe-CEP/CEP-Resources)** (`https://github.com/Adobe-CEP/CEP-Resources`). The contents inside the CEP folder remain **untouched and unmodified** by SYT Team, and all rights and ownership of the original CEP resources remain with Adobe.

Download a newer CEP folder (e.g. `CEP_12.x`) from **[https://github.com/Adobe-CEP/CEP-Resources](https://github.com/Adobe-CEP/CEP-Resources)**, place it inside `extension/`, and run:

```powershell
.\start.ps1 set-cep
```

This lists all detected `CEP_*` folders, prompts you to pick one by number, and updates `pages/index.html` and `cli/build-zxp.ps1` while keeping `CSXS` runtime at `4.0` for broad AE compatibility. To require a minimum CSXS runtime version, pass `-RuntimeVersion`:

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
3. Under **Remote Target**, find your extension and click **inspect** to open Chrome DevTools (`Console`, `Elements`, `Network`).

> [!NOTE]
> **AE CC 2018 / older CEP:** Opening `http://localhost:8088` directly in modern Chrome shows a blank page (`document.registerElement is not a function` in the old CEF frontend). Using `chrome://inspect/#devices` uses Chrome's own DevTools instead and works reliably.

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
- **`logs/*.log.txt`**: PowerShell transcript logs of local CLI commands.
- **`dist/`**: Packaged `.zxp` extensions, installer scripts, and locally generated self-signed `.p12` certificates.
- **Windows Registry (`HKCU:\Software\Adobe\CSXS.*`)**: `PlayerDebugMode` is toggled locally only when you run `.\start.ps1 debug` and removed when you run `.\start.ps1 clean`.

All generated build artifacts and logs are excluded from Git by `.gitignore`.

### 3. Extensions You Build
If you use this skeleton to build an extension that connects to external APIs, servers, or third-party services, you are responsible for providing your own privacy policy covering how your extension handles user data.
