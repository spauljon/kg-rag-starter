## Architecture

```text
+-----------------------+            +-------------------------+
|       App Runner      |  VPC conn  |        VPC (private)    |
|  (Agent / API layer)  +----------->|                         |
|  - Instance Role      |            |  +-------------------+  |
|  - Calls Weaviate     |            |  |   Neptune Cluster |  |
|  - Calls Neptune      |            |  |   :8182 HTTPS     |  |
+-----------------------+            |  +---------+---------+  |
                                     |            ^            |
                                     |            | SG allow   |
                                     |  +---------+---------+  |
                                     |  |   Weaviate (int)  |  |
                                     |  +-------------------+  |
                                     +-------------------------+
```
## Prerequisites
* Existing VPC with 2+ private subnets
* Terraform >= 1.6
* AWS CLI v2 on bastion (initial seeding)
* App Runner container image (for later agent step)

## Neptune Sample Database Setup
- This assumes that the terraform neptune cluster and writer deployed successfully.
- Perform the following actions from the bastion host (that assumes a role with the right neptune permissions)

### Verify the Bastion Role
The output from:

```text
aws sts get-caller-identity
```

should resemble this:
```json
{
"UserId": "AROAXYKJU7OLORER5J3OQ:i-0ed25ad50b4549567",
"Account": "533267282838",
"Arn": "arn:aws:sts::533267282838:assumed-role/rag-bastion-role/i-0ed25ad50b4549567"
}
```

In particular, the `Arn` should be the bastion assumed role with the `NeptuneDataAPI` and `NeptuneDBDataAccess` permissions.

### Verify: A Simple Roundtrip
The output from:
```text
aws neptunedata execute-open-cypher-query   --endpoint https://rag-neptune-cluster.cluster-cupqieoiyzky.us-east-1.neptune.amazonaws.com:8182   --open-cypher-query 'RETURN 1 as ok'
```
should resemble this:
```json
{
  "results": [
    {
      "ok": 1
    }
  ]
}
```

### Introduce Sample Content
#### 1.  Create this file on the bastion host:
Save the following statements to a file (say, `seed.cyp`)
```sql
// Institutions
CREATE (:Institution {external_id:"inst:CMU", name:"Carnegie Medical University", country:"US"});
CREATE (:Institution {external_id:"inst:NHRI", name:"North Hills Research Institute", country:"US"});

// Topics
CREATE (:Topic {external_id:"topic:graph-rag", name:"Graph RAG"});
CREATE (:Topic {external_id:"topic:care-pathways", name:"Care Pathways"});
CREATE (:Topic {external_id:"topic:wearables", name:"Wearable Biometrics"});

// Authors
CREATE (:Author {external_id:"auth:ajones", name:"Alex Jones", orcid:"0000-0001-1234-5678"});
CREATE (:Author {external_id:"auth:msingh", name:"Maya Singh", orcid:"0000-0002-9876-5432"});
CREATE (:Author {external_id:"auth:tng",    name:"Tracy Ng",  orcid:"0000-0003-1010-8888"});

// Papers (note: keep a place to store the Weaviate object ID that holds the embedding)
CREATE (:Paper {
  external_id:"paper:GRAG-2025-01",
  title:"Precision Care with Graph-Augmented RAG",
  year:2025,
  weaviate_id:null,       // fill this after you insert to Weaviate
  abstract:"We show that graph constraints improve factual precision over vector-only pipelines."
});

CREATE (:Paper {
  external_id:"paper:WEAR-2025-07",
  title:"Streaming Wearables for Early Sepsis Detection",
  year:2025,
  weaviate_id:null,
  abstract:"A streaming pipeline correlates wearable vitals with EHR signals to flag risk."
});

// Relationships
MATCH (i:Institution {external_id:"inst:CMU"}), (a:Author {external_id:"auth:msingh"})
CREATE (a)-[:AFFILIATED_WITH]->(i);

MATCH (i:Institution {external_id:"inst:NHRI"}), (a:Author {external_id:"auth:tng"})
CREATE (a)-[:AFFILIATED_WITH]->(i);

// Authorship & tagging
MATCH (p:Paper {external_id:"paper:GRAG-2025-01"}), (a1:Author {external_id:"auth:ajones"}), (a2:Author {external_id:"auth:msingh"})
CREATE (a1)-[:AUTHORED]->(p),
       (a2)-[:AUTHORED]->(p);

MATCH (p:Paper {external_id:"paper:GRAG-2025-01"}), (t1:Topic {external_id:"topic:graph-rag"}), (t2:Topic {external_id:"topic:care-pathways"})
CREATE (p)-[:HAS_TOPIC]->(t1),
       (p)-[:HAS_TOPIC]->(t2);

MATCH (p:Paper {external_id:"paper:WEAR-2025-07"}), (a3:Author {external_id:"auth:tng"})
CREATE (a3)-[:AUTHORED]->(p);

MATCH (p:Paper {external_id:"paper:WEAR-2025-07"}), (t:Topic {external_id:"topic:wearables"})
CREATE (p)-[:HAS_TOPIC]->(t);

```

#### 2.  Create a script to parse and execute it:
Save the following as a script (say, `cypseed.sh`)

**N.B.  Your endpoint will be different**

```text
#!/usr/bin/env bash
set -euo pipefail

ENDPOINT="${ENDPOINT:-https://rag-neptune-cluster.cluster-cupqieoiyzky.us-east-1.neptune.amazonaws.com:8182}"
FILE="${1:-seed.cyp}"

# 1) Strip // comments and empty lines
CLEAN="$(sed -E 's#//.*$##' "$FILE" | sed '/^[[:space:]]*$/d')"

# 2) Split by ';' using awk (record separator), emit NUL between records
#    We keep internal newlines intact
awk 'BEGIN{RS=";"; ORS="\0"} {gsub(/^[ \t\r\n]+|[ \t\r\n]+$/, "", $0); if (length($0)>0) print $0}' \
  <<< "$CLEAN" \
  | while IFS= read -r -d '' STMT; do
      # Optional: show the first line of the statement for progress
      echo "[RUN] $(echo "$STMT" | head -n1)..."
      # Safest way to pass multi-line content to AWS CLI: use a temp file + file://
      TMP="$(mktemp)"
      printf '%s\n' "$STMT" > "$TMP"
      aws neptunedata execute-open-cypher-query \
        --endpoint "$ENDPOINT" \
        --open-cypher-query "file://$TMP" >/dev/null
      rm -f "$TMP"
    done

echo "Done."

```

Then make it executable, and run it:

```text
chmod +x cypseed.sh
./cypseed.sh seed.cyp
```

### Exercise the open cypher query api
Here are some sample queries.

**N.B.  Your endpoint will be different**

```text
aws neptunedata execute-open-cypher-query --endpoint https://rag-neptune-cluster.cluster-cupqieoiyzky.us-east-1.neptune.amazonaws.com:8182 --open-cypher-query 'MATCH (p:Paper) RETURN p.title, p.external_id LIMIT 5'

aws neptunedata execute-open-cypher-query --endpoint https://rag-neptune-cluster.cluster-cupqieoiyzky.us-east-1.neptune.amazonaws.com:8182   --open-cypher-query 'MATCH (n) RETURN labels(n) as labels, count(*) as count'

aws neptunedata execute-open-cypher-query   --endpoint https://rag-neptune-cluster.cluster-cupqieoiyzky.us-east-1.neptune.amazonaws.com:8182   --open-cypher-query 'MATCH (a:Author)-[:AUTHORED]->(p:Paper) RETURN a.name, p.title'

```
