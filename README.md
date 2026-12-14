# db.tools

[![Build](https://img.shields.io/github/actions/workflow/status/ultreia-io/db.tools/R-CMD-check-linux-release.yaml?branch=develop&label=Build&logo=githubactions&logoColor=white)](https://github.com/ultreia-io/db.tools/actions/workflows/R-CMD-check-linux-release.yaml?query=branch%3Adevelop)
[![Website](https://img.shields.io/badge/website-documentation-blue?logo=readthedocs&logoColor=white)](https://ultreia-io.github.io/db.tools/index.html)
[![License](https://img.shields.io/badge/license-LGPL--2.1-blue?logo=gnu&logoColor=white)](https://github.com/ultreia-io/db.tools/blob/main/LICENSE)

[![Latest release](https://img.shields.io/github/v/release/ultreia-io/db.tools?sort=date&label=Latest%20release&color=blue&logo=github&logoColor=white)](https://github.com/ultreia-io/db.tools/releases/latest)
[![CRAN release](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fcrandb.r-pkg.org%2Fdb.tools&query=%24.Version&label=CRAN%20release&color=brightgreen&logo=r&logoColor=white)](https://CRAN.R-project.org/package=db.tools)

[![Coverage develop](https://img.shields.io/codecov/c/github/ultreia-io/db.tools/develop?label=coverage%20develop&logo=codecov)](https://app.codecov.io/gh/ultreia-io/db.tools/tree/develop)
[![Coverage main](https://img.shields.io/codecov/c/github/ultreia-io/db.tools/main?label=coverage%20main&logo=codecov)](https://app.codecov.io/gh/ultreia-io/db.tools/tree/main)

## About this project

`db.tools` provides reusable database operations for R applications built on DBI.

Callers supply their drivers, connection settings and SQL. Database schemas and form models remain in consumers.

See [Terminology][terminology] for the concepts used throughout the documentation.

## Features

**Connections and configuration**

- Open DBI connections from application-owned YAML.
- Resolve secrets from explicit session environment references.
- Scope a connection to a callback and close it after success or failure.

**Queries and SQL resources**

- Execute parameterized queries and return `data.table` results.
- Read SQL from explicit UTF-8 files.
- Keep parameter binding and database types under the selected driver's control.

**H2 backups**

- Restore plain or gzip-compressed SQL backups into new temporary or persistent directories.
- Supply fresh connections to the restored database without restoring it again.
- Protect existing files and clean up unsuccessful restores.
- Use the optional RJDBC backend with a caller-selected H2 jar.

## Related packages

- [db.atlas](https://github.com/ultreia-io/db.atlas) extracts schema metadata and generates documentation.
- `ros.db.atlas` applies the atlas engine to the ROS database.
- [form.tools](https://github.com/ultreia-io/form.tools) loads model-defined tables and operates on workbooks.

## Installation

### CRAN

Once `db.tools` is available on CRAN, install it with `install.packages()`.

```r
install.packages("db.tools")
```

### GitHub release

Install `pak` once, then use it to install the latest GitHub release.

```r
install.packages("pak")
pak::pak("ultreia-io/db.tools@*release")
```

### Development version

With `pak` installed, install from the `develop` branch.

```r
pak::pak("ultreia-io/db.tools@develop")
```

Install the DBI driver appropriate to your database separately.

For H2 backups, install RJDBC and supply a compatible H2 driver jar.

## Documentation

### Docs

- [Terminology](https://ultreia-io.github.io/db.tools/terminology.html) — database access, credentials and H2 backups.
- [Package resources](https://ultreia-io.github.io/db.tools/articles/package-resources.html) — download the sample configurations, SQL query and H2 backup.

### Guides

- [Guide 01 - Configure a connection provider](https://ultreia-io.github.io/db.tools/articles/guide-01-configure-connection-provider.html) — write a YAML configuration and manage a connection.
- [Guide 02 - Run SQL queries](https://ultreia-io.github.io/db.tools/articles/guide-02-run-sql-queries.html) — bind parameters and run queries from SQL files.
- [Guide 03 - Use an H2 backup as a connection provider](https://ultreia-io.github.io/db.tools/articles/guide-03-use-h2-backup.html) — restore, query and reopen an H2 database.

### R API

- [R API reference](https://ultreia-io.github.io/db.tools/reference/index.html) — connection, query and backup functions.

### For developers

- [Contributing](https://ultreia-io.github.io/db.tools/CONTRIBUTING.html) — prepare and submit a change.
- [Maintainer guide](https://ultreia-io.github.io/db.tools/DEVELOPMENT.html) — run local checks and prepare a release.
- [CI workflows](https://ultreia-io.github.io/db.tools/CI.html) — follow the platform checks, site deployment and release workflows.

[terminology]: https://ultreia-io.github.io/db.tools/terminology.html
