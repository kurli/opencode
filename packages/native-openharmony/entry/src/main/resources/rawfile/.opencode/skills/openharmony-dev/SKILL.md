---
name: openharmony-dev
description: Development workflow for OpenHarmony applications using ArkTS
license: MIT
compatibility: openharmony
---

## What I do

- Guide OpenHarmony application development
- Help with ArkTS syntax and best practices
- Assist with UI component implementation
- Support debugging and testing workflows

## When to use me

Use this skill when you are:

- Building OpenHarmony applications
- Implementing UI components with ArkTS
- Setting up project structure
- Debugging OpenHarmony-specific issues

## Common Tasks

### Creating a New Page

```typescript
@Entry
@Component
struct MyPage {
  build() {
    Column() {
      Text('Hello OpenHarmony')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
    }
  }
}
```

### Using State Management

```typescript
@Entry
@Component
struct CounterPage {
  @State count: number = 0

  build() {
    Column() {
      Text(`Count: ${this.count}`)
      Button('Increment')
        .onClick(() => {
          this.count++
        })
    }
  }
}
```

## Best Practices

1. Use `@State` decorator for reactive state
2. Follow naming conventions for components
3. Implement proper lifecycle methods
4. Test on real devices when possible
