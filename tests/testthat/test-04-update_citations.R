# `update_citations()` prints every result.
# A silent print method keeps the test output clean.
registerS3method(
  "print",
  "fake_citation_meta",
  function(x, ...) invisible(x)
)

# Replace `citation_meta` by a lightweight fake.
# It records the visited folders and returns an object without problems,
# so these tests only cover the file discovery and the `ignore` argument.
mock_citation_meta <- function(env = parent.frame()) {
  visited <- new.env()
  visited$paths <- character(0)
  testthat::local_mocked_bindings(
    citation_meta = list(
      new = function(path) {
        visited$paths <- c(visited$paths, path)
        structure(
          list(
            get_errors = character(0),
            get_warnings = character(0),
            get_notes = character(0)
          ),
          class = "fake_citation_meta"
        )
      }
    ),
    .env = env
  )
  return(visited)
}

# Create a project with relevant and irrelevant files.
create_project <- function(env = parent.frame()) {
  root <- tempfile("update_citations")
  c(
    "README.md",
    "a/README.md",
    "a/b/index.md",
    "foo/x/index.qmd",
    "foobar/DESCRIPTION",
    "other/oldREADME.md",
    "other/READMExmd"
  ) |>
    file.path(root, x = _) -> files
  vapply(
    unique(dirname(files)),
    dir.create,
    logical(1),
    recursive = TRUE,
    showWarnings = FALSE
  )
  file.create(files)
  do.call(
    on.exit,
    list(substitute(unlink(r, recursive = TRUE), list(r = root)), add = TRUE),
    envir = env
  )
  return(root)
}

visited_folders <- function(visited, root) {
  prefix <- paste0(root, "/")
  paths <- visited$paths
  inside <- startsWith(paths, prefix)
  paths[inside] <- substring(paths[inside], nchar(prefix) + 1L)
  sort(paths)
}

test_that("visited_folders strips literal root prefixes", {
  root <- tempfile()
  visited <- list(
    paths = c(
      paste0(root, "/."),
      paste0(root, "/a/b"),
      paste0(root, "-other/a")
    )
  )
  expect_identical(
    visited_folders(visited, root),
    sort(c(".", "a/b", paste0(root, "-other/a")))
  )
})

test_that("update_citations finds only exact file names", {
  visited <- mock_citation_meta()
  root <- create_project()
  expect_null(update_citations(root))
  # `other/` only contains look-alike files and must be skipped
  expect_identical(
    visited_folders(visited, root),
    sort(c(".", "a", "a/b", "foo/x", "foobar"))
  )
})

test_that("update_citations uses the working directory by default", {
  visited <- mock_citation_meta()
  root <- create_project()
  old_wd <- setwd(root)
  on.exit(setwd(old_wd), add = TRUE)
  update_citations(ignore = c("a", "foo*"))
  expect_identical(visited$paths, "./.")
})

test_that("update_citations ignores directories and subdirectories", {
  visited <- mock_citation_meta()
  root <- create_project()
  update_citations(root, ignore = c("a", "foo"))
  expect_identical(visited_folders(visited, root), c(".", "foobar"))
})

test_that("update_citations ignores files", {
  visited <- mock_citation_meta()
  root <- create_project()
  update_citations(root, ignore = c("README.md", "a/README.md"))
  expect_identical(
    visited_folders(visited, root),
    sort(c("a/b", "foo/x", "foobar"))
  )
})

test_that("update_citations supports glob patterns", {
  visited <- mock_citation_meta()
  root <- create_project()
  update_citations(root, ignore = c("*/index.*", "foo*"))
  expect_identical(visited_folders(visited, root), c(".", "a"))
})

test_that("update_citations warns when everything is ignored", {
  visited <- mock_citation_meta()
  root <- create_project()
  expect_warning(
    update_citations(root, ignore = "*"),
    "no relevant files found"
  )
  expect_length(visited$paths, 0)
})

test_that("update_citations validates `ignore`", {
  mock_citation_meta()
  root <- create_project()
  expect_error(
    update_citations(root, ignore = 1),
    "`ignore` must be a character vector"
  )
  expect_error(
    update_citations(root, ignore = NA_character_),
    "`ignore` must not contain missing values"
  )
})
