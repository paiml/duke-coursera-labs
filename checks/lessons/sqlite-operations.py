assert cursor.execute("SELECT path, bytes FROM files").fetchall() == [("/home/user/.zshrc", 100)]
