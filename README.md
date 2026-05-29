# AnycubicSlicerNext Flatpak

Run [Anycubic Slicer Next](https://store.anycubic.com/pages/anycubic-slicer-next) on **any Linux distro** — not just Ubuntu 24.04.

## Why?

Anycubic only officially supports Ubuntu 24.04 (noble). Their installer script hard-checks for it and their `.deb` requires glibc 2.38+, locking out Debian, Fedora, Arch, LMDE, and everything else.

This Flatpak repackages the official binary so the host distro and glibc version don't matter. If you have Flatpak, you can run it.

This is particularly relevant for **Anycubic Kobra X** owners — the Kobra X printer profile (with ACE Gen 2 multicolor support) is not yet in OrcaSlicer, making Anycubic Slicer Next the only viable multicolor slicer for this printer on Linux.

## Install

### Prerequisites

Install Flatpak if you don't have it:

- **Debian/Ubuntu/LMDE**: `sudo apt install flatpak`
- **Fedora**: Already installed
- **Arch**: `sudo pacman -S flatpak`
- **openSUSE**: `sudo zypper install flatpak`

Add Flathub if you haven't:

```bash
flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
```

Install the required runtime:

```bash
flatpak install flathub org.gnome.Platform//46
```

### Build and Install

```bash
git clone https://github.com/Voliotinc/anycubicslicernext-flatpak.git
cd anycubicslicernext-flatpak

# Download .deb and build (handles the untrusted CDN cert)
./build.sh

# Install locally
flatpak-builder --force-clean --install --user --disable-download build-dir com.anycubic.SlicerNext.yml

# Run
flatpak run com.anycubic.SlicerNext
```

### Build Dependencies

Only needed if building from source:

```bash
flatpak install flathub org.gnome.Sdk//46
```

## Tested On

- Debian bookworm (glibc 2.36)

Should work on any x86-64 Linux distro with Flatpak. The runtime bundles everything the app needs — no host library dependencies beyond what Flatpak itself requires.

## How It Works

The official `.deb` is downloaded from Anycubic's CDN, extracted, and repackaged into a Flatpak. The binary has `/usr/share/AnycubicSlicerNext` hardcoded, but inside a Flatpak `/usr` is the runtime's read-only filesystem. A build step patches the binary to use `/app/share/AnycubicSlicerNext` instead (same string length = binary-safe replacement).

The GNOME 46 runtime provides WebKitGTK and other GTK3 dependencies that the freedesktop runtime doesn't include.

## Known Issues

- **GTK warnings on launch**: Cosmetic `Gtk-CRITICAL` messages about `gtk_widget_set_size_request` and `gtk_cell_layout_get_cells` — these are upstream bugs in Anycubic's code and don't affect functionality.
- **Startup wizard freezes**: The wizard is a WebKitGTK webview that hangs on some GPU/Mesa combinations. The Flatpak sets both `WEBKIT_DISABLE_COMPOSITING_MODE=1` and `WEBKIT_DISABLE_DMABUF_RENDERER=1` to work around this. If you still hit a freeze, please open an issue with your GPU and distro.
- **NVIDIA — blank 3D view**: On NVIDIA GPUs the 3D model view can render blank. The wrapper auto-detects NVIDIA (via `/dev/nvidia*`) and routes OpenGL through zink (`MESA_LOADER_DRIVER_OVERRIDE=zink`, `GBM_BACKEND=dri`); AMD/Intel are unaffected. You can override either value with `flatpak run --env=...` if needed.
- **Analytics SSL error**: `SensorsAnalytics SDK send failed: SSL peer certificate or SSH remote key was not OK` — Anycubic's telemetry can't phone home. This is fine.
- **Untrusted CDN certificate**: Anycubic's download server uses a Chinese CA (Beijing Xinchacha Credit Management Co.) not in standard root stores. The build script uses `curl -k` to bypass this. The `.deb` integrity is verified by SHA256 checksum.

## Updating

When Anycubic releases a new version:

1. Check the package index: `curl -k "https://cdn-universe-slicer.anycubic.com/prod/dists/noble/main/binary-amd64/Packages"`
2. Update `url:` and `sha256:` in `com.anycubic.SlicerNext.yml`
3. Clear the cache and rebuild: `rm -rf .flatpak-builder/downloads && ./build.sh`

## License

AGPL-3.0 — consistent with the upstream OrcaSlicer/PrusaSlicer/BambuStudio lineage.
