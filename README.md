# nb-clean

A small bash entry point that removes outputs and execution counts from Jupyter notebooks. It uses an inline Python helper and reads `nb-clean.toml`.

## Usage

```sh
bin/nb-clean notebooks/demo.ipynb
bin/nb-clean --check notebooks/demo.ipynb
```

Run tests with `bash tests/test_nb_clean.sh`.
