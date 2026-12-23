# docker-statmind-r

Base image for brainlife.io Apps built on the StatMIND (Mejia lab) R packages.
Published as `brainlife/statmind-r`.

## What is inside (tag `2027.01`)

- R 4.4.2 (`rocker/r-ver:4.4.2`)
- Connectome Workbench 2.0.1, `wb_command` on `PATH`; ciftiTools is pointed at it
  in `/usr/local/lib/R/etc/Rprofile.site`. The download is checked against its sha256.
- fMRIscrub 0.15.2 and fMRItools 0.10.1 (pinned versions from CRAN), and ciftiTools 0.22.0, installed from
  GitHub at commit `94ab4d0c52e56b2a07c32d93847757aa10c4d7e7` (the v0.22.0 release; CRAN still has 0.21.1)
- Tool packages from the dated Posit Package Manager snapshot that `rocker/r-ver:4.4.2` uses (2025-02-27), so
  rebuilds get the same versions: RNifti, jsonlite, ggplot2, testthat, remotes, the dependencies of the three
  StatMIND packages, and fastICA and pesel (needed by fMRIscrub's projection scrubbing)

INLA is not in this tag; it will arrive in a later tag.

## Build and check

    docker build --platform linux/amd64 -t brainlife/statmind-r:2027.01 .
    docker run --rm --platform linux/amd64 brainlife/statmind-r:2027.01 Rscript /opt/check.R

`check.R` also runs as the last build step, so a broken build fails. It prints `OK` on success.

## License

GPL-3 (see [LICENSE](LICENSE)), like fMRIscrub.

## Credits

fMRIscrub, ciftiTools and fMRItools are written by the StatMIND lab (Amanda Mejia,
Indiana University). Connectome Workbench is from the Human Connectome Project.
