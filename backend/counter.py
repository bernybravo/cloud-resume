import boto3
import os
import json
table_name = os.environ["TABLE_NAME"] 
source = boto3.resource("dynamodb")
table = source.Table(table_name) 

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

def lambda_handler(event, context):
    total = increment_visits(table)
    
    response= {"statusCode":200,
                 "headers":{"Content-Type":"application/json"},
                 "body":json.dumps({"count":total})
                 }

    return response

