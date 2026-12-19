#!/usr/bin/env python3
"""Minimal Herdr plugin: brand icons, clean model names, and effort levels."""

import json
import os
import re
import subprocess
import sys
from pathlib import Path

SOURCE_ID = "herdr-agent-badges"
STATE_DIR = Path(
    os.environ.get(
        "HERDR_PLUGIN_STATE_DIR",
        Path.home() / ".local" / "state" / "herdr" / "plugins" / SOURCE_ID,
    )
)
OBS_FILE = STATE_DIR / "observations.json"

# Brand glyphs from HerdrAgentIconsMax (PUA U+E1A0..U+E1B6)
BRAND_ICONS = {
    "claude": "\ue1a0",
    "codex": "\ue1a1",
    "opencode": "\ue1a2",
    "omp": "\ue1a3",
    "kilo": "\ue1a7",
    "pi": "\ue1a9",
    "cursor": "\ue1ab",
    "grok": "\ue1b1",
    "agy": "\ue1b2",
    "devin": "\ue1b5",
    "muse": "\u25c8",
    # Other AI agents (Nerd Font)
    "gemini": "\U000f06a9",
    "kimi": "\U000f06a9",
    "hermes": "\U000f06a9",
    "copilot": "\uf4b8",
    "aider": "\U000f06a9",
    "qwen": "\U000f06a9",
}

# Nerd Font v3 icons for common dev commands and runtimes
COMMAND_ICONS = {
    # JS / TS runtimes & package managers
    "bun": "\ue76f",
    "bunx": "\ue76f",
    "node": "\ue718",
    "nodejs": "\ue718",
    "npm": "\ue71e",
    "npx": "\ue71e",
    "pnpm": "\ue718",
    "pnpx": "\ue718",
    "yarn": "\ue6a7",
    "deno": "\ue7c0",
    "tsx": "\ue628",
    "tsc": "\ue628",
    "ts-node": "\ue628",
    # Frontend / build / task runners
    "vite": "\uf0e7",
    "vitest": "\uf0e7",
    "turbo": "\uf0e7",
    "next": "\ue718",
    "nuxt": "\ue718",
    "astro": "\uf135",
    "nest": "\ue718",
    "jest": "\U000f0668",
    "playwright": "\U000f0668",
    "cypress": "\U000f0668",
    "make": "\ue673",
    "cmake": "\ue673",
    "just": "\ue673",
    # Backend & systems languages
    "python": "\ue73c",
    "python3": "\ue73c",
    "pip": "\ue73c",
    "pip3": "\ue73c",
    "uv": "\ue73c",
    "poetry": "\ue73c",
    "pytest": "\ue73c",
    "uvicorn": "\ue73c",
    "go": "\ue627",
    "air": "\ue627",
    "cargo": "\ue7a8",
    "rustc": "\ue7a8",
    "rustup": "\ue7a8",
    "java": "\ue738",
    "javac": "\ue738",
    "mvn": "\ue738",
    "gradle": "\ue738",
    "php": "\ue73d",
    "composer": "\ue73d",
    "ruby": "\ue739",
    "bundle": "\ue739",
    "rails": "\ue739",
    "dotnet": "\ue77f",
    "elixir": "\ue62d",
    "mix": "\ue62d",
    "zig": "\ue6a9",
    # Containers / Infra / Cloud
    "docker": "\uf308",
    "docker-compose": "\uf308",
    "podman": "\uf308",
    "kubectl": "\U000f10fe",
    "k9s": "\U000f10fe",
    "helm": "\U000f10fe",
    "minikube": "\U000f10fe",
    "terraform": "\U000f1062",
    "tofu": "\U000f1062",
    "aws": "\ue7ad",
    "gcloud": "\U000f02ad",
    "ssh": "\U000f08c0",
    "nginx": "\ue776",
    # Git & Editors
    "git": "\ue702",
    "lazygit": "\ue702",
    "gh": "\uf408",
    "tig": "\ue702",
    "nvim": "\ue62b",
    "vim": "\ue62b",
    "vi": "\ue62b",
    "tmux": "\uebc8",
    "zellij": "\uebc8",
    # Databases
    "psql": "\ue76e",
    "postgres": "\ue76e",
    "pg_dump": "\ue76e",
    "mysql": "\ue704",
    "mariadb": "\ue704",
    "redis-cli": "\ue76d",
    "redis-server": "\ue76d",
    "mongosh": "\ue7a4",
    "mongo": "\ue7a4",
    "sqlite": "\ue7c4",
    "sqlite3": "\ue7c4",
    "prisma": "\U000f01bc",
    "drizzle-kit": "\U000f01bc",
    # Network / utilities
    "curl": "\U000f059f",
    "wget": "\U000f059f",
    "http": "\U000f059f",
    "btop": "\uf080",
    "htop": "\uf080",
}

DEFAULT_TERMINAL_ICON = "\uf120"  # Nerd Font terminal (nf-fa-terminal)


def resolve_icon(agent: str) -> str:
    """Resolve brand icon for AI agents, or Nerd Font icon for shell commands."""
    if agent in BRAND_ICONS:
        return BRAND_ICONS[agent]
    # Parse command tokens (skip leading VAR=val assignments and sudo/env wrappers)
    parts = agent.split()
    wrappers = {"sudo", "env", "time", "watch", "nohup", "exec"}
    cmd = ""
    for part in parts:
        if "=" in part and not part.startswith("-"):
            continue
        base = os.path.basename(part).lower()
        if base in wrappers:
            continue
        cmd = base
        break
    if cmd in COMMAND_ICONS:
        return COMMAND_ICONS[cmd]
    # Also check subcommand (e.g. `npx prisma studio`, `bunx vitest`)
    if len(parts) > 1:
        sub = os.path.basename(parts[1]).lower()
        if sub in COMMAND_ICONS:
            return COMMAND_ICONS[sub]
    return DEFAULT_TERMINAL_ICON

# Control-class invisible tags for Herdr token color rules
STATUS_TAGS = {
    "done": "\u2060",     # U+2060 WORD JOINER
    "working": "\u2061",  # U+2061 FUNCTION APPLICATION
    "blocked": "\u2062",  # U+2062 INVISIBLE TIMES
}

EFFORT_RE = re.compile(
    r"\s*\((low|medium|high|max|xhigh|minimal|none)\)\s*$", re.IGNORECASE
)


def split_model_effort(raw: str | None) -> tuple[str, str]:
    """Strip any provider/ prefix and split trailing (Effort) into (model, effort)."""
    if not raw:
        return "", ""
    text = raw.strip()
    effort = ""
    m = EFFORT_RE.search(text)
    if m:
        effort = m.group(1).lower()
        text = text[: m.start()].strip()
    # Strip provider prefixes like "openrouter/qwen/qwen3-coder" or "Claude/Opus 5.5"
    if "/" in text:
        text = text.rsplit("/", 1)[-1].strip()
    return text, effort


def load_json(path: Path) -> dict:
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except Exception:
        return {}


def save_observation(key: str, model: str, effort: str) -> None:
    if not key:
        return
    STATE_DIR.mkdir(parents=True, exist_ok=True)
    data = load_json(OBS_FILE)
    data[key] = {"model": model, "effort": effort}
    tmp = OBS_FILE.with_suffix(".tmp")
    tmp.write_text(json.dumps(data), encoding="utf-8")
    tmp.replace(OBS_FILE)


def read_claude_defaults() -> tuple[str, str]:
    cfg = load_json(Path.home() / ".claude" / "settings.json")
    model = str(cfg.get("model") or "").strip()
    effort = str(cfg.get("effortLevel") or "").strip().lower()
    if not effort:
        ms = cfg.get("modelSettings")
        if isinstance(ms, dict):
            for v in ms.values():
                if isinstance(v, dict) and v.get("effortLevel"):
                    effort = str(v["effortLevel"]).strip().lower()
                    break
    return model, effort


def read_agy_defaults() -> tuple[str, str]:
    cfg = load_json(Path.home() / ".gemini" / "antigravity-cli" / "settings.json")
    return split_model_effort(cfg.get("model"))


def read_codex_defaults() -> tuple[str, str]:
    path = Path.home() / ".codex" / "config.toml"
    model, effort = "", ""
    try:
        for line in path.read_text(encoding="utf-8").splitlines():
            s = line.strip()
            if s.startswith("model ="):
                model = s.split("=", 1)[1].strip().strip('"').strip("'")
            elif s.startswith("model_reasoning_effort ="):
                effort = s.split("=", 1)[1].strip().strip('"').strip("'").lower()
    except Exception:
        pass
    return model, effort


def read_pi_defaults() -> tuple[str, str]:
    cfg = load_json(Path.home() / ".pi" / "agent" / "settings.json")
    model, _ = split_model_effort(cfg.get("defaultModel"))
    effort = str(cfg.get("defaultThinkingLevel") or "").strip().lower()
    return model, effort


def read_opencode_defaults() -> tuple[str, str]:
    cfg = load_json(Path.home() / ".config" / "opencode" / "opencode.json")
    model, effort = split_model_effort(cfg.get("model"))
    return model, effort


def handle_statusline(provider: str, chain_cmd: str | None = None) -> None:
    raw = sys.stdin.read()
    try:
        payload = json.loads(raw) if raw.strip() else {}
    except Exception:
        payload = {}

    pane_id = os.environ.get("HERDR_PANE_ID") or ""
    session_id = str(payload.get("session_id") or "").strip()

    # Extract model name across Claude and Agy statusLine payloads
    model_raw = ""
    m_obj = payload.get("model")
    if isinstance(m_obj, dict):
        model_raw = str(m_obj.get("display_name") or m_obj.get("id") or "")
    elif isinstance(m_obj, str):
        model_raw = m_obj

    model, effort = split_model_effort(model_raw)
    if not effort:
        for field in ("effort", "effort_level", "reasoning_effort", "thinking_level"):
            val = payload.get(field)
            if isinstance(val, str) and val.strip():
                effort = val.strip().lower()
                break
        if not effort and isinstance(m_obj, dict):
            for field in ("effort", "effort_level", "reasoning_effort"):
                val = m_obj.get(field)
                if isinstance(val, str) and val.strip():
                    effort = val.strip().lower()
                    break

    if session_id:
        save_observation(f"{provider}:session:{session_id}", model, effort)
    if pane_id:
        save_observation(f"{provider}:pane:{pane_id}", model, effort)

    # Trigger quick sync in background so Herdr updates right away
    try:
        subprocess.Popen(
            [sys.executable, __file__, "sync"],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
    except Exception:
        pass

    # Forward original stdin to chained statusLine command if configured
    if chain_cmd:
        try:
            proc = subprocess.run(
                chain_cmd, shell=True, input=raw, text=True, capture_output=True
            )
            if proc.stdout:
                sys.stdout.write(proc.stdout)
                sys.stdout.flush()
        except Exception:
            pass


def resolve_model_effort(pane: dict, obs: dict) -> tuple[str, str]:
    agent = (pane.get("agent") or "").lower()
    pane_id = pane.get("pane_id") or ""
    sess = pane.get("agent_session") or {}
    session_id = str(sess.get("value") or "").strip()

    model, effort = "", ""
    # 1. Live observation by session_id or pane_id
    for key in (
        f"{agent}:session:{session_id}" if session_id else "",
        f"{agent}:pane:{pane_id}" if pane_id else "",
    ):
        if key and key in obs:
            entry = obs[key]
            model = entry.get("model") or model
            effort = entry.get("effort") or effort
            if model and effort:
                return model, effort

    # 2. Agent config defaults
    defaults_map = {
        "claude": read_claude_defaults,
        "agy": read_agy_defaults,
        "codex": read_codex_defaults,
        "pi": read_pi_defaults,
        "opencode": read_opencode_defaults,
    }
    if agent in defaults_map:
        d_model, d_effort = defaults_map[agent]()
        if not model:
            model = d_model
        if not effort:
            effort = d_effort

    if not model:
        model = agent
    return model, effort


def sync_panes() -> None:
    herdr = os.environ.get("HERDR_BIN_PATH") or "herdr"
    try:
        out = subprocess.check_output([herdr, "pane", "list"], text=True)
        panes = json.loads(out).get("result", {}).get("panes", [])
    except Exception:
        return

    obs = load_json(OBS_FILE)

    for pane in panes:
        agent = (pane.get("agent") or "").lower()
        if not agent:
            continue
        pane_id = pane.get("pane_id")
        if not pane_id:
            continue

        status = (pane.get("agent_status") or "").lower()
        glyph = resolve_icon(agent)
        icon = glyph + STATUS_TAGS.get(status, "")
        model, effort = resolve_model_effort(pane, obs)

        raw_cwd = (pane.get("foreground_cwd") or pane.get("cwd") or "").rstrip("/")
        home = str(Path.home()).rstrip("/")
        if not raw_cwd:
            dir_name = ""
        elif raw_cwd == home:
            dir_name = "~"
        else:
            dir_name = os.path.basename(raw_cwd) or "/"

        existing = pane.get("tokens") or {}
        if (
            existing.get("badge_icon") == icon
            and existing.get("badge_model") == model
            and existing.get("badge_effort", "") == effort
            and existing.get("badge_dir", "") == dir_name
        ):
            continue

        cmd = [
            herdr,
            "pane",
            "report-metadata",
            pane_id,
            "--source",
            SOURCE_ID,
            "--token",
            f"badge_icon={icon}",
            "--token",
            f"badge_model={model}",
        ]
        if dir_name:
            cmd += ["--token", f"badge_dir={dir_name}"]
        else:
            cmd += ["--clear-token", "badge_dir"]
        if effort:
            cmd += ["--token", f"badge_effort={effort}"]
        else:
            cmd += ["--clear-token", "badge_effort"]

        subprocess.run(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

    sync_workspaces(herdr, panes)


def detect_workspace_icon(cwd: str) -> str:
    """Detect a Nerd Font icon from the workspace's project directory."""
    if not cwd:
        return "\uf07b"  # folder
    p = Path(cwd)
    if str(p).rstrip("/") == str(Path.home()).rstrip("/"):
        return "\uf015"  # home
    if not p.is_dir():
        return "\uf07b"

    checks = [
        (("bun.lock", "bun.lockb", "bunfig.toml"), "\ue76f"),       # Bun
        (("Cargo.toml",), "\ue7a8"),                                # Rust
        (("go.mod",), "\ue627"),                                    # Go
        (("pyproject.toml", "requirements.txt", "Pipfile"), "\ue73c"),  # Python
        (("tsconfig.json",), "\ue628"),                             # TypeScript
        (("package.json",), "\ue718"),                              # Node/JS
        (("composer.json",), "\ue73d"),                             # PHP
        (("Gemfile",), "\ue739"),                                   # Ruby
        (("pom.xml", "build.gradle", "build.gradle.kts"), "\ue738"),  # Java
        (("mix.exs",), "\ue62d"),                                   # Elixir
        (("build.zig",), "\ue6a9"),                                 # Zig
        (("Dockerfile", "docker-compose.yml", "compose.yml"), "\uf308"),  # Docker
    ]
    for filenames, glyph in checks:
        if any((p / f).exists() for f in filenames):
            return glyph
    if (p / ".git").exists():
        return "\ue702"  # git repo
    return "\uf07b"  # folder


def sync_workspaces(herdr: str, panes: list[dict]) -> None:
    try:
        out = subprocess.check_output([herdr, "workspace", "list"], text=True)
        workspaces = json.loads(out).get("result", {}).get("workspaces", [])
    except Exception:
        return

    # Map workspace_id -> first pane's cwd
    ws_cwd: dict[str, str] = {}
    for pane in panes:
        wid = pane.get("workspace_id")
        cwd = pane.get("cwd") or pane.get("foreground_cwd") or ""
        if wid and cwd and wid not in ws_cwd:
            ws_cwd[wid] = cwd

    for ws in workspaces:
        wid = ws.get("workspace_id")
        if not wid:
            continue
        status = (ws.get("agent_status") or "").lower()
        glyph = detect_workspace_icon(ws_cwd.get(wid, ""))
        icon = glyph + STATUS_TAGS.get(status, "")

        existing = ws.get("tokens") or {}
        if existing.get("space_icon") == icon:
            continue

        subprocess.run(
            [
                herdr,
                "workspace",
                "report-metadata",
                wid,
                "--source",
                SOURCE_ID,
                "--token",
                f"space_icon={icon}",
            ],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )


def main() -> None:
    cmd = sys.argv[1] if len(sys.argv) > 1 else "sync"
    if cmd == "sync":
        sync_panes()
    elif cmd in ("claude-statusline", "agy-statusline"):
        provider = cmd.split("-", 1)[0]
        chain_cmd = None
        if "--chain" in sys.argv:
            idx = sys.argv.index("--chain")
            if idx + 1 < len(sys.argv):
                chain_cmd = sys.argv[idx + 1]
        handle_statusline(provider, chain_cmd)


if __name__ == "__main__":
    main()
