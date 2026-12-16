from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.bash import BashOperator


DBT_PROJECT_DIR = "/opt/airflow/dbt/my_bi_project"
DBT_PROFILES_DIR = "/opt/airflow/.dbt"


with DAG(
    dag_id="trivio_avia_search_results_segments_hourly",
    start_date=datetime(2026, 12, 1),
    schedule="23 * * * *",
    catchup=False,
    max_active_runs=1,
    default_args={
        "owner": "airflow",
        "depends_on_past": False,
        "retries": 2,
        "retry_delay": timedelta(minutes=5),
        "execution_timeout": timedelta(minutes=30),
    },
    tags=["trivio", "dbt", "avia_search_results_segments"],
) as dag:

    dbt_run_segments = BashOperator(
        task_id="dbt_run_avia_search_results_segments",
        bash_command=(
            f"cd {DBT_PROJECT_DIR} && "
            f"/home/airflow/.local/bin/dbt run "
            f"--no-partial-parse "
            f"--select avia_search_results_segments "
            f"--profiles-dir {DBT_PROFILES_DIR}"
        ),
    )
