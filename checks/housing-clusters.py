assert len(kmeans.labels_) == len(cluster_df) == len(df_numerical)
assert set(cluster_df["cluster"]) == {0, 1, 2}
prices = df_comparison.drop("SizeRank")
assert prices.shape[1] == 4 and (prices["Palo Alto"] > prices["Median USA"]).all()
