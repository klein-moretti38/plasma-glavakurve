#!/usr/bin/env python3
import asyncio
import json
import os
import signal
import tempfile
from websockets.asyncio.server import broadcast, serve

HOST = "127.0.0.1"
PORT = 18432
CFG_PATH = os.path.join(tempfile.gettempdir(), f"glavakurve-cava-{os.getuid()}.conf")

CLIENTS = set()
CURRENT_CFG = {
    "bars": 40,
    "fps": 45,
    "sensitivity": 100,
    "monstercat": 1,
    "noise_reduction": 77,
}

cava_proc = None
reader_task = None
stop_timer = None


def write_cava_config(cfg: dict) -> None:
    content = f"""[general]
framerate = {cfg['fps']}
bars = {cfg['bars']}
autosens = 1
sensitivity = {cfg['sensitivity']}
lower_cutoff_freq = 50
higher_cutoff_freq = 10000
sleep_timer = 1

[input]
method = pipewire
source = auto

[output]
method = raw
raw_target = /dev/stdout
data_format = ascii
ascii_max_range = 1000
bar_delimiter = 59
frame_delimiter = 10

[smoothing]
monstercat = {cfg['monstercat']}
waves = 0
noise_reduction = {cfg['noise_reduction']}
"""
    with open(CFG_PATH, "w", encoding="utf-8") as f:
        f.write(content)


async def stop_cava() -> None:
    global cava_proc, reader_task
    if reader_task and not reader_task.done():
        reader_task.cancel()
        try:
            await reader_task
        except asyncio.CancelledError:
            pass
    reader_task = None

    if cava_proc and cava_proc.returncode is None:
        cava_proc.terminate()
        try:
            await asyncio.wait_for(cava_proc.wait(), timeout=2.0)
        except asyncio.TimeoutError:
            cava_proc.kill()
            await cava_proc.wait()
    cava_proc = None


async def read_cava_loop(proc: asyncio.subprocess.Process) -> None:
    assert proc.stdout is not None
    while True:
        raw = await proc.stdout.readline()
        if not raw:
            break
        frame = raw.decode("ascii", errors="ignore").strip().rstrip(";")
        if frame and CLIENTS:
            broadcast(CLIENTS, frame)


async def start_cava() -> None:
    global cava_proc, reader_task, stop_timer
    if stop_timer and not stop_timer.done():
        stop_timer.cancel()
        stop_timer = None

    await stop_cava()
    write_cava_config(CURRENT_CFG)
    cava_proc = await asyncio.create_subprocess_exec(
        "cava", "-p", CFG_PATH,
        stdout=asyncio.subprocess.PIPE,
        stderr=asyncio.subprocess.DEVNULL,
    )
    reader_task = asyncio.create_task(read_cava_loop(cava_proc))


async def delayed_stop() -> None:
    await asyncio.sleep(2.0)
    if not CLIENTS:
        await stop_cava()


async def handler(websocket) -> None:
    global stop_timer
    CLIENTS.add(websocket)
    if stop_timer and not stop_timer.done():
        stop_timer.cancel()
        stop_timer = None

    if cava_proc is None or cava_proc.returncode is not None:
        await start_cava()

    try:
        async for message in websocket:
            try:
                data = json.loads(message)
            except json.JSONDecodeError:
                continue

            new_cfg = dict(CURRENT_CFG)
            if "bars" in data:
                new_cfg["bars"] = max(8, min(128, int(data["bars"])))
            if "fps" in data:
                new_cfg["fps"] = max(15, min(60, int(data["fps"])))
            if "sensitivity" in data:
                new_cfg["sensitivity"] = max(10, min(500, int(data["sensitivity"])))
            if "monstercat" in data:
                new_cfg["monstercat"] = 1 if bool(data["monstercat"]) else 0

            if new_cfg != CURRENT_CFG:
                CURRENT_CFG.update(new_cfg)
                await start_cava()
    finally:
        CLIENTS.discard(websocket)
        if not CLIENTS:
            stop_timer = asyncio.create_task(delayed_stop())


async def main() -> None:
    stop_event = asyncio.Event()
    loop = asyncio.get_running_loop()
    for sig in (signal.SIGINT, signal.SIGTERM):
        loop.add_signal_handler(sig, stop_event.set)

    try:
        async with serve(handler, HOST, PORT):
            await stop_event.wait()
    finally:
        await stop_cava()
        if os.path.exists(CFG_PATH):
            os.remove(CFG_PATH)


if __name__ == "__main__":
    asyncio.run(main())
