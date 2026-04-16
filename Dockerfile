# bulkrna-Bioc-stage2（中间镜像）：在 bulkrna-Bioc-stage1 上安装 Bioconductor 富集栈（clusterProfiler / enrichplot / Reactome 链）。
# 完整 bulk-bioc + survival 需再构建 bulkrna-Bioc（基于本镜像，装 CRAN 钉版）。
# 依赖链：bulkrna-base → bulkrna-bioc-stage1 → 本镜像 → bulkrna-Bioc。
#
# 构建示例：
#   cd /home/ubuntu/zhaoyiran/TOOL-Dockerfile/bulkRNA/bulkrna-Bioc-stage1 && docker build -t quay.io/1733295510/bulkrna-bioc-stage1:V1.0.1 .
#   cd /home/ubuntu/zhaoyiran/TOOL-Dockerfile/bulkRNA/bulkrna-Bioc-stage2 && docker build -t quay.io/1733295510/bulkrna-bioc-stage2:V1.0.1 .

ARG STAGE1_IMAGE=quay.io/1733295510/bulkrna-bioc-stage1:V1.1
FROM ${STAGE1_IMAGE}

LABEL maintainer="1733295510 <1733295510@qq.com>"
LABEL org.opencontainers.image.title="bulkRNA-Bioc-stage2"
LABEL org.opencontainers.image.description="Intermediate: stage1 + libglpk + Bioc 3.20 enrichment (clusterProfiler, enrichplot, reactome.db, graphite, ReactomePA). No survival/CRAN pin stack."

ENV DEBIAN_FRONTEND=noninteractive
ENV LANG=C.UTF-8
ENV LC_ALL=C.UTF-8

ARG R_INSTALL_NCPUS=4
ENV R_INSTALL_NCPUS=${R_INSTALL_NCPUS}

ENV P3M_CRAN_URL=https://p3m.dev/cran/__linux__/noble/latest

USER root
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
    libglpk40 \
 && rm -rf /var/lib/apt/lists/*

# 以下每层 BiocManager::install 仅指定一个 Bioconductor 包名。
# version='3.20' 仅用于选择 Bioconductor 3.20 仓库 URL，并非下载名为「Bioconductor」的独立包；也不重复安装 BiocManager（父链已含）。
# base-image-Bioconductor 仅显式装 BiocManager/remotes；bulkrna-bioc-stage1 亦未含 clusterProfiler/富集栈，此处为首次安装。
RUN R -e "options(timeout = max(7200, getOption('timeout'))); \
  nc <- suppressWarnings(as.integer(Sys.getenv('R_INSTALL_NCPUS', '4'))); \
  nc <- if (is.na(nc) || nc < 1L) 1L else nc; \
  options(Ncpus = nc); \
  repos <- BiocManager::repositories(version = '3.20'); \
  repos['CRAN'] <- Sys.getenv('P3M_CRAN_URL'); \
  options(repos = repos); \
  stopifnot(packageVersion('ggplot2') == '3.5.2'); \
  BiocManager::install('clusterProfiler', version = '3.20', ask = FALSE, update = FALSE, Ncpus = 1L); \
  stopifnot(packageVersion('ggplot2') == '3.5.2')"

RUN R -e "options(timeout = max(7200, getOption('timeout'))); \
  nc <- suppressWarnings(as.integer(Sys.getenv('R_INSTALL_NCPUS', '4'))); \
  nc <- if (is.na(nc) || nc < 1L) 1L else nc; \
  options(Ncpus = nc); \
  repos <- BiocManager::repositories(version = '3.20'); \
  repos['CRAN'] <- Sys.getenv('P3M_CRAN_URL'); \
  options(repos = repos); \
  stopifnot(packageVersion('ggplot2') == '3.5.2'); \
  BiocManager::install('enrichplot', version = '3.20', ask = FALSE, update = FALSE, Ncpus = 1L); \
  stopifnot(packageVersion('ggplot2') == '3.5.2')"

RUN R -e "options(timeout = max(7200, getOption('timeout'))); \
  nc <- suppressWarnings(as.integer(Sys.getenv('R_INSTALL_NCPUS', '4'))); \
  nc <- if (is.na(nc) || nc < 1L) 1L else nc; \
  options(Ncpus = nc); \
  repos <- BiocManager::repositories(version = '3.20'); \
  repos['CRAN'] <- Sys.getenv('P3M_CRAN_URL'); \
  options(repos = repos); \
  stopifnot(packageVersion('ggplot2') == '3.5.2'); \
  BiocManager::install('reactome.db', version = '3.20', ask = FALSE, update = FALSE, Ncpus = 1L); \
  stopifnot(packageVersion('ggplot2') == '3.5.2')"

RUN R -e "options(timeout = max(7200, getOption('timeout'))); \
  nc <- suppressWarnings(as.integer(Sys.getenv('R_INSTALL_NCPUS', '4'))); \
  nc <- if (is.na(nc) || nc < 1L) 1L else nc; \
  options(Ncpus = nc); \
  repos <- BiocManager::repositories(version = '3.20'); \
  repos['CRAN'] <- Sys.getenv('P3M_CRAN_URL'); \
  options(repos = repos); \
  stopifnot(packageVersion('ggplot2') == '3.5.2'); \
  BiocManager::install('graphite', version = '3.20', ask = FALSE, update = FALSE, Ncpus = 1L); \
  stopifnot(packageVersion('ggplot2') == '3.5.2')"

RUN R -e "options(timeout = max(7200, getOption('timeout'))); \
  nc <- suppressWarnings(as.integer(Sys.getenv('R_INSTALL_NCPUS', '4'))); \
  nc <- if (is.na(nc) || nc < 1L) 1L else nc; \
  options(Ncpus = nc); \
  repos <- BiocManager::repositories(version = '3.20'); \
  repos['CRAN'] <- Sys.getenv('P3M_CRAN_URL'); \
  options(repos = repos); \
  stopifnot(packageVersion('ggplot2') == '3.5.2'); \
  BiocManager::install('ReactomePA', version = '3.20', ask = FALSE, update = FALSE, Ncpus = 1L); \
  stopifnot(packageVersion('ggplot2') == '3.5.2')"

RUN R -e "\
  suppressPackageStartupMessages({\
    library(SummarizedExperiment);\
    library(DESeq2);\
    library(limma);\
    library(clusterProfiler);\
    library(enrichplot);\
    library(ReactomePA);\
    library(GSVA);\
    library(GSEABase);\
    library(biomaRt);\
    library(ComplexHeatmap);\
    library(org.Hs.eg.db);\
  });\
  stopifnot(packageVersion('ggplot2') == '3.5.2');\
  cat('bulkRNA-Bioc-stage2 OK: clusterProfiler', as.character(packageVersion('clusterProfiler')), \
      ' ReactomePA', as.character(packageVersion('ReactomePA')), \
      ' ggplot2', as.character(packageVersion('ggplot2')), '\n')\
"

WORKDIR /work
