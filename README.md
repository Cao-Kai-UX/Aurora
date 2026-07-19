# Aurora — Face-Controlled Screen Orientation

**Aurora** turns your iPhone X+ into a face-tracking orientation device. The screen follows your head instead of gravity — lie on your side and the display rotates to stay upright **relative to you**.

It also includes:
- ✨ **Aurora** — a beautiful particle dreamscape
- ✈️ **Face Pilot** — retro flight simulator cockpit
- 🏛️ **Head Gov** — a parody "head of state" government interface
- 😤 **The Gallery** — things you can never see the front of

> ⚠️ **Note**: Aurora controls orientation **only within itself**. iOS doesn't let third-party apps change system-wide orientation. When you switch apps, default gravity-based rotation resumes.
>
> → [Help us ask Apple to change this](https://www.apple.com/feedback/iphone.html)

---

## Requirements

- **Hardware**: iPhone X or newer (requires TrueDepth camera)
- **OS**: iOS 16.0+

> iOS Simulator doesn't support ARKit face tracking. Must run on a physical device.

---

## How It Works

```
TrueDepth Camera (60fps infrared)
    ↓ face roll + yaw angles
ARKit ARFaceTrackingConfiguration
    ↓
OrientationManager
    → low-pass filter (α=0.12, ~140ms)
    → hysteresis deadband (±12°)
    → UIDeviceOrientation mapping
    ↓
UIWindowScene.requestGeometryUpdate()
    → Screen rotates to match your head
```

All face data **stays on your device**. No network connection needed.

---

## Experiences

### 1. Aurora ✨
Particle dreamscape with deep space stars, flowing aurora curtains, and floating fireflies. The scene has a subtle parallax that follows your head tilt.

### 2. Face Pilot ✈️
A 1990s flight simulator cockpit. The attitude indicator follows your face roll. Warning lights flash on orientation changes. Radio chatter updates periodically. **Your face is the pilot.**

### 3. Head Gov 🏛️
"Your head is the head of state." A parody political administration interface with a cabinet, approval ratings, and executive orders that fire each time the orientation changes. **Constitutional crisis = no face detected.**

### 4. The Gallery 😤
Things that **never** show you their front. Using ARKit yaw tracking, each image rotates away from you faster than you can turn to see its face. Features: The Cat, The Celebrity, The Statue, and The Selfie Mirror.

---

## Building from Source

### With GitHub Actions (no Mac needed!)

1. Push this repo to GitHub (public repo required for free macOS CI minutes)
2. Go to **Actions** tab → **Build Aurora** workflow → **Run workflow**
3. Wait ~5-10 minutes
4. Download the `Aurora-unsigned.zip` artifact
5. Install on iPhone via **Sideloadly** (Windows/Mac) or **AltStore**

### With Xcode (Mac only)

```bash
brew install xcodegen
xcodegen generate
open Aurora.xcodeproj
# Select your device → Cmd+R
```

### Project Structure

```
EyeOrientationLock/
├── AppDelegate.swift              # Application entry
├── SceneDelegate.swift            # Scene setup + DI wiring
├── OrientationController.swift    # UIKit orientation bridge
├── FaceTracker.swift              # ARKit face tracking (roll + yaw)
├── OrientationManager.swift       # Filter, hysteresis, mapping
├── CameraPreview.swift            # ARSCNView SwiftUI wrapper
├── ContentView.swift              # Main carousel navigation
├── Info.plist                     # Permissions + config
├── project.yml                    # XcodeGen project spec
├── .github/workflows/build.yml    # CI build pipeline
├── Models/
│   ├── AppTheme.swift             # Theme enum + destinations
│   └── FeedbackStore.swift        # "Ask Apple" counter
├── Views/
│   ├── AuroraView.swift           # Particle dreamscape
│   ├── StatusOverlay.swift        # Aurora status panel
│   ├── FacePilotView.swift        # Retro cockpit HUD
│   ├── HeadGovView.swift          # Political satire
│   ├── GalleryView.swift          # Un-turnable 3D gallery
│   ├── SettingsView.swift         # Apple feedback campaign
│   └── TipJarView.swift           # Donation options
└── README.md
```

---

## Orientation Mapping

| Head Position | Screen Orientation |
|---|---|
| Upright | Portrait |
| Tilted right (45°–135°) | Landscape Left |
| Tilted left (−45° to −135°) | Landscape Right |
| Nearly upside down | Portrait Upside Down |

12° hysteresis deadband at each boundary prevents jitter.

---

## The "Face the System" Campaign

iOS doesn't expose an API for third-party apps to control system-wide orientation. Aurora includes a **petition counter** that lets you send feedback to Apple with one tap:

1. Open **Settings** (gear icon in the top bar)
2. Tap **Send Feedback to Apple** → opens their feedback page in Safari
3. The counter goes up 📈

The more people ask, the harder it is for Apple to ignore. Share the petition with friends.

---

## Tip Jar

If Aurora brings you joy, confusion, or a conversation starter:

| Tier | Price |
|---|---|
| ☕️ Coffee | $1.99 |
| 🍜 Ramen | $4.99 |
| 🍕 Pizza | $9.99 |
| 🏛️ Lobbyist | $19.99 |

> 💀 Apple takes 30%. Just so you know.

---

## Battery

| Mode | Estimated Drain |
|---|---|
| Active (tracking + scene) | ~13–16% / hour |
| Idle (scene only, no face) | ~8–10% / hour |
| Background | 0% (tracking stops) |

---

## Privacy

- **No data leaves your device**. Camera feed is processed on-device by ARKit.
- **No internet access required**.
- **No storage of face data**. All tracking is ephemeral.
- **No analytics, no tracking, no ads.**

---

## License

MIT
