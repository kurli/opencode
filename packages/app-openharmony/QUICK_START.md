# OpenCode for OpenHarmony - Quick Start Guide

## Prerequisites

Before you begin, ensure you have:

- Node.js v18 or higher installed
- Bun v1.3.5 or higher installed
- Basic knowledge of TypeScript and SolidJS
- Understanding of OpenHarmony development (optional but helpful)

## Getting Started

### 1. Clone and Install

```bash
# Navigate to the OpenCode repository
cd /path/to/opencode

# Install dependencies
bun install
```

### 2. Run Development Server

```bash
# Navigate to the OpenHarmony app package
cd packages/app-openharmony

# Start development server
bun run dev
```

The application will be available at `http://localhost:4445`

### 3. Explore the Demo

Open your browser and navigate to `http://localhost:4445` to see:

- Platform information display
- Terminal command execution demo
- Platform feature testing (notifications, clipboard, storage)

## Project Structure

```
packages/app-openharmony/
├── src/
│   ├── index.tsx              # Entry point
│   ├── app.tsx                # Main app component
│   ├── context/
│   │   ├── platform.ts        # Platform interface
│   │   └── openharmony-platform.ts  # OpenHarmony implementation
│   ├── bridge/
│   │   ├── ohos-bridge.ts     # Bridge implementation
│   │   └── ohos-bridge-init.ts  # Bridge initialization
│   ├── components/
│   │   └── DemoComponent.tsx  # Demo component
│   └── utils/
│       └── helpers.ts         # Utility functions
├── index.html                 # HTML entry point
├── vite.config.ts            # Vite configuration
├── tsconfig.json             # TypeScript configuration
├── package.json              # Dependencies and scripts
└── README.md                 # Package documentation
```

## Development Workflow

### Adding a New Platform Method

1. **Define method in Platform interface** (`src/context/platform.ts`):

```typescript
export interface Platform {
  // ... existing methods
  myNewMethod: (param: string) => Promise<string>
}
```

2. **Implement in OpenHarmony platform** (`src/context/openharmony-platform.ts`):

```typescript
myNewMethod: async (param: string): Promise<string> => {
  try {
    return await OHOSBridge.myNewMethod(param)
  } catch (error) {
    console.error("Method failed:", error)
    throw new Error("Failed to execute myNewMethod")
  }
}
```

3. **Add bridge method** (`src/bridge/ohos-bridge.ts`):

```typescript
async myNewMethod(param: string): Promise<string> {
  const result = await this.sendMessage('myNewMethod', { param })
  return result as string
}
```

4. **Use in component**:

```typescript
import { usePlatform } from "./context/platform"

const platform = usePlatform()

const handleClick = async () => {
  const result = await platform.myNewMethod("test")
  console.log(result)
}
```

### Creating a New Component

1. Create component file in `src/components/`:

```typescript
import { createSignal } from 'solid-js'
import { usePlatform } from '../context/platform'

export const MyComponent = () => {
  const platform = usePlatform()
  const [data, setData] = createSignal('')

  const handleAction = async () => {
    const result = await platform.readFile('/path/to/file')
    setData(result)
  }

  return (
    <div class="bg-gray-800 rounded p-4">
      <h3 class="text-lg font-semibold mb-2">My Component</h3>
      <p>{data()}</p>
      <button onClick={handleAction}>Load Data</button>
    </div>
  )
}
```

2. Import and use in `app.tsx`:

```typescript
import { MyComponent } from './components/MyComponent'

export const App: ParentComponent = (props) => {
  return (
    <PlatformProvider>
      <div class="min-h-screen bg-gray-900 text-white">
        {/* ... existing content */}
        <MyComponent />
      </div>
    </PlatformProvider>
  )
}
```

## Testing

### Manual Testing

1. **Terminal Demo**: Execute commands in the terminal demo section
2. **Platform Features**: Test notifications, clipboard, and storage
3. **Platform Info**: Verify platform information is displayed correctly

### Mock Bridge Testing

The application uses a mock bridge implementation when native layer is not available. This allows development and testing without an OpenHarmony device.

### Device Testing

To test on a real OpenHarmony device:

1. Build the application:

   ```bash
   bun run build
   ```

2. Copy `dist/` contents to your OpenHarmony project resources

3. Load `index.html` in your WebView component

4. Implement native bridge handlers

## Common Tasks

### Add a New Dependency

```bash
# Add a dependency
bun add package-name

# Add a dev dependency
bun add -D package-name
```

### Build for Production

```bash
bun run build
```

The production build will be in the `dist/` directory.

### Run Type Checking

```bash
bun run typecheck
```

### Format Code

The project uses Prettier for code formatting. Run:

```bash
# From root directory
bun run format
```

## Debugging

### Console Logs

Check the browser console for:

- Bridge initialization messages
- Platform method calls
- Error messages

### Network Requests

Use browser DevTools to inspect:

- WebSocket connections
- HTTP API calls
- Network errors

### Bridge Communication

To debug bridge communication:

1. Open browser DevTools
2. Check Console for bridge messages
3. Look for `OHOSBridge` messages
4. Verify message format and responses

## Troubleshooting

### Bridge Not Working

**Problem**: Bridge methods return errors or timeout

**Solutions**:

1. Check if `window.OHOSBridge` is defined in console
2. Verify native message handlers are registered
3. Check console for bridge initialization logs
4. Test with mock implementation (should work by default)

### Build Errors

**Problem**: Build fails with TypeScript errors

**Solutions**:

1. Run `bun run typecheck` to see all errors
2. Check TypeScript types and interfaces
3. Verify imports are correct
4. Check dependencies are installed

### Platform Methods Not Working

**Problem**: Platform methods throw errors

**Solutions**:

1. Check if bridge is initialized
2. Verify method names match between bridge and native
3. Check console for specific error messages
4. Test with mock implementation

## Next Steps

After getting familiar with the basic setup:

1. **Read Documentation**: Check `IMPLEMENTATION_SUMMARY.md` for detailed architecture
2. **Review AGENTS.md**: Understand AI agent guidelines for this package
3. **Explore Components**: Look at existing components for patterns
4. **Test on Device**: Set up OpenHarmony development environment
5. **Implement Native Layer**: Create OpenHarmony native application

## Resources

- **OpenCode Documentation**: https://opencode.ai/docs
- **OpenHarmony Developer Docs**: https://developer.huawei.com/consumer/cn/doc/
- **SolidJS Documentation**: https://www.solidjs.com/
- **Vite Documentation**: https://vitejs.dev/

## Getting Help

- **GitHub Issues**: Report bugs or request features
- **Discord**: Join the community discussion
- **Documentation**: Check package README.md and AGENTS.md

## Contributing

See the main repository's CONTRIBUTING.md for contribution guidelines. When contributing to this package:

1. Follow OpenHarmony-specific guidelines in AGENTS.md
2. Test on actual OpenHarmony devices when possible
3. Update documentation with your changes
4. Add tests for new features
