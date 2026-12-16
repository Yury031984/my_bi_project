from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.bash import BashOperator


DBT_PROJECT_DIR = "/opt/airflow/dbt/my_bi_project"
DBT_PROFILES_DIR = "/opt/airflow/.dbt"


with DAG(
    dag_id="trivio_provider_hotels_hourly",
    start_date=datetime(2026, 1, 1),
    schedule="9 * * * *",
    catchup=False,
    max_active_runs=1,
    default_args={
        "retries": 2,
        "retry_delay": timedelta(minutes=5),
        "execution_timeout": timedelta(minutes=15),
    },
    tags=["trivio", "dbt", "provider_hotels"],
) as dag:

    run_dbt_provider_hotels = BashOperator(
        task_id="dbt_run_provider_hotels",
        bash_command=(
            f"cd {DBT_PROJECT_DIR} && "
            f"/home/airflow/.local/bin/dbt run --no-partial-parse --select provider_hotels --profiles-dir {DBT_PROFILES_DIR}"
        ),
    )
