import boto3

def increment_visits(table):
    response = table.update_item(
        Key={"id":"visits"},
        UpdateExpression="ADD #count :inc",
        ExpressionAttributeNames={"#count":"count"},
        ExpressionAttributeValues={":inc":1},
        ReturnValues="UPDATED_NEW",
            )
    print(response)
    return int(response["Attributes"]["count"])

if __name__ == "__main__":
    source = boto3.resource("dynamodb")
    table = source.Table("cloud-resume-visits")

    increment_visits(table)
