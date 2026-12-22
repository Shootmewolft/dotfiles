#!/usr/bin/env python3
import json
import os
import re
import signal
import subprocess
import sys
import time
from pathlib import Path

COMMAND_LIST = "list"
COMMAND_STOP = "stop"
RUNTIME_PATTERN = re.compile(r"^(node|bun|deno|php|ruby|java|dotnet|python[\d.]*|uvicorn|gunicorn|air)$")
GO_BUILD_MARKER = "/go-build"
FRAMEWORKS = {
    "next": "Next.js",
    "astro": "Astro",
    "vite": "Vite",
    "nuxt": "Nuxt",
    "nest": "NestJS",
    "remix": "Remix",
    "storybook": "Storybook",
    "expo": "Expo",
    "uvicorn": "Uvicorn",
    "django": "Django",
    "artisan": "Laravel",
}
PROCESS_PATTERN = re.compile(r"pid=(\d+)")
CLOCK_TICKS = os.sysconf("SC_CLK_TCK")
MEMORY_PATTERN = re.compile(r"^Vm(?:RSS|Swap):\s+(\d+) kB$", re.MULTILINE)


def find_project_root(directory):
    home = Path.home()
    for candidate in (directory, *directory.parents):
        if candidate == home:
            return None
        if (candidate / ".git").exists():
            return candidate
    return None


def is_dev_process(executable, root):
    if RUNTIME_PATTERN.match(executable.name) or GO_BUILD_MARKER in str(executable):
        return True
    return executable.is_relative_to(root)


def framework_name(command_line, executable):
    words = re.split(r"[^a-z]+", command_line.lower())
    return next((label for key, label in FRAMEWORKS.items() if key in words), executable.name)


def uptime_seconds(process):
    stat_fields = (process / "stat").read_text().rpartition(")")[2].split()
    started = int(stat_fields[19]) / CLOCK_TICKS
    return int(time.clock_gettime(time.CLOCK_BOOTTIME) - started)


def describe(pid, port):
    process = Path("/proc") / str(pid)
    try:
        directory = Path(os.readlink(process / "cwd"))
        executable = Path(os.readlink(process / "exe").removesuffix(" (deleted)"))
        root = find_project_root(directory)
        if root is None or not is_dev_process(executable, root):
            return None
        command_line = (process / "cmdline").read_bytes().replace(b"\0", b" ").decode(errors="replace")
        memory_kb = sum(map(int, MEMORY_PATTERN.findall((process / "status").read_text())))
        return {
            "pid": pid,
            "port": port,
            "project": root.name,
            "package": directory.name if directory != root else "",
            "framework": framework_name(command_line, executable),
            "memoryMb": round(memory_kb / 1024),
            "uptimeMinutes": uptime_seconds(process) // 60,
        }
    except (OSError, ValueError, IndexError):
        return None


def list_servers():
    output = subprocess.run(["ss", "-ltnpH"], capture_output=True, text=True, check=True).stdout
    listeners = {
        (int(pid), int(line.split()[3].rpartition(":")[2]))
        for line in output.splitlines()
        for pid in PROCESS_PATTERN.findall(line)
    }
    servers = [describe(pid, port) for pid, port in listeners]
    return sorted(filter(None, servers), key=lambda server: server["port"])


def stop_server(pid, port):
    if any(server["pid"] == pid and server["port"] == port for server in list_servers()):
        os.kill(pid, signal.SIGTERM)


if __name__ == "__main__":
    match sys.argv[1:]:
        case [command] if command == COMMAND_LIST:
            print(json.dumps(list_servers(), separators=(",", ":"), ensure_ascii=False), end="")
        case [command, pid, port] if command == COMMAND_STOP:
            stop_server(int(pid), int(port))
        case _:
            sys.exit(f"usage: dev_servers.py {COMMAND_LIST} | {COMMAND_STOP} PID PORT")
