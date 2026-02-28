# OpenCode AI Assistant for OpenHarmony

AI-powered development assistant optimized for OpenHarmony devices.

## Overview

This is the OpenHarmony-specific web implementation of OpenCode that runs through OpenHarmony's WebView component. It provides a native-like experience while leveraging web technologies.

## Architecture

### Web Layer

- **Frontend**: SolidJS-based web application
- **Bridge**: Communication layer between web and native code
- **UI**: TailwindCSS for styling, optimized for touch interfaces

### Native Layer (to be implemented)

- **Terminal Service**: Shell command execution
- **File Service**: File system operations
- **Process Service**: Process management
- **Storage Service**: Persistent data storage

### Communication

- **WebView Messages**: Bidirectional communication between web and native
- **WebSocket**: Real-time communication with OpenCode backend
- **HTTP API**: RESTful API calls for additional functionality

## Development

### Setup

```bash
# Install dependencies
bun install

# Run development server
bun run dev

# Build for production
bun run build

# Preview production build
bun run serve
```

### File Structure

```
src/
├── index.tsx              # Entry point
├── app.tsx                # Main app component
├── context/               # Platform context
│   ├── platform.ts        # Platform interface
│   └── openharmony-platform.ts  # OpenHarmony implementation
├── bridge/                # Native bridge
│   ├── ohos-bridge.ts     # Bridge implementation
│   └── ohos-bridge-init.ts  # Bridge initialization
├── components/            # UI components
├── utils/                 # Utility functions
└── types/                 # TypeScript types
```

## OpenHarmony Integration

### Native Bridge API

The bridge expects the following native methods to be implemented in OpenHarmony:

#### Terminal Operations

- `terminal.execute(command: string) -> string`
- Execute shell commands and return output

#### File Operations

- `file.read(path: string) -> string`
- `file.write(path: string, content: string) -> void`
- `file.list(path: string) -> string[]`

#### Process Management

- `process.start(command: string, args: string[]) -> number`
- `process.kill(pid: number) -> void`

#### Storage

- `storage.get(key: string) -> string | null`
- `storage.set(key: string, value: string) -> void`

#### Clipboard

- `clipboard.read() -> string`
- `clipboard.write(text: string) -> void`

#### Platform

- `notify(title: string, description?: string, href?: string) -> void`
- `openLink(url: string) -> void`

### Native Implementation Example

```typescript
// OpenHarmony native side
import web_webview from "@ohos.web.webview"

class NativeBridge {
  handleMessage(controller: web_webview.WebviewController, message: string) {
    const request = JSON.parse(message)

    switch (request.method) {
      case "terminal.execute":
        // Execute command and return result
        const result = this.executeCommand(request.params.command)
        this.sendResponse(controller, request.id, { result })
        break

      case "file.read":
        const content = this.readFile(request.params.path)
        this.sendResponse(controller, request.id, { result: content })
        break

      // ... handle other methods
    }
  }

  sendResponse(controller: web_webview.WebviewController, id: string, response: any) {
    controller.runJavaScript(`
      window.postMessage(${JSON.stringify({ id, ...response })}, '*')
    `)
  }
}
```

## Deployment

### Prerequisites

1. OpenHarmony SDK and DevEco Studio
2. Compatible OpenHarmony device or emulator
3. Native OpenHarmony application with WebView component

### Steps

1. Build the web application:

   ```bash
   bun run build
   ```

2. Integrate the built files into OpenHarmony native app:
   - Copy `dist/` contents to OpenHarmony resources
   - Load `index.html` in WebView component
   - Implement native bridge handlers

3. Build and deploy the OpenHarmony application

## Current Status

- [x] Basic project structure
- [x] Platform abstraction layer
- [x] Bridge interface and mock implementation
- [ ] Native OpenHarmony application
- [ ] Terminal integration
- [ ] File system integration
- [ ] AI assistant UI components
- [ ] Performance optimization
- [ ] Device testing

## Roadmap

### Phase 1: Proof of Concept

- Basic OpenHarmony WebView container
- Mock terminal operations
- Simple UI demonstration

### Phase 2: Core Features

- Native terminal service
- File operations
- Basic AI assistance
- Code editing interface

### Phase 3: Full Features

- Complete AI integration
- Project management
- Advanced editing features
- Performance optimization

### Phase 4: Production

- Multi-device support
- Comprehensive testing
- Documentation
- App store deployment

## Contributing

See main [CONTRIBUTING.md](../../CONTRIBUTING.md) for guidelines.

## License

MIT
