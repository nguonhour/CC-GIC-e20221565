import json
import os

import requests


def main():
    base_url = os.environ["INVOKE_URL"].rstrip("/")
    fruit = {"name": "Grapes", "color": "Green", "flavor": "Sour"}
    print("POST /fruit", json.dumps(fruit))
    response = requests.post(f"{base_url}/fruit", json=fruit, timeout=15)
    print(response.status_code, response.text)
    response.raise_for_status()

    response = requests.get(
        f"{base_url}/fruit/Grapes", params={"color": "Green"}, timeout=15
    )
    print(f"GET {response.url} -> {response.status_code}")
    response.raise_for_status()
    item = response.json().get("Item")
    print(json.dumps(item, indent=2))
    expected = {key.title(): {"S": value} for key, value in fruit.items()}
    if item != expected:
        raise SystemExit("Read-back did not match the posted fruit. Run GET again to verify.")


if __name__ == "__main__":
    main()
