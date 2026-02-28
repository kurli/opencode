# Quick DevEco Studio Setup

## Immediate Steps

1. **Open DevEco Studio**
2. **Open Project**: Navigate to `/Users/applre/Documents/opencode/packages/native-openharmony`
3. **Configure Signing**: File > Project Structure > Signing Configs
   - ✅ Support HarmonyOS
   - ✅ Automatically generate signature
4. **Sync Project**: Click Sync Now button
5. **Build**: Build > Build Project (Cmd+F9)

## Test Files Ready

- ✅ **Test HTML**: `entry/src/main/resources/rawfile/index.html`
- ✅ **Project Structure**: Complete OpenHarmony layout
- ✅ **Configuration**: All `.json5` files configured
- ✅ **Documentation**: Setup guide available

## Build Output Location

```
entry/build/outputs/hap/debug/entry-debug-unsigned.hap
```

## Quick Test

After building, test the bridge functionality by looking for:

- ✅ WebView loads the HTML page
- ✅ Bridge buttons work in test interface
- ✅ Console logs show bridge communication
