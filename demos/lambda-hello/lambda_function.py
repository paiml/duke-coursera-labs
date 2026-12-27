def lambda_handler(event, context):
    missing = [name for name in ("x", "y") if name not in event]
    if missing:
        return {"error": f"missing: {', '.join(missing)}"}
    return {"total": event["x"] + event["y"]}
