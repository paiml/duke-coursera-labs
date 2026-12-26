# cell 5
clients = pd.concat([clients, new_clients], ignore_index=True)
clients

# cell 7
clients.loc[0, 'age'] = 33
clients

# cell 9
clients['CH_count'] = -1
clients

# cell 11
clients['CH_count'] += 1
clients

# cell 13
replaced = clients.replace(0, 99)
replaced
