import sqlalchemy
import time
import pandas as pd
import os

def load_raw_csv(df, engine):
    indian_rest_df = df[df['Country Code'] == 1]
    indian_rest_df.to_sql('zomato_raw_data', engine, if_exists='replace', index=False)
    print("Loaded raw data into database")

def read_csv(filename):
    return pd.read_csv(filename, encoding_errors="replace", skipinitialspace=True)

def get_sql_engine(postgresURL):
    return sqlalchemy.create_engine(postgresURL, pool_pre_ping=True)

def load_raw_data(filename):
    postgresURL = os.getenv("POSTGRES_URL")
    engine = get_sql_engine(postgresURL)
    for _ in range(1, 30 + 1):
        try:
            with engine.connect() as conn:
                conn.execute(sqlalchemy.text("SELECT 1"))
                print("Database engine is ready.")
            break
        except sqlalchemy.exc.OperationalError as e:
            print(f"DB not ready yet: {e}")
            time.sleep(5)
    else:
        raise RuntimeError("Database engine was not ready after maximum retries.")
    df = read_csv(filename)
    load_raw_csv(df, engine)

