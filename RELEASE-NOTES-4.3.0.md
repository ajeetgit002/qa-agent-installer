# QA Agent 4.3.0 - release notes

## Install
- **Windows:** double-click `INSTALL.cmd`.
- **Mac / Linux:** `sh install.sh`.
- The installer finds Claude Code, Codex and Antigravity and adds the agent to each. It installs the browser parts and registers the QA gateway (MCP server `qa`).
- An earlier version is upgraded in place. `node setup/install.mjs --rollback` goes back to it.
- After installing, restart your AI tool. Then run `qa doctor` in a project folder: every line should say OK.

## What is new
- **Phones and tablets (responsive web).** Start a run on a phone or tablet screen (`device`: "Pixel 7", "iPhone 14", "iPad", or "390x844").
  - You can tap and swipe with a real touch screen.
  - Every observation has a `## Screen:` line, and the `fits` check fails when a page is wider than the screen.
- **Native mobile apps (Android, iOS) through Appium.** They use the same step rules and evidence as web runs: the expectation first, then the action, and the engine decides the verdict.
- **Test data, prepared and cleaned up automatically.** Records are created at run start and deleted at run end (`testData.records`, tool `qa_data`).
  - Only this run's records are deleted, and never on production.
  - Anything that could not be deleted is named in the report.
- **One call per step (`qa_step`).** Known steps go in one call (`qa_steps`). In our 20-case benchmark, tool calls dropped by 62% and answer size by 74%, with the same verdicts.
- **Human-like actions.** Any action can be done at a screen point: click, right-click, drag, type, scroll, upload, tap, swipe. Controls that only respond to the mouse are no longer BLOCKED.
- **Tables** are read as rows and columns. A new `cell` check tests one cell by its row and column.
- **Two users in one run** (`qa_switch_user`). Each identity is verified on screen. The report lists every sign-in.
- **Sign-in safety after a pause.** If someone else signed in while a run was paused, this is found before the next step. The other user is signed out, and the run's user is signed in again and verified.
- **Known screens.** The agent learns the way to each screen from finished runs, so the next run does not explore again.
- **Works under heavy load.**
  - A busy engine is no longer stopped as hung.
  - A Chrome that is closed or crashes is brought back.
  - The CLI commands no longer freeze: `qa browser check`, `qa doctor`, `qa a11y`.
- **Honest empty results.** A result that says nothing was done always says why. For example, a process list that could not be read shows "NOT counted", not "0".
- **Saved passwords.** Saved credentials are typed by the engine only. They never appear in chat, logs, reports or evidence.

## What was checked for this build
- Every changed area passed its own tests and the tests of the areas it affects, on Windows 11:
  - the gateway and its recovery;
  - sign-in and two users;
  - mobile and native;
  - test data;
  - the screen map;
  - the installer;
  - reports;
  - the engine core.
- **Real Android emulator** (Appium 3.9 + UiAutomator2), Settings app:
  - tap, toggle, back and swipe all passed;
  - a deliberately wrong expectation correctly FAILED.
- **Heavy load:** about 2 GB of memory held and 6 of 8 CPU cores busy, with antivirus on.
  - The recovery and isolation tests passed 3 of 3.
  - Two defects found under this load were fixed and re-tested under the same load.
- This installer was installed into a clean test profile and checked:
  - version 4.3.0;
  - no test files shipped;
  - `qa doctor` and `qa browser check` run;
  - the QA gateway lists all 30 tools.

## Not yet done for this build
- **The complete regression suite has not been run on this exact build.** Per-area tests above passed, but the full suite takes about 2 hours and is still to be run. Report anything unusual to the QA Agent owner.
- **macOS and Linux:** not tested yet. They are proven by the Windows/macOS/Linux check that runs when the release is tagged.
- **iOS native apps:** the code and tests are there, but they were not run on a real iPhone simulator, because that needs a Mac with Xcode.
- **One rare stall:** a browser test once stalled in a long test run and never came back. It could not be reproduced since, so it is watched, not fixed.
