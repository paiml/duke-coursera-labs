assert ax.get_yscale() == "log" and len(fig.axes) == 1
assert [line.get_ydata()[-1] for line in ax.lines] == [1, 99, 9801]
