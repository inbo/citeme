#' Check which paths match one of the ignore patterns
#'
#' A path is ignored when the path itself or one of its parent directories
#' matches one of the glob patterns in `ignore`.
#' @param path A character vector of file paths relative to the root.
#' @param ignore A character vector of glob patterns relative to the root.
#' @return A logical vector with the same length as `path`.
#' @importFrom utils glob2rx
#' @noRd
is_ignored <- function(path, ignore = character(0)) {
  if (length(ignore) == 0 || length(path) == 0) {
    return(logical(length(path)))
  }
  # Normalise the patterns to match the output of `list.files()`:
  # forward slashes, no leading `./` and no trailing `/`.
  ignore <- gsub("\\\\", "/", ignore)
  ignore <- sub("^(\\./)+", "", ignore)
  ignore <- sub("/+$", "", ignore)
  # `glob2rx()` returns anchored regular expressions.
  regex <- paste(glob2rx(ignore), collapse = "|")
  vapply(
    path,
    FUN = function(x) {
      # Build the path itself and all its parent directories,
      # e.g. `a/b/c.md` gives `a`, `a/b` and `a/b/c.md`.
      parts <- strsplit(x, "/", fixed = TRUE)[[1]]
      candidates <- vapply(
        seq_along(parts),
        FUN = function(i) {
          paste(parts[seq_len(i)], collapse = "/")
        },
        FUN.VALUE = character(1)
      )
      any(grepl(regex, candidates))
    },
    FUN.VALUE = logical(1),
    USE.NAMES = FALSE
  )
}
