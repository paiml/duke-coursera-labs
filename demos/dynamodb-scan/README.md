# Scanning a DynamoDB table from the command line

    sh demo.sh

`demo.sh` starts DynamoDB Local in a container, makes a table with four made-up customers and runs two
scripts: a scan of names and cities, and a filtered count that also shows how many items were read.
It needs Docker; no AWS account. On AWS, run `load.sh` and the two scripts with your own credentials and
delete the table afterwards: `aws dynamodb delete-table --table-name customers`.
