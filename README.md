# Light+Photo Bundle Setup

macOS installer for **LightCraft 0.23.0** and **PhotoCraft 0.24.6**. It walks through one license agreement, activates the Mac with one license code, then copies both apps into Applications in one step.

- **Website:** https://site-steel-five-21.vercel.app
- **Download:** https://github.com/Sparkyk5/light-photo-bundle/releases/latest/download/LightPhoto-Bundle-Setup.zip (712 MB, macOS 11.0 or later, Apple silicon and Intel)
- **All releases:** https://github.com/Sparkyk5/light-photo-bundle/releases

## What is in the repo

- `installer/` — SwiftUI app source, resources, and `build.sh`
- `.github/workflows/build-installer.yml` — builds the app on a macOS cloud runner
- `scripts/pack.py` — adds both DMGs to the built app and makes the final zip
- `scripts/make_code.py` — makes a license code and its fingerprint
- `site/` — landing page, pricing page, and demo checkout (Vercel); the Download button points at the latest GitHub Release

## Build and release

1. Push to `main`. The **Build installer** workflow compiles the app and uploads the `LightPhotoBundleSetup-build` artifact. To use another Mac runner image, start the workflow by hand and pick it in `runner`.
2. Download the artifact, then run `python scripts/pack.py LightPhotoBundleSetup-build.zip` on the build PC (needs both app DMGs in the project folder).
3. Create a GitHub Release and upload `dist/LightPhoto-Bundle-Setup.zip` with that exact name.
4. The website downloads from `https://github.com/Sparkyk5/light-photo-bundle/releases/latest/download/LightPhoto-Bundle-Setup.zip`.
5. Deploy the site from `site/` with `npx vercel deploy --prod`.

The two app DMGs and `dist/` are not in git.
