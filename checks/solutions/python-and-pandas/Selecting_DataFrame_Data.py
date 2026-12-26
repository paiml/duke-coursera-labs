# cell 3
red_mask = df['color'] == 'Red'

# cell 5
red_df = df[red_mask]

# cell 7
red_df.color.unique()

# cell 9
no_red = df[~red_mask]

# cell 11
no_red.color.unique()

# cell 13
three_mask = df['integers'] <= 3

# cell 15
mixed_df = df[red_mask & three_mask]

# cell 17
mixed_df['color'].unique()

# cell 19
mixed_df['integers'].unique()
