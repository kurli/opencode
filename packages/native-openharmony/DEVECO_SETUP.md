# OpenCode DevEco Studio Setup Guide

This guide helps you set up the OpenCode native OpenHarmony project in DevEco Studio.

## Prerequisites

- DevEco Studio 4.0 or later
- OpenHarmony SDK API 12
- OpenHarmony device or emulator

## Project Setup Steps

### 1. Open Project in DevEco Studio

1. Launch DevEco Studio
2. Click "Open" or "Import Project"
3. Navigate to: `/Users/applre/Documents/opencode/packages/native-openharmony`
4. Select the project and click "Open"

### 2. Configure Project Signing

1. Go to **File > Project Structure** (or press `Cmd+;`)
2. Select **Signing Configs** tab
3. Check the following:
   - ✅ **Support HarmonyOS**
   - ✅ **Automatically generate signature**
4. Click **OK** to auto-generate signing certificate

### 3. Sync Project

1. Click **Sync Now** in the top bar (or use the toolbar sync button)
2. Wait for project synchronization to complete
3. Verify no errors in the build output

### 4. Check Project Structure

Your project should show:

```
├── entry/
│   ├── src/main/
│   │   ├── ets/
│   │   │   ├── entryability/
│   │   │   │   └── EntryAbility.ets
│   │   │   ├── pages/
│   │   │   │   └── IndexPage.ets
│   │   │   ├── bridge/
│   │   │   │   └── BridgeHandler.ets
│   │   │   └── services/
│   │   │       ├── TerminalService.ets
│   │   │       ├── FileSystemService.ets
│   │   │       ├── StorageService.ets
│   │   │       ├── ClipboardService.ets
│   │   │       └── PlatformService.ets
│   │   ├── module.json5
│   │   └── resources/
│   │       └── rawfile/
│   │           └── index.html
├── AppScope/
│   └── app.json5
├── build-profile.json5
└── ohos/
    └── libs/
```

## Build Steps

### 1. Select Build Variant

1. In the **Build** menu, select **Edit Build Variants**
2. Choose **debug** or **release**
3. Click **OK**

### 2. Build Project

1. Go to **Build > Build Project** (or press `Cmd+F9`)
2. Wait for build to complete
3. Check output in Build window

### 3. Find Build Output

The built .hap file will be located at:

```
entry/build/outputs/hap/debug/
├── entry-debug-unsigned.hap    # Main application package
└── entry-debug-unsigned.hap.info # Package information
```

## Installation Steps

### 1. Device Setup

1. Enable **Developer Mode** on your OpenHarmony device:
   - Settings > About Phone > Tap Build Number 7 times
   - Return to Settings > Developer Options
   - Enable **USB Debugging**

2. Connect device via USB

### 2. Install Application

#### Method 1: DevEco Studio

1. In the **Run** menu, select **Run 'entry'**
2. Choose your connected device
3. Click **OK**

#### Method 2: Command Line

1. Install OpenHarmony SDK command line tools
2. Run:
   ```bash
   hdc install entry/build/outputs/hap/debug/entry-debug-unsigned.hap
   ```

### 3. Launch Application

Find and launch **OpenCode** on your device's home screen.

## Testing on Device

### 1. Verify WebView Loading

1. Launch OpenCode app
2. Check if the web interface loads
3. Look for loading indicator then content

### 2. Test Bridge Functionality

1. Tap the bridge test buttons
2. Check if responses are returned
3. Monitor logs for errors

### 3. View System Logs

1. Connect device to computer
2. Open terminal and run:
   ```bash
   hdc hilog
   ```
3. Look for "OpenCode" tag messages

## Troubleshooting

### Build Issues

#### Error: "Compilation failed"

- Check SDK version in `build-profile.json5`
- Verify OpenHarmony SDK installation
- Check `module.json5` syntax

#### Error: "Signing certificate not found"

- Go to **File > Project Structure > Signing Configs**
- Check "Support HarmonyOS" is enabled
- Click "Automatically generate signature"

#### Error: "Module not found"

- Check `module.json5` for correct paths
- Verify all `.ets` files are valid
- Run **Tools > Sync Project**

### Runtime Issues

#### WebView Not Loading

1. Check if `index.html` is in `rawfile` directory
2. Verify WebView source path in `IndexPage.ets`
3. Check logs for file path errors

#### Bridge Not Working

1. Verify JavaScript injection in `IndexPage.ets`
2. Check console logs in WebView
3. Monitor hilog for bridge messages

### Device Issues

#### App Won't Install

1. Check device compatibility (API 9+)
2. Verify signing configuration
3. Check available storage space

#### App Crashes

1. Check hilog for crash details
2. Verify all imports are available
3. Check for missing permissions

## Development Tips

### 1. Use Hot Reload

For WebView development:

1. Edit `index.html` in `rawfile` directory
2. Save changes
3. Rebuild and reinstall app

### 2. Debug with Logs

Add more logging to see what's happening:

```typescript
hilog.info(0x0000, "OpenCode", "Debug message: %{public}s", "details")
```

### 3. Test Incrementally

1. Start with basic WebView loading
2. Add bridge functionality
3. Add service implementations
4. Test full integration

## Configuration Files

### build-profile.json5

Controls build settings and signing configuration

### module.json5

Defines application structure, permissions, and capabilities

### app.json5

Contains application bundle information and metadata

## Advanced Configuration

### Adding Permissions

Add to `module.json5` under `requestPermissions`:

```json
{
  "requestPermissions": [
    {
      "name": "ohos.permission.INTERNET",
      "reason": "$string:permission_internet_reason",
      "usedScene": {
        "abilities": ["EntryAbility"],
        "when": "inuse"
      }
    }
  ]
}
```

### Adding Resources

Add strings, colors, and media:

```
resources/base/element/
├── string.json     # Text resources
├── color.json      # Color resources
└── media/          # Images and icons
```

## Next Steps

After successfully building and running the basic OpenCode app:

1. **Enhance Bridge Implementation**: Add real terminal and file system access
2. **Integrate OpenCode Web App**: Replace test.html with full OpenCode web app
3. **Add AI Features**: Connect to OpenCode backend services
4. **Optimize Performance**: Improve WebView loading and responsiveness
5. **Add More Features**: File picker, process management, etc.

## Getting Help

- **OpenHarmony Documentation**: https://developer.huawei.com/consumer/cn/
- **DevEco Studio Help**: Built into the IDE
- **Community Forums**: https://developer.huawei.com/consumer/cn/forum/

## Success Criteria

Your setup is successful when:

- ✅ Project opens in DevEco Studio without errors
- ✅ Build completes successfully
- ✅ .hap file is generated
- ✅ App installs and launches on device
- ✅ WebView loads the web interface
- ✅ Bridge communication works
- ✅ Logs show "OpenCode" messages

Happy coding with OpenCode on OpenHarmony! 🚀
