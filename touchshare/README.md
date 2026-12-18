# Fairways two-player stroke play

The game embeds the studio's existing Touch Share v2 room, frame codec, acknowledgements, retry, WebSocket and HTTP mailbox from Touch Chess commit `9f7156d62ba4f9a7e291fb32bc5ad5cdd3ee88d6`. Only the configuration helper was adapted to avoid Chess's settings dependency. No relay deployment is necessary.

Fairways uses game ID `touch-fairways` with course protocol version 3 for the Cedar Run tee-corridor update. Match endpoints must both use the same course version, so earlier builds cannot join these rounds. A full invitation `touchfairways://j/touch-fairways/CODE/KEY` includes a private, freshly generated 16-byte key. The endpoints derive the match key locally with the room ID; neither the invite link nor link secret is sent to the relay. Invitations do not contain selfie, name, or other profile data. Treat a link or QR as a private invite: whoever receives it can take the single guest seat. Some messaging apps will not auto-link arbitrary schemes; use the QR or copy and paste the full link in Online. Camera, screenshot scanning, and sharing the same QR PNG and link require the FairwaysMedia Android bridge; desktop supports the same direct/pasted-link protocol without Android media UI.

Each player has an independent ball on the same hole, alternating strokes until one holes and then letting the other play out. Both advance together, and two-player rounds do not qualify for the solo initials board. Terminating the process drops the in-memory match; temporary network loss does not. Play Again after an online round returns to a fresh solo round. To rematch online, start another invitation.

The wire body is 14 bytes before the encrypted Touch Share envelope:

| Bytes | Field |
| --- | --- |
| 0–1 | Global settled-shot serial, little endian |
| 2 | Zero-based hole ID (0–8) |
| 3 | Penalty, completed, next turn, pickup bit flags |
| 4–7 | Final x, y in signed 1/32-yard units |
| 8 | Shooter's stroke count |
| 9 | Course protocol version |
| 10–13 | Weather mode, turf wetness, quantized wind x/y |

Match weather derives from a shared seed and the hole/shot number. No one sends per-frame flight, inputs, or image data. A received shot must match the active hole, sequence, turn, stroke increment, and conditions; a repeated packet is harmless. An acknowledged result leaves the outbox, and the quantized position is the shooter's next lie. Scores are not a server-authoritative anti-cheat system.

Run `godot --headless --path . -s tests/touch_share_round.gd` for live two-peer WSS/mid-round disconnect, or pass `-- http://127.0.0.1:PORT` to use the repository's local Chess relay HTTP test server. The test reports actual sealed payload bytes separately from the 14-byte game payload; neither includes IP/network overhead.

For a fully offline encrypted two-peer match, with disconnect/retry and all nine holes, run `godot --headless --path . -s tests/touch_share_local.gd`. This uses in-memory transport pairs, not the live relay.
