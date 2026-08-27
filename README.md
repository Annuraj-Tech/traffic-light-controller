# Traffic Light Controller — Verilog FSM

A Moore finite state machine that controls traffic lights at a single 4-way intersection with a main road and a side road. The side road only gets a green light when a vehicle sensor (`side_req`) triggers a request, mimicking a real demand-actuated signal.

## Design Overview

The controller cycles through four states:

1. **Main Green** — main road flows, side road held at red.
2. **Main Yellow** — triggered once the minimum green time has elapsed *and* the side road has a pending request.
3. **Side Green** — side road flows, main road held at red.
4. **Side Yellow** — transition back to main green.

If there is no `side_req`, the main road stays green indefinitely, modeling a real actuated signal that doesn't waste time switching for an empty road.

### State Diagram

```
        side_req & timer done
 ┌─────────────────────────────┐
 │                              ▼
MAIN_GREEN ──timer──► MAIN_YELLOW ──timer──► SIDE_GREEN ──timer──► SIDE_YELLOW
 ▲                                                                       │
 └───────────────────────────────timer──────────────────────────────────┘
```

## Module Interface

| Signal | Direction | Width | Description |
|--------|-----------|-------|--------------|
| `clk` | input | 1 | System clock |
| `rst_n` | input | 1 | Active-low synchronous reset |
| `side_req` | input | 1 | Side road vehicle/pedestrian sensor |
| `main_light` | output | 3 | One-hot: `100`=Red, `010`=Yellow, `001`=Green |
| `side_light` | output | 3 | One-hot: `100`=Red, `010`=Yellow, `001`=Green |

## Timing Parameters

`GREEN_TIME` and `YELLOW_TIME` are set small (8 and 3 clock cycles) for fast simulation. For real FPGA deployment, scale these using your board's clock frequency.

## Repository Structure

```
traffic-light-controller/
├── traffic_light_controller.v
├── traffic_light_controller_tb.v
└── README.md
```

## Simulation

```bash
iverilog -o tlc_sim traffic_light_controller.v traffic_light_controller_tb.v
vvp tlc_sim
gtkwave traffic_light.vcd
```

The testbench asserts `side_req` after a delay and monitors state transitions on every clock edge, confirming the FSM only switches to the side road once both the timer and request condition are satisfied.

## Possible Extensions

- Add a pedestrian crossing state with a dedicated walk signal.
- Support a 4-way intersection with independent N-S / E-W phases.
- Replace the fixed timer with an adaptive one based on live traffic density.

## Author

**Annuraj**
