import boto3


def main():
    table = boto3.resource("dynamodb", region_name="us-east-1").Table("Fruits")
    for name, color, flavor in [
        ("Apple", "Red", "Sweet"),
        ("Apple", "Green", "Sour"),
        ("Lemon", "Yellow", "Sour"),
    ]:
        table.put_item(Item={"Name": name, "Color": color, "Flavor": flavor})
        print(f"Saved {name} / {color} / {flavor}")


if __name__ == "__main__":
    main()
