<div align="center">

  <h1>DumprX</h1>

  <h4>Based Upon Phoenix Firmware Dumper from DroidDumps, with some Changes and Improvements</h4>

</div>


## What this really is

You might've used firmware extractor via dumpyara from https://github.com/AndroidDumps/. This toolkit is revamped edition of the tools with some improvements and feature additions.

## The improvements over dumpyara

- [x] dumpyara's and firmware_extractor's scripts are merged with handpicked shellcheck-ed and pylint-ed improvements
- [x] The script can download and dump firmware from different filehosters such as Mega.NZ, Mediafire.com, AndroidFileHost.com and from Google Drive URLs
- [x] File as-well-as Folder as an input is processed thoroughly to check all kinds of supported firmware types
- [x] All the external tools are now inherited into one place and unnesessary files removed
- [x] Binary tools are updated to latest available source
- [x] LG KDZ utilities are updated to support latest firmwares
- [x] Installation requirements are narrowed down to minimal for playing with this toolkit
- [x] Recovery Dump is made too

## Recommendations before Playing with Firmware Dumper

This toolkit can run in any Debian/Ubuntu distribution, Ubuntu Bionic and Focal would be best, other versions are not tested.

Support for Alpine Linux is added and tested. You can give it a try.

For any other UNIX Distributions, please refer to internal [Setup File](setup.sh) and install the required programs via their own package manager.

## Prepare toolkit dependencies / requirements

To prepare for this toolkit, run [Setup File](setup.sh) at first, which is needed only one time. After that, run [Main Script](dumper.sh) with proper argument.

## Usage

If you want to push your dump to GitLab, set:
```bash
export PUSH_TO_GITLAB=true
```

If you want to use SSH to push, set:
```bash
export DUMPRX_USE_SSH=true
```

Run this toolkit with proper firmware file/folder path or URL

```bash
./dumper.sh 'Firmware File/Extracted Folder -OR- Supported Website Link'
```

Help Context:

```text
  >> Supported Websites:
        1. Directly Accessible Download Link From Any Website
        2. Filehosters like - mega.nz | mediafire | gdrive | onedrive | androidfilehost
         >> Must Wrap Website Link Inside Single-quotes ('')
  >> Supported File Formats For Direct Operation:
         *.zip | *.rar | *.7z | *.tar | *.tar.gz | *.tgz | *.tar.md5
         *.ozip | *.ofp | *.ops | *.kdz | ruu_*exe
         system.new.dat | system.new.dat.br | system.new.dat.xz
         system.new.img | system.img | system-sign.img | UPDATE.APP
         *.emmc.img | *.img.ext4 | system.bin | system-p | payload.bin
         *.nb0 | .*chunk* | *.pac | *super*.img | *system*.sin
```

## How to use it to Upload the Dump in GitHub

- Copy your GITHUB_TOKEN in a file named .github_token and add your GitHub Organization name in another file named .github_orgname inside the project directory.
  - If only Token is given but Organization is not, your Git Username will be used.
- Copy your Telegram Token in a file named .tg_token and Telegram Chat/Channel ID in another file named .tg_chat file if you want to publish the uploading info in Telegram.

## GitHub Actions Workflow (Automated Dump)

This repository ships a manual workflow at [`.github/workflows/dump.yml`](.github/workflows/dump.yml) that runs the whole DumprX pipeline on a GitHub-hosted runner and pushes the dump to a brand-new GitHub repository — large ROM files included — using **Git LFS**.

### Required secrets

Set these under **Settings → Secrets and variables → Actions** of this repository (note: the built-in `GITHUB_TOKEN` cannot create the dump repository, so a Personal Access Token is required):

| Secret | Required | Description |
| --- | --- | --- |
| `DUMPRX_GITHUB_TOKEN` | ✅ | Classic PAT with the `repo` scope (or a fine-grained PAT with Administration + Contents: read/write). Used to create & push the dump repo. |
| `DUMPRX_GITHUB_ORG` | ➖ | GitHub organization/user that will own the dump repo. Falls back to the PAT owner if unset; can also be overridden per-run with the `github_org` input. |
| `DUMPRX_TG_TOKEN` / `DUMPRX_TG_CHAT` | ➖ | Telegram bot token / chat ID, only when `telegram_notify` is enabled. |

### How to run

1. Merge this workflow to the default branch (so the **Run workflow** button appears).
2. Go to **Actions → Firmware Dump → Run workflow**.
3. Fill in the inputs:
   - `firmware_url` — direct download link or a supported filehoster link (`mega.nz`, `mediafire`, `gdrive`, `onedrive`, `androidfilehost`). Prefilled with the stok ROM **Redmi Note 10 Pro (surya) — MIUI 14.0.2.0.SJGMIXM (Android 12)**:
     `https://bigota.d.miui.com/V14.0.2.0.SJGMIXM/surya_global_images_V14.0.2.0.SJGMIXM_20230612.0000.00_12.0_global_5c97f3fb79.tgz`
   - `github_org` — (optional) target org/user for the dump repo.
   - `use_lfs` — (default: `true`) tracks **all dump files > 50 MB with Git LFS** instead of committing them as raw blobs. Files are split only when they exceed GitHub's ~2 GB per-file LFS limit.
   - `telegram_notify` — (default: `false`) send a Telegram message when the upload finishes.
4. Run it. The runner dumps the firmware, creates `<brand>/<codename>` as a new repository, and pushes everything — LFS objects included.

### Notes & caveats

- **LFS quota**: GitHub's free tier includes only 1 GB LFS storage + 1 GB/month bandwidth. ROM dumps are usually several GB, so you need a paid LFS data pack (or self-hosted LFS) on the account/org that owns the dump repository.
- **Disk & time limits**: GitHub-hosted runners have limited disk space (the workflow frees preinstalled toolchains to maximize it) and a 360-minute cap per job. Very large firmware may not fit — use a self-hosted runner for those.
- `DUMPRX_USE_LFS=true` can also be set when running `dumper.sh` locally. Tune the thresholds with `DUMPRX_LFS_ABOVE` (default `50M`) and the split limit with `DUMPRX_SPLIT_MIN`/`DUMPRX_SPLIT_PART` (defaults `1900M`/`1800M`).
- With `DUMPRX_USE_LFS` unset, the dumper keeps its legacy behavior (split files above 62 MB into 47 MB parts, LFS only as a fallback for files above 100 MB).


## Main Scripture Credit

As mentioned above, this toolkit is entirely focused on improving the Original Firmware Dumper available:  [Dumpyara](https://github.com/AndroidDumps/) [Phoenix Firmware Dumper](https://github.com/DroidDumps)

Credit for those tools goes to everyone whosoever worked hard to put all those programs in one place to make an awesome project.

## Download Utilities Credits

- mega-media-drive_dl.sh (for downloading from mega.nz, mediafire.com, google drive)
  - shell script, most of it's part belongs to badown by @stck-lzm
- afh_dl (for downloading from androidfilehosts.com)
  - python script, by @kade-robertson
- aria2c
- wget

## Internal Utilities Credits

- sdat2img.py (system-dat-to-img v1.2, python script)
  - by @xpirt, @luxi78, @howellzhu
- simg2img (Android sparse-to-raw images converter, binary built from source)
  - by @anestisb
- unsin (Xperia Firmware Unpacker v1.13, binary)
  - by @IgorEisberg
- extract\_android\_ota\_payload.py (OTA Payload Extractor, python script)
  - by @cyxx, with metadata update from [Android's update_engine Git Repository](https://android.googlesource.com/platform/system/update_engine/)
- extract-dtb.py (dtbs extractor v1.3, python script)
  - by @PabloCastellano
- dtc (Device Tree Compiler v1.6, binary built from source)
  - by kernel.org, from their [dtc Git Repository](https://git.kernel.org/pub/scm/utils/dtc/dtc.git)
- vmlinux-to-elf and kallsyms_finder (kernel binary to analyzable ELF converter, python scripts)
  - by @marin-m
- ozipdecrypt.py (Oppo/Oneplus .ozip Firmware decrypter v1.2, python script)
  - by @bkerler
- ofp\_qc\_extract.py and ofp\_mtk\_decrypt.py (Oppo .ofp firmware extractor, python scripts)
  - by @bkerler
- opscrypto.py (OnePlus/Oppo ops firmware extractor, python script)
  - by @bkerler
- lpunpack (OnePlus/Other super.img unpacker, binary built from source)
  - by @LonelyFool
- splituapp.py (UPDATE.APP extractor, python script)
  - by @superr
- pacextractor (Extractor of SpreadTrum firmware files with extension pac. See)
  - by @HemanthJabalpuri
- nb0-extract (Nokia/Sharp/Infocus/Essential nb0-extract, binary built from source)
  - by Heineken @Eddie07 / "FIH mobile"
- kdztools' unkdz.py and undz.py (LG KDZ and DZ Utilities, python scripts)
  - Originally by IOMonster (thecubed on XDA), Modified by @ehem (Elliott Mitchell) and improved by @steadfasterX
- RUU\_Decrypt\_Tool (HTC RUU/ROM Decryption Tool v3.6.8, binary)
  - by @nkk71 and @CaptainThrowback
- extract-ikconfig (.config file extractor from kernel image, shell script)
  - From within linux's source code by @torvalds
- unpackboot.sh (bootimg and ramdisk extractor, modified shell script)
  - Originally by @xiaolu and @carlitros900, stripped to unpack functionallity, by me @rokibhasansagar
- twrpdtgen by @SebaUbuntu
