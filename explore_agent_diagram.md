# Explore Agent Implementation in OpenCode

## Architecture Overview

Explore agents are specialized subagents that run in isolated sessions with restricted permissions, designed specifically for codebase exploration and analysis.

## Implementation Components

### 1. Agent Definition (`packages/opencode/src/agent/agent.ts:127-149`)

```typescript
explore: {
  name: "explore",
  permission: PermissionNext.merge(
    defaults,
    PermissionNext.fromConfig({
      "*": "deny",
      grep: "allow",
      glob: "allow",
      list: "allow",
      bash: "allow",
      webfetch: "allow",
      websearch: "allow",
      codesearch: "allow",
      read: "allow",
      external_directory: {
        [Truncate.DIR]: "allow",
        [Truncate.GLOB]: "allow",
      },
    }),
    user,
  ),
  description: `Fast agent specialized for exploring codebases...`,
  prompt: PROMPT_EXPLORE,
  mode: "subagent",
  native: true,
}
```

### 2. System Prompt (`packages/opencode/src/agent/prompt/explore.txt`)

Defines the explore agent's behavior and capabilities:

- File search specialist
- Tool usage guidelines (Glob, Grep, Read, Bash)
- Return format requirements
- Strict prohibition of file creation/modification

### 3. Task Tool (`packages/opencode/src/tool/task.ts`)

Creates and manages explore agent sessions:

- Permission validation
- Session isolation
- Result aggregation
- Event streaming

## Sequence Diagram

```mermaid
sequenceDiagram
    participant User as User/Plan Agent
    participant Task as Task Tool
    permission Check Permission
    participant Agent as Agent System
    participant Session as Explore Session
    participant LLM as LLM Model
    participant Tools as File Tools
    participant Bus as Event Bus

    User->>Task: Launch explore agent
    Note over User: Calls with subagent_type="explore"

    Task->>permission: Check task permission
    permission-->>Task: Permission granted

    Task->>Agent: Get explore agent config
    Agent-->>Task: Agent definition

    Task->>Session: Create isolated session
    Note over Task: With restricted permissions

    Task->>Session: Send user prompt
    Session->>LLM: Forward prompt + system prompt
    Note over LLM: Includes explore.txt prompt

    loop Parallel Tool Execution
        LLM->>Tools: Call search tools (glob, grep, read)
        Tools->>Tools: Execute file operations
        Tools-->>LLM: Return results
    end

    LLM->>Session: Return search findings
    Session->>Bus: Emit tool events
    Session-->>Task: Return response

    Task->>User: Return results with metadata
    Note over Task: Includes session_id and tool summary
```

## Key Implementation Details

### Permission System

- Default deny-all policy for explore agents
- Explicit allow list for search/read tools
- Enforced through PermissionNext.merge()

### Session Isolation

- Each explore agent gets a dedicated session
- Parent-child relationship tracking
- Independent permission scope

### Event Communication

- Real-time tool execution via Bus events
- Progress tracking through metadata updates
- Structured result aggregation

### Tool Restrictions

- edit/write tools explicitly denied
- Only observational tools allowed
- External directory access limited to listing

## Execution Flow

1. **Launch**: Plan agent calls Task tool with explore agent type
2. **Validate**: System checks task permission
3. **Configure**: Agent definition loaded with explore-specific permissions
4. **Isolate**: New session created with restricted tool access
5. **Execute**: LLM receives explore prompt and performs searches
6. **Stream**: Tool events broadcast via Bus
7. **Aggregate**: Results collected and formatted
8. **Return**: Search findings sent back to calling agent

This architecture ensures explore agents can efficiently analyze codebases while maintaining strict separation from modification capabilities.
