#' Update all citation files in the project.
#' @param root the root of the files to check.
#' Looks recursively for `README.md`, `DESCRIPTION`, `_quarto.yml`, `index.md`,
#' `index.qmd` or `index.Rmd`.
#' @param fail When should the function fail.
#' `"error"`: at least one error occurs.
#' `"warning"`: at least one error or warning occurs.
#' `"note"`: at least one error, warning or note occurs.
#' @return invisible `NULL` or an error in case of a failure
#' @importFrom stats setNames
#' @export
#' @family utils
update_citations <- function(root, fail = c("error", "warning", "note")) {
  fail <- match.arg(fail)
  c(
    "DESCRIPTION", "README.md", "_quarto.yml", "index.md", "index.qmd",
    "index.Rmd"
  ) |>
    paste(collapse = "|") |>
    sprintf(fmt = "(%s)") |>
    list.files(path = root, recursive = TRUE) |>
    dirname() |>
    unique() -> to_update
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
