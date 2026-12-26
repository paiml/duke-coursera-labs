# cell 3
clients.rename(columns={'first': 'First', 'last': 'Last', 'age': 'Age'}, inplace=True)
clients

# cell 5
clients['Name'] = clients.First + ' ' + clients.Last
clients

# cell 7
clients.drop(columns=['First', 'Last'], inplace=True)
clients
