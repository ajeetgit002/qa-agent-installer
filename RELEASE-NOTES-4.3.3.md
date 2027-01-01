# QA Agent 4.3.3 - release notes

## Install
- **Windows:** double-click `INSTALL.cmd`.
- **Mac / Linux:** `sh install.sh`.
- The installer finds Claude Code, Codex and Antigravity and adds the agent to each. It installs the browser parts and registers the QA gateway (MCP server `qa`).
- An earlier version is upgraded in place. `node setup/install.mjs --rollback` goes back to it.
- After installing, restart your AI tool. Then run `qa doctor` in a project folder: every line should say OK.

## After the update, once
- **Projects with automated tests made by the agent:** run `qa framework helper` once in each of them. Until then their results are NOT VERIFIED.

## Fixed in 4.3.3: table rows in automated tests
- **A check of a table row works in automated tests,** in Playwright and in Java. Example: "the order of Mehta Traders shows the total 100". Before, every automated test with such a check failed for no reason.
- **An order that is not saved is a FAIL,** also when the list still shows an equal order of an earlier run.
- **Not certain is not a FAIL.** When the test cannot tell which row is meant, the result is NOT VERIFIED, with the reason and what to do about it.
- **File downloads and "the page fits the screen"** are still checked by hand only. An automated test used to call them FAIL; now it says NOT VERIFIED.

## Fixed in 4.3.3: how tables are read, by hand and in automated tests
- **Merged cells:** with a heading over two columns, two heading rows, a cell over several rows or a "Total" row, every value now belongs to its own column. Before, a correct table could FAIL with something like `Total is "Mehta"`.
- **Amounts:** a check for 100 is now met by "₹100.00", and 1200 by "1,200.00". Before, the right amount could FAIL because of how it was written. The other way round it stays strict: a test that asks for "1,200.00" needs exactly that.
- **Table components:** a grid with fixed columns (AG Grid) is read as whole rows, and a table whose headings stand in a separate table (Ant Design, Element) gets its column names. A filter line below the headings is not taken for data.
- **Long lists:** the agent checks up to 1000 rows of a table. Before, everything after row 40 was reported as missing.
- **Wide tables:** the whole row is read, not only its first 300 characters.
- **Amounts in pieces:** "₹500" is found when the sign and the number are written apart, and "$ 500" equals "$500". "100" is no longer found inside "1100", which could turn a wrong total into a PASS.
- **Hidden text and icons** in a cell are no longer part of its value.
- **Lists that show only a part of their rows** ("20 of 500"): the agent first looks for the row as a person would, with the filter, the search or the next page. Only when it is nowhere in the list, it is a FAIL. The same goes for a grid that shows only some of its columns: the agent first scrolls it to the side.

Earlier runs are still judged by the rules of their version, and their certificates stay valid.

## What was checked for this build
On Windows 10, Node.js 24:
- **Complete regression suite:** 74 test files, 473 tests, all passed.
  - After that run, two more fixes for tables were made: merged cells, and amounts such as "₹100.00". The 36 test files they can affect were run again on the final code: 228 tests, all passed.
- **Tables:** read from the real AG Grid, MUI DataGrid, Ant Design, Element Plus and DataTables components, with made-up data, and compared with what is on the screen.
- **Installer:** installed into an empty profile, and as an update from 4.3.2. Both times the check at the end said "Everything required is in place."
- **The installed copies:** each one then tested a small practice shop. The login and a correct order PASSED, and an order with a wrong total FAILED, as it should.
- **From a manual run to an automated test:** made with the installed program, in Playwright and in Java. The right order passed, and a wrong total failed at its own check.

## Not yet done for this build
- **macOS and Linux:** not tested by hand. An automatic check on both starts with every release; its result was not known when these notes were written.
- **iOS native apps:** the code and tests are there, but they were not run on a real iPhone simulator, because that needs a Mac with Xcode.

Everything from 4.3.0, 4.3.1 and 4.3.2 is still here: see the release notes of those versions.
