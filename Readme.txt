# BPSK Pulse Shaping & Matched Filter with SRRC (BER + Eye Diagrams) — MATLAB

This project simulates a **baseband BPSK communication system** that uses:
- **Square-Root Raised Cosine (SRRC)** pulse shaping at the transmitter,
- a **matched SRRC filter** at the receiver,
- **AWGN** channel noise,
- **BER simulation vs theoretical BER**, and
- **eye diagram visualization** at the matched filter output for different roll-off factors.

---

## Files Included
- `main_matched_srrc.m`  
  Main script: generates bits, shapes pulses with SRRC, adds noise, applies matched filter, samples, detects bits, plots BER and eye diagrams.

- `srrcFunction.m`  
  Generates the SRRC pulse (handles special cases and normalizes energy).

- `plotEyeDiagram.m`  
  Plots an eye diagram from the received/matched-filtered signal.

- `raisedCosineFunction.m`  
  Raised cosine pulse (utility function, optional/for comparison).

- `sincFunction.m`  
  Sinc pulse (utility function, optional/for comparison).

- `rectFunction.m`  
  Rectangular pulse (utility function, optional/for comparison).

---

## What the Simulation Does (Pipeline)
1. Generate random bits `d[k]`
2. NRZ mapping: `a[k] = 2d[k] - 1`  (BPSK symbols)
3. Upsampling by factor `L`
4. SRRC pulse shaping using `srrcFunction(L, Nsym, beta)`
5. Add AWGN based on `Eb/N0` and oversampling factor
6. Apply matched filter (same SRRC pulse)
7. Sample at correct instants after compensating total filter delay
8. Hard decision detection and BER calculation
9. Plot:
   - signal before/after SRRC
   - signal before/after matched filter (example at Eb/N0 = 10 dB)
   - theoretical vs simulated BER curve
   - eye diagram at matched filter output (Eb/N0 = 30 dB)
   - eye diagrams for multiple roll-off values

---

## How to Run
1. Open MATLAB and set the project folder as the **Current Folder**.
2. Run:
   - `main_matched_srrc.m`

That’s it — the script produces all figures automatically.

---

## Key Parameters (in `main_matched_srrc.m`)
- `L = 4`  
  Upsampling factor (samples per symbol)

- `beta = 0.3`  
  SRRC roll-off factor

- `Nsym = 8`  
  Filter span in symbols (controls SRRC length)

- `Nbits = 1e5`  
  Number of bits for BER simulation

- `EbN0dB_vec = 0:20`  
  Range of Eb/N0 values for BER curve

- `EbN0dB_eye = 30`  
  Eb/N0 for eye diagram plotting

You can modify these values to see how BER and the eye opening change.

---

## Expected Outputs
Running the main file will generate figures for:
- **Upsampled NRZ sequence** (before pulse shaping)
- **SRRC-shaped waveform**
- **Received signal before and after matched filtering** (example Eb/N0)
- **Simulated BER vs theoretical BER** (BPSK in AWGN)
- **Eye diagram** at matched filter output:
  - for a fixed beta (e.g., 0.3)
  - for multiple betas (0.3, 0.5, 0.8, 1.0)

---

## Notes / Implementation Details
- The SRRC filter delay is computed as:
  - `delay_one = (length(p)-1)/2`
  - `totaldelay = 2*delay_one`  (Tx + Rx filters)
- Sampling is performed after compensating for `totaldelay`.
- The matched filter output is scaled by `1/L` to normalize amplitude before detection.

---

## Troubleshooting
- **Undefined function errors**: make sure all `.m` files are in the same folder.
- **No plots**: confirm MATLAB is not running in a non-graphics mode.
- **Different BER results**: randomness is expected; `rng(1)` is used for repeatability.

---

## Author / Academic Use
This project is intended for learning and demonstrating:
- SRRC pulse shaping,
- matched filtering,
- symbol sampling after ISI-mitigating filters,
- BER validation (theory vs simulation),
- eye diagram interpretation.
