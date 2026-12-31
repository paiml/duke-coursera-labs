import pandas as pd
clients = pd.DataFrame({"name": ["Ann", "Bob"], "visits": [3, 5]})
new_rows = pd.DataFrame({"name": ["Cara", "Dev"], "visits": [2, 7]})
hasattr(clients, "append")
clients = pd.concat([clients, new_rows])
clients
clients.reset_index()
clients = clients.reset_index(drop=True)
clients
clients.loc[1, "name"] = "Frankie"
clients
clients.loc[0:1, "visits"] = 10
clients
len(clients.iloc[0:1])
clients["visits"] + 1
clients["visits"].tolist()
clients["visits"] -= 3
clients
clients = clients.replace(-1, 0)
clients
clients["visits"][0] = 99
clients["visits"].tolist()
