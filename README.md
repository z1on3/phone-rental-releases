# phone-rental-releases

Public **release artifacts** for the Phone Rental / Pisotab system. This repo holds no source —
only the built binaries the **CV Rental Tools** desktop installer downloads at provisioning time.

The desktop app's **Automated Setup** tab (and the **Flash Firmware** tab's "Download latest from
GitHub" button) query this repo's **latest GitHub Release** via the GitHub API and pull the assets
by name — so operators never locate build files by hand.

## Asset naming convention (required)

Each GitHub Release must attach these assets, named **exactly**:

| Asset          | What it is                                  | Consumed by                          |
|----------------|---------------------------------------------|--------------------------------------|
| `*.apk`        | Flutter kiosk app (release APK, any name)   | Automated Setup → `adb install -r`   |
| `firmware.bin` | ESP8266 NodeMCU firmware image              | Flash Firmware → esptool `write_flash` @ `0x0` |
| `littlefs.bin` | LittleFS config image (`4m1m`, 1 MiB)       | Flash Firmware → esptool `write_flash` @ `0x300000` |

The APK is matched by the `.apk` suffix (name may vary, e.g. `app-release.apk`). The two `.bin`
assets are matched by exact filename. If an asset is missing the tool reports it clearly and the
operator can still fall back to picking a local file.

## Cutting a new release

From the **phone-rental** source repo, after building the APK and firmware:

```bash
# APK:      app/build/app/outputs/flutter-apk/app-release.apk
# firmware: firmware/.pio/build/nodemcuv2/firmware.bin
# littlefs: firmware/.pio/build/nodemcuv2/littlefs.bin
scripts/publish-release.sh v1.1.0
```

See [`scripts/publish-release.sh`](scripts/publish-release.sh) — it verifies the three artifacts
exist, then runs `gh release create <tag> ...` with them attached. The desktop app always tracks
`releases/latest`, so the newest published (non-draft, non-prerelease) release is what gets
deployed.
