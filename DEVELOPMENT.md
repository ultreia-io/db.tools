# Maintainer guide

`develop` is the integration branch. `main` contains releases. Implementation branches use `feature/`.

## Code organization

| File                 | Responsibility                                      |
|----------------------|-----------------------------------------------------|
| `database.R`         | Connection, query and SQL file operations.          |
| `h2.R`               | H2 backup restoration and connection providers.     |
| `db.tools-package.R` | Package documentation.                              |

Internal helpers follow the public functions in each file.

The package owns database operations; consumers own form models, application schemas and export rules.

## Local verification

Install the development dependencies, LaTeX, Java and RJDBC. Run this from the package root.

```sh
export H2_JAR=/path/to/h2.jar
Rscript tools/check.R
```

The script generates documentation, runs tests and `R CMD check --as-cran`, and builds the website.

Local and GitHub checks stop early if RJDBC or the H2 driver cannot load.

Plain `R CMD check`, as run by CRAN, skips H2 tests and examples when the optional driver setup is absent.

Check results and source archives are written to `build/`. Local and CI checks share the CRAN mirror settings in `tools/check.Renviron`. CI fails on errors, warnings, or an incomplete check.

## GitHub Actions

**R-CMD-check (Linux R-release)** builds and checks the source package on pushes to `develop` and `feature/**`, on pull requests, and on manual runs. Release PRs from this repository into `main` use the checks already run by **Release - Start**. Pushes and manual runs on `develop` measure H2-enabled test coverage with `covr` and report it to Codecov.

The Linux R-release check saves the source archive as `checked-package`. Run **R-CMD-check (All platforms)** to verify that same archive in parallel on Linux R-devel, macOS, and Windows. Each platform check can also run individually. These workflows find or start the Linux R-release check for the selected commit before using its archive.

See [CI workflows](https://github.com/ultreia-io/db.tools/blob/develop/.github/CI.md) for triggers, artifacts and the release sequence.

## Examples and website

Packaged resources live in `inst/examples/survey/`. Update the corresponding guide when changing them.

```sh
Rscript tools/build-site.R
```

Website dependencies are declared in `Config/Needs/website`. Run **Deploy Site** manually on `develop` to publish the current documentation. The workflow installs the checked package, verifies H2, and builds the Markdown terminology page and versioned downloads with pkgdown.

Edit `README.md` directly. Roxygen generates `NAMESPACE` and `man/`.

## GitHub release

1. Prepare the stable version, NEWS and CRAN check evidence on `develop`.
2. Run the complete local checks and resolve their findings.
3. Commit with `[db.tools] Release <version>`, then push when authorized.
4. Run **Release - Start** on `develop`. It waits for the four checks, records the Linux archive ID, and opens or updates the release PR.
5. Review the release PR and merge it into `main` to start **Release - Finish**.

**Release - Finish** verifies that the merged files match the checked commit. It reports coverage for the merged commit on Codecov and publishes the checked `.tar.gz` and its `.tar.gz.sha256` checksum. GitHub Pages uses the same archive. The CRAN job verifies the published archive against its checksum before submission.

Confirm CRAN's email after submission. For an interrupted submission, inspect its release markers and job log before retrying. The manual **Release - Finish** action accepts an existing tag and retries submission using the published archive.

## License

LGPL-2.1. See [LICENSE](LICENSE).
