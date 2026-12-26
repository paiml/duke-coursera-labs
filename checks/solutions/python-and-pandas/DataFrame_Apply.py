# cell 3
column_max = df.apply(max)
column_max

# cell 5
row_max = df.apply(max, axis=1)
row_max

# cell 7
def odd_bigger(row):
    if row['odd'] > row['even']:
        return True
    return False

# cell 9
bigger = df.apply(odd_bigger, axis=1)
bigger

# cell 11
df['Odd Bigger'] = bigger
df
