---
type: grilling
status: closed
blocked-by: 0003
---

# 0004 — Reward economy: stickers + character companion

## Question

How do stickers/stars and the character companion combine into one loop? Decide: what a child earns per completed exercise, where rewards live (sticker album screen?), what the character does (reacts per success, grows/unlocks with progress, appears during exercises?), and how the economy scales across age bands (a 2yo should be flooded with rewards; a 4yo should earn them). Blocked by the difficulty ladder, since what you reward depends on what an exercise is. Skills: grilling + domain-modeling.

## Resolution

One loop: complete a letter → hear its klank; complete a word → **+1 sticker**, praise phrase (Dutch TTS), and the companion 🐻 bounces and says "Ik ben trots op je!". Stickers live in the sticker album screen (`StickerAlbumView`), which also lists learned words. Scaling: age 2–3 gets praise per letter (lenient mode makes every letter succeed → flooded with rewards); age 4+ earns per word. Sticker pool: ⭐🐶🌈🍎🚗🐝🌸🦋⚽🎈.
