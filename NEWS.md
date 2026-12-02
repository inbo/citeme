# citeme 0.2.0

## New features

* Prepare package for CRAN.
* Improved `README.md` and `vignette("organisation", package = "citeme")`.
* Use SPDX licenses names when using R 4.6.0 or later.
* Improve documentation.
* Sort `.zenodo.json` elements to ensure a stable order in the longer run.
* `individual2badge()` separates role and affiliation footnotes with a space to
  make distinguishable for persons.
* New `get_token()` function.
* `update_citations()` gains an `ignore` argument to skip files and
  directories.
  Paths are relative to `root` and may contain glob patterns.
  Ignoring a directory also ignores its subdirectories.
* `update_citations()` uses the current working directory as default `root`.

## Bugfixes

* Fix license badges with spaces in the license name.
* Fix `.zenodo.json` roles.
* Fix the detection of modified citation files.
* `update_citations()` only matches exact file names (e.g. no longer
  `oldREADME.md`).

# citeme 0.1.4

* Add `ask_keywords()` function for interactive keyword input.
* Handle non-existing configuration directory (#15 by @damianoodolni).
* Make sure to use `true` and `false` when writing logical values to YAML.

# citeme 0.1.3

* Handle `README` without language badge.

# citeme 0.1.2

* `ask_language()` now requires a vector of languages instead of an `org_list`.
* `individual2badge()` now supports the `"pbl"` role for publishers.
* `citation_meta` handles publishers in `README.md`.
* Improve rule handling by `org_list`.

# citeme 0.1.1

* Add `publisher` field to `org_item` class with role `"pbl"` (#6).
  Similar to `funder`, this allows organisations to specify publisher
  requirements.
* Add `which_publisher` and `get_default_publisher` active bindings to
  `org_list`.
* Update `validate_rules()` to validate publisher requirements.
* Update `citation_description.R` to include publisher in community detection.
* Update `yaml_individual()` to handle publisher entries from YAML metadata.

# citeme 0.1.0

* Migrate the `citation_meta` class from `checklist`.
* Export a set of interactive input functions: `ask_email()`, `ask_language()`,
  `ask_new_license()`, `ask_orcid()`, `ask_ror()`, `ask_url()`, `ask_yes_no()`,
  `new_org_list()`, `new_org_item()`, `select_license()`.
* Export a set of validation functions: `validate_citation()`,
  `validate_language()`, `validate_license()`, `validate_orcid()`,
  `validate_ror()`, `validate_url()`.
* Export organisation related functions: `cache_org()`,
  `get_available_organisations()`
* Export utility functions `coalesce()`, `is_tracked_not_modified()`,
  `ssh_http()`,  `org_list_from_url()`.
* Rename `*author` and `author*` functions to `*individual` and `individual*`
  functions.
* Add Markdown version of licenses.
* Add [`checklist`](https://inbo.github.io/checklist/) machinery.
* Add draft of AI agent instructions.
* Remove the dependencies on the `fs` and `sessioninfo` packages.

# citeme 0.0.1

* Initial release
* Extracted person and organisation management functionality from
  [`checklist`](https://inbo.github.io/checklist/) package.
* Core R6 classes: `org_item` and `org_list`
* Author management functions: `use_author()`, `store_authors()`, `author2df()`
* Validation functions: `validate_email()`, `validate_orcid()`
* Support for multiple languages, ORCID/ROR identifiers, and licensing
  requirements.
