"""Flask microservice that turns an amount of money into coins."""

from flask import Flask, jsonify

app = Flask(__name__)

COINS = ((25, "quarters"), (10, "dimes"), (5, "nickels"), (1, "pennies"))


def change(amount):
    """Return the fewest coins for a dollar amount, largest coin first."""
    # round() matters: 1.15 * 100 is 114.99999999999999, and int() drops a cent.
    cents = round(amount * 100)
    result = []
    for value, name in COINS:
        number, cents = divmod(cents, value)
        if number:
            result.append({number: name})
    return result


@app.route("/")
def hello():
    """Return a friendly HTTP greeting."""
    return "Hello World! I can make change at route: /change"


@app.route("/change/<int:dollar>/<int:cents>")
def changeroute(dollar, cents):
    """Return the coins for dollar.cents as JSON."""
    print(f"Make Change for {dollar}.{cents:02d}")
    return jsonify(change(dollar + cents / 100))


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5000, debug=True)
