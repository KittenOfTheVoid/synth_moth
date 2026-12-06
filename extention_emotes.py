import aiohttp

# BetterTTV
BTTV_GLOBAL = "https://api.betterttv.net/3/cached/emotes/global"
BTTV_CHANNEL = "https://api.betterttv.net/3/cached/users/twitch/"

# 7TV (актуальный v3)
SEVENTV_GLOBAL = "https://7tv.io/v3/emote-sets/global"
SEVENTV_CHANNEL = "https://7tv.io/v3/users/twitch/"

class EmoteManager:
    def __init__(self, channel_id):
        self.emotes = {}   # code -> url
        self.channel_id = channel_id

    async def load_bttv(self):
        async with aiohttp.ClientSession() as session:
            # Global
            async with session.get(BTTV_GLOBAL) as r:
                for e in await r.json():
                    self.emotes[e["code"]] = f"https://cdn.betterttv.net/emote/{e['id']}/2x"

            if self.channel_id:
                async with session.get(BTTV_CHANNEL + self.channel_id) as r:
                    data = await r.json()
                    for e in data.get("channelEmotes", []) + data.get("sharedEmotes", []):
                        self.emotes[e["code"]] = f"https://cdn.betterttv.net/emote/{e['id']}/2x"

    async def load_7tv(self):
        async with aiohttp.ClientSession() as session:
            # Global
            async with session.get(SEVENTV_GLOBAL) as r:
                data = await r.json()
                for e in data.get("emotes", []):
                    self.emotes[e["name"]] = f"https://cdn.7tv.app/emote/{e["id"]}/2x.webp"

            if self.channel_id:
                async with session.get(SEVENTV_CHANNEL + self.channel_id) as r:
                    data = await r.json()
                    emote_set = data.get("emote_set") or {}
                    for e in emote_set.get("emotes", []):
                        self.emotes[e["name"]] = f"https://cdn.7tv.app/emote/{e["id"]}/2x.webp"

    def get_emotes(self):
        return self.emotes