# Live beautify (current)

Beautify uses **LiveKit camera + client overlay** on every viewer (host and audience).  
This keeps the camera running and avoids black/white screens from Banuba camera handoff.

Banuba SDK code remains in the repo for a future **publish-path** integration (Agora-like quality in the encoded stream).

## Testing

1. Go live as host.
2. Open **Beautify** → try **Glow**, **Smooth**, **Slim**, **Studio**.
3. Camera should stay on; each preset should look clearly different.
4. Viewers receive the same preset via `live_video_filter` socket.

## Logs

`Beautify: overlay preset=beautyGlow intensity=0.92`  
`🎨 live_video_filter emit ...`
