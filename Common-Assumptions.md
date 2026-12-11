# Hardware Physics, Standards, and OS-Agnostic Experiments

Computation is a physical process: electrical charge moves across conductors, logic gates switch states, capacitors charge and discharge, and energy dissipates as heat over measurable time. Measurement standards and hardware/language specifications—not OS-specific utilities or unconfirmed mathematical abstractions—define what is observed and what is guaranteed.

## Separation of Domains

- **Physical & Metrological Layer (SI & Hardware):** Quantities defined in the International System of Units (SI) and observed on physical hardware: time in seconds ($\mathrm{s}$), energy in joules ($\mathrm{J}$), power in watts ($\mathrm{W} = \mathrm{J}\cdot\mathrm{s}^{-1}$), electrical current in amperes ($\mathrm{A}$), potential in volts ($\mathrm{V}$), temperature in kelvin ($\mathrm{K}$), and charge/storage capacity in bits or bytes. Every reading is finite, bounded by instrument resolution and noise floor, with no unconfirmed infinities.
- **Standardized Execution & Interface Layer:** Formal specifications that govern how programs and hardware interact without assuming a particular operating system or distribution:
  - Language standards such as ISO/IEC 9899 (C), which define well-defined behavior, implementation-defined behavior, unspecified behavior, and undefined behavior.
  - Hardware, bus, and interface standards (such as IEEE 754 for binary floating-point arithmetic, or standard serial/power/debug interfaces) that constrain representation and physical signaling.
  - Structural design concepts such as coupling (https://en.wikipedia.org/wiki/Coupling_(computer_programming))—how tightly one module's physical or interface state depends on another's internal assumptions.
- **Abstract Modeling Layer:** Mathematical constructs and optimization frameworks—such as Pareto efficiency / Pareto frontier (https://en.wikipedia.org/wiki/Pareto_efficiency)—that evaluate trade-offs within a chosen model. A model organizes measured quantities, but selecting which physical quantity (`J`, `s`, `K`, byte count, or fault count) takes priority is an explicit specification choice, not a physical law.

## Avoiding Undefined Behavior at the Standard & Hardware Boundary

In standards like ISO/IEC 9899 (C), **undefined behavior** means the standard places no requirement on what the implementation does when a precondition is violated (for example: out-of-bounds memory access, signed integer overflow, data races, or dereferencing invalid pointers). Across different compilers, optimization flags, or target architectures, the resulting machine instructions—and therefore timing, memory state, and electrical behavior—can diverge unpredictably.

To avoid undefined behavior without relying on OS-specific assumptions:
1. **Enforce explicit bounds and domain checks** before indexing memory, dividing, or converting widths.
2. **Use explicit unsigned or checked arithmetic** where wraparound or overflow would otherwise be undefined or implementation-dependent.
3. **Avoid hidden state and implicit global assumptions** (tight coupling) so behavior depends only on explicit inputs and documented standard guarantees.

## OS-Agnostic Experiments (Hardware, Standards, and Faults)

### 1. Elapsed Time and Energy per Fixed Workload
Measure wall-clock time ($\mathrm{s}$) using a standard high-resolution clock (`clock_gettime` with `CLOCK_MONOTONIC` in POSIX C, or hardware cycle/timer counters) while recording input/output power ($\mathrm{V} \times \mathrm{I}$ in $\mathrm{W}$) with an inline power meter or board sensor over a repeated loop of identical work:
- Compute total energy $E = \int P(t)\,dt \approx \bar{P}\,\Delta t$ in joules ($\mathrm{J}$) and energy per operation $E / N$.
- Repeat across multiple runs and report spread (minimum, median, maximum) rather than a single sample, accounting for thermal drift ($\Delta T$ in $\mathrm{K}$) and clock/frequency scaling.

### 2. Static & Dynamic Memory Footprint vs. Standard Limits
Measure exact byte sizes of compiled artifacts and static buffers using standard types (`sizeof(...)`, `alignof(...)` in C11+ or compiler/linker size reports) and observe peak active memory on the target hardware:
- Compare total static allocation bytes against available SRAM/RAM bytes on the target device.
- Verify alignment and struct layout explicitly so hardware alignment faults do not occur on strict-alignment architectures.

### 3. Undefined Behavior & Boundary Fault Testing
Compile a test target with standard warning flags plus sanitizer/trap instrumentation where supported by the toolchain, and feed boundary inputs (zero length, maximum representable values, unaligned or out-of-range offsets, invalid sequences):
- Confirm zero sanitizer violations, zero traps/faults, and deterministic outputs across optimization levels (for example, `-O0` vs. `-O2`).

## Standards & Reference Links

- SI Base Units & Constants (NIST): https://www.nist.gov/si-redefinition/definitions-si-base-units
- 2019 Revision of the SI: https://en.wikipedia.org/wiki/2019_revision_of_the_SI
- Undefined Behavior: https://en.wikipedia.org/wiki/Undefined_behavior
- Coupling in Computer Programming: https://en.wikipedia.org/wiki/Coupling_(computer_programming)
- Pareto Efficiency: https://en.wikipedia.org/wiki/Pareto_efficiency

how those physical quantities couple in real hardware and which one comes first.

Stating $\Delta t$ ($\mathrm{s}$) as the primary priority makes the ranking concrete instead of treating every unit as equal weight.
