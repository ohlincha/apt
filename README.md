# APT repository for the ohlincha instrument programs

Debian 13 (trixie) and Ubuntu 24.04 (noble) packages of LibreSorb, LibreUVVis, LibreDrop, LibreRaman, LibreIR,
LibreTap, CrossTitrate, victor-dmm and USB Thermo Logger, rebuilt from the projects' GitHub releases (the newest
three versions of each) and served at <https://ohlincha.github.io/apt/>.

## Use it (once per computer)

```
sudo apt install -y curl
sudo install -d -m 0755 /etc/apt/keyrings
sudo curl -fsSL https://ohlincha.github.io/apt/ohlincha.gpg -o /etc/apt/keyrings/ohlincha.gpg
echo "deb [signed-by=/etc/apt/keyrings/ohlincha.gpg] https://ohlincha.github.io/apt trixie main" \
  | sudo tee /etc/apt/sources.list.d/ohlincha.list
sudo apt update
sudo apt install libresorb libreuvvis
```

On Ubuntu 24.04 write `noble` instead of `trixie`. New releases then arrive with `sudo apt upgrade`.

Signing key: `ohlincha APT repository`, fingerprint `1C30 AEA6 2BEC 6A64 8A56  BD91 B297 C790 D13F CEC7`.

## How it is built

`.github/workflows/publish.yml` runs every hour (and on push or by hand). It lists the releases of the projects in
`scripts/projects.txt` (`scripts/releases.sh`); when they differ from the published list it downloads their .deb
files and builds a signed repository with apt-ftparchive (`scripts/build.sh`): `*_debian13.deb` go
to trixie, `*_ubuntu24.04.deb` to noble, `*_all.deb` to both. The signing key is the `APT_SIGNING_KEY` secret.
Nothing is stored in this repository but the scripts and the public key; GitHub Pages serves the result.

Not affiliated with or endorsed by any instrument manufacturer; product names are used only to state compatibility.
