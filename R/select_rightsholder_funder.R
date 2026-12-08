#' @title Select the rights holder, funder or publisher
#' Select the rights holder, funder or publisher from an organisation object.
#' Returns the defaults set by the organisation when none are selected.
#' @param org Organisation object.
#' Defaults to organisation object created from the current working directory.
#' @param type Character, either `"rightsholder"`, `"funder"` or `"publisher"`
#' @return A list with the selected names and the updated organisation object
#' @export
#' @family organisation
select_rightsholder_funder <- function(
  org = org_list$new()$read("."),
  type = c("rightsholder", "funder", "publisher")
) {
  type <- match.arg(type)
  available <- org$get_default_name
  selection <- character(0)
  fmt <- "Add a %s?"
  while (
    length(available) > 0 &&
      isTRUE(ask_yes_no(sprintf(fmt = fmt, type), default = FALSE))
  ) {
    fmt <- "Add another %s?"
    c(paste("default", type), available, paste("other", type)) |>
      menu_first(title = sprintf("Select a %s:", type)) -> selected
    if (selected > 1) {
      if (selected > length(available) + 1) {
        current <- get_available_organisations()
        org <- org$add_item(new_org_item(
          languages = current$languages,
          licenses = current$licenses
        ))
        available <- org$get_default_name
      }
      selection <- c(selection, names(available)[selected - 1])
    } else {
      selection <- ifelse(
        type == "rightsholder",
        org$get_default_rightsholder,
        ifelse(
          type == "funder",
          org$get_default_funder,
          org$get_default_publisher
        )
      )
    }
  }
  if (length(selection) == 0) {
    selection <- ifelse(
      type == "rightsholder",
      org$get_default_rightsholder,
      ifelse(
        type == "funder",
        org$get_default_funder,
        org$get_default_publisher
      )
    )
  }
  return(list(selection = selection, org = org))
}
