# OpenHarmony App Agent Guidelines

## Overview

This package contains the OpenHarmony-specific web application for OpenCode. When working with this package, follow these guidelines.

## Key Differences from Main Web App

1. **Platform Target**: OpenHarmony devices instead of web browsers
2. **Native Bridge**: Communication with OpenHarmony native layer
3. **Performance**: Optimized for mobile hardware constraints
4. **UI**: Touch-first interface design

## Development Commands

- `bun run dev` - Start development server on port 4445
- `bun run build` - Build for production
- `bun run serve` - Preview production build

## Architecture

### Platform Abstraction

All platform-specific code goes through the `Platform` interface:

- Never call native APIs directly
- Use `usePlatform()` hook to access platform methods
- Platform implementation is in `context/openharmony-platform.ts`

### Bridge Communication

- All native communication goes through `OHOSBridge`
- Never bypass the bridge layer
- Bridge methods are async and return Promises
- Always handle bridge errors appropriately

### Component Guidelines

- Optimize for touch interactions
- Use larger tap targets (minimum 44x44px)
- Consider screen real estate constraints
- Implement responsive layouts
- Test on various screen sizes

## Code Style

- Follow main repository style guidelines
- Use TypeScript for all new code
- Add JSDoc comments for bridge methods
- Keep components focused and modular

## Testing

- Test with mock bridge implementation first
- Test on actual OpenHarmony devices when possible
- Test various screen sizes and orientations
- Test with slow network conditions
- Test with limited memory scenarios

## Performance

- Minimize bundle size
- Lazy load components when possible
- Optimize images and assets
- Use code splitting
- Implement efficient data fetching

## OpenHarmony Specifics

### Native Layer Integration

The web app expects the following native methods to be implemented:

1. **Terminal**: `terminal.execute()`
2. **File System**: `file.read()`, `file.write()`, `file.list()`
3. **Process**: `process.start()`, `process.kill()`
4. **Storage**: `storage.get()`, `storage.set()`
5. **Clipboard**: `clipboard.read()`, `clipboard.write()`
6. **Platform**: `notify()`, `openLink()`

### WebView Integration

- Load the built `dist/index.html` in WebView
- Set up message handlers for bridge communication
- Implement native method handlers
- Handle WebView lifecycle events

## Common Patterns

### Using Platform Methods

```typescript
import { usePlatform } from "./context/platform"

const platform = usePlatform()

const readFile = async (path: string) => {
  try {
    const content = await platform.readFile(path)
    // Handle content
  } catch (error) {
    // Handle error
  }
}
```

### Bridge Communication

```typescript
import { OHOSBridge } from "./bridge/ohos-bridge"

const result = await OHOSBridge.terminalExecute("ls -la")
console.log(result)
```

### Creating OpenHarmony-Specific Components

```typescript
import { usePlatform } from './context/platform'

export const OpenHarmonyButton = () => {
  const platform = usePlatform()

  const handleClick = async () => {
    await platform.notify('Button clicked')
  }

  return (
    <button onClick={handleClick}>
      Click me
    </button>
  )
}
```

## Troubleshooting

### Bridge Not Working

1. Check if `window.OHOSBridge` is defined
2. Verify native message handlers are registered
3. Check console for bridge initialization logs
4. Test with mock implementation

### Performance Issues

1. Profile using OpenHarmony DevTools
2. Check bundle size and splitting
3. Optimize asset loading
4. Reduce unnecessary re-renders

### Native Methods Not Working

1. Verify native implementation
2. Check method signatures match
3. Review native console logs
4. Test bridge communication separately

## Future Enhancements

- Add more native service integrations
- Implement offline-first capabilities
- Add biometric authentication support
- Implement push notifications
- Add background task support
- Implement device-specific features
