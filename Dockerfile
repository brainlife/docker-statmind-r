FROM rocker/r-ver:4.4.2

# Libraries Workbench (wb_command) and the R packages need at runtime/build time.
RUN apt-get update && apt-get install -y --no-install-recommends \
      unzip curl ca-certificates \
      libgl1 libglu1-mesa libopengl0 libegl1 libxkbcommon0 libfontconfig1 libfreetype6 \
      libcurl4-openssl-dev libssl-dev libxml2-dev libpng-dev libtiff-dev libjpeg-dev \
      libharfbuzz-dev libfribidi-dev libuv1-dev \
      libgl1-mesa-dev libglu1-mesa-dev libx11-dev libfreetype6-dev \
    && rm -rf /var/lib/apt/lists/*

# Connectome Workbench 2.0.1 (provides wb_command, used by ciftiTools). The zip is checked
# against its sha256 so a changed download fails the build.
ARG WB_SHA256=2a58b075132d63cf94af45d2ede77cc000becb68a3a7f553d13774fda6e7391b
RUN mkdir -p /opt/workbench && cd /opt \
    && curl -fsSL -o wb.zip https://www.humanconnectome.org/storage/app/media/workbench/workbench-linux64-v2.0.1.zip \
    && echo "${WB_SHA256}  wb.zip" | sha256sum -c - \
    && unzip -q wb.zip -d /opt/workbench-unzip \
    && cp -a /opt/workbench-unzip/*/. /opt/workbench/ \
    && rm -rf wb.zip /opt/workbench-unzip
ENV PATH="/opt/workbench/bin_linux64:${PATH}"

# CRAN packages come from rocker/r-ver's date-fixed Posit Package Manager snapshot
# (2025-02-27; the default repos option), so rebuilds get the same versions.
# This list is the tool packages, every dependency of the three pinned packages, and
# fastICA + pesel (fMRIscrub Suggests; pscrub() needs them).
RUN Rscript -e 'pkgs <- c("remotes", "RNifti", "jsonlite", "ggplot2", "testthat", \
        "matrixStats", "fields", "gifti", "htmltools", "oro.nifti", "RColorBrewer", \
        "rgl", "viridisLite", "xml2", "e1071", "robustbase", \
        "fastICA", "pesel"); \
      install.packages(pkgs); \
      stopifnot(all(pkgs %in% rownames(installed.packages())))'

# Pinned StatMIND packages (their dependencies were installed above, so dependencies = FALSE).
# The 2025 snapshot predates fMRItools 0.10.1 and fMRIscrub 0.15.2, so those two are
# fetched from current CRAN, which keeps its archive. ciftiTools 0.22.0 is not on CRAN
# (CRAN has 0.21.1); it is installed from GitHub, pinned by commit SHA (= tag v0.22.0).
RUN Rscript -e 'remotes::install_version("fMRItools", version = "0.10.1", \
        repos = "https://cloud.r-project.org", dependencies = FALSE); \
      remotes::install_github("mandymejia/ciftiTools@94ab4d0c52e56b2a07c32d93847757aa10c4d7e7", dependencies = FALSE); \
      remotes::install_version("fMRIscrub", version = "0.15.2", \
        repos = "https://cloud.r-project.org", dependencies = FALSE)'

# Tell ciftiTools where Workbench lives
RUN echo 'if (requireNamespace("ciftiTools", quietly = TRUE)) ciftiTools::ciftiTools.setOption("wb_path", "/opt/workbench")' \
      >> /usr/local/lib/R/etc/Rprofile.site

# Build fails if anything above is broken
COPY check.R /opt/check.R
RUN Rscript /opt/check.R
