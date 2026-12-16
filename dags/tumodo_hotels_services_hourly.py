from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.bash import BashOperator


DBT_PROJECT_DIR = "/opt/airflow/dbt/my_bi_project"
DBT_PROFILES_DIR = "/opt/airflow/.dbt"


with DAG(
    dag_id="tumodo_hotels_services_hourly",
    start_date=datetime(2026, 1, 1),
    schedule="35 * * * *",
    catchup=False,
    max_active_runs=1,
    default_args={
        "retries": 2,
        "retry_delay": timedelta(minutes=5),
        "execution_timeout": timedelta(minutes=15),
    },
    tags=["tumodo", "dbt", "hotels_services"],
) as dag:

    run_dbt_hotels_services = BashOperator(
        task_id="dbt_run_hotels_services",
        bash_command=(
            f"cd {DBT_PROJECT_DIR} && "
            f"/home/airflow/.local/bin/dbt run --no-partial-parse --select tumodo_hotels_services --profiles-dir {DBT_PROFILES_DIR}"
        ),
    )
