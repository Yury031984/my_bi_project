from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.bash import BashOperator

default_args = {
    'owner': 'data-engineering',
    'depends_on_past': False,
    'retries': 2,
    'retry_delay': timedelta(minutes=5),
}

with DAG(
    dag_id='trivio_data_quality_daily',
    default_args=default_args,
    schedule='30 5 * * *',
    start_date=datetime(2026, 12, 1),
    catchup=False,
    max_active_runs=1,
    tags=['trivio', 'dbt', 'quality'],
) as dag:

    run_data_quality_checks = BashOperator(
        task_id='dbt_run_data_quality_checks',
        bash_command=(
            'cd /opt/***/dbt/my_bi_project && '
            '/home/***/.local/bin/dbt run '
            '--no-partial-parse '
            '--select trivio_data_quality_checks '
            '--profiles-dir /opt/***/.dbt'
        ),
    )
