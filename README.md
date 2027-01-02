# FLYTRAP

**A mobile-first autonomous fruit-fly maze game built with Godot 4 and GDScript.**

You are the laboratory operator. You do not steer the fly directly: you issue a high-level objective and its simulated neural control system handles navigation.

## Run it

1. Install the Godot 4 Android Editor from the official Godot download page.
2. Download this repository as a ZIP or clone it with a Git client.
3. Import the folder containing project.godot into Godot.
4. Open the project and run the main scene.

Use the **Compatibility** renderer. The project uses GDScript only and does not require C# or external assets.

## Operator commands

| Command | Behaviour |
|---|---|
| EXPLORE | Search unexplored maze cells |
| SEEK FOOD | Navigate to the nearest remaining food sample |
| REACH EXIT | Find a path to the exit |
| EVADE | Move away from the nearest hostile |
| STING | Chase and attack a nearby hostile |

## Current systems

- Procedurally generated connected maze with A* pathfinding.
- Autonomous fruit fly with health and energy.
- Simulated neural population encoding, 20 Hz scanner, noise, latency, bounded packet queue and motor decoding.
- Patrolling hostiles that pursue the fly when it approaches.
- Pulsing laser, electric and steam hazards.
- Food samples restore health and energy.
- Touch-friendly operator controls, telemetry and restart after specimen loss.
- Headless neural pipeline and maze smoke tests in GitHub Actions.

## Neural simulation disclaimer

The neural scanner and populations are game simulations inspired by neural coding concepts. They are not a biological connectome, real neural recordings or a medically validated brain-computer interface.

## Device target

Designed for lightweight 2D rendering on Android phones such as the Samsung Galaxy A06. The project uses Godot 4's Compatibility renderer and avoids heavy 3D effects.

See [docs/NEURAL_ARCHITECTURE.md](docs/NEURAL_ARCHITECTURE.md) for the control pipeline.
