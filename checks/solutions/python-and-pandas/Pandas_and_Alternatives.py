# cell 2
import pandas as pd
import numpy as np

# cell 4
df = pd.read_csv('USCG.Search.Rescue.Stats.csv')

# cell 6
df.head()

# cell 8
df.tail()

# cell 10
df.Cases

# cell 12
df.describe()

# cell 14
busy = df[df.Cases > df.Cases.mean()]
busy

# cell 16
np_array = df.to_numpy()

# cell 18
np_array.shape

# cell 20
cube = np_array.reshape(4, 13, 9)
cube

# cell 22
import dask.dataframe as dd

# cell 24
ddf = dd.read_csv('USCG.Search.Rescue.Stats.csv')

# cell 26
ddf.std()

# cell 28
deviation = ddf.std().compute()
deviation
