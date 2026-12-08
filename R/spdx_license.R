#' @importFrom tools analyze_license
spdx_license <- function(license) {
  spdx_license <- analyze_license(license)
  if (
    package_version(paste(version$major, version$minor, sep = ".")) <
      package_version("4.6.0")
  ) {
    return(
      list(
        license = spdx_license$components,
        notes = "Checking SPDX license is only available from R 4.6.0"
      )
    )
  }
  if (spdx_license$spdx != "") {
    return(list(license = spdx_license$spdx, notes = character(0)))
  }
  return(
    list(
      license = spdx_license$components,
      notes = paste(
        "We could not convert the license in a valid SPDX identifier.",
        "Use the code below to check the licenses in your organisation.",
        "```",
        "my_org <- citeme::org_list$new()$read()",
        "names(my_org$get_allowed_licenses(type = \"all\"))",
        "```",
        sep = "\n"
      )
    )
  )
}
