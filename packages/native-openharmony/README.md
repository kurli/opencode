# OpenCode for OpenHarmony - Native Application

This directory contains the native OpenHarmony application that hosts the OpenCode web application.

## Project Structure

```
packages/native-openharmony/
├── AppScope/
│   └── app.json5                     # Application-level configuration
├── entry/
│   ├── src/main/
│   │   ├── ets/
│   │   │   ├── entryability/
│   │   │   │   └── EntryAbility.ets   # Application entry point
│   │   │   ├── pages/
│   │   │   │   └── IndexPage.ets       # Main page with WebView
│   │   │   ├── bridge/
│   │   │   │   └── BridgeHandler.ets   # JavaScript bridge handler
│   │   │   ├── services/
│   │   │   │   ├── TerminalService.ets   # Terminal service
│   │   │   │   ├── FileSystemService.ets # File system service
│   │   │   │   ├── StorageService.ets   # Storage service
│   │   │   │   ├── ClipboardService.ets # Clipboard service
│   │   │   │   ├── PlatformService.ets # Platform service
│   │   │   │   └── SkillService.ets    # Skill management service
│   │   │   ├── tools/
│   │   │   │   ├── BashTool.ets         # Shell command execution
│   │   │   │   ├── ReadTool.ets         # File reading
│   │   │   │   ├── WriteTool.ets        # File writing
│   │   │   │   ├── GlobTool.ets         # File pattern matching
│   │   │   │   ├── GrepTool.ets         # Content search
│   │   │   │   └── SkillTool.ets        # Skill loading tool
│   │   │   └── framework/
│   │   │       ├── ToolRegistry.ets     # Tool management
│   │   │       ├── AgentRegistry.ets    # Agent management
│   │   │       ├── tool.ets             # Tool interfaces
│   │   │       └── agent.ets            # Agent interfaces
│   │   ├── module.json5                # Module configuration
│   │   └── resources/
│   │       ├── base/
│   │       │   ├── element/
│   │       │   │   ├── string.json
│   │       │   │   └── color.json
│   │       │   ├── media/
│   │       │   └── rawfile/          # Web app files go here
│   │       └── rawfile/
│   └── build-profile.json5
└── ohos/
    └── libs/
```

## Components

### EntryAbility.ets

Main application entry point that:

- Initializes the application
- Sets up the main window
- Loads the IndexPage

### IndexPage.ets

Main page that:

- Hosts the WebView component
- Injects JavaScript bridge
- Handles WebView lifecycle events
- Manages communication between web and native

### BridgeHandler.ets

JavaScript bridge handler that:

- Processes messages from web application
- Calls appropriate native services
- Returns responses to web application
- Handles errors gracefully

### Services

- **TerminalService**: Executes shell commands
- **FileSystemService**: Manages file operations
- **StorageService**: Handles persistent storage
- **ClipboardService**: Manages clipboard operations
- **PlatformService**: Platform-specific functionality
- **SkillService**: Manages skill discovery and loading

## Skills System

The native OpenHarmony app supports the OpenCode skills system, allowing you to define reusable instructions and specialized knowledge for the AI assistant.

### Features

- Automatic skill discovery from `.opencode/skills/` and `.claude/skills/` directories
- YAML frontmatter parsing for skill metadata
- On-demand skill loading through the `skill` tool
- Skill name validation and error handling

### Quick Start

1. Create a skill directory:

   ```bash
   mkdir -p .opencode/skills/my-skill
   ```

2. Add a `SKILL.md` file with frontmatter:

   ```markdown
   ---
   name: my-skill
   description: Brief description of what this skill does
   ---

   ## Instructions

   Your skill content here...
   ```

3. The AI assistant will automatically discover and use the skill

For detailed documentation, see [SKILLS.md](./SKILLS.md).

## Configuration

### AppScope/app.json5

Application-level configuration:

- Bundle name: com.opencode.app
- Version: 1.0.0
- Target API: 12
- Device types: phone, tablet

### entry/src/main/module.json5

Module configuration:

- Entry point: EntryAbility
- Permissions: Internet, file access
- Abilities: Main page

## Features

### JavaScript Bridge

- Bidirectional communication between web and native
- Message-based protocol with request/response
- Error handling and timeout management
- Support for all OpenCode platform operations

### WebView Integration

- Loads the OpenCode web application
- Injects bridge JavaScript
- Handles page lifecycle events
- Manages loading states

### Service Implementation

- Terminal command execution
- File system operations
- Key-value storage
- Clipboard management
- Platform notifications

## Building

### Using DevEco Studio

1. Open the project in DevEco Studio
2. Configure signing (File > Project Structure > Signing Configs)
3. Build the project (Build > Build Project)
4. Install on device or emulator

### Command Line

```bash
# Build the project
hvigorw assembleHap --mode module -p module=entry@default

# Install on device
hdc install entry/build/outputs/hap/debug/entry-debug-unsigned.hap
```

## Integration with Web App

### Adding Web App Files

1. Build the web application:

   ```bash
   cd packages/app-openharmony
   bun run build
   ```

2. Copy build files to native project:

   ```bash
   cp -r dist/* packages/native-openharmony/entry/src/main/resources/rawfile/
   ```

3. The WebView will automatically load `index.html` from rawfile

### Bridge Communication

The native bridge expects messages in this format:

```json
{
  "id": "unique_message_id",
  "method": "service.method",
  "params": {
    "param1": "value1",
    "param2": "value2"
  }
}
```

Responses:

```json
{
  "id": "unique_message_id",
  "result": "method_result",
  "error": "error_message_if_any"
}
```

## Testing

### Emulator Testing

1. Start the OpenHarmony emulator
2. Build and install the application
3. Launch the application
4. Test web app functionality

### Device Testing

1. Connect OpenHarmony device
2. Enable developer mode
3. Install the application
4. Test all features

## Debugging

### Logging

All native operations are logged using `hilog` with tag "OpenCode". Monitor logs using:

```bash
hdc hilog
```

### Bridge Debugging

- Check console logs in the web application
- Monitor native logs for bridge messages
- Verify message format and responses

## Permissions

The application requires these permissions:

- `ohos.permission.INTERNET` - For AI assistant connectivity
- `ohos.permission.READ_WRITE_DOWNLOAD_DIRECTORY` - For file management

## Future Enhancements

1. **Real Terminal Integration**: Implement actual shell command execution
2. **File Picker**: Native file selection dialogs
3. **Background Tasks**: Support for background operations
4. **Biometric Authentication**: Enhanced security
5. **Multi-Window Support**: Better tablet experience

## Requirements

### Development

- DevEco Studio 4.0+
- OpenHarmony SDK API 12
- OpenHarmony device or emulator
- Node.js (for building web app)

### Runtime

- OpenHarmony 5.0+
- Minimum 2GB RAM
- Storage space for projects and files
- Internet connection for AI features

## Troubleshooting

### WebView Not Loading

- Check if index.html is in rawfile
- Verify file paths are correct
- Check module configuration

### Bridge Not Working

- Verify JavaScript is properly injected
- Check message format
- Monitor logs for errors

### Service Failures

- Check permissions in module.json
- Verify service implementations
- Review native logs

## Contributing

When contributing to this native application:

1. Follow OpenHarmony development guidelines
2. Test on real devices when possible
3. Update documentation with changes
4. Add appropriate error handling
5. Follow the existing code style
