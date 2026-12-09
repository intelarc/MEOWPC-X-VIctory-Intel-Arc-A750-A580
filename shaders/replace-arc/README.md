# replace-arc

Upstream larpcity's Arc-line sources (`release/arc-v1.3.1` @ 1c20dc238) of the replacement
shaders whose committed-hit reads it guards (`LARP_COMMITTED_GUARD`). `apps/larp/build.rs`
builds the Arc B-series copies (`battlemage/`) of these programs from here, with the guard
defined; every other program's B-series copy is built from `shaders/replace` at 32 lanes.

Byte for byte upstream's files, except:

- `559d9f0184e15fe3.compute.hlsl` (TraceShadowRays_Checkerboard): the four
  `GroupMemoryBarrier()` of our copy in `shaders/replace` (A580 port, 09be426ad) are added at
  the same places. Without them the B580 ran the program without the fences the A750 has.

With the guard left out, every file here preprocesses to the same code as its namesake in
`shaders/replace` at `LARP_HOST_WAVE=32`.
