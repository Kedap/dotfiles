// Indicador de estado en tmux + sonido + notificación para pi.
// Usa el mismo script que Claude Code y Codex: ~/.local/bin/tmux-agent
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { spawn } from "node:child_process";
import { homedir } from "node:os";
import { join } from "node:path";

const script = join(homedir(), ".local/bin/tmux-agent");

function report(state: "working" | "blocked" | "done" | "clear") {
  if (!process.env.TMUX_PANE) return;
  try {
    const child = spawn(script, [state, "pi"], { stdio: "ignore", detached: true });
    child.on("error", () => {});
    child.unref();
  } catch {
    // sin tmux-agent: no hacer nada
  }
}

export default function (pi: ExtensionAPI) {
  pi.on("agent_start", () => report("working"));
  // agent_settled: pi ya no va a continuar solo (sin reintentos ni cola)
  pi.on("agent_settled", () => report("done"));
  pi.on("session_shutdown", () => report("clear"));
}
