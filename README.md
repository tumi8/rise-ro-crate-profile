# Research Infrastructure Shareable Experiments RO-Crate Profile (RISE RO-Crate Profile)

RISE is an RO-Crate profile for packaging metadata and artifacts of experiments conducted in Research Infrastructures (RIs). RISE artifacts document what was executed, in which environment, and with which results.

- **Profile definition (latest stable)**: https://tumi8.github.io/rise-ro-crate-profile
- **Profile definition (development)**: https://tumi8.github.io/rise-ro-crate-profile/dev

## Tooling

The following tools are used to generate, validate, or modify the profile.

### Environment Setup

1. Create the virtual environment:

    ```bash
    bash utils/create_venv.sh
    ```

    This creates `venv-rise-profile/` in the repository root and installs dependencies from `requirements.txt`.

2. Activate the virtual environment:

    ```bash
    source venv-rise-profile/bin/activate
    ```

3. Generate the profile:

    ```bash
    python generate_profile.py
    ```

### Profile Generation

The profile is defined in `profile_definition.json`. The script `generate_profile.py` generates all profile resources from it:

- `rise-ro-crate-profile.md` — Profile description page
- `ro-crate-metadata.json` — Profile Crate
- `types.csv` / `vocabulary.csv` — External type mappings and profile vocabulary
- `context.jsonld` — JSON-LD context
- `rise-ro-crate-profile-schema.json` — JSON Schema for validation
- `rise-ro-crate-profile.ts` — TypeScript interfaces
- `rise_ro_crate_profile.py` — Pydantic models
- `pyproject.toml` / `LICENSE` — Packaging of the Pydantic models

All output files are written to the folder `generated_profile/`.

The Pydantic models can be installed with pip as the module `rise_ro_crate_profile`.
Pin a commit, or the tag of a version released after 1.0.1 (older tags cannot be installed):

```bash
pip install "rise-ro-crate-profile @ git+https://github.com/tumi8/rise-ro-crate-profile.git@<commit>#subdirectory=generated_profile"
pip install "rise-ro-crate-profile @ git+https://github.com/tumi8/rise-ro-crate-profile.git@<version>#subdirectory=generated_profile"
```

### Profile Validation

The script `validate_metadata.py` validates if a `ro-crate-metadata.json` file conforms to the RISE profile.

```bash
python validate_metadata.py path/to/ro-crate-metadata.json
```

The exit code is `0` if the crate is valid and `1` otherwise.

By default, the crate is validated against the profile version in this repository.
To validate a crate that uses another version, download the JSON Schema of that version and pass it with `--schema`:

```bash
curl -O https://tumi8.github.io/rise-ro-crate-profile/<version>/rise-ro-crate-profile-schema.json
python validate_metadata.py --schema rise-ro-crate-profile-schema.json path/to/ro-crate-metadata.json
```

> **Note:** This validator is a work in progress. The main validation logic is functional, but not every edge case may be covered yet.

### Utility Scripts

| Script | Description |
|---|---|
| `utils/create_venv.sh` | Creates and initializes the virtual environment |
| `utils/build_pages.sh` | Builds versioned profile pages from git tags (used by CI) |
| `utils/build_structure_svg.sh` | Compiles the structure diagram from LaTeX to SVG |

## Citation

If you use this profile, please cite [our paper](https://doi.org/10.1145/3820002.3828591):

```bibtex
@inproceedings{hauser2026rise,
  author    = {Hauser, Eric and Warmuth, Kilian and Kempf, Marcel and Harte, Lennard and Carle, Georg},
  title     = {{RISE}: An {RO-Crate} Profile for Standardizing Research Infrastructure Experimental Artifacts},
  booktitle = {Proceedings of the 4th ACM Conference on Reproducibility and Replicability},
  series    = {ACM REP '26},
  location  = {Delft, Netherlands},
  publisher = {ACM},
  year      = {2026},
  month     = jul,
  pages     = {167--178},
  doi       = {10.1145/3820002.3828591}
}
```

## Disclaimer

The tooling scripts (`generate_profile.py`, `validate_metadata.py`, utility scripts) were created with the help of AI coding tools.
The profile design and definitions are human-authored.
