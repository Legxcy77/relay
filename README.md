# Relay

Editorial dark AI command center & personal workspace for mobile (**Flutter + n8n + Ollama**).

## Features

- **Command Chat (`คำสั่ง`):** Channel-organized workspace (`#general`, `#midnight-chef`, `#ideas`, `#links`) with instant slash commands (`/task`, `/note`, `/notes`) and 1-tap conversion from any message into a tracked task.
- **Tasks & Notes (`งาน & โน้ต`):** Local-first Hive persistence with 0ms status cycling (`Todo → In Progress → Done`).
- **Command Sheet (`⌘K`):** Quick-jump channel switcher and n8n shortcuts.
- **n8n + Ollama Bridge (`เชื่อมต่อ`):** Connects over USB (`adb reverse`), local Wi-Fi, or Tailscale to self-hosted n8n workflows backed by local Ollama models (`gemma3:4b`, `qwen2.5:7b`, `qwen3:14b`), including URL summarization.

## Getting Started

1. Import `n8n/command_hub_workflow.json` into your self-hosted n8n instance and publish it.
2. Run the Flutter app:
   ```bash
   flutter pub get
   flutter test
   flutter run --profile
   ```
3. Open the **เชื่อมต่อ** tab to point to your n8n webhook (`http://127.0.0.1:5678/webhook/command-chat` over USB `adb reverse`, or your Tailscale IP).
