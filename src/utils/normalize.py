import pandas as pd

def read_csv(filename):
    return pd.read_csv(filename, encoding_errors="replace")

def create_table(df, table, columns):
    id = table+"_id"
    table = df[columns].drop_duplicates().reset_index(drop=True)
    table[id] = table.index + 1
    return merge_table(df, table, columns)

def merge_table(base, table, condition):
    df = pd.merge(
            base,
            table,
            on=condition,
            how="left"
        )
    return df

def onenf(df):
    df["Cuisines"] = df["Cuisines"].str.split(",")
    #df["Cuisines"] = df["Cuisines"].str.strip()
    df_1nf = df.explode("Cuisines")
    return df_1nf

def normalize(filename):
    output_file = "/Users/hararasudhan/Documents/Project/zomato_dw/data/zomato_norm.csv"
    df = read_csv(filename)
    df = onenf(df)
    df['Cuisines'].fillna('Unknown')
    df = create_table(df, "Address", ['Address', 'City', 'Country Code', 'Longitude', 'Latitude'])
    df = create_table(df, "Price", ['Currency', 'Price range'])
    df = create_table(df, "Cuisine", ['Cuisines'])
    df = create_table(df, "Rating", ['Rating color', 'Rating text', 'Votes'])
    df.to_csv(output_file)
    print("Normalization Done")
    return output_file
