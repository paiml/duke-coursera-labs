from flask import Flask, jsonify

# Elastic Beanstalk looks for an object named "application" by default.
application = Flask(__name__)


@application.route("/")
def hello():
    return "Hello World\n"


@application.route("/echo/<name>")
def echo(name):
    return jsonify({"name": name})


if __name__ == "__main__":
    application.run(host="127.0.0.1", port=5000)
