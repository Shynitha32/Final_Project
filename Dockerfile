FROM rocker/tidyverse:4.5.1 AS base

RUN apt-get update && apt-get install -y libnode-dev

RUN mkdir /home/rstudio/project
WORKDIR /home/rstudio/project

RUN mkdir -p renv
COPY renv.lock renv.lock
COPY .Rprofile .Rprofile
COPY renv/activate.R renv/activate.R
COPY renv/settings.json renv/settings.json

RUN mkdir renv/.cache
ENV RENV_PATHS_CACHE=renv/.cache

RUN Rscript -e "renv::restore(prompt = FALSE)"

###### DO NOT EDIT STAGE 1 BUILD LINES ABOVE ######

FROM rocker/tidyverse:4.5.1

RUN apt-get update && apt-get install -y libnode-dev

RUN mkdir /home/rstudio/project

WORKDIR /home/rstudio/project
COPY --from=base /home/rstudio/project .

###### DO NOT EDIT STAGE 2 BUILD LINES ABOVE ######

COPY Makefile .
COPY report_combined.Rmd .
COPY render_combined_report.R .

RUN mkdir -p data table/code table/output figure/code figure/output report

COPY data/data.rds data/

COPY table/code/ table/code/
COPY table/report_table.Rmd table/

COPY figure/code/ figure/code/
COPY figure/report_figure.Rmd figure/

CMD make report_combined.html && mv report_combined.html report/