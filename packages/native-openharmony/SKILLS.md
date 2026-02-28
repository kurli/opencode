# Skills System

The native OpenHarmony application now supports the skills system, allowing you to define reusable instructions and specialized knowledge for the AI assistant.

## What are Skills?

Skills are markdown files (`SKILL.md`) that contain specialized instructions, best practices, and guidance for specific tasks. They are loaded on-demand by the AI assistant when needed.

## Skill Locations

Skills are searched in these directories (relative to the app's files directory):

1. `.opencode/skills/<name>/SKILL.md`
2. `.claude/skills/<name>/SKILL.md`

## Creating a Skill

Each skill must have:

- A directory with the skill name
- A `SKILL.md` file with YAML frontmatter

### Example Structure

```
.opencode/
└── skills/
    └── openharmony-dev/
        └── SKILL.md
```

### SKILL.md Format

```markdown
---
name: openharmony-dev
description: Development workflow for OpenHarmony applications
---

## What I do

- Guide OpenHarmony application development
- Help with ArkTS syntax and best practices

## When to use me

Use this skill when building OpenHarmony applications.
```

### Frontmatter Requirements

- `name` (required): Must match the directory name
  - 1-64 characters
  - Lowercase alphanumeric with hyphens
  - Pattern: `^[a-z0-9]+(-[a-z0-9]+)*$`
- `description` (required): Brief description (1-1024 characters)
- `license` (optional)
- `compatibility` (optional)

## Using Skills

The AI assistant will:

1. List available skills in the `skill` tool description
2. Load skill content when the task matches
3. Follow the instructions provided in the skill

## Adding Skills to the App

Skills are stored in the app's files directory. You can add skills by:

1. **Through the web interface**: If the web app supports skill management
2. **By file transfer**: Copy skill directories to the app's files directory
3. **Bundled with the app**: Include skills in `resources/rawfile/.opencode/skills/`

## Example Skill

See the included `openharmony-dev` skill for a complete example:

```bash
entry/src/main/resources/rawfile/.opencode/skills/openharmony-dev/SKILL.md
```

## Troubleshooting

If a skill doesn't appear:

1. Check the directory name matches the `name` in frontmatter
2. Verify frontmatter syntax (YAML format)
3. Ensure the SKILL.md file is in the correct location
4. Check the app logs for parsing errors

View logs:

```bash
hdc hilog | grep SkillService
```

## Implementation Details

- **SkillService**: Manages skill discovery and loading
- **SkillTool**: Provides the `skill` tool to the AI assistant
- **Auto-discovery**: Skills are loaded when the tool is first accessed
- **Caching**: Skills are cached after initial discovery

## Future Enhancements

- Skill marketplace/repository
- Dynamic skill updates
- Skill sharing between users
- Permission-based skill access
