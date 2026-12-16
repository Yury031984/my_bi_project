from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.bash import BashOperator


DBT_PROJECT_DIR = "/opt/airflow/dbt/my_bi_project"
DBT_PROFILES_DIR = "/opt/airflow/.dbt"


with DAG(
    dag_id="tumodo_company_history_12h",
    start_date=datetime(2026, 1, 1),
    schedule="0 0,12 * * *",
    catchup=False,
    max_active_runs=1,
    default_args={
        "retries": 2,
        "retry_delay": timedelta(minutes=5),
        "execution_timeout": timedelta(minutes=30),
    },
    tags=["tumodo", "dbt", "company_history"],
) as dag:

    run_dbt_company_history = BashOperator(
        task_id="dbt_run_company_history",
        bash_command=(
            f"cd {DBT_PROJECT_DIR} && "
            f"/home/airflow/.local/bin/dbt run --no-partial-parse --select tumodo_company_history --profiles-dir {DBT_PROFILES_DIR}"
        ),
    )
