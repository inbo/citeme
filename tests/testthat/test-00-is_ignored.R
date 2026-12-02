paths <- c(
  "README.md",
  "a/README.md",
  "a/b/index.md",
  "foobar/DESCRIPTION",
  "foo/x/index.qmd"
)

test_that("is_ignored returns FALSE without patterns or paths", {
  expect_identical(is_ignored(paths), logical(5))
  expect_identical(is_ignored(character(0), "a"), logical(0))
})

test_that("is_ignored ignores directories and their subdirectories", {
  expect_identical(
    is_ignored(paths, c("foo", "a/b")),
    c(FALSE, FALSE, TRUE, FALSE, TRUE)
  )
  # `a` covers `a/README.md` and the nested `a/b/index.md`
  expect_identical(
    is_ignored(paths, "a"),
    c(FALSE, TRUE, TRUE, FALSE, FALSE)
  )
})

test_that("is_ignored does not treat a directory as a prefix", {
  # `foo` must not match `foobar`
  expect_false(is_ignored("foobar/DESCRIPTION", "foo"))
})

test_that("is_ignored ignores individual files", {
  expect_identical(
    is_ignored(paths, "a/README.md"),
    c(FALSE, TRUE, FALSE, FALSE, FALSE)
  )
  expect_identical(
    is_ignored(paths, "README.md"),
    c(TRUE, FALSE, FALSE, FALSE, FALSE)
  )
})

test_that("is_ignored supports glob patterns", {
  expect_identical(
    is_ignored(paths, "*/README.md"),
    c(FALSE, TRUE, FALSE, FALSE, FALSE)
  )
  expect_identical(
    is_ignored(paths, "foo*"),
    c(FALSE, FALSE, FALSE, TRUE, TRUE)
  )
  expect_identical(
    is_ignored(paths, "index.?md"),
    logical(5)
  )
  expect_identical(
    is_ignored(paths, "*/index.*"),
    c(FALSE, FALSE, TRUE, FALSE, TRUE)
  )
})

test_that("is_ignored normalises the patterns", {
  expected <- c(FALSE, TRUE, TRUE, FALSE, FALSE)
  expect_identical(is_ignored(paths, "./a"), expected)
  expect_identical(is_ignored(paths, "a/"), expected)
  expect_identical(is_ignored(paths, "./a/"), expected)
  expect_identical(
    is_ignored(paths, "a\\b"),
    c(FALSE, FALSE, TRUE, FALSE, FALSE)
  )
})
