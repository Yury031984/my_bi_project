from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.bash import BashOperator


DBT_PROJECT_DIR = "/opt/airflow/dbt/my_bi_project"
DBT_PROFILES_DIR = "/opt/airflow/.dbt"


with DAG(
    dag_id="bi_otdel_razvitiya_t_kam_transactions_hourly",
    start_date=datetime(2026, 1, 1),
    schedule="27 * * * *",
    catchup=False,
    max_active_runs=1,
    default_args={
        "retries": 2,
        "retry_delay": timedelta(minutes=5),
        "execution_timeout": timedelta(hours=2),
    },
    tags=["bi", "dbt", "otdel_razvitiya_t_kam_transactions"],
) as dag:

    run_dbt_otdel_razvitiya = BashOperator(
        task_id="dbt_run_otdel_razvitiya_t_kam_transactions",
        bash_command=(
            f"cd {DBT_PROJECT_DIR} && "
            f"/home/airflow/.local/bin/dbt run --no-partial-parse --select bi_otdel_razvitiya_t_kam_transactions --profiles-dir {DBT_PROFILES_DIR}"
        ),
    )
