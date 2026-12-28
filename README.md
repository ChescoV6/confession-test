# Gratia

A native, always-dark Catholic confession guide for iPhone, written in Swift 6 and SwiftUI with Apple's Liquid Glass APIs. It walks through **Home → Examination of Conscience → Last Confession → Confession Guide** and keeps everything you select or type in memory only.

No Mac is required. GitHub Actions generates the Xcode project with XcodeGen, runs the unit tests, builds and verifies an unsigned `Gratia.ipa`, publishes it to the rolling latest release with a BariStore/AltStore source feed, and uploads it as a workflow artifact.

---

## Repository layout

```text
.
├── .github/
│   └── workflows/
│       └── build.yml
├── .gitignore
├── README.md
├── gratia-logo.png                  # official 2172×724 source logo (repository root)
├── project.yml                      # XcodeGen specification
├── scripts/
│   └── generate_icon.py             # Pillow script that builds the opaque app icon
└── Gratia/
    ├── App/
    │   ├── ConfessionSession.swift  # @Observable, main-actor, in-memory session state
    │   └── GratiaApp.swift          # @main, NavigationStack root, privacy shield + 5-minute erase
    ├── Models/
    │   ├── ExaminationItem.swift    # all 36 examination items
    │   ├── LastConfession.swift     # time units, singular/plural, answer kinds
    │   └── PrayerOption.swift       # the three prayers, word-for-word
    ├── Theme/
    │   └── GratiaTheme.swift        # color tokens, background, screen chrome, accessibility helpers
    ├── Views/
    │   ├── Components/
    │   │   ├── GlassSegmentedPicker.swift
    │   │   ├── GratiaLogoView.swift
    │   │   └── GuideCard.swift
    │   ├── ConfessionGuideView.swift
    │   ├── ExaminationView.swift
    │   ├── HomeView.swift
    │   ├── HowConfessionWorksView.swift
    │   ├── LastConfessionView.swift
    │   └── PrivacyShieldView.swift
    └── Resources/
        ├── Info.plist
        └── Assets.xcassets/
            ├── Contents.json
            ├── AccentColor.colorset/Contents.json
            ├── LaunchBackground.colorset/Contents.json
            ├── GratiaLogo.imageset/
            │   ├── Contents.json
            │   └── gratia-logo.png  # byte-identical copy of the root logo
            └── AppIcon.appiconset/
                ├── Contents.json
                └── AppIcon.png      # generated RGB icon, 1024×1024, no alpha
```

---

## Where to upload the logo

Upload the official 2172 × 724 transparent PNG to the **repository root** with this exact path and name:

```text
gratia-logo.png
```

It must sit next to `project.yml` and `README.md` — **not** inside `scripts/`, `.github/`, or the `Gratia/` folder.

The copy at `Gratia/Resources/Assets.xcassets/GratiaLogo.imageset/gratia-logo.png` is already included in this repository. Every CI run copies the root `gratia-logo.png` over that asset and regenerates the app icon from it, so the root file is the single source of truth.

If `gratia-logo.png` is missing, the workflow stops at **Check for official logo** with a GitHub error annotation naming the missing file. If it is the wrong size, `scripts/generate_icon.py` stops with a clear message. The icon script crops the emblem at `(895, 134)–(1278, 597)`, places it at 68% of a 1024 × 1024 canvas in `#D4B26A` on `#0E0D12`, and validates that the result is RGB with no alpha channel.

You do not need to redraw, trace, restyle, or replace the logo. The wordmark is used unmodified as a template image tinted `#F4EFE3`; only the app icon is cropped and recolored exactly as specified.

---

## Beginner guide: from files to Gratia on your iPhone

### What you need

- A GitHub account.
- A Windows PC (recommended) **or** a phone with a web browser. A PC is much easier for uploading files and running Sideloadly.
- An iPhone updated to **iOS 26.0 or later**.
- A free or paid Apple ID.
- A USB cable for the first install.

### Step 1 — Create the GitHub repository

1. Sign in at [github.com](https://github.com).
2. Click **+** (top right) → **New repository**.
3. Repository name: `gratia` (or anything you like).
4. Choose **Public** if you want free GitHub-hosted macOS Actions minutes without worrying about private-repo minute limits.
5. Do **not** add a README, `.gitignore`, or license — this project already contains them. Starting empty avoids merge conflicts.
6. Click **Create repository**.

If your default branch is `master`, rename it to `main` (repository **Settings → Branches** or the branch dropdown on the Code tab). The workflow runs on pushes to `main`.

### Step 2 — Upload the files

Use whichever method matches your device.

#### Option A — Windows PC with GitHub Desktop (recommended)

1. Download and install [GitHub Desktop](https://desktop.github.com/).
2. Sign in with your GitHub account.
3. In GitHub Desktop choose **File → Clone repository**, pick the repository you just created, choose a local folder, and click **Clone**.
4. Extract the `Gratia-repository.zip` you received. It contains a folder named `Gratia`.
5. Open the extracted `Gratia` folder and copy **everything inside it** (not the outer folder itself) into the local repository folder you cloned in step 3. That includes:
   - the hidden `.github` folder,
   - `gratia-logo.png` at the top level,
   - `project.yml`, `scripts/`, `Gratia/`, `README.md` and `.gitignore`.
6. In File Explorer, turn on **View → Show → Hidden items** so you can confirm `.github` was copied.
7. In GitHub Desktop, confirm the changed files list includes `.github/workflows/build.yml` and `gratia-logo.png`.
8. Enter a summary such as `Initial Gratia project`, click **Commit to main**, then click **Push origin**.
9. Skip to Step 3.

#### Option B — Browser upload (PC, or a phone browser in desktop mode)

1. Extract the zip on the device where you will upload.
2. Open your repository on github.com and click **Add file → Upload files**.
3. Drag in the contents of the extracted `Gratia` folder (all files and folders, including `.github` and `gratia-logo.png`). On a phone browser, use **Choose your files** and select the files from the Files app; repeat if needed.
4. Scroll down, enter a commit message, and click **Commit changes**.
5. Check the repository file list:
   - `gratia-logo.png` must be at the top level.
   - `.github/workflows/build.yml` must exist. If your browser skipped the hidden `.github` folder, click **Add file → Create new file**, type `.github/workflows/build.yml` in the filename box (typing `/` creates the folders), paste the full workflow file, and commit.
6. If the upload put files inside an extra folder (for example `Gratia-main/`), move them to the repository root or re-upload from inside the extracted folder. `project.yml` must be at the top level.

#### Phone-only tip

Uploading a project through a phone browser works but is slow because you may need to create several files by hand. If possible, do the upload once on a Windows PC using GitHub Desktop, then run the workflow and download the artifact from your phone. For git on a phone, an iOS git client such as Working Copy can clone the repository and import the extracted folder, including hidden folders.

### Step 3 — Run the GitHub Actions workflow

1. Open the repository on GitHub and click the **Actions** tab.
2. If Actions are disabled, click **I understand my workflows, go ahead and enable them**.
3. A push to `main` starts **Build Gratia IPA** automatically.
4. To run it manually: **Actions → Build Gratia IPA → Run workflow → Run workflow** (branch `main`).
5. Wait for the run to finish. A green check means the IPA was built and verified.
6. Open the completed run and scroll to the **Artifacts** section at the bottom.
7. Click **Gratia-unsigned-ipa** to download `Gratia-unsigned-ipa.zip`.
8. Unzip that download. Inside you will find **`Gratia.ipa`**. (Do not try to sideload the outer zip.)

The run also has a **Gratia-build-log** artifact if the build fails. It contains the full `xcodebuild` log.

### Step 4 — Sideload the unsigned IPA

The IPA is intentionally unsigned. Your computer or sideloading tool signs it with your own Apple ID before it reaches the iPhone.

#### With Sideloadly on Windows (simplest)

1. Install the [Apple Devices](https://apps.microsoft.com/detail/9np83lwlpz9k) app from the Microsoft Store (or iTunes from Apple's website). This provides the iPhone drivers Sideloadly needs.
2. Download and install [Sideloadly](https://sideloadly.io/) for Windows.
3. Unlock your iPhone, connect it by USB, tap **Trust** on the iPhone, and enter your passcode.
4. Open Sideloadly. Your iPhone should appear in the **iDevice** dropdown.
5. Drag `Gratia.ipa` into Sideloadly (or click the IPA icon and pick it).
6. Enter your Apple ID in the **Apple account** field.
7. Click **Start**. Enter your Apple ID password and complete two-factor authentication when asked.
8. Wait for Sideloadly to report that the app was installed. If it asks to register your device or create a certificate, allow it to continue.

#### With AltStore or SideStore

1. Install AltStore (via AltServer on a PC) or SideStore using its normal setup.
2. Add `Gratia.ipa` to AltStore/SideStore and sign it with your Apple ID.
3. Refresh it from the app before the signature expires.

If you only have an iPhone and no computer, the repo and workflow still work entirely from the phone browser, but installing an unsigned IPA still needs a signing setup on the device (for example SideStore paired previously, or another signing service). The IPA is the same file.

### Step 5 — Turn on Developer Mode on the iPhone

Developer Mode is required for development-signed apps on modern iOS.

1. On the iPhone, open **Settings → Privacy & Security**.
2. Scroll to **Developer Mode** and turn it on. The toggle usually appears after you have connected the phone to a computer and attempted a sideload.
3. Tap **Restart** and enter your passcode when prompted.
4. After the phone restarts, unlock it and confirm **Turn On** when asked.

If you cannot see **Developer Mode**, keep the phone connected, run the Sideloadly install again, then check Settings again.

### Step 6 — Trust the developer profile

1. On the iPhone, open **Settings → General → VPN & Device Management** (it may be called **Profiles & Device Management**).
2. Under **Developer App**, tap your Apple ID.
3. Tap **Trust "…"**, then **Trust** again.
4. Open **Gratia** from the Home Screen.

### Step 7 — Know when the signature expires

- A **free Apple ID** signature lasts **7 days**. After 7 days the app stops opening. Re-sideload the same `Gratia.ipa` with Sideloadly (or refresh it in AltStore/SideStore) to get another 7 days. Free accounts also have limits on how many apps can be signed at once.
- A paid **Apple Developer Program** membership signs for **1 year** and uses the same IPA.
- The app itself has no account, no server, and no subscription.

---

## What the workflow does

`.github/workflows/build.yml` runs on **`xcode-27`** and performs these steps:

1. Checks out the repository and fails clearly if `gratia-logo.png` is missing at the root.
2. Copies the root logo into `GratiaLogo.imageset`, so the uploaded logo is always the one bundled.
3. Prints `xcodebuild -version` and the installed SDKs.
4. Installs Python 3.13 and Pillow 13.0.0, then runs `scripts/generate_icon.py`.
5. Downloads XcodeGen 2.49.1, verifies its SHA-256 checksum, installs it under `$RUNNER_TEMP`, and runs `xcodegen generate --spec project.yml`.
6. Runs the `GratiaTests` unit tests on the first available iPhone simulator with `xcodebuild test`.
7. Runs a Release build for `generic/platform=iOS` with `CODE_SIGNING_ALLOWED=NO`, `CODE_SIGNING_REQUIRED=NO`, `CODE_SIGN_IDENTITY=""`, all output in `build/DerivedData`, with the full log written to `build/xcodebuild.log`. The marketing version is `1.0.<run number>` and the build number is the workflow run number (`GITHUB_RUN_NUMBER`), so every published build has a newer version that BariStore recognizes as an update.
8. On failure: prints the `error:` / `fatal error:` / `BUILD FAILED` / test lines in a log group and uploads the build and test logs to `Gratia-build-log`.
9. Copies `Gratia.app` into `build/Payload/` and zips it as `build/Gratia.ipa`.
10. Verifies the archive contains `Payload/Gratia.app/Gratia`, `Payload/Gratia.app/Assets.car`, and `Payload/Gratia.app/Info.plist`, and checks the bundle ID (`io.github.ChescoV6.Gratia`), version (`1.0.<run number>`), and build number (`<run number>`) in the built `Info.plist`.
11. Uploads the verified file as the artifact **Gratia-unsigned-ipa**.
12. On a successful build from `main`, the `publish` job downloads the IPA, renames it to `Gratia-<version>-<build>-unsigned.ipa`, generates `SHA256.txt` and the AltStore/BariStore source file `apps.json` with the latest three builds, and creates or updates the rolling **`latest`** GitHub release (marked as Latest) with those assets.

### BariStore / AltStore source

After the first successful `main` build (or manual workflow run on `main`), add this URL as a source in BariStore (also works with AltStore, SideStore, and LiveContainer):

```text
https://github.com/ChescoV6/confession-test/releases/latest/download/apps.json
```

The same file is available at the fixed release-asset URL `https://github.com/ChescoV6/confession-test/releases/download/latest/apps.json`. The release page is https://github.com/ChescoV6/confession-test/releases/latest.

Actions are pinned to full commit SHAs for the versions current at the time of writing:

| Action | Version | Commit |
| --- | --- | --- |
| `actions/checkout` | v7.0.1 | `3d3c42e5aac5ba805825da76410c181273ba90b1` |
| `actions/setup-python` | v7.1.0 | `6d4fd22b20465ccc0f7354476588e8df7c9ca0e0` |
| `actions/upload-artifact` | v7.0.2 | `cf430e030ddbb5b0abf93d22962f4752f3646cd9` |

---

## Privacy design

- **Memory only.** Every selection, typed note, time answer, prayer choice, and text-size setting lives in `ConfessionSession`, an `@Observable` object owned by the app's `@State`. There is no `UserDefaults`, `AppStorage`, `SceneStorage`, file, database, SwiftData, Core Data, iCloud, keychain, analytics, logging, or networking code anywhere in the target.
- **App switcher cover.** Whenever `scenePhase` is not `.active`, `GratiaRootView` covers the entire window with `PrivacyShieldView` — an opaque `#0E0D12` screen with the ivory Gratia wordmark. The how-confession-works sheet applies the same shield to its own content.
- **Five-minute erase.** Entering the background records the time and starts a 300-second task. If the app is still backgrounded when it finishes, or if the elapsed time on returning to `.active` is 300 seconds or more, `session.resetAll()` runs: navigation returns to Home, every answer and typed note is erased, the prayer returns to Act of Contrition, the text size returns to default, and the sheet closes.
- **Keyboard learning.** The free-text field and number field both use `.autocorrectionDisabled(true)`. The note field is marked `.privacySensitive()`, as are the selected-sin rows and the spoken prayer/sin text.
- **Finish erases too.** The guide's **Finish** button calls the same `resetAll()` and pops to Home.

The app declares no entitlements and requests no permissions. `ITSAppUsesNonExemptEncryption` is `false`.

---

## Design and Liquid Glass

### Palette

| Token | Hex | Use |
| --- | --- | --- |
| Background | `#0E0D12` | Base of every screen and the launch screen color |
| Background lift | `#17141F` | Bottom of the subtle background gradient |
| Card | `#1C1A24` | Sin rows, guide cards, sheet cards, picker tracks |
| Primary text | `#F4EFE3` | Titles, body, spoken words, template-tinted logo |
| Secondary text | `#ABA6B5` | Instructions, hints, captions |
| Accent | `#D4B26A` | Section headers, checkmarks, selection borders, text-size accents |
| Accent deep | `#4A3719` | Tint for prominent glass buttons and selected glass pills so light labels stay readable |

The background, text, and accent tokens are used exactly as specified. `accentDeep` is an accessibility-safe darker companion used as the fill/tint behind prominent actions and selected glass segments; without it, a light system label on `#D4B26A` would fall below 4.5:1.

### Typography

- Serif (`.fontDesign(.serif)` / `.system(..., design: .serif)`) is used for screen titles, card titles, the step numbers, spoken guide text, and prayers.
- System sans is used for sin rows, instructions, controls, labels, and hints.
- Guide spoken text starts at 23 pt scaled and instructions at 16 pt scaled. Both use `@ScaledMetric`, so they grow with Dynamic Type, and both are multiplied by the user's **A− / A+** scale (85% to 160%). Nothing is capped or truncated; cards, rows, buttons, and bars grow and wrap.
- The home logo is displayed at up to 360 pt wide; the small logo at the end of the guide is 160 pt wide.

### Liquid Glass APIs used

- `glassEffect(_:in:)` for the selected-segment pill and the selection-count chip.
- `Glass.regular`, `.tint(_:)`, and `.interactive()` on custom glass controls.
- `GlassEffectContainer` around groups of glass controls: the examination bottom bar, the last-confession choices, the segmented pickers, the guide bottom bar, and the sheet's Done area.
- `glassEffectID(_:in:)` with a `@Namespace` for the prayer and unit picker selection pill, which morphs between segments with `.glassEffectTransition(.matchedGeometry)` and the choice rows.
- `.buttonStyle(.glass)` for secondary actions (Clear, Done, the How confession works link, A−, A+).
- `.buttonStyle(.glassProminent)` for the primary actions (Begin, Next, Show my guide, Finish, Done).
- `scrollEdgeEffectStyle(.soft, for: .top)` and `.soft` for `.bottom` on every reading scroll view.
- `.buttonBorderShape(.capsule)` and `.controlSize(.large)` on glass buttons.

Glass is limited to floating controls, bars, chips, and buttons. Long-form reading surfaces (rows, guide cards, the how-it-works sheet) are solid `#1C1A24` or `#0E0D12`. No glass view is placed on top of another glass view. Every bottom action bar is attached with `safeAreaInset(edge: .bottom)`, so scroll content always ends above it.

### Reduce Motion and Reduce Transparency

- All custom animations check `accessibilityReduceMotion` and pass `nil` instead of an animation when it is enabled.
- When `accessibilityReduceTransparency` is on, `GratiaBackground` uses the flat `#0E0D12` color with no gradient, and only `.regular` glass (never `.clear`) is used; the system renders it in its higher-contrast reduced-transparency form.
- Haptics use SwiftUI's `.sensoryFeedback(.selection, ...)` on row selection, choice changes, prayer changes, and text-size changes.

### Contrast (WCAG relative luminance)

| Pair | Ratio |
| --- | --- |
| Ivory `#F4EFE3` on background `#0E0D12` | 16.87:1 |
| Ivory on card `#1C1A24` | 14.97:1 |
| Secondary `#ABA6B5` on background | 8.16:1 |
| Secondary on card | 7.24:1 |
| Gold `#D4B26A` on background | 9.56:1 |
| Gold on card | 8.49:1 |
| Background `#0E0D12` on gold (number badges) | 9.56:1 |
| Ivory on deep gold `#4A3719` | 9.88:1 |
| White on deep gold `#4A3719` (prominent glass label) | 11.34:1 |
| Gold on deep gold | 5.60:1 |

Status bar and navigation bars are dark: `UIUserInterfaceStyle` is `Dark`, `.preferredColorScheme(.dark)` is applied at the root and on the sheet, the navigation bar background is hidden so the `#0E0D12` background shows through, and the custom launch screen color is `LaunchBackground` (`#0E0D12`), so there are no white launch or toolbar strips.

---

## Feature checklist

- **Home:** large ivory template wordmark, tagline "A guide for your confession", prominent glass **Begin**, glass link **How confession works** opening a native sheet with the seven steps, and the footnote "Gratia helps you prepare. It does not replace the sacrament or a priest."
- **Examination of Conscience:** instruction at top, two sticky section headers, 36 tappable cards in the exact listed order, gold checkmark and gold border when selected, VoiceOver label/value/selected state and selection hint, optional multi-line "Something else" field, and a floating glass bottom bar with live count, **Clear** (confirmation dialog), and **Next** (disabled until a row is selected or the note has non-whitespace text).
- **Last Confession:** the exact question, numeric input, segmented days/weeks/months/years picker, **I don't remember**, **This is my first confession**, singular/plural formatting ("1 week", "3 weeks"), and a glass **Show my guide** button that is disabled until the answer is valid.
- **Confession Guide:** seven numbered cards in the required order, large serif spoken text versus small secondary instructions, only the selected statements in listed order followed by the note, a default-Act-of-Contrition glass segmented prayer picker with all three exact prayers plus **My own words**, A− / A+ size controls, the screen kept awake while visible, a small ivory wordmark at the end, and **Finish** which erases everything and returns Home.
- **Privacy:** all data in memory, logo cover when inactive, erase and return Home after five minutes in the background, no network or persistence code.

---

## Troubleshooting

| Problem | What to do |
| --- | --- |
| Workflow says **Missing gratia-logo.png at the repository root** | Upload the official PNG with the exact filename `gratia-logo.png` to the top level of the repository, next to `project.yml`. Commit and run the workflow again. |
| Workflow says the logo must be 2172x724 | You uploaded a different or resized file. Use the original `gratia-logo.png` supplied with this project. |
| Workflow did not start after pushing | Confirm you pushed to `main` (not `master`), check the **Actions** tab is enabled, and start it manually with **Run workflow**. |
| **No runner matching labels: xcode-27** | The workflow is intentionally pinned to `runs-on: xcode-27`. Make sure the repository can use GitHub's Xcode 27 hosted runner image; if the image is not yet enabled for your account or organization, check GitHub's available runner labels or make the repository public, then re-run. |
| Build failed | Open the failed run, read the **Print compiler errors** step, then download the **Gratia-build-log** artifact for the full `xcodebuild` output. The errors are in the log lines containing `error:`. |
| Artifact missing | Artifacts are at the bottom of the completed run page; they expire after 30 days. Re-run the workflow. A failed build uploads only `Gratia-build-log`. |
| Sideloadly rejects the file | Make sure you unzipped `Gratia-unsigned-ipa.zip` and selected `Gratia.ipa`, not the zip. Confirm the IPA is about a few megabytes and is unsigned; Sideloadly adds the signature. |
| Sideloadly cannot find the iPhone | Install **Apple Devices** from the Microsoft Store, unlock the phone, tap **Trust**, try another USB cable/port, and reopen Sideloadly. |
| Sideloadly login/2FA fails | Complete two-factor authentication when prompted; if it keeps failing, sign in to your Apple account in Apple Devices or iTunes first and retry. |
| **Untrusted Developer** when opening Gratia | Settings → General → VPN & Device Management → your Apple ID → **Trust**. |
| **Developer Mode** toggle is missing | Connect to the PC and run the sideload again, then check Settings → Privacy & Security → Developer Mode. Restart and confirm when it appears. |
| App stops opening after about a week | A free Apple ID signature expires after **7 days**. Re-sideload the same `Gratia.ipa` or refresh it in AltStore/SideStore. A paid Apple Developer account extends that to 1 year. |
| App will not install on iPhone | Confirm the iPhone is on **iOS 26.0 or later** (the deployment target). Remove an older copy of Gratia if its signing certificate or bundle ID conflicts, then re-sideload. |
| No logo or missing app icon | Check that `gratia-logo.png` is at the repo root and re-run the workflow; the sync step copies it to `GratiaLogo.imageset` and the icon script rebuilds `AppIcon.png`. The IPA verification step checks for `Assets.car`. |
| App shows a blank/white launch or bar | This build forces `Dark` appearance, a `#0E0D12` launch color, and a dark root background. If you modified those files, restore `Info.plist` and `GratiaTheme.swift` from this repository. |
| Private repo Actions minutes are exhausted | Make the repository public or add Actions minutes to your account; macOS runners consume minutes faster than Linux runners. |

---

## Technical reference

- **Bundle ID:** `io.github.ChescoV6.Gratia`
- **Display name:** `Gratia`
- **Version:** `1.0` (build `1`) locally; CI release builds use `1.0.<run number>` (build `<run number>`) so BariStore detects each new build as an update.
- **Deployment target:** iOS 26.0 (iPhone only, portrait only)
- **Language:** Swift 6, `SWIFT_STRICT_CONCURRENCY = complete`
- **UI:** SwiftUI only for the app; `UIKit` is imported only for `UIApplication.shared.isIdleTimerDisabled` (keeping the guide awake), which has no SwiftUI equivalent.
- **Project generation:** XcodeGen 2.49.1 from `project.yml`; no `.pbxproj` is checked in.
- **App icon:** `scripts/generate_icon.py` with Pillow 13.0.0; 1024 × 1024 RGB PNG, no alpha.
- **Artifacts:** `Gratia-unsigned-ipa` (the `Gratia.ipa` inside a zip) and, on failure, `Gratia-build-log`.
