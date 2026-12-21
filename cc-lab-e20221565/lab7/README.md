# Cloud Lab 7 Submission — API Gateway and DynamoDB

The Regional REST API in US East (N. Virginia), `us-east-1`, connects directly to DynamoDB. I tested both endpoints from AWS CloudShell.

- **Student name:** Heng Nguonhour
- **Student ID:** e20221565
- **Learner Lab user name:** `voclabs/user5619605=HENG_NGUON_HOUR`
- **Date tested:** December 21, 2026
- **Date completed:** Pending

---

## 1. DynamoDB table

The `Fruits` table reached **Active** with `Name` as its string partition key and `Color` as its string sort key.

![Fruits table](images/01-dynamodb-table.png)

## 2. Table items

I ran `python3 populate_table.py` in CloudShell. A table scan returned three items.

| Name | Color | Flavor |
|---|---|---|
| Apple | Green | Sour |
| Apple | Red | Sweet |
| Lemon | Yellow | Sour |

![Items in the Fruits table](images/02-dynamodb-items.png)

## 3. REST API resources

Both methods in `FruitsAPI` use `LabRole` to send a POST request to the corresponding DynamoDB action.

| Resource | Method | DynamoDB action |
|---|---|---|
| `/fruit` | POST | `PutItem` |
| `/fruit/{name}` | GET | `GetItem` |

![API resources and methods](images/03-api-resources.png)

## 4. GET mapping template

The GET integration maps the `name` path parameter and `color` query parameter to the two key attributes used by `GetItem`.

```json
{
  "TableName": "Fruits",
  "Key": {
    "Name": {"S": "$input.params('name')"},
    "Color": {"S": "$input.params('color')"}
  }
}
```

![GET mapping template](images/04-get-mapping-template.png)

## 5. POST /fruit

The `AddFruit` request model describes the three string properties of an `application/json` request body.

```json
{
  "$schema": "http://json-schema.org/draft-04/schema#",
  "title": "AddFruitModel",
  "type": "object",
  "properties": {
    "name": {"type": "string"},
    "color": {"type": "string"},
    "flavor": {"type": "string"}
  }
}
```

The POST integration template converts the request body to the DynamoDB `PutItem` format.

```text
#set($inputRoot = $input.path('$'))
{
  "TableName": "Fruits",
  "Item": {
    "Name": {"S": "$inputRoot.name"},
    "Color": {"S": "$inputRoot.color"},
    "Flavor": {"S": "$inputRoot.flavor"}
  }
}
```

In CloudShell, `python3 add_fruit.py` posted `{"name":"Grapes","color":"Green","flavor":"Sour"}`. The POST returned HTTP 200 with `{}`. A follow-up GET returned HTTP 200 and the stored Grapes / Green / Sour item.

![POST request](images/05-post-request.png)

## 6. GET /fruit/{name}

The command `python3 get_fruit.py` called `GET /fruit/Apple?color=Red`. The API returned HTTP 200 and an item with `Name=Apple`, `Color=Red`, and `Flavor=Sweet`.

![GET request](images/06-get-request.png)

## 7. Stage and Invoke URL

The API was deployed to stage `v1`. Its Invoke URL during testing was `https://tao0avhlre.execute-api.us-east-1.amazonaws.com/v1`.

![Stage v1](images/07-stage.png)

## Scripts

- [populate_table.py](populate_table.py)
- [get_fruit.py](get_fruit.py)
- [add_fruit.py](add_fruit.py)

---

## Questions

1. `Apple / Red` and `Apple / Green` are two separate items. Why does DynamoDB accept two items with the same `Name`?

   The primary key combines Name and Color. Red and Green give the two Apple records distinct keys.

2. Your API's `GET` method sends a `POST` request to DynamoDB. Explain why.

   API Gateway accepts GET from the client and calls the DynamoDB GetItem service action using its POST protocol.

3. What does a mapping template do? Use your GET template as the example: where does each value come from?

   The template builds a GetItem payload. Fruits is a fixed table name. Name comes from the URL path and Color from the query string. Each value is wrapped in a DynamoDB string attribute (S).

4. What happened when you called `GET /fruit/Apple` **without** the `color` parameter? Why?

   DynamoDB needs both key attributes for `GetItem`. The HTTP status and response body for the missing-color request still need to be recorded. Test in CloudShell with `curl -i "$INVOKE_URL/fruit/Apple"`.

5. This API has no server and no Lambda function. Name one advantage and one limit of integrating API Gateway directly with DynamoDB.

   Direct integration removes a compute component to deploy and maintain. More complex business logic is difficult to express in a mapping template.

## Problems and how I solved them

CloudShell initially reported that it could not find `populate_table.py`. After uploading the script, I ran it again and verified all three saved items in DynamoDB.

## Clean up

- [x] `FruitsAPI` deleted.
- [x] `Fruits` table deleted.
