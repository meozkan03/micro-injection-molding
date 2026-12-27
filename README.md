# Micro-Injection Molding: Effects of Geometric Scaling on Flow and Cooling

ME455 Manufacturing of Polymeric Structures, Fall 2026-2027, final project (topic 1.3)

**Group 5:** Begüm TEZCAN, Mehmet ÖZKAN

## What it does

This is an interactive MATLAB app that compares a conventional injection molding cavity (A) with a micro-scale one (B).
You change the cavity size, scale factor, flow rate, melt viscosity and mold temperature. The app shows the melt front, the temperature in the cavity, the frozen layer, the gate pressure and the cooling time.

The question behind it: when a cavity gets smaller, flow gets harder and cooling gets faster. Which one decides whether the part fills?

## Software dependencies

MATLAB R2020b or newer. No toolboxes are needed.

## How to run

1. Download the repository (Code > Download ZIP) and extract the whole folder.
2. In MATLAB, set this folder as the Current Folder.
3. Type `microInjectionApp` in the Command Window.

The app has three tabs: **Flow and temperature**, **Results and scaling**, **Model and references**.

## Reproduce one example

1. Start the app. It opens with demo case **1. Same melt speed**. Cavity A is 60 x 20 x 2 mm. Cavity B is 10 times smaller in every direction. Press **Play**. B fills in 12 ms with 14.7 MPa, and A fills in 120 ms with 5.2 MPa.
2. Choose demo case **2. Same filling time** and press **Play**. B should also fill in 120 ms, but it is solid after 40 ms. It stops at 34 % of its length (short shot).

`runCases` gives the same numbers without the app and writes `results.csv`:

| Case | Filling time | Cooling time | Result | Gate pressure | Without frozen layer |
|---|---|---|---|---|---|
| A, conventional | 120 ms | 4.03 s | fills | 5.2 MPa | 4.9 MPa |
| B1, same melt speed | 12 ms | 40 ms | fills | 14.7 MPa | 11.8 MPa |
| B2, same filling time | 120 ms | 40 ms | short shot at 34 % | | 4.9 MPa |
| B3, B2 with an 85 °C mold | 120 ms | 128 ms | fills, close to the limit | 12.0 MPa | 4.9 MPa |
| B4, only the thickness is 10 times smaller | 12 ms | 40 ms | short shot at 37 % | 120 MPa (limit) | 282 MPa |

Each comparison changes one input:

- **A to B1:** all dimensions x 0.1 at the same melt speed.
- **B1 to B2:** flow rate 10 times lower. The melt freezes before the cavity is full.
- **B2 to B3:** mold temperature 30 to 85 °C. Cooling is slower and the cavity just fills.
- **A to B4:** only the thickness x 0.1. The melt is still hot, but a full cavity would need about 352 MPa, so the pressure limit stops the front.

## Files

| File | Content |
|---|---|
| `microInjectionApp.m` | The app: inputs, animation, table and graphs |
| `cavityModel.m` | Filling time, shear rate, cooling time, short-shot check |
| `gatePressure.m` | Gate pressure with the frozen layer |
| `slabTemperature.m` | Temperature through the thickness |
| `scaleCavity.m` | Makes cavity B from cavity A |
| `ppData.m` | Polypropylene data and the source of each value |
| `runCases.m`, `results.csv` | Demo cases and their results |
| `verifyModel.m` | Checks against worked examples in the lecture notes |

## The model

The cavity is a thin slit with length L, width W and thickness h, filled from one edge at a constant flow rate Q.

**Flow** [1, Ch. 6b, slide 5]. The melt follows the power law.

    wall shear rate   = 2(2n+1)/n * Q/(W h^2)
    gate pressure     p_iso = (2x/h) * m * (wall shear rate)^n       x: front position
    filling time      = W L h / Q

**Frozen layer** [1, Ch. 6b, slides 11 and 12]. A layer delta grows on each wall. The filled length is cut into 200 slices, and each slice has its own age, because the melt arrives there at a different time.

    delta = C * sqrt(alpha * age)
    p / p_iso = [h / (h - 2 delta)]^(2n+1)       used in every slice

**Cooling** [1, Ch. 6 Part 1, slide 9]. One-dimensional conduction to two walls gives the temperature (Fourier series) and the time until the mean temperature reaches the ejection temperature.

    t_cool = h^2/(pi^2 alpha) * ln[ (8/pi^2)(Tmelt - Tmold)/(Teject - Tmold) ]

**Short shot.** The front stops when the melt at the gate is solid (filling time longer than t_cool), or when the gate pressure reaches the pressure limit.

**Scaling.** Cavity B is cavity A multiplied by a scale factor. You choose what stays the same: melt speed, filling time or flow rate.

## Calculated or only sketched

| Calculated by the model | Only sketched or described |
|---|---|
| Front position, filling time, short shot | Curved melt front (fountain flow) |
| Temperature, frozen layer, cooling time | Trapped air, burn marks, hesitation |
| Gate pressure | Orientation and residual stress |

## Assumptions and limitations

- W is much larger than h. Flow is laminar, with constant flow rate and no wall slip.
- Hot melt that passes a slice later does not warm it again, so the model freezes too early.
- The melt is treated as solid when its mean temperature reaches the ejection temperature (90 °C). This is our own assumption. The lecture uses this temperature only for ejection.
- When the pressure limit is reached, the front stops. A real machine would slow down and push the melt a little further.
- C = 0.5 is the example value on the lecture slide. It is not measured for this case and does not change with the mold temperature.
- Viscosity does not change with temperature and there is no shear heating. m and n are for 230 °C, so the melt temperature is fixed.
- Above about 10^4 1/s the power law is less certain.
- Gate, runner, packing, crystallization and venting are not included.

Use the results for trends and comparisons, not as exact values.

## Verification

`verifyModel` compares the code with the lecture notes: cooling times of 13.9 s, 5.8 s and 8.9 s from the worked examples, the Newtonian slit equation, and the mean temperature at the cooling time. All agree within 1 %.

## References

1. ME455 lecture notes, Fall 2026: Chapter 6 Part 1, Chapter 6b, Chapter 6c. All equations and PP data.
2. H. Zhang, H. Liu, N. Zhang, "A Review of Microinjection Moulding of Polymeric Micro Devices", Micromachines 13, 1530, 2022. doi:10.3390/mi13091530. Background: fast freezing of small features.
3. A. Eladl et al., "Effect of Process Parameters on Flow Length and Flash Formation in Injection Moulding of High Aspect Ratio Polymeric Micro Features", Micromachines 9, 58, 2018. doi:10.3390/mi9020058. Experiments: thin features limit the flow length.
4. H. Janeschitz-Kriegl, "Injection moulding of plastics II", Rheologica Acta 18, 693-701, 1979. doi:10.1007/BF01533343. Theory of the frozen layer along a rectangular cavity.

