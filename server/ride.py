"""Serve the exported game and small private riding groups."""
import asyncio
import json
import math
import os
from pathlib import Path
from aiohttp import web, WSMsgType

ROOT = Path(__file__).resolve().parents[1] / "exports/web"
rooms = {}
bounds = [(-145,145),(-145,195),(-4,4),(0,80),(0,6),(0,2),(0,6),(0,3600),(0,1)]


def valid(data):
    return (isinstance(data,list) and len(data)==len(bounds)
            and all(type(x) in (float,int) and lo<=x<=hi and math.isfinite(x)
                    for x,(lo,hi) in zip(data,bounds))
            and all(int(data[i])==data[i] for i in [4,5,6,8]))


async def ride(request):
    name = request.match_info["room"]
    ws = web.WebSocketResponse(max_msg_size=512,heartbeat=15)
    await ws.prepare(request)
    if len(rooms)>=64 and name not in rooms:
        return await reject(ws)
    group = rooms.setdefault(name,{})
    if len(group)>=6:
        return await reject(ws)
    number = next(i for i in range(1,7) if i not in group)
    group[number] = None
    last = 0
    try:
        async for msg in ws:
            now = asyncio.get_running_loop().time()
            if msg.type!=WSMsgType.TEXT or now-last<.045:
                continue
            last = now
            try:
                data = json.loads(msg.data)
            except ValueError:
                break
            if not valid(data):
                break
            group[number] = data
            await ws.send_json([number,{k:v for k,v in group.items() if v}])
    finally:
        group.pop(number)
        if not group:
            rooms.pop(name)
    return ws


async def reject(ws):
    await ws.close(code=1008,message=b"capacity")
    return ws


async def index(request):
    return web.FileResponse(ROOT/"index.html")


app = web.Application()
app.router.add_get(r"/ride/{room:[A-Za-z0-9_-]{1,24}}",ride)
app.router.add_get("/",index)
app.router.add_static("/",ROOT)
if __name__=="__main__":
    web.run_app(app,host=os.getenv("HOST","127.0.0.1"),port=int(os.getenv("PORT","8080")))
