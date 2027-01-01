# QA Agent 4.3.2 - release notes

## Install
- **Windows:** double-click `INSTALL.cmd`.
- **Mac / Linux:** `sh install.sh`.
- The installer finds Claude Code, Codex and Antigravity and adds the agent to each. It installs the browser parts and registers the QA gateway (MCP server `qa`).
- An earlier version is upgraded in place. `node setup/install.mjs --rollback` goes back to it.
- After installing, restart your AI tool. Then type `/qa setup doctor` in the chat (Codex: `$qa setup doctor`). The check should say "Everything required is in place."

## After the update, once
- **Projects with automated tests made by the agent:** type `/qa framework helper` in the chat, once in each of them. Until then their results are NOT VERIFIED.

## New in 4.3.2
- **The AI sees the screen.** With every new screen, every FAIL and the end of a case, Claude gets a small picture of the page, so a broken logo, a cut button or a wrong total is noticed. Other AI tools get the path of the screenshot.
  - A screen that shows a saved password, or a CAPTCHA, is never sent as a picture.
  - To switch it off for a project: `"workflow": { "look": { "picturesForAI": "off" } }` in `.qa-agent/project.config.json`.
- **"Test the login" starts at once.** A direct request needs no story file, no import and no review. The agent runs only what you asked for and answers in a few lines.
- **Broken images, cut buttons and slow answers** (over 3 seconds) are named at the step where they happen, not only in the report.

## Fixed in 4.3.2: correct things are no longer called FAIL
- **Passwords.** A typed password is correct when the field is filled and its text is hidden. An empty field, or a readable password, still FAILs.
- **Tables.** When the same text stands in several rows, the row that the action added or changed is meant. If that is not certain, the agent is asked which row it means. That is no FAIL.
- **Save and reload.** A page that reloads right after saving is no longer reported as "the server did not answer", and the 5 second wait for it is gone.
- **Errors of another page,** such as a dashboard error on the way to the order form, are reported apart. They no longer fail the case that tests something else.
- **A working application is PASSED,** also when nobody has approved a picture of its new screens yet. Before, it ended as "not verified, 0%". A person still approves each picture once; the agent shows the command for it. Until then the story is not COMPLETE and the build is not READY.
- **A wrong check of the agent can be corrected once.** This is only possible when the test case did not ask for that check. The report shows both results and the reason. A FAIL of something the test case asks for is never taken back.
- **Impossible counts** such as "Showing 4 of 3 orders" are found with any word, not only "items" or "results".

## Fixed in 4.3.2: automated login tests
- An automated sign-in test failed for no reason, because the password dots of the manual run were compared with other characters. The test now checks that the field is filled and its text is hidden. Neither the password nor its length is stored in the test contract.

## Good to know
- If the sign-in screen itself is tested and the password is saved in the project, a person has to allow it once (`auth.aiMayTypePassword`). The agent now says so at the start of the run.

## What was checked for this build
On Windows 10, Node.js 24:
- **Complete regression suite:** 72 test files, 468 tests.
  - In the full run 465 passed and 3 failed. Those 3 were older tests that still expected the old rule for new screens ("not verified"). The rule changed on purpose in this version, so the tests were updated.
  - After that, these 3 tests and the tests of every area changed since the full run were run again, and all of them passed.
- **Installer:** installed into an empty profile, and as an update from 4.3.1. Both times the check at the end said "Everything required is in place."
- **The installed copies:** each one then tested a small practice shop. The login and a correct order PASSED, and an order with a wrong total FAILED, as it should.

## Not yet done for this build
- **macOS and Linux:** not tested by hand. An automatic check on both starts with every release; its result was not known when these notes were written.
- **iOS native apps:** the code and tests are there, but they were not run on a real iPhone simulator, because that needs a Mac with Xcode.
- **Automated tests with table checks:** a check of one table cell works in a manual run, but not yet in the automated test that is generated from it. Keep such cases manual for now.

Everything from 4.3.0 and 4.3.1 is still here: see the release notes of those versions.
