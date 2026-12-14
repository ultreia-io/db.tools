# db.tools 0.2.0

* Resolve `!env` references inside YAML sequences.
* Allow interactive secret entry with `db_connect_from_yaml(prompt = TRUE)` and reuse entered values for the R session.

# db.tools 0.1.2

* [CRAN] Quote software names in DESCRIPTION.

# db.tools 0.1.1

* [feature] Bind RJDBC query parameters through the standard `db_query()` `params` argument.
* [CRAN] Remove the broken license link from the README.
* [build] Deploy the documentation and report coverage from the release commit.

# db.tools 0.1.0

* Configure database connections from YAML, run parameterized queries, and manage connection cleanup.
* Restore H2 SQL backups into temporary or persistent databases.
