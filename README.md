```
# IoT RPL Blackhole Attack & Security Analysis

A comprehensive simulation and security analysis of dynamic Blackhole attacks in Low-Power and Lossy Networks (LLNs) using **Contiki-NG**, **Cooja**, and **IPv6/6LoWPAN** stack.

---

## System Architecture & Attack Flow

The project demonstrates a multi-stage attack lifecycle on an IoT mesh network, bridging the virtual simulation with the host macOS environment:



```
[ Mac Terminal ] <---- (tun0 Tunnel) ----> [ Border Router (Node 8) ]
      |                                           |
      | Ping6 / HTTP Request                      | RPL DODAG Root
      v                                           v
[ Host Browser ] <---------------------- [ 6LoWPAN IoT Mesh ]
   (Visualizer)                                /      \
                                              /        \
                                       [Node 2] <---> [Node 1] <---> [Client nodes]
                                          ^
                                          | (Serial Port Injection)
                                          |
                                   [ JavaScript Script ]
                                (Runtime Code Injection)
```

**Attack Mechanism:** The system utilizes a **Serial Port Injection** technique. At the 3rd minute of simulation, a JavaScript-based script injects a `HACK` command into **Node 2**. This triggers a runtime transition where Node 2 begins broadcasting a "Fake Rank" (the best path to the root), successfully intercepting and dropping network traffic (Blackhole).

---

## Deployment & Execution

**1. Clone & Setup:**
```bash
git clone <repo_url> && cd IoT-RPL-Blackhole-Attack
```

**2. Tooling Requirements (M1/M2 Mac Optimized):**
* **Contiki-NG:** IoT Operating System.
* **Cooja Simulator:** Java-based network simulator.
* **Tunslip6:** Bridge tool for IPv6 tunneling.

**3. Building the Bridge (Border Router Connection):**
```bash
# Navigate to serial-io tools
cd contiki-ng/tools/serial-io
make tunslip6

# Establish the IPv6 tunnel (Use your Mac password)
sudo ./tunslip6 -a 127.0.0.1 -p 60001 fd00::1/64
```

**4. Running the Simulation:**
* Open `demo_blackhole.csc` in Cooja.
* Start Node 8 (Border Router) Serial IP Server on port `60001`.
* Press **Start** and observe the "Serial Injection" at 03:00.

---

## Verification & Analysis (Live Demo Guide)

### 1. External Connectivity (The Border Router Test)
Verify if the virtual IoT network is reachable from your physical Mac:
```bash
# Ping the Border Router from Mac Terminal
ping6 fd00::208:8:8:8
```
**Web Visualizer:** Open `http://[fd00::208:8:8:8]/` in your browser to see the live Neighbor Table and Routing Links.

### 2. Malicious Behavior Detection
Monitor the **Mote Output** to witness the attack transition:
* **Pre-Attack:** Nodes send normal `hello` requests to the Server.
* **Injection (03:00):** `>>> SERIAL INJECTION SUCCESS: NODE 2 IS NOW MALICIOUS! <<<`
* **Post-Attack:** Node 2 broadcasts `WARNING: Fake Rank started`, causing neighbor nodes to route traffic through the blackhole.

### 3. Log Level Management (Resource Optimization)
The project implements a custom logging framework to simulate IoT memory constraints. Change the `#define LOG_LEVEL` in `malicious.c` to test:
* `LOG_LEVEL_DBG`: Full verbosity for researchers.
* `LOG_LEVEL_NONE`: Silent mode for production (saves Flash/RAM).

---

## Project Components

| Component | Language | Description |
|-----------|----------|-------------|
| `malicious.c` | C | The core logic with dynamic attack states. |
| `demo_blackhole.csc` | XML | Cooja simulation topology and radio settings. |
| `tunslip6` | C | Bridge tool for Mac-to-IoT communication. |
| `Makefile` | Make | Compilation rules for the Contiki-NG stack. |
| `simulation_script.js` | JS | Logic for timed command injection. |

---

```