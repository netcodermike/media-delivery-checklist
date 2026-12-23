# Media Delivery Checklist

Compare an expected media manifest against a delivery inventory for missing files, unexpected files, and size changes.

![Sample run from Media Delivery Checklist](docs/demo.webp)

## Run

Install PowerShell 7 or newer. Run these commands from the repository root.

```sh
pwsh -NoProfile -File app.ps1 sample.json
```

Replace `sample.json` with a JSON file following the same structure. The app prints a JSON report to standard output.

Each manifest maps relative paths to byte sizes. Slash direction and letter case are normalized. The comparison reads the supplied JSON only.

## Verify

Run `python check.py` with Python 3.11 or newer after the build step when applicable. The check verifies the bundled scenario and confirms that an invalid input returns an error.

## Report field `matched_files`

Expected paths delivered with the correct byte count, after path normalization. File contents are not compared.

Supply a single JSON object. A surrounding array is rejected even if it contains just one object.
