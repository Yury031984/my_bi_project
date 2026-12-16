from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.bash import BashOperator

DBT_BIN = "/home/airflow/.local/bin/dbt"
DBT_PROJECT_DIR = "/opt/airflow/dbt/my_bi_project"
DBT_PROFILES_DIR = "/opt/airflow/.dbt"

default_args = {
    "owner": "data-engineering",
    "depends_on_past": False,
    "retries": 1,
    "retry_delay": timedelta(minutes=10),
}

with DAG(
    dag_id="tumodo_data_quality_checks",
    default_args=default_args,
    start_date=datetime(2026, 1, 1),
    schedule="30 5 * * *",
    catchup=False,
    max_active_runs=1,
    tags=["tumodo", "dbt", "quality"],
) as dag:
    run_tumodo_dq = BashOperator(
        task_id="run_tumodo_data_quality_checks",
        bash_command=(
            f"cd {DBT_PROJECT_DIR} && "
            f"{DBT_BIN} run --no-partial-parse "
            f"--select tumodo_data_quality_checks "
            f"--profiles-dir {DBT_PROFILES_DIR}"
        ),
        env={"DBT_PARTIAL_PARSE": "false"},
        append_env=True,
    )
