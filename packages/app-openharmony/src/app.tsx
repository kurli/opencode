import { createContext, useContext, JSX, ParentComponent } from "solid-js"
import { Platform } from "./context/platform"
import { OpenHarmonyPlatform } from "./context/openharmony-platform"
import { DemoComponent } from "./components/DemoComponent"

// Platform Context
const PlatformContext = createContext<Platform>(OpenHarmonyPlatform)

export const usePlatform = () => {
  const platform = useContext(PlatformContext)
  if (!platform) {
    throw new Error("usePlatform must be used within PlatformProvider")
  }
  return platform
}

// Platform Provider
export const PlatformProvider: ParentComponent = (props) => {
  return <PlatformContext.Provider value={OpenHarmonyPlatform}>{props.children}</PlatformContext.Provider>
}

// Main App Component
export const App: ParentComponent = (props) => {
  return (
    <PlatformProvider>
      <div class="min-h-screen bg-gray-900 text-white">
        <div class="container mx-auto px-4 py-6">
          <header class="mb-6">
            <h1 class="text-2xl font-bold">OpenCode AI Assistant</h1>
            <p class="text-gray-400 text-sm">OpenHarmony Edition</p>
          </header>
          <main class="space-y-4">
            <div class="bg-gray-800 rounded-lg p-4">
              <h2 class="text-lg font-semibold mb-2">Welcome to OpenCode</h2>
              <p class="text-gray-300 text-sm">AI-powered development assistant for OpenHarmony devices</p>
            </div>
            <DemoComponent />
            {props.children}
          </main>
        </div>
      </div>
    </PlatformProvider>
  )
}
