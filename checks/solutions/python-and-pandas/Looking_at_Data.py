# cell 4
df.head(3)

# cell 6
df.describe()

# cell 8
df.describe(include='object')

# cell 10
df.describe(include='all')

# cell 12
colors_only = df['color']
colors_only

# cell 14
two_columns = df[['color', 'floats']]
two_columns

# cell 16
three_rows = df[10:13]
three_rows

# cell 18
by_label = df.loc[:, 'color']
by_label

# cell 20
four_rows = df.loc[10:13, ['color', 'integers']]
four_rows

# cell 22
by_position = df.iloc[10:13, 0:2]
by_position
