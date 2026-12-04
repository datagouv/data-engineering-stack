# slim: no bundled providers, so uv.lock of the DAGs describes the whole environment
FROM apache/airflow:slim-3.2.1-python3.12

USER root

# MySQL key rotation (https://dev.mysql.com/doc/refman/8.0/en/checking-gpg-signature.html)
# RUN apt-key adv --keyserver keyserver.ubuntu.com --recv-keys A8D3785C

RUN apt-get update -y
RUN apt-get install git -y
RUN apt-get install lftp -y
RUN apt-get install zip -y
RUN apt-get install wget -y
RUN apt-get install p7zip-full -y
RUN apt-get install nano -y
RUN apt-get install jq -y
RUN apt-get install libmagic1 -y

USER airflow
# Install the locked dependencies of the DAGs into the image's virtualenv (--active).
# --locked: fail if uv.lock is out of date with pyproject.toml.
# --inexact: don't uninstall pip and uv, which the image has but uv.lock doesn't.
# The last check fails the build if uv.lock has another Airflow version than the image.
COPY dags/datagouvfr_data_pipelines/pyproject.toml dags/datagouvfr_data_pipelines/uv.lock ./
RUN uv sync --locked --no-default-groups --no-install-project --inexact --active --no-cache \
 # fail on conflicting dependencies in the virtualenv
 && uv pip check \
 && python -c "import os, airflow; assert airflow.__version__ == os.environ['AIRFLOW_VERSION'], airflow.__version__"
