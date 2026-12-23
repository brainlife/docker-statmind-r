# docker-statmind-r

Base image for brainlife.io Apps built on the StatMIND (Mejia lab) R packages.
Published as `brainlife/statmind-r`.

## What is inside (tag `2027.01`)

- R 4.4.2 (`rocker/r-ver:4.4.2`)
- Connectome Workbench 2.0.1, `wb_command` on `PATH`; ciftiTools is pointed at it
  in `/usr/local/lib/R/etc/Rprofile.site`
- fMRIscrub 0.15.2, ciftiTools 0.22.0, fMRItools 0.10.1 (pinned; ciftiTools 0.22.0 is installed from its
  GitHub release tag because CRAN still has 0.21.1)
- RNifti, jsonlite, ggplot2, testthat, remotes (current CRAN at build time)

INLA is not in this tag; it will arrive in a later tag.

## Build and check

    docker build --platform linux/amd64 -t brainlife/statmind-r:2027.01 .
    docker run --rm --platform linux/amd64 brainlife/statmind-r:2027.01 Rscript /opt/check.R

`check.R` also runs as the last build step, so a broken build fails. It prints `OK` on success.

## Credits

fMRIscrub, ciftiTools and fMRItools are written by the StatMIND lab (Amanda Mejia,
Indiana University). Connectome Workbench is from the Human Connectome Project.
