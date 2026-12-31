"""Isolated loopback test of the six-player limit and room separation."""
import asyncio
from aiohttp import WSMsgType
from aiohttp.test_utils import TestClient, TestServer
from server.ride import app


async def main():
    async with TestClient(TestServer(app)) as client:
        slots = [await client.ws_connect("/ride/test") for _ in range(6)]
        other = await client.ws_connect("/ride/other")
        state = [35,151,0,45,2,3,1,0,1,2,1,4,5,0]
        for i, peer in enumerate(slots):
            await peer.send_json(state)
            packet = await peer.receive_json(timeout=3)
            assert packet[0] == i+1 and len(packet[1]) == i+1
        print("PASS six connected")
        full = await client.ws_connect("/ride/test")
        assert (await full.receive(timeout=3)).type == WSMsgType.CLOSE
        print("PASS room full")
        await other.send_json(state)
        assert len((await other.receive_json(timeout=3))[1]) == 1
        print("PASS separate room")
        await asyncio.sleep(.15)
        state[3] = 0
        await slots[0].send_json(state)
        assert (await slots[0].receive_json(timeout=3))[3]["1"]>0
        print("PASS timed landing")
        for peer in slots + [other]:
            await peer.close()


if __name__ == "__main__":
    asyncio.run(main())
