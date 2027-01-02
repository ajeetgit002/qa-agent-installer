# QA Agent 4.3.6 - Installer

Claude Code, Codex aur Antigravity ke liye QA agent. Is folder me sirf installer hai.

## Install

Google Chrome pehle se hona chahiye. Node.js na ho to installer khud download karne ka option deta hai (administrator permission nahi lagti).

- **Windows:** `INSTALL.cmd` par double-click karein.
- **Mac ya Linux:** `sh install.sh` chalayein.

Phir AI tool band karke dobara kholein aur chat me likhein: `/qa setup doctor` (Codex me `$qa setup doctor`).

Install ke baad yeh folder delete kar sakte hain. Agent isme se nahi chalta.

## Pehla test

1. AI tool me apne project ka folder kholein. Khaali folder bhi chalega.
2. Likhein, test ya UAT site ke address ke saath (production ka nahi):
   `/qa poora app test karo https://test.mycompany.com, user qa.tester`
3. Site login maange to agent batata hai password kis file me likhna hai. Password chat me na likhein.

Agent khud sign in karta hai, har screen dekhta hai, test cases likhta hai aur chalata hai. Ant me ek jawab: kya theek, kya FAIL (picture ke saath) aur kya test nahi hua.

Agli baar address ki zaroorat nahi. Aur baatein: `login test karo`, `aur scenario nikalo`, `naye build me kya badla`. Badi app me pehle sirf zaroori case: `P1 cases chalao`. Saare case ek ghanta ya zyada le sakte hain.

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
