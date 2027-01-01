# QA Agent 4.3.4 - release notes

## Install
- **Windows:** double-click `INSTALL.cmd`.
- **Mac / Linux:** `sh install.sh`.
- The installer finds Claude Code, Codex and Antigravity and adds the agent to each. It installs the browser parts and registers the QA gateway (MCP server `qa`).
- An earlier version is upgraded in place. `node setup/install.mjs --rollback` goes back to it.
- After installing, restart your AI tool. Then run `qa doctor` in a project folder: every line should say OK.

## After the update, once
- **Projects with automated tests made by the agent:** run `qa framework helper` once in each of them. Until then their results are NOT VERIFIED.

## New in 4.3.4: charts and live dashboards
Ask for it in the chat, for example: "test the charts of the dashboard, hover and right click too".
- **Hover, click, double click, right click and tap** on a named point of a chart, such as "Feb" of "Sales". The agent finds the point with the real mouse and checks the tooltip or the menu that opens.
- **All the data of a chart** is read as a table, so it can be compared with a list, an API or an exported file.
- **Live data:** the agent watches the screen and names what changed. A live board that stands still is a FAIL.
- The same checks run in the automated tests it writes, in Playwright and in Java.

## Fixed in 4.3.4
- **File downloads and "the page fits the screen"** are now checked in automated tests too. Before, they were NOT VERIFIED there.
- **Amounts:** a test case that says `100` is met by `₹100.00` in any text or field, not only in a table. Another amount never counts: not `1,100.00`, not `100.50`.
- **No false FAIL** of the look check for controls that only screen readers use, and none when a live dashboard shows new data.

## Limits
- Checked on 18 charts of 13 libraries and on three public sample reports of Power BI. Your own dashboard can behave differently: tell us what you see.
- Maps and 3D charts that the graphics card draws are judged by their picture. Their data cannot be read.
- A report inside a frame of another address, such as Power BI in a portal, is read only when that address is listed in `allowedOrigins` of `.qa-agent/project.config.json`.
- Signing in to your company's Power BI is done by a person.
