# QA Agent - release notes

All versions in one file, the newest first.

## Install
- **Windows:** double-click `INSTALL.cmd`.
- **Mac / Linux:** `sh install.sh`.
- The installer finds Claude Code, Codex and Antigravity and adds the agent to each. It installs the browser parts and registers the QA gateway (MCP server `qa`).
- An earlier version is upgraded in place. `node setup/install.mjs --rollback` goes back to it.
- After installing, restart your AI tool. Then run `qa doctor` in a project folder: every line should say OK.

## After every update, once
- **Projects with automated tests made by the agent:** run `qa framework helper` once in each of them. Until then their results are NOT VERIFIED.

## 4.3.6
### New
- **"Test the whole app" in one request.** The agent signs in, opens the menus, links, tabs and forms by itself, reads every screen and writes the test cases: right, empty and wrong values, limits, search, lists. Nothing is saved, sent or deleted on the way, and you do not have to name a screen.
- **Start in one line.** Open a folder (an empty one is fine) and write `/qa test the whole app https://your-test-site.com`. There is no settings file to fill in first. If the application has a sign-in, the agent asks once for the login name; the password goes into a file, never into the chat.
- **Most of these cases run without waiting for the AI.** What the agent knows from its walk it does itself, in about 4 seconds for each case. In our two practice applications that was three out of four cases. On a live (production) environment it saves nothing.
- **What did the new build change?** Ask again after a new build: it names what is new, gone or different, and which test cases to run first.
- **Checks that need no exact words.** A wrong value is refused, it asks before it deletes, pressing Save twice saves once, an empty search says so, a list is in the right order. By hand, in Playwright and in Java.
- **Impact for test cases done by hand too**, not only for automated tests.

### Fewer questions
- The agent no longer asks for the build number, which screen to test, or whether to go on. What is unclear is listed once, at the end.
- **Claude Code asked "Allow?" for every QA tool.** The installer now offers to allow these tools once. It is your choice, and `--ask-tools` takes it back.

### Fixed
- A save that was made twice could still pass. Now it fails.
- Text that only stood in the form could count as "shown after saving". Now the application has to show it itself: in the list, in a read-only field, or on the page of the new entry.
- A good case came out NOT VERIFIED when the server refused a wrong value, as it should, or when the page kept asking the server for news.
- Two fields with the same name, one in the list and one in the form: the right one is checked.
- Dates go into the right parts of a date field.
- Fields and icon buttons without a name in the code are known by what stands beside them.
- Save and reload in one case works.

### What still needs a person
- Maps and 3D charts are judged by their picture; their data cannot be read.
- Mobile apps, and charts in a frame of another address, are tested by hand, not by an automated test.
- Signing in to your company's Power BI, and a real CAPTCHA.
- A big application takes time: start with the important cases ("only P1").

## 4.3.5
### New
- **Automated tests do everything a hand does.** Scroll, reload, drag (also drag and drop of cards), file upload and swipe now run in the automated tests, in Playwright and in Java. Before, a case with one of them had to stay manual.
- **"Automate the login" in one command.** Test it by hand first, then say "automate it" (or `qa automate <manual run>`). You approve once what the test has to see; then it is written and run.
- **Mobile apps: live numbers.** The agent can watch a number of an Android or iOS app and say how it changed.
- **`qa plan --help`, `qa test --help`** and the others list every sub-command.

### Stricter and fairer checks
- **`12` is not `12 %`.** By hand the agent looks again and says which one stands there; in an automated test it is a FAIL.
- **Wide tables.** When a table is scrolled to the side, a row is still known by the name that is out of view (for tables that give their rows an id).
- **Live boards.** Two numbers that change one after the other both count.
- **Another mouse** that moves over the window while a chart is read does not disturb the reading any more.

### What still needs a person
- Maps and 3D charts are judged by their picture; their data cannot be read.
- Mobile apps, and charts in a frame of another address, are tested by hand, not by an automated test.
- Signing in to your company's Power BI.
- A manual run made before 4.3.5 does not say how far a scroll or a drag went: run such a case once more by hand before you automate it.

## 4.3.4
### New: charts and live dashboards
Ask for it in the chat, for example: "test the charts of the dashboard, hover and right click too".
- **Hover, click, double click, right click and tap** on a named point of a chart, such as "Feb" of "Sales". The agent finds the point with the real mouse and checks the tooltip or the menu that opens.
- **All the data of a chart** is read as a table, so it can be compared with a list, an API or an exported file.
- **Live data:** the agent watches the screen and names what changed. A live board that stands still is a FAIL.
- The same checks run in the automated tests it writes, in Playwright and in Java.

### Fixed
- **File downloads and "the page fits the screen"** are now checked in automated tests too. Before, they were NOT VERIFIED there.
- **Amounts:** a test case that says `100` is met by `₹100.00` in any text or field, not only in a table. Another amount never counts: not `1,100.00`, not `100.50`.
- **No false FAIL** of the look check for controls that only screen readers use, and none when a live dashboard shows new data.

### Limits
- Checked on 18 charts of 13 libraries and on three public sample reports of Power BI. Your own dashboard can behave differently: tell us what you see.
- Maps and 3D charts that the graphics card draws are judged by their picture. Their data cannot be read.
- A report inside a frame of another address, such as Power BI in a portal, is read only when that address is listed in `allowedOrigins` of `.qa-agent/project.config.json`.
- Signing in to your company's Power BI is done by a person.

## 4.3.3
### Fixed: table rows in automated tests
- **A check of a table row works in automated tests,** in Playwright and in Java. Example: "the order of Mehta Traders shows the total 100". Before, every automated test with such a check failed for no reason.
- **An order that is not saved is a FAIL,** also when the list still shows an equal order of an earlier run.
- **Not certain is not a FAIL.** When the test cannot tell which row is meant, the result is NOT VERIFIED, with the reason and what to do about it.
- **File downloads and "the page fits the screen"** are still checked by hand only. An automated test used to call them FAIL; now it says NOT VERIFIED.

### Fixed: how tables are read, by hand and in automated tests
- **Merged cells:** with a heading over two columns, two heading rows, a cell over several rows or a "Total" row, every value now belongs to its own column. Before, a correct table could FAIL with something like `Total is "Mehta"`.
- **Amounts:** a check for 100 is now met by "₹100.00", and 1200 by "1,200.00". Before, the right amount could FAIL because of how it was written. The other way round it stays strict: a test that asks for "1,200.00" needs exactly that.
- **Table components:** a grid with fixed columns (AG Grid) is read as whole rows, and a table whose headings stand in a separate table (Ant Design, Element) gets its column names. A filter line below the headings is not taken for data.
- **Long lists:** the agent checks up to 1000 rows of a table. Before, everything after row 40 was reported as missing.
- **Wide tables:** the whole row is read, not only its first 300 characters.
- **Amounts in pieces:** "₹500" is found when the sign and the number are written apart, and "$ 500" equals "$500". "100" is no longer found inside "1100", which could turn a wrong total into a PASS.
- **Hidden text and icons** in a cell are no longer part of its value.
- **Lists that show only a part of their rows** ("20 of 500"): the agent first looks for the row as a person would, with the filter, the search or the next page. Only when it is nowhere in the list, it is a FAIL. The same goes for a grid that shows only some of its columns: the agent first scrolls it to the side.

Earlier runs are still judged by the rules of their version, and their certificates stay valid.

### What was checked for this build
On Windows 10, Node.js 24:
- **Complete regression suite:** 74 test files, 473 tests, all passed.
  - After that run, two more fixes for tables were made: merged cells, and amounts such as "₹100.00". The 36 test files they can affect were run again on the final code: 228 tests, all passed.
- **Tables:** read from the real AG Grid, MUI DataGrid, Ant Design, Element Plus and DataTables components, with made-up data, and compared with what is on the screen.
- **Installer:** installed into an empty profile, and as an update from 4.3.2. Both times the check at the end said "Everything required is in place."
- **The installed copies:** each one then tested a small practice shop. The login and a correct order PASSED, and an order with a wrong total FAILED, as it should.
- **From a manual run to an automated test:** made with the installed program, in Playwright and in Java. The right order passed, and a wrong total failed at its own check.

### Not yet done for this build
- **macOS and Linux:** not tested by hand. An automatic check on both starts with every release; its result was not known when these notes were written.
- **iOS native apps:** the code and tests are there, but they were not run on a real iPhone simulator, because that needs a Mac with Xcode.

Everything from 4.3.0, 4.3.1 and 4.3.2 is still here: see the release notes of those versions.

## 4.3.2
### New
- **The AI sees the screen.** With every new screen, every FAIL and the end of a case, Claude gets a small picture of the page, so a broken logo, a cut button or a wrong total is noticed. Other AI tools get the path of the screenshot.
  - A screen that shows a saved password, or a CAPTCHA, is never sent as a picture.
  - To switch it off for a project: `"workflow": { "look": { "picturesForAI": "off" } }` in `.qa-agent/project.config.json`.
- **"Test the login" starts at once.** A direct request needs no story file, no import and no review. The agent runs only what you asked for and answers in a few lines.
- **Broken images, cut buttons and slow answers** (over 3 seconds) are named at the step where they happen, not only in the report.

### Fixed: correct things are no longer called FAIL
- **Passwords.** A typed password is correct when the field is filled and its text is hidden. An empty field, or a readable password, still FAILs.
- **Tables.** When the same text stands in several rows, the row that the action added or changed is meant. If that is not certain, the agent is asked which row it means. That is no FAIL.
- **Save and reload.** A page that reloads right after saving is no longer reported as "the server did not answer", and the 5 second wait for it is gone.
- **Errors of another page,** such as a dashboard error on the way to the order form, are reported apart. They no longer fail the case that tests something else.
- **A working application is PASSED,** also when nobody has approved a picture of its new screens yet. Before, it ended as "not verified, 0%". A person still approves each picture once; the agent shows the command for it. Until then the story is not COMPLETE and the build is not READY.
- **A wrong check of the agent can be corrected once.** This is only possible when the test case did not ask for that check. The report shows both results and the reason. A FAIL of something the test case asks for is never taken back.
- **Impossible counts** such as "Showing 4 of 3 orders" are found with any word, not only "items" or "results".

### Fixed: automated login tests
- An automated sign-in test failed for no reason, because the password dots of the manual run were compared with other characters. The test now checks that the field is filled and its text is hidden. Neither the password nor its length is stored in the test contract.

### Good to know
- If the sign-in screen itself is tested and the password is saved in the project, a person has to allow it once (`auth.aiMayTypePassword`). The agent now says so at the start of the run.

### What was checked for this build
On Windows 10, Node.js 24:
- **Complete regression suite:** 72 test files, 468 tests.
  - In the full run 465 passed and 3 failed. Those 3 were older tests that still expected the old rule for new screens ("not verified"). The rule changed on purpose in this version, so the tests were updated.
  - After that, these 3 tests and the tests of every area changed since the full run were run again, and all of them passed.
- **Installer:** installed into an empty profile, and as an update from 4.3.1. Both times the check at the end said "Everything required is in place."
- **The installed copies:** each one then tested a small practice shop. The login and a correct order PASSED, and an order with a wrong total FAILED, as it should.

### Not yet done for this build
- **macOS and Linux:** not tested by hand. An automatic check on both starts with every release; its result was not known when these notes were written.
- **iOS native apps:** the code and tests are there, but they were not run on a real iPhone simulator, because that needs a Mac with Xcode.
- **Automated tests with table checks:** a check of one table cell works in a manual run, but not yet in the automated test that is generated from it. Keep such cases manual for now.

Everything from 4.3.0 and 4.3.1 is still here: see the release notes of those versions.

## 4.3.1
### Fixed
- **No false FAIL for screen-reader text.** Text that is hidden on purpose for screen readers is no longer reported as "clipped text" by `qa test visual`.
- **A missing label no longer fails a working test.** It is shown in the report as a "UI issue". Overflow, overlap, cut text, broken images and baseline differences still FAIL.
- **Test data cleanup tells the truth.** If the session had ended and the delete request landed on the sign-in page, the record could be reported as deleted. It is now reported as NOT deleted, with the reason.
- **Direct requests.** For "test the login" or "run TC-12" the agent is told to run only that case and answer briefly. The full process is for a story, sprint, regression or release.
- **Run time.** Every run report shows the total time and the slowest cases.
- **Faster new Playwright frameworks.** Two tests run at the same time by default (`QA_WORKERS` changes it).

### From 4.3.0 (all of it is still here)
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

### What was checked for this build
On Windows 11, Node.js 24:
- **Complete regression suite:** 69 test files, 455 tests. 451 passed, 3 were skipped and 1 failed on a time limit while the computer was busy.
  - The time limit in that test was corrected, and it passes.
  - The 3 skipped tests need extra packages or a setting. They were run separately with these and passed.
- **After the last fixes,** the tests of every changed area were run again and passed.
- **Installer:** installed into an empty profile, and as an update from 4.1.0. `qa doctor` reported everything required in place both times.
- **From 4.3.0:** a real Android emulator (Appium, Settings app), and recovery under heavy load.

### Not yet done for this build
- **macOS and Linux:** not tested yet. They are proven by the Windows/macOS/Linux check that runs when the release is tagged.
- **iOS native apps:** the code and tests are there, but they were not run on a real iPhone simulator, because that needs a Mac with Xcode.
- **One rare stall:** a browser test once stalled in a long test run and never came back. It could not be reproduced since, so it is watched, not fixed.

## 4.3.0
### What is new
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

### What was checked for this build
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

### Not yet done for this build
- **The complete regression suite has not been run on this exact build.** Per-area tests above passed, but the full suite takes about 2 hours and is still to be run. Report anything unusual to the QA Agent owner.
- **macOS and Linux:** not tested yet. They are proven by the Windows/macOS/Linux check that runs when the release is tagged.
- **iOS native apps:** the code and tests are there, but they were not run on a real iPhone simulator, because that needs a Mac with Xcode.
- **One rare stall:** a browser test once stalled in a long test run and never came back. It could not be reproduced since, so it is watched, not fixed.
