# Lean Six Sigma Tools for jamovi

A jamovi module that brings essential **Lean Six Sigma capability metrics** directly into the jamovi statistical environment. Designed for quality engineers, process analysts, and Six Sigma practitioners who want a free, open-source tool for process capability studies.

## Metrics Implemented

| Metric | Description |
|---|---|
| **Cp** | Process capability index (potential) — ratio of specification width to process spread |
| **Cpk** | Process capability index (actual) — accounts for process centering |
| **Pp** | Process performance index (potential) — uses overall standard deviation |
| **Ppk** | Process performance index (actual) — uses overall standard deviation with centering |
| **DPMO** | Defects Per Million Opportunities |
| **Sigma Level** | Sigma level derived from DPMO via normal distribution (optional +1.5σ shift) |

### Formulas

```
Cp  = (USL - LSL) / (6 × σ_within)
Cpk = min(USL - x̄, x̄ - LSL) / (3 × σ_within)

Pp  = (USL - LSL) / (6 × σ_overall)
Ppk = min(USL - x̄, x̄ - LSL) / (3 × σ_overall)

DPMO        = (Defects / (Units × Opportunities)) × 1,000,000
Sigma Level ≈ derived from DPMO (normal distribution lookup, ±1.5σ shift optional)
```

## Prerequisites

- [jamovi](https://www.jamovi.org/) (latest version)
- [R](https://cloud.r-project.org/) installed on your system

## Installing the Module in jamovi

### Option 1 — Install from source (developers / contributors)

1. **Install `jmvtools`** in your R console:

   ```r
   install.packages('jmvtools', repos = c('https://repo.jamovi.org', 'https://cran.r-project.org'))
   ```

   > If you have a slow internet connection, increase the download timeout first:
   > ```r
   > options(timeout = 600)
   > ```

2. **Verify `jmvtools` can find jamovi**:

   ```r
   jmvtools::check()
   ```

   If jamovi is installed in a non-standard location, specify the path manually:

   ```r
   jmvtools::check(home = '/path/to/jamovi')
   # To persist the path for the current R session:
   options(jamovi_home = '/path/to/jamovi')
   ```

3. **Clone this repository**:

   ```bash
   git clone https://github.com/<your-username>/LeanSixSigmaJamoviTools.git
   cd LeanSixSigmaJamoviTools
   ```

4. **Start jamovi** (it must be running before the next step).

5. **Build and install the module** from your R console (working directory set to the cloned repo):

   ```r
   jmvtools::install()
   ```

   After this completes, switch to your jamovi window — a new **Lean Six Sigma** menu should appear in the ribbon.

### Option 2 — Side-load a `.jmo` file

jamovi modules are distributed as `.jmo` files. Running `jmvtools::install()` (see Option 1, step 5) automatically produces one in the root of the repository — for example `LeanSixSigmaJamoviTools.jmo`.

> **Platform compatibility warning:** A `.jmo` file only works on the OS, CPU architecture, and jamovi series (current vs. solid) it was built on. A file built on Linux x64 will not work on Windows or an Apple Silicon Mac. If you share the file with someone else, their setup must match yours exactly.

Once you have the `.jmo` file:

1. Open jamovi.
2. Click the **"+"** (library) icon in the top-right corner.
3. Select the **Side-load** tab.
4. Choose the `.jmo` file — the module installs locally and appears in the ribbon immediately.

### Option 3 — Load as a developer module (source directory)

1. Open jamovi.
2. Go to **Analyses > Developer > Load module**.
3. Point to the directory where you cloned this repository.
4. The module will be loaded immediately for the current session.

## Usage

1. Open your dataset in jamovi.
2. Select **Lean Six Sigma** from the analysis ribbon.
3. Assign your process measurement variable and enter the specification limits (LSL, USL).
4. For DPMO, enter the number of defect opportunities per unit.
5. Results are displayed in the output panel automatically.

## License

This project is licensed under the **GNU General Public License v3.0**. See [LICENSE](LICENSE) for details.
