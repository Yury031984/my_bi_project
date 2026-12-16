from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.bash import BashOperator

default_args = {
    'owner': 'airflow',
    'depends_on_past': False,
    'retries': 2,
    'retry_delay': timedelta(minutes=5),
}
    
with DAG(
    dag_id='trivio_avia_search_results_hourly',
    default_args=default_args,
    schedule='25 * * * *',
    start_date=datetime(2026, 12, 1),
    catchup=False,
    max_active_runs=1,
    tags=['trivio', 'dbt', 'avia_search_results'],
) as dag:

    dbt_run_avia_search_results = BashOperator(
        task_id='dbt_run_avia_search_results',
        bash_command=(
            'cd /opt/***/dbt/my_bi_project && '
            '/home/***/.local/bin/dbt run '
            '--no-partial-parse '
            '--select avia_search_results '
            '--profiles-dir /opt/***/.dbt'
        ),
    )
