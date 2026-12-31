from datetime import datetime, timezone

CONTENT = """<html>
  <p>Hello website Lambda</p>
  <p>Built at {time} UTC</p>
</html>"""


def lambda_handler(event, context):
    now = datetime.now(timezone.utc).strftime("%H:%M:%S")
    return {
        "statusCode": 200,
        "headers": {"Content-Type": "text/html"},
        "body": CONTENT.format(time=now),
    }
