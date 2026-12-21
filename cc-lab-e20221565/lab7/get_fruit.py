import json
import os

import requests


def main():
    base_url = os.environ["INVOKE_URL"].rstrip("/")
    response = requests.get(
        f"{base_url}/fruit/Apple", params={"color": "Red"}, timeout=15
    )
    print(f"GET {response.url} -> {response.status_code}")
    print(json.dumps(response.json(), indent=2))
    response.raise_for_status()


if __name__ == "__main__":
    main()
