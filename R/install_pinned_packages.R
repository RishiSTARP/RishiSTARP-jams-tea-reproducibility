# Install documented core package versions for the clean R 4.6.2 reproduction.
if (getRversion() != "4.6.2") stop("Reproduction requires R 4.6.2; found ", getRversion())
if (!requireNamespace("remotes", quietly=TRUE)) install.packages("remotes", repos="https://cloud.r-project.org")

install_exact <- c(readxl="1.6.0", lavaan="0.7-4", psych="2.6.9")
for (pkg in names(install_exact)) {
  message("Installing pinned ", pkg, " ", install_exact[[pkg]])
  remotes::install_version(pkg, version=unname(install_exact[[pkg]]),
    repos="https://cloud.r-project.org", upgrade="never",
    dependencies=c("Depends","Imports","LinkingTo"))
}

# semTools and readr are required, but their exact versions were not preserved
# in the archived source run. Install current compatible releases and record them.
for (pkg in c("semTools","readr")) {
  if (!requireNamespace(pkg, quietly=TRUE)) {
    install.packages(pkg, repos="https://cloud.r-project.org",
      dependencies=c("Depends","Imports","LinkingTo"))
  }
}
actual <- vapply(c(names(install_exact),"semTools","readr"),
  function(p) as.character(utils::packageVersion(p)), character(1))
expected_display <- c(readxl="1.6.0", lavaan="0.7.4", psych="2.6.9")
check <- data.frame(package=names(actual), actual=unname(actual),
  historically_pinned=names(actual) %in% names(expected_display),
  expected=ifelse(names(actual) %in% names(expected_display),
    expected_display[names(actual)], NA_character_),
  matches=ifelse(names(actual) %in% names(expected_display),
    unname(actual)==unname(expected_display[names(actual)]), NA))
print(check)
if (!all(check$matches[check$historically_pinned])) stop("A historically pinned package version differs.")
write.csv(check, "R_package_version_check.csv", row.names=FALSE)
print(sessionInfo())
