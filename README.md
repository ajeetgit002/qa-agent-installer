# QA Agent 4.3.4 - Installer

Claude Code, Codex aur Antigravity ke liye QA agent. Is folder me sirf installer hai.

## Install

Google Chrome pehle se hona chahiye. Node.js na ho to installer khud download karne ka option deta hai (administrator permission nahi lagti).

- **Windows:** `INSTALL.cmd` par double-click karein.
- **Mac ya Linux:** `sh install.sh` chalayein.

Phir AI tool band karke dobara kholein aur chat me likhein: `/qa setup doctor` (Codex me `$qa setup doctor`).

Install ke baad yeh folder delete kar sakte hain. Agent isme se nahi chalta.

## Kahan install hota hai

| Kya | Windows | Mac / Linux |
|---|---|---|
| Program | `%LOCALAPPDATA%\qa-agent\app` | `~/.local/share/qa-agent/app` |
| Aapke projects aur data | `%USERPROFILE%\.claude\qa-agent` | `~/.claude/qa-agent` |

## Update aur wapas jaana

- **Update:** naya installer lekar `INSTALL.cmd` dobara chalayein. Aapka data waisa hi rehta hai.
- **Purane version par wapas:** `INSTALL.cmd --rollback` (Mac / Linux: `sh install.sh --rollback`).
- **Saare options:** `INSTALL.cmd --help`.

Poori jaankari `QA_Agent_User_Guide.docx` me hai.
