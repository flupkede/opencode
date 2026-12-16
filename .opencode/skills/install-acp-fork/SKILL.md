---
name: install-acp-fork
description: Installeer of werk Filip's opencode fork-build (ACP-fixes) bij voor gebruik als ACP-agent in Zed. Trigger bij "installeer de fork acp build", "opencode fork", "Filip's opencode", "fork build bijwerken" of "zet mijn Zed op de fork agent". Gebruik dit niet voor de gewone opencode-installatie.
---

# OpenCode fork-build installeren (ACP)

Installeert de fork-build van `flupkede/opencode` (Filip's ACP-fixes) **naast** de officiële
opencode: de binary komt in `~/.opencode/fork/opencode-acp[.exe]`, dus `opencode upgrade`, brew
en npm raken hem niet. Het script downloadt altijd de nieuwste release, verifieert SHA256SUMS en
installeert deze skill meteen mee.

## Stappen

1. Run het install-script (PowerShell op Windows, bash op Linux/macOS):

   ```powershell
   irm https://github.com/flupkede/opencode/releases/latest/download/install.ps1 | iex
   ```

   ```bash
   curl -fsSL https://github.com/flupkede/opencode/releases/latest/download/install.sh | bash
   ```

   Voor een specifieke versie: replace `latest/download` met `download/<tag>`. PowerShell
   kan `-Version` niet meegeven via `irm | iex` — gebruik daar de scriptblock-vorm:

   ```powershell
   & ([scriptblock]::Create((irm https://github.com/flupkede/opencode/releases/download/<tag>/install.ps1))) -Version <tag>
   ```

   In bash: `install.sh | bash -s -- <tag>`.

2. Controleer de installatie: run `~/.opencode/fork/opencode-acp --version` (PowerShell:
   `& "$HOME\.opencode\fork\opencode-acp.exe" --version`). De output moet een versie tonen.

3. Zet Zed erop: voeg in Zed's `settings.json` (`%APPDATA%\Zed\settings.json` op Windows,
   `~/.config/zed/settings.json` op Linux/macOS) het `agent_servers`-item toe dat het
   script print (command = het absolute pad naar `opencode-acp`, args `["acp"]`). Herlaad Zed.

4. Eerste keer: inloggen hoeft maar één keer en deelt de provider-credentials met de gewone
   opencode (zelfde auth.json). Draai in een terminal `opencode auth login` (de officiële
   binary) of `opencode-acp auth login`, voor je de ACP-client start.

## Verifiëren dat de ACP-agent werkt

- Start Zed en kies de "OpenCode (fork)" agent. Geen output of ongeldige protocol-output?
  Zet `--print-logs` vóór `acp` in de args (`"args": ["--print-logs", "acp"]`); de fork schrijft
  zijn logs dan naar stderr, stdout blijft puur ACP.
- `opencode-acp` in een gewone terminal lijkt te "hangen": normaal — het proces wacht op ACP-
  berichten op stdin. Start het vanuit de ACP-client, niet direct.

## Regels

- Draai nooit `opencode-acp upgrade`: die kan de fork-binary overschrijven met een officiële
  release. Bijwerken = dit script opnieuw draaien. Draait de agent nog (Zed open), dan zet
  het script de oude binary aan de kant als `opencode-acp.exe.old` en zet de nieuwe erin;
  herlaad Zed daarna.
- De fork-build leest en schrijft dezelfde sessions/config als de officiële opencode. Grote
  versie-afstand kan sessions ontoegankelijk maken; daarom alleen recent-gebouwde releases.
- Windows-helpers in de fork-build zijn niet ondertekend; SmartScreen kan een waarschuwing
  geven bij de eerste run. Dat is bekend, geen infectie.
