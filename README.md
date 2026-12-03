# HCoT artifact: pre-deployment verification and a tamper-evident decision log
<img width="916" height="274" alt="image" src="https://github.com/user-attachments/assets/5264cb27-9605-49d4-b9f8-67d5c2f711c7" />


A small, reproducible artifact that tests nine documented behaviors of
[hcot-cli 0.2.0](https://pypi.org/project/hcot-cli/0.2.0/)
([source](https://github.com/Cloudexpert-JQ/hcot)): signing a file, rejecting
tampered, unsigned or wrongly keyed files before "deployment", and detecting
edits to the log that records every decision.
![Uploading image.png…]()


- **Runs on:** any Linux or macOS machine or Jupyter environment with Python 3.10+.
- **Hardware:** CPU only. No GPU, no Docker, no special network.
- **Time:** about 1 minute, mostly `pip install`; the experiments take about 1–2 seconds.
- **Network:** only to install `hcot-cli` from PyPI.

## Quick start

```bash
git clone <this repository> && cd hcot-artifact
python3 -m pip install -r requirements.txt     # installs hcot-cli==0.2.0
bash run_all.sh                                # exit code 0 = all 9 matched
```

Or open `hcot_artifact.ipynb` in Jupyter and run the cells in order; each
experiment prints `exit=` next to its expected value.

## Experiments and expected results

| ID | Claim tested | Expected |
|---|---|---|
| E1 | A file can be signed with an RSA private key | exit 0 |
| E2 | The signed file verifies with the matching public key | PASS, exit 0 |
| E3 | Appending one line to the file makes verification fail | FAIL, exit 1 |
| E4 | Checking with an unrelated public key fails | FAIL, exit 1 |
| E5 | A file with no signature fails | FAIL, exit 1 |
| E6 | The log of E2–E5 verifies as intact | OK, exit 0 |
| E7 | Rewriting a logged decision (FAIL→PASS) is detected | TAMPERED, exit 1 |
| E8 | Deleting a log entry is detected | TAMPERED, exit 1 |
| E9 | Swapping two log entries is detected | TAMPERED, exit 1 |

`run_all.sh` writes `results/summary.json` (tool and Python versions,
platform, time, and expected vs. actual exit code for each experiment).
`results/reference-summary.json` is the author's reference run.

## Files

| File | Purpose |
|---|---|
| `hcot_artifact.ipynb` | Step-by-step notebook (E1–E9) with explanations |
| `run_all.sh` | Runs all experiments from scratch and checks them |
| `scripts/make_keys.py` | Creates two throwaway RSA key pairs (uses `cryptography`) |
| `scripts/tamper_log.py` | Edits a log in one of three ways for E7–E9 |
| `requirements.txt` | Pins `hcot-cli==0.2.0` |

## What this artifact does not show

- **Not a production signing system.** Keys are plain RSA PEM files with no
  certificate chain or transparency log. For production use Sigstore
  (cosign, sigstore-python), in-toto and SLSA provenance, which this work
  builds on.
- No vulnerability scanning, no SBOM, no container-image signing or layer
  inspection.
- The log is **tamper-evident, not tamper-proof**: someone who can rewrite the
  whole file can recompute every hash. E7–E9 show detection of edits made
  without recomputing the chain.
- It does not implement the HCoT paper's AI code analysis, decentralized key
  management or encrypted bundles.
- Results show the tool behaves as documented; they say nothing about
  performance at scale.

## Background

Qureshi, J. (2025). *A Secure and Integrated Approach to Software Code and
Docker Image Signing: Introducing the Hybrid Chain of Trust (HCoT) Algorithm.*
International Journal of Artificial Intelligence and Machine Learning 5(2),
16–22. doi:10.51483/IJAIML.5.2.2025.16-22

## How to cite

See `CITATION.cff` (GitHub shows a "Cite this repository" button). Archived on
Zenodo: Qureshi, J. (2026). *HCoT artifact: pre-deployment verification and a
tamper-evident decision log* (v1.0.1). doi:10.5281/zenodo.24770886


## License

MIT
