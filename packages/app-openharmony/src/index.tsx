import { render } from "solid-js/web"
import { App } from "./app"
import "./bridge/ohos-bridge"

const root = document.getElementById("root")

if (root) {
  render(() => <App />, root)
} else {
  console.error("Root element not found")
}
