#' Update all citation files in the project.
#' @param root the root of the files to check.
#' Defaults to the current working directory.
#' Looks recursively for `README.md`, `DESCRIPTION`, `_quarto.yml`, `index.md`,
#' `index.qmd` or `index.Rmd`.
#' @param fail When should the function fail.
#' `"error"`: at least one error occurs.
#' `"warning"`: at least one error or warning occurs.
#' `"note"`: at least one error, warning or note occurs.
#' @param ignore An optional character vector of paths to ignore, relative to
#' `root`.
#' Paths can be files or directories and may contain glob patterns
#' (e.g. `"archive/*"` or `"*/README.md"`).
#' Ignoring a directory also ignores all its subdirectories.
#' Note that `*` also matches `/`.
#' @return invisible `NULL` or an error in case of a failure
#' @section Continuous integration:
#' Run `update_citations()` automatically on every push with the
#' `check_citation` GitHub Action
#' (<https://github.com/inbo/actions/tree/main/check_citation>).
#' The action fails when `update_citations()` returns an error, for example
#' when the citation files are outdated.
#' Its `path`, `fail` and `ignore` inputs correspond to the `root`, `fail`
#' and `ignore` arguments.
#' See `vignette("github_action", package = "citeme")` for a worked example.
#' @examples
#' \dontrun{
#' # Fail when at least one warning or error occurs
#' update_citations(".", fail = "warning", ignore = "archive/*")
#' }
#' @importFrom stats setNames
#' @importFrom utils glob2rx
#' @export
#' @family utils
update_citations <- function(
  root = ".",
  fail = c("error", "warning", "note"),
  ignore = character(0)
) {
  fail <- match.arg(fail)
  stopifnot(
    "`ignore` must be a character vector" = is.character(ignore),
    "`ignore` must not contain missing values" = !anyNA(ignore)
  )
  # Escape the dots and anchor the pattern so only exact file names match.
  c(
    "DESCRIPTION",
    "README.md",
    "_quarto.yml",
    "index.md",
    "index.qmd",
    "index.Rmd"
  ) |>
    gsub(pattern = ".", replacement = "\\.", fixed = TRUE) |>
    paste(collapse = "|") |>
    sprintf(fmt = "^(%s)$") |>
    list.files(path = root, recursive = TRUE) -> relevant
  relevant <- relevant[!is_ignored(relevant, ignore = ignore)]
  to_update <- unique(dirname(relevant))
  if (length(to_update) == 0) {
    warning("no relevant files found")
    return(invisible(NULL))
  }
  file.path(root, to_update) |>
    vapply(
      FUN = function(x) {
        list(citation_meta$new(x))
      },
      FUN.VALUE = vector(mode = "list", length = 1)
    ) -> results
  hide <- sapply(results, print)
  rm(hide)
  meta_errors <- vapply(
    results,
    FUN = function(x) {
      length(x$get_errors) == 0
    },
    FUN.VALUE = logical(1)
  )
  meta_warnings <- vapply(
    results,
    FUN = function(x) {
      length(x$get_warnings) == 0
    },
    FUN.VALUE = logical(1)
  )
  meta_notes <- vapply(
    results,
    FUN = function(x) {
      length(x$get_notes) == 0
    },
    FUN.VALUE = logical(1)
  )
  sprintf("`%s`", to_update[!meta_errors]) |>
    paste(collapse = ", ") |>
    sprintf(
      fmt = paste(
        "Errors found in citation meta data.",
        "Please check folder%2$s: %1$s.",
        sep = "\n"
      ),
      ifelse(sum(!meta_errors) > 1, "s", "")
    ) |>
    setNames(object = all(meta_errors)) |>
    c(
      sprintf("`%s`", to_update[!meta_warnings]) |>
        paste(collapse = ", ") |>
        sprintf(
          fmt = paste(
            "Warnings found in citation meta data.",
            "Please check folder%2$s: %1$s.",
            sep = "\n"
          ),
          ifelse(sum(!meta_warnings) > 1, "s", "")
        ) |>
        setNames(object = all(meta_warnings)),
      sprintf("`%s`", to_update[!meta_notes]) |>
        paste(collapse = ", ") |>
        sprintf(
          fmt = paste(
            "Notes found in citation meta data.",
            "Please check folder%2$s: %1$s.",
            sep = "\n"
          ),
          ifelse(sum(!meta_notes) > 1, "s", "")
        ) |>
        setNames(object = all(meta_notes))
    ) |>
    as.list() -> problems
  problems[c(TRUE, fail %in% c("warning", "note"), fail == "note")] |>
    do.call(what = stopifnot)
  return(invisible(NULL))
}
