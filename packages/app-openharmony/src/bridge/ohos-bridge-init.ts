/**
 * OpenHarmony Bridge Initialization
 *
 * This file initializes the communication bridge between the web app
 * and the OpenHarmony native layer. It should be imported before any
 * other components that use the bridge.
 */

import { OHOSBridge } from "./ohos-bridge"

// Initialize bridge
console.log("OpenHarmony Bridge initialized")

// Make bridge available globally for debugging
// @ts-expect-error - Global debugging property
window.OHOSBridgeInstance = OHOSBridge

// Log bridge availability
// @ts-expect-error - OHOS specific API
if (window.OHOSBridge && window.OHOSBridge.postMessage) {
  console.log("Native OpenHarmony Bridge detected")
} else {
  console.log("Running in development mode (mock bridge)")
}
