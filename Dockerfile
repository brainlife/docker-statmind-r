FROM rocker/r-ver:4.4.2

# Libraries Workbench (wb_command) and the R packages need at runtime/build time.
RUN apt-get update && apt-get install -y --no-install-recommends \
      unzip curl ca-certificates \
      libgl1 libglu1-mesa libopengl0 libegl1 libxkbcommon0 libfontconfig1 libfreetype6 \
      libcurl4-openssl-dev libssl-dev libxml2-dev libpng-dev libtiff-dev libjpeg-dev \
      libharfbuzz-dev libfribidi-dev libuv1-dev \
      libgl1-mesa-dev libglu1-mesa-dev libx11-dev libfreetype6-dev \
    && rm -rf /var/lib/apt/lists/*

# Connectome Workbench 2.0.1 (provides wb_command, used by ciftiTools)
RUN mkdir -p /opt/workbench && cd /opt \
    && curl -fsSL -o wb.zip https://www.humanconnectome.org/storage/app/media/workbench/workbench-linux64-v2.0.1.zip \
    && unzip -q wb.zip -d /opt/workbench-unzip \
    && cp -a /opt/workbench-unzip/*/. /opt/workbench/ \
    && rm -rf wb.zip /opt/workbench-unzip
ENV PATH="/opt/workbench/bin_linux64:${PATH}"

# Tools Apps need (current CRAN at build time)
RUN Rscript -e 'options(repos = c(CRAN = "https://cloud.r-project.org")); \
      install.packages(c("remotes", "RNifti", "jsonlite", "ggplot2", "testthat")); \
      stopifnot(all(c("remotes", "RNifti", "jsonlite", "ggplot2", "testthat") %in% rownames(installed.packages())))'

# Pinned StatMIND packages. ciftiTools 0.22.0 is not on CRAN (CRAN has 0.21.1),
# so it is installed from its GitHub release tag; the other two come from CRAN.
RUN Rscript -e 'options(repos = c(CRAN = "https://cloud.r-project.org")); \
      remotes::install_version("fMRItools", version = "0.10.1"); \
      remotes::install_github("mandymejia/ciftiTools@v0.22.0"); \
      remotes::install_version("fMRIscrub", version = "0.15.2")'

# Tell ciftiTools where Workbench lives
RUN echo 'if (requireNamespace("ciftiTools", quietly = TRUE)) ciftiTools::ciftiTools.setOption("wb_path", "/opt/workbench")' \
      >> /usr/local/lib/R/etc/Rprofile.site

# Build fails if anything above is broken
COPY check.R /opt/check.R
RUN Rscript /opt/check.R
