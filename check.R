# Sanity check for brainlife/statmind-r. Prints OK when everything works.
pkgs <- c("fMRIscrub", "ciftiTools", "fMRItools", "RNifti", "jsonlite", "ggplot2", "testthat", "fastICA", "pesel")
for (p in pkgs) suppressPackageStartupMessages(library(p, character.only = TRUE))

stopifnot(packageVersion("fMRIscrub") == "0.15.2")
stopifnot(packageVersion("ciftiTools") == "0.22.0")
stopifnot(packageVersion("fMRItools") == "0.10.1")
stopifnot(nzchar(Sys.which("wb_command")))

# CIFTI round trip through Workbench
xii <- ciftiTools::as.xifti(
  cortexL = matrix(rnorm(32492 * 5), ncol = 5),
  cortexR = matrix(rnorm(32492 * 5), ncol = 5)
)
f <- tempfile(fileext = ".dtseries.nii")
ciftiTools::write_cifti(xii, f)
stopifnot(ncol(as.matrix(ciftiTools::read_cifti(f))) == 5)

# Projection scrubbing needs fastICA and pesel
set.seed(1)
stopifnot(!is.null(fMRIscrub::pscrub(matrix(rnorm(60 * 500), 60))))

cat("OK\n")
