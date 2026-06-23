FROM rocker/tidyverse:4.4.3

WORKDIR /project
COPY . .

CMD ["Rscript", "scripts/run_pipeline.R"]
