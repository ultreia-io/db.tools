# db.tools 0.2.0

* [dependencies] Import `askpass`.
* [fix] Resolve `!env` references inside YAML sequences.
* [feature] Add `prompt = TRUE` to `db_connect_from_yaml()`.
* [feature] Reuse prompted secrets for the current R session.
* [docs] Document YAML credentials, terminology, and CI workflows.
* [build] Reuse the checked source package across CI workflows.

# db.tools 0.1.2

* [CRAN] Quote software names in DESCRIPTION.

# db.tools 0.1.1

* [feature] Bind RJDBC query parameters through the standard `db_query()` `params` argument.
* [CRAN] Remove the broken license link from the README.
* [build] Deploy the documentation and report coverage from the release commit.

# db.tools 0.1.0

* Configure database connections from YAML, run parameterized queries, and manage connection cleanup.
* Restore H2 SQL backups into temporary or persistent databases.
