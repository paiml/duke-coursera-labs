# cell 2
import pandas as pd

data = {'col1': ['v1', 'v2', 'v3'],
        'col2': [0, 1, 2]}
df1 = pd.DataFrame(data)

# cell 4
data = [['v1', 0], ['v2', 1], ['v3', 2]]
df2 = pd.DataFrame(data, columns=['col1', 'col2'])

# cell 6
rescue = pd.read_csv('USCG.Search.Rescue.Stats.csv')
