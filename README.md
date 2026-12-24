# PhotoForge Setup

macOS installer for **LightCraft 0.23.0** and **PhotoCraft 0.24.6**. It walks through one license agreement, activates the Mac with one license code, then copies the apps that the code unlocks into Applications in one step.

You can buy the **PhotoForge Bundle** (both apps), **LightCraft** alone, or **PhotoCraft** alone. In the setup, choose what you bought and paste your license code. Setup checks the code, switches to the right app or bundle if needed, and installs only that.

- **Website:** https://photoforge-craft.vercel.app
- **Download:** https://github.com/Sparkyk5/photoforge/releases/latest/download/PhotoForge-Setup.zip (712 MB, macOS 11.0 or later, Apple silicon and Intel)
- **All releases:** https://github.com/Sparkyk5/photoforge/releases

## License codes

The installer stores only SHA-256 fingerprints in `installer/Sources/LicenseConfig.swift`:

- `bundleHash` — unlocks LightCraft + PhotoCraft
- `lightCraftHash` — unlocks LightCraft only
- `photoCraftHash` — unlocks PhotoCraft only

Make a new code with `python scripts/make_code.py --product bundle` (or `lightcraft` / `photocraft`). Codes never go in the repo or on the site.

## What is in the repo

- `installer/` — SwiftUI app source, resources, and `build.sh`
- `.github/workflows/build-installer.yml` — builds the app on a macOS cloud runner
- `scripts/pack.py` — adds both DMGs to the built app and makes the final zip
- `scripts/make_code.py` — makes license codes and their fingerprints
- `site/` — landing page, pricing page, and demo checkout (Vercel); the Download button points at the latest GitHub Release

## Build and release

1. Push to `main`. The **Build installer** workflow compiles the app and uploads the `PhotoForgeSetup-build` artifact. To use another Mac runner image, start the workflow by hand and pick it in `runner`.
2. Download the artifact, then run `python scripts/pack.py PhotoForgeSetup-build.zip` on the build PC (needs both app DMGs in the project folder).
3. Create a GitHub Release and upload `dist/PhotoForge-Setup.zip` with that exact name.
4. The website downloads from `https://github.com/Sparkyk5/photoforge/releases/latest/download/PhotoForge-Setup.zip`.
5. Deploy the site from `site/` with `npx vercel deploy --prod`.

The two app DMGs and `dist/` are not in git.
