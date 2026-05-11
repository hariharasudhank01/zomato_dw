import utils.raw_ingestion as raw
import utils.normalize as norm

def main():
    filename = "/Users/hararasudhan/Documents/Project/zomato_dw/data/zomato.csv"
    norm_dataframe = norm.normalize(filename)
    print("done")
    raw.load_raw_data(norm_dataframe)

main()

