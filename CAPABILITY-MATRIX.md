# QA Agent capability matrix (4.3.0, with the additions of 4.3.2 to 4.3.6)

What an experienced human QA engineer does, and how QA Agent does it. Every line was checked in the code, not in the
prompts, and names the test that proves it. **Verified** = covered by an automated test of this release. **Real host** = also
checked by hand on a real system, named. **Environmental limit** = the code is there, but this release could not be proven on
that system here; what would prove it is named. Nothing in this table is "planned for later".

## 1. Understand the application

| Capability | How (code) | Proof |
|---|---|---|
| Read the story, its acceptance criteria and business rules | `requirements.mjs`, `basis.mjs`, trace in `trace.mjs` | Verified: `core` |
| Use a design (Figma export, images) as the basis | `design.mjs`, `visual.mjs` | Verified: `core`. A Figma API token is the project's own |
| Know earlier defects of the area | defects from the tracker actions are indexed in the knowledge base: confirmed = observed fact, proposed = unverified, rejected = not indexed (`knowledge/sources.mjs`) | Verified: `knowledge` (A9) |
| Relevant knowledge only (RAG) | scoped search with a context budget, cache of unchanged chunks, gate tags (`knowledge/`) | Verified: `knowledge`, `knowledge-b`, B5 |
| The whole application without naming a screen | `qa_explore` / `qa plan app` (`app-map.mjs`): menu, links, tabs and the forms behind "Add" or "Edit" are opened, every screen is read, its cases are written (elements, forms, limits, lists, menu, reload, sign-out); writes of the page are stopped while a button is tried; what was not pressed is listed with the reason | Verified: `app-map` (an application whose menu is made of buttons). **Real host:** the public OrangeHRM demo and the Sauce Labs shop |
| The engine does the cases it knows (4.3.6) | `qa_steps {known: true}` (`known-checks.mjs`): menu, screens, forms with right, wrong and missing values, an entry saved and saved twice, the question before a delete, searches, order, reload, without an AI turn; what it is not sure of is no FAIL, it stays for the tester; on a `production` environment it saves nothing | Verified: `app-map` (planted defects found, none invented), `app-map-office` |
| What a tester knows without the words of the application (4.3.6) | kinds `refused`, `asks`, `once`, `empty`, `sorted`: judged from the two looks and from what the application sent, asked and told in a window of the browser; for `asks` nothing leaves the browser, and no address is opened that may delete at once (`/delete.php?id=5`) | Verified: `rules-six`, `hands-playwright`, `hands-java` (by hand and as generated tests, with planted defects) |
| What a new build changed | the walk is compared with the last one: new, gone and changed controls, limits, columns, screens, and the written cases of every story that touches; a change in the code: `qa impact`, also for cases done by hand | Verified: `app-map`, `impact-by-hand` |
| Learn the screens once | **screen map**: after every manual run the engine learns from its own ledger which control on which screen led to which screen; the next run starts with the known screens and the way to each (`screen-map.mjs`) | Verified: `screen-map` |
| Know roles and who may do what | `auth.identity`, `auth.accounts`, whole-word identity check, accounts must differ | Verified: `gateway-auth-recovery`, `human-qa` |

## 2. Find and use every control

| Capability | How (code) | Proof |
|---|---|---|
| Every control with a uid | accessibility tree with stable uids, frames included (`gateway.look`) | Verified: `gateway` |
| See the screen, not only its text | a small picture of every new screen, every FAIL and the end of a case goes to Claude; another AI tool gets the path of the screenshot; never a screen with a readable saved password or a CAPTCHA; can be switched off (`gateway.picture`) | Verified: `direct-request` |
| Any action, at any time | click, double click, right click, hover, drag, type, press, select, scroll, upload, navigate, reload, back; before the step's expectations = exploration, never judged | Verified: `gateway` ("no action limits") |
| Mouse-only controls (icon `div`, ⋮, merged menus) | screen point `{x, y}` with real mouse events; missing name = accessibility finding | Verified: `gateway` (point actions) |
| A control below the screen | mouse-wheel scroll until it is visible | Verified: `gateway` |
| Inside iframes and shadow DOM | the hit test goes into same-origin frames and open shadow roots; another origin's frame never becomes a false finding | Verified: `gateway` (frames, shadow DOM) |
| Tables and grids: a cell of a row | tables read as rows (`row "Number=INV-7 \| Status=Open"`), up to 1000 rows of a table, expectation `cell`; the same reader and the same rules by hand and in the generated tests (Playwright, Java); a row that cannot be told is no FAIL | Verified: `gateway`, `human-qa`, `fair-verdicts`, `table-rows`, `table-rows-java` |
| Charts (canvas and SVG): hover, click, double click, right-click, tap | every chart and every named number is on the list of the screen; `point` / `series` / `label`: the engine finds the point with the real mouse and tells what it shows; expectation `tooltip`: only what came with the pointer counts, not the same words elsewhere on the screen; `readchart`: all points as rows; the menu of the application, or a note that it was the browser's own (`chart-reader.mjs`, `charts.mjs`); the same in the generated tests | Verified: `charts`, `charts-playwright`, `charts-java`. **Real host:** 18 charts of 13 libraries (Chart.js, ECharts, Highcharts, ApexCharts, Plotly, D3, Recharts, TradingView, amCharts, Vega, Frappe, CanvasJS, uPlot) and three public sample reports of Power BI. What the graphics card draws (WebGL) cannot be read |
| Live data (a monitoring board) | `watch` looks on without touching and names what changed; expectation `changes` for a number, a field, a chart or a table row; a board that stands still is a FAIL | Verified: `charts`, `charts-playwright`, `charts-java` |
| An amount is an amount everywhere | `100` is met by `₹100.00` in text, fields and tables, never by `1,100.00`, `100.50` or a clock (`table-rules.mjs`, rules 4) | Verified: `charts`, `table-rows` |
| A file download | saved in the run (name, size, sha256), expectation `download`, proof of the step; the same in the generated tests: a message without a file is a FAIL | Verified: `gateway`, `charts-playwright`, `charts-java` |
| Questions of the page (confirm, prompt) | answered with the action (`dialog`) | Verified: `gateway` |
| New tab, popup | followed as the current page | Verified: `gateway` |
| CAPTCHA | test key / test code only where a person authorised it; else the person | Verified: `captcha`, `automation-captcha` |

## 3. Screens and devices

| Capability | How (code) | Proof |
|---|---|---|
| Responsive web on phone and tablet screens | `qa_run_start {device}` (Pixel 7, iPhone 14, iPhone SE, Galaxy S23, iPad, landscape, `WIDTHxHEIGHT`): screen size, pixel ratio, touch, phone browser name on every page of the run, kept across recovery (`devices.mjs`) | Verified: `gateway` (responsive and mobile web) |
| Change the screen mid-run (rotate, desktop) | action `device`, as a step or before it | Verified: same test |
| Touch: tap and swipe | real touch events (`devices.touch`) | Verified: same test |
| "The page does not fit the phone" | screen line in every observation; expectation `fits`, also in the generated tests on the same screen; case-end phone check | Verified: same test (deliberate defect FAILS), `charts-playwright`, `charts-java` |
| Native Android app | `qa_run_start {platform: "android"}` through an Appium server: the app's own screen as the same tree (rows, switches, fields), tap, long press, type (through the device's input), phone keys, swipe, back, deep links, watching live numbers, before/after screenshots, app crash from logcat, lost session restarted (`native.mjs`) | Verified: `native` (stand-in Appium server). **Real host:** Android emulator (Pixel-class, 1080x2400), Appium 3.9 + UiAutomator2 8.7, Settings app: 4 cases PASS, 1 deliberately false expectation FAIL, certificate valid, 62 s |
| Native iOS app | the same code path with XCUITest capabilities and the iOS page source | Verified: `native` (iOS page source and settings). **Environmental limit:** no macOS here; proven only on a Mac with Xcode and a simulator |

## 4. Get to the right state, and leave it clean

| Capability | How (code) | Proof |
|---|---|---|
| Wait for slow pages like a person | loading signs, open requests, 10 s / 60 s rules | Verified: `gateway` (slow page) |
| Preconditions | any action before `qa_expect` (preparation) | Verified: `gateway` |
| Automatic test data | `testData.records`: created by the engine at `qa_run_start` with run-unique values, in order (a record may use a field of an earlier one), with the browser's own session or a token from the environment; in the signed ledger (`test-data.mjs`) | Verified: `test-data` (unit + live run) |
| Safe cleanup | at `qa_run_finish` (or `qa_data cleanup`): only the records this run created, newest first; never on production; never to another origin; what could not be deleted is in the answer and the report; leftovers of earlier runs are named at the next start | Verified: `test-data` |
| Sign in, sessions, two users | engine-owned sign-in, bounded re-sign-in, `qa_switch_user` with sign-out proven; after a pause or a take-over, a sign-in nobody in this run did is found before the next step and another identity is signed out (look on resumption); every sign-in and how the identity was verified in the report | Verified: `gateway-auth-recovery` (incl. "look on resumption"), `org-portal` |
| Recover from interruptions | checkpoint and take-over, write reconcile, browser and app relaunch, bounded limits | Verified: `gateway-lifecycle`, `gateway-auth-recovery`, B5 |

## 5. Kinds of testing

| Kind | How (code) | Proof |
|---|---|---|
| A direct request ("test the login") | `qa_run_start {cases}`: the engine writes the cases down, runs only them, and asks for no review (`direct.mjs`) | Verified: `direct-request` (over the MCP server) |
| Functional and exploratory (manual) | gateway, `EXP-` stories | Verified: `gateway` |
| Retest of a defect | `qa retest` | Verified: `core` |
| Regression and impact | `impact.mjs`, `qa regression` | Verified: `core` |
| E2E automation in the project's framework | `qa auto`, generation, healing | Verified: `automation-*` |
| From a run done by hand to an automated test | `qa automate <run>`: contract, one approval, test, first run (`automate-run.mjs`) | Verified: `automate-run` |
| Every action of a hand in an automated test | click, double and right click, hover, type, press, select, navigate, scroll, reload, drag (also HTML5 drag and drop), upload (button or field), tap, swipe, another screen, a chart's points, watching live data, back; also what was done before the step (a form that was opened), and the message of a window of the browser (4.3.6); Playwright and Selenium (Java) | Verified: `hands-*`, `charts-*`, `table-rows*` (each also with planted defects) |
| `12` is not `12 %` | by hand a question to the tester, in an automated test a FAIL | Verified: `rules-five` |
| A wide grid scrolled to the side | a row keeps the name that is out of view, when the grid gives its rows an id | Verified: `rules-five`, `hands-*` |
| Automated sign-in | the password field is checked as "filled, its text hidden"; neither the password nor its length is in the contract | Verified: `automation-sign-in` |
| Scheduled regression without an AI | Windows Task Scheduler or cron (`schedule.mjs`), CI workflows (`ci.mjs`) | Verified: `automation-suite`, `automation-ci` |
| API | `qa test api` | Verified: `core` |
| Database | `qa exec --run --tc -- <the project's own client>`, with evidence | Verified: `exec` (in `core`) |
| Security (authorised) | passive by default, active only with a named authorisation (`security-scope.mjs`, ZAP) | Verified: `security-*`, `zap` |
| Accessibility | axe and keyboard checks; unnamed controls found by point actions | Verified: a11y tests |
| Controls without a name (4.3.6) | a field is called by the words beside it, a button or a sign by its icon, in a table row with the name of the row; by hand, and in Playwright and Java tests; the missing name stays an accessibility finding | Verified: `hands-playwright`, `hands-java` ("without a name"), read on a public HR application |
| Performance | page timing; load only with a named approver | Verified: perf tests |

## 6. Verdicts, evidence, review

| Capability | How (code) | Proof |
|---|---|---|
| Verdict only from what the engine saw | expectations before the action, engine observation, certificate | Verified: `gateway`, certificate checks |
| What is right is a PASS | a typed password, the row the action added among several alike, a page that reloads after a save, an error of another page (told apart), a new screen whose picture still waits for a person (`expectations.mjs`, `looks.mjs`) | Verified: `fair-verdicts` |
| Controls for screen readers only (a skip link, 1px scroll buttons) | not reported as covered or overlapping; a missing name of one still is, and so is a covered control of ordinary size (`visual-combined.mjs`, `visual.mjs`) | Verified: `interactions`, `capabilities` |
| An approved picture of a live board | charts, numbers and times are left out of the comparison when the picture differs, and the report names them; another colour or heading is still a difference (`visual-combined.mjs`) | Verified: `charts` |
| The tester's own checks kept apart | `own` label; FAIL only on own checks asks to confirm first | Verified: `run-report` |
| A wrong check of the tester | corrected once and in the open (`qa_reopen_case`), a step done again names its earlier FAIL; a FAIL of what the test case asks for is never taken back | Verified: `direct-request`, `fair-verdicts` |
| Independent reviewer | `review.mjs`, qa-reviewer agent, hand-over at `qa_run_finish` | Verified: `core` |
| A report a person can read | steps, preparation, recoveries, sign-ins, user switches, test data | Verified: `run-report`, `test-data`, `gateway-auth-recovery` |
| The right next command | every `qa ...` named in texts resolves through the router | Verified: `guidance` |

## 7. Credentials never reach the AI

| Rule | How (code) | Proof |
|---|---|---|
| Never in an action | any `qa_*` call that carries a saved credential is refused without repeating it | Verified: `gateway`, `native` |
| Typed only by the engine | `credential: "password" \| "username"`; the password only with `auth.aiMayTypePassword`, only into a password field of the app (browser and native) | Verified: `gateway`, `native` |
| Never in screen text, ledger, answers, reports, knowledge | one list of every configured credential, masked everywhere | Verified: `gateway`, `native`, `knowledge` |
| Test-data tokens | read from the environment, masked in every record | Verified: `test-data` |

## 8. Speed without losing coverage

| Capability | How | Proof |
|---|---|---|
| One call per step | `qa_step` = expect + act + engine verdict; `qa_steps` for a known straight path, stops at the first non-PASS | Verified: `gateway` |
| Only what changed | answers after an action show the changed lines; `qa_observe` the whole screen | Verified: `gateway`, benchmark |
| Measured | 20 cases, same fixture, before = 4.2.1: MCP calls 114 -> 43 (-62%), answer tokens about 23,600 -> 6,100 (-74%), time -9%, verdicts 20/20 both (`docs/benchmarks/4.3.0-gateway.md`) | Benchmark |

## Environmental limits of this release (honest list)

- **iOS native apps:** code and tests present; not proven on a real simulator (needs macOS and Xcode).
- **macOS and Linux:** proven only by the 6-configuration CI matrix on a release tag (issue 8).
- **Load and memory pressure:** proven on this Windows laptop only (about 2 GB of memory held (about 1 GB left free), 6 of 8 cores busy (CPU 100 %), antivirus on; the recovering-engine, consecutive-runs and isolation tests passed 3 of 3. Two real defects showed up and were fixed: a fresh call was taken for a stalled one before its first progress arrived, and a Chrome that died under load was not recognised as lost. After the fixes the same tests pass under the same load (busy engine and stalled call 3 of 3, recovery without a reconnect 2 of 2)). Not measured on other machines.
