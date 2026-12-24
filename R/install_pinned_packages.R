# Install exact package versions used by the archived R 4.6.2 run.
if (getRversion() != "4.6.2") stop("Exact reproduction requires R 4.6.2; found ",getRversion())
if (!requireNamespace("remotes",quietly=TRUE)) install.packages("remotes",repos="https://cloud.r-project.org")
versions <- c(readxl="1.6.0",lavaan="0.7-4",semTools="0.5-10",psych="2.6.9",readr="2.2.0")
for (pkg in names(versions)) {
  message("Installing ",pkg," ",versions[[pkg]])
  remotes::install_version(pkg,version=unname(versions[[pkg]]),
    repos="https://cloud.r-project.org",upgrade="never",
    dependencies=c("Depends","Imports","LinkingTo"))
}
actual <- vapply(names(versions),function(p) as.character(utils::packageVersion(p)),character(1))
check <- data.frame(package=names(versions),expected=unname(versions),actual=unname(actual),
                    matches=unname(actual)==unname(versions))
print(check)
if (!all(check$matches)) stop("Pinned package version mismatch.")
print(sessionInfo())
