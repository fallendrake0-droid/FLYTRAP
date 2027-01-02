# FLYTRAP neural autonomy

FLYTRAP is a deterministic game simulation with a deliberately noisy neural-inspired control channel. It is not a biological brain emulator.

## Control pipeline
1. Objective selection: the operator chooses EXPLORE, FOOD, EXIT or EVADE.
2. Autonomous brain: chooses a target and computes a navigation vector.
3. Population encoder: represents movement as directional population activity.
4. Scanner: samples at 20 Hz, adds bounded noise and latency, and drops stale packets.
5. Decoder: exponentially smooths population activity and reconstructs a motor vector.
6. Motor controller: converts decoded activity into movement velocity.

## Simulation boundaries
- The scanner queue is capped at 12 packets.
- Packets older than 800 ms are discarded.
- Scanner sampling is fixed at 50 ms (20 Hz), independent of the physics tick.
- Signal noise is bounded and configurable.
- Neural telemetry describes this simulated control pipeline; it is not measured biological neural data.

## Mobile performance
The project uses Godot 4 GDScript and the Compatibility renderer. Maze dimensions and actor counts are intentionally small for entry-level Android hardware. Avoid per-frame allocations in future sensory and telemetry extensions.
