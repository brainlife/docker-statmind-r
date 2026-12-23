<h1 align="center">statmind-r</h1>

<p align="center">
  A container image with R and the StatMIND lab's fMRI packages (fMRIscrub, ciftiTools, fMRItools) and Connectome Workbench, for brainlife.io Apps.
</p>

<p align="center">
  <a href="https://hub.docker.com/r/brainlife/statmind-r"><img src="https://img.shields.io/badge/image-brainlife%2Fstatmind--r%3A2027.01-2b6cb0" alt="brainlife/statmind-r:2027.01"></a>
  <a href="https://github.com/mandymejia/fMRIscrub"><img src="https://img.shields.io/badge/fMRIscrub-0.15.2-orange" alt="fMRIscrub 0.15.2"></a>
  <a href="https://www.r-project.org/"><img src="https://img.shields.io/badge/R-4.4.2-blue" alt="R 4.4.2"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3-lightgrey" alt="GPL-3 license"></a>
</p>

This repository builds the image `brainlife/statmind-r`. It is not an App: it is the software environment that
brainlife.io Apps built on the StatMIND lab's R packages run in. Each tag pins every version, so an App that
names a tag always runs with the same software.

## What is inside (tag `2027.01`)

| Software | Version | Source |
|---|---|---|
| R | 4.4.2 | base image `rocker/r-ver:4.4.2` |
| [fMRIscrub](https://github.com/mandymejia/fMRIscrub) | 0.15.2 | CRAN (pinned with `remotes::install_version`) |
| [fMRItools](https://cran.r-project.org/package=fMRItools) | 0.10.1 | CRAN (pinned with `remotes::install_version`) |
| [ciftiTools](https://github.com/mandymejia/ciftiTools) | 0.22.0 | GitHub, commit `94ab4d0c52e56b2a07c32d93847757aa10c4d7e7` (the v0.22.0 release; CRAN has 0.21.1) |
| [Connectome Workbench](https://www.humanconnectome.org/software/connectome-workbench) | 2.0.1 | `workbench-linux64-v2.0.1.zip`, checked against its sha256; `wb_command` is on `PATH` |
| Other R packages | snapshot of 2025-02-27 | the dated Posit Package Manager snapshot that `rocker/r-ver:4.4.2` uses |

The other R packages are RNifti, jsonlite, ggplot2, testthat, remotes, the dependencies of the three StatMIND
packages (matrixStats, fields, gifti, htmltools, oro.nifti, RColorBrewer, rgl, viridisLite, xml2, e1071,
robustbase), and fastICA and pesel, which fMRIscrub's projection scrubbing (`pscrub()`) needs.

ciftiTools is pointed at Workbench (`/opt/workbench`) in `/usr/local/lib/R/etc/Rprofile.site`, so CIFTI files
can be read and written without any setup. INLA is not in this tag.

## Using it in an App

Name the tag in the App's `main` and run R through Singularity/Apptainer, which pulls the image from Docker Hub:

```bash
#!/bin/bash
#PBS -l nodes=1:ppn=4,vmem=16gb,walltime=2:00:00
set -e

IMAGE=docker://brainlife/statmind-r:2027.01

# Call Rscript directly (no 'bash -c'): some clusters' singularity wrapper re-splits arguments.
singularity exec -e "$IMAGE" Rscript "$(dirname "$0")/run.R"
```

`run.R` reads `config.json` from the task folder and writes the outputs there. To try commands by hand:

```bash
singularity exec -e docker://brainlife/statmind-r:2027.01 Rscript -e 'packageVersion("fMRIscrub")'
docker run --rm --platform linux/amd64 brainlife/statmind-r:2027.01 wb_command -version
```

The image is built for `linux/amd64`; on an Apple-silicon Mac, Docker runs it under emulation.

## Building and checking locally

```bash
docker build --platform linux/amd64 -t brainlife/statmind-r:2027.01 .
docker run --rm --platform linux/amd64 brainlife/statmind-r:2027.01 Rscript /opt/check.R
```

`check.R` loads every package, checks the pinned versions of fMRIscrub, ciftiTools and fMRItools, checks that
`wb_command` is on the path, writes and reads back a CIFTI file through Workbench, and runs `pscrub()` on random
data. It prints `OK` on success. It also runs as the last step of the build, so a broken build fails, and the
GitHub workflow in `.github/workflows/build.yml` builds the image and runs it on every push and pull request.

## Apps that use it

- [brainlife/app-statmind-fmriscrub](https://github.com/brainlife/app-statmind-fmriscrub): flags outlying fMRI
  timepoints with fMRIscrub and writes spike regressors, a report and, optionally, cleaned data.

## Citing

If you use an App built on this image, please cite the packages it uses:

- Mejia AF, Nebel MB, Eloyan A, Caffo B, Lindquist MA. PCA leverage: outlier detection for high-dimensional functional magnetic resonance imaging data. *Biostatistics* 18(3):521–536 (2017). [doi:10.1093/biostatistics/kxw050](https://doi.org/10.1093/biostatistics/kxw050)
- Pham DD, McDonald D, Ding L, Nebel MB, Mejia A. Less is more: balancing noise reduction and data retention in fMRI with data-driven scrubbing. *NeuroImage* 119972 (2023).
- Pham DD, Muschelli J, Mejia AF. ciftiTools: A package for reading, writing, visualizing and manipulating CIFTI files in R. *NeuroImage* 250 (2022). [doi:10.1016/j.neuroimage.2022.118877](https://doi.org/10.1016/j.neuroimage.2022.118877)
- Marcus et al. Informatics and Data Mining Tools and Strategies for the Human Connectome Project. *Frontiers in Neuroinformatics* 5 (2011). [doi:10.3389/fninf.2011.00004](https://doi.org/10.3389/fninf.2011.00004)
- Hayashi S, Caron BA, Heinsfeld AS, et al. brainlife.io: a decentralized and open-source cloud platform to support neuroscience research. *Nature Methods* 21:809–813 (2024). [doi:10.1038/s41592-024-02237-2](https://doi.org/10.1038/s41592-024-02237-2)
- Avesani P, McPherson B, Hayashi S, et al. The open diffusion data derivatives, brain data upcycling via integrated publishing of derivatives and reproducible open cloud services. *Scientific Data* 6:69 (2019). [doi:10.1038/s41597-019-0073-y](https://doi.org/10.1038/s41597-019-0073-y)

The fMRIscrub and ciftiTools entries are the ones printed by `citation("fMRIscrub")` and `citation("ciftiTools")`
inside the image.

## Authors

**fMRIscrub, ciftiTools and fMRItools:** the StatMIND lab (Amanda Mejia). **Connectome Workbench:** the Human
Connectome Project.

**Image:** maintained by the brainlife.io team: Franco Pestilli.

## Funding

[![Wellcome-226486/Z/22/Z](https://img.shields.io/badge/Wellcome-226486%2FZ%2F22%2FZ-purple.svg)](https://wellcome.org/)
[![NIH-NINDS-U24NS140384](https://img.shields.io/badge/NIH_NINDS-U24NS140384-green.svg)](https://reporter.nih.gov/project-details/11261037)
[![NIH-NINDS-UM1NS132207](https://img.shields.io/badge/NIH_NINDS-UM1NS132207-green.svg)](https://reporter.nih.gov/project-details/11411328)
[![NIH-NIBIB-R01EB029272](https://img.shields.io/badge/NIH_NIBIB-R01EB029272-green.svg)](https://reporter.nih.gov/project-details/10262925)
[![NIH-NIBIB-R01EB030896](https://img.shields.io/badge/NIH_NIBIB-R01EB030896-green.svg)](https://reporter.nih.gov/project-details/10428625)
[![NIH-NIMH-R01MH126699](https://img.shields.io/badge/NIH_NIMH-R01MH126699-green.svg)](https://reporter.nih.gov/project-details/10460628)
[![NIH-NIDCD-R01DC020088](https://img.shields.io/badge/NIH_NIDCD-R01DC020088-green.svg)](https://reporter.nih.gov/project-details/11140284)
[![NSF-BCS-1734853](https://img.shields.io/badge/NSF_BCS-1734853-blue.svg)](https://www.nsf.gov/awardsearch/showAward?AWD_ID=1734853)
[![NSF-BCS-2203524](https://img.shields.io/badge/NSF_BCS-2203524-blue.svg)](https://www.nsf.gov/awardsearch/showAward?AWD_ID=2203524)
[![NSF-IIS-1636893](https://img.shields.io/badge/NSF_IIS-1636893-blue.svg)](https://www.nsf.gov/awardsearch/showAward?AWD_ID=1636893)
[![NSF-OAC-2148729](https://img.shields.io/badge/NSF_OAC-2148729-blue.svg)](https://www.nsf.gov/awardsearch/showAward?AWD_ID=2148729)
[![NSF-IIS-1912270](https://img.shields.io/badge/NSF_IIS-1912270-blue.svg)](https://www.nsf.gov/awardsearch/showAward?AWD_ID=1912270)
[![NSF-IIS-2148700](https://img.shields.io/badge/NSF_IIS-2148700-blue.svg)](https://www.nsf.gov/awardsearch/showAward?AWD_ID=2148700)
[![NSF-OAC-1916518](https://img.shields.io/badge/NSF_OAC-1916518-blue.svg)](https://www.nsf.gov/awardsearch/showAward?AWD_ID=1916518)

<sub>brainlife.io is publicly funded, and acknowledging that support helps keep it running. This image was developed with support from Wellcome, the U.S. National Institutes of Health (including the BRAIN Initiative BRAIN CONNECTS program: The Axonal Projectome EXchange, U24NS140384, and the Center for Mesoscale Connectomics, UM1NS132207) and the U.S. National Science Foundation.</sub>

## License

[GPL-3](LICENSE), the same as fMRIscrub. Connectome Workbench is distributed under its own licence (GPL-2 or
later), and each R package under its own licence.
