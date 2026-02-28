import { createSignal, onMount } from "solid-js"
import { usePlatform } from "../context/platform"
import { generateId } from "../utils/helpers"

export const DemoComponent = () => {
  const platform = usePlatform()
  const [command, setCommand] = createSignal("ls -la")
  const [output, setOutput] = createSignal("")
  const [isExecuting, setIsExecuting] = createSignal(false)
  const [notificationSent, setNotificationSent] = createSignal(false)

  const executeCommand = async () => {
    setIsExecuting(true)
    try {
      const result = await platform.executeCommand(command())
      setOutput(result)
    } catch (error) {
      setOutput(`Error: ${error instanceof Error ? error.message : "Unknown error"}`)
    } finally {
      setIsExecuting(false)
    }
  }

  const sendNotification = async () => {
    try {
      await platform.notify("OpenCode Demo", "Notification from OpenHarmony web app", undefined)
      setNotificationSent(true)
      setTimeout(() => setNotificationSent(false), 3000)
    } catch (error) {
      console.error("Notification failed:", error)
    }
  }

  const testClipboard = async () => {
    try {
      await platform.writeClipboard("Hello from OpenCode OpenHarmony!")
      const content = await platform.readClipboard()
      setOutput(`Clipboard test successful. Content: ${content}`)
    } catch (error) {
      setOutput(`Clipboard test failed: ${error instanceof Error ? error.message : "Unknown error"}`)
    }
  }

  const testStorage = async () => {
    try {
      const key = `test_${generateId()}`
      const value = "Test value from OpenHarmony"
      await platform.setStorageItem(key, value)
      const retrieved = await platform.getStorageItem(key)
      setOutput(`Storage test successful. Written: ${value}, Retrieved: ${retrieved}`)
    } catch (error) {
      setOutput(`Storage test failed: ${error instanceof Error ? error.message : "Unknown error"}`)
    }
  }

  return (
    <div class="space-y-6">
      {/* Terminal Demo */}
      <div class="bg-gray-800 rounded-lg p-4">
        <h3 class="text-lg font-semibold mb-3">Terminal Demo</h3>
        <div class="flex gap-2 mb-3">
          <input
            type="text"
            value={command()}
            onInput={(e) => setCommand(e.currentTarget.value)}
            placeholder="Enter command..."
            class="flex-1 bg-gray-700 rounded px-3 py-2 text-sm text-white placeholder-gray-400 border border-gray-600 focus:border-blue-500 focus:outline-none"
          />
          <button
            onClick={executeCommand}
            disabled={isExecuting()}
            class="px-4 py-2 bg-blue-600 hover:bg-blue-700 disabled:bg-gray-600 rounded text-sm font-medium disabled:cursor-not-allowed"
          >
            {isExecuting() ? "Running..." : "Execute"}
          </button>
        </div>
        {output() && <pre class="bg-gray-900 rounded p-3 text-sm font-mono overflow-x-auto">{output()}</pre>}
      </div>

      {/* Platform Features Demo */}
      <div class="bg-gray-800 rounded-lg p-4">
        <h3 class="text-lg font-semibold mb-3">Platform Features Demo</h3>
        <div class="grid grid-cols-1 gap-3">
          <button
            onClick={sendNotification}
            class="px-4 py-3 bg-green-600 hover:bg-green-700 rounded text-sm font-medium transition-colors"
          >
            {notificationSent() ? "✓ Notification Sent" : "Send Notification"}
          </button>
          <button
            onClick={testClipboard}
            class="px-4 py-3 bg-purple-600 hover:bg-purple-700 rounded text-sm font-medium transition-colors"
          >
            Test Clipboard
          </button>
          <button
            onClick={testStorage}
            class="px-4 py-3 bg-orange-600 hover:bg-orange-700 rounded text-sm font-medium transition-colors"
          >
            Test Storage
          </button>
        </div>
      </div>

      {/* Platform Info */}
      <div class="bg-gray-800 rounded-lg p-4">
        <h3 class="text-lg font-semibold mb-3">Platform Information</h3>
        <div class="space-y-2 text-sm">
          <div class="flex justify-between">
            <span class="text-gray-400">Platform:</span>
            <span class="font-mono">{platform.platform}</span>
          </div>
          <div class="flex justify-between">
            <span class="text-gray-400">OS:</span>
            <span class="font-mono">{platform.os || "N/A"}</span>
          </div>
          <div class="flex justify-between">
            <span class="text-gray-400">Version:</span>
            <span class="font-mono">{platform.version}</span>
          </div>
          <div class="flex justify-between">
            <span class="text-gray-400">Online:</span>
            <span class="font-mono">{platform.isOnline() ? "Yes" : "No"}</span>
          </div>
        </div>
      </div>
    </div>
  )
}
