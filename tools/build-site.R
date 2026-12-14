# Identify the resource archive with the package version being built.
resources_version <- read.dcf("DESCRIPTION", fields = "Version")[[1L]]
resources_archive <- paste0("db.tools-resources-", resources_version, ".zip")

# Replace generated downloads with the current packaged examples.
website_assets <- "pkgdown/assets"
unlink(website_assets, recursive = TRUE)
dir.create(website_assets, recursive = TRUE, showWarnings = FALSE)
if (!file.copy("inst/examples", website_assets, recursive = TRUE, overwrite = TRUE))
  stop("Could not prepare package resource downloads.", call. = FALSE)

# Keep the archive layout identical to the installed resources.
zip::zipr(resources_archive, "examples", root = website_assets)

# Publish the licence linked from the website.
if (!file.copy("LICENSE", file.path(website_assets, "LICENSE"), overwrite = TRUE))
  stop("Could not prepare the website licence.", call. = FALSE)

site <- pkgdown::as_pkgdown()
local({
  page <- "inst/doc/terminology.md"
  copy <- ".github/terminology.md"
  if (file.exists(copy) || !file.copy(page, copy))
    stop("Could not prepare the terminology page.", call. = FALSE)
  on.exit(unlink(copy))

  pkgdown::clean_site(site)
  pkgdown::build_site(site, new_process = FALSE, preview = FALSE,
    install = getOption("pkgdown.install", TRUE))

  # Point the page's source link back to the packaged Markdown.
  output <- file.path(site$dst_path, "terminology.html")
  html <- readLines(output, encoding = "UTF-8")
  writeLines(gsub(copy, page, html, fixed = TRUE), output, useBytes = TRUE)
})
