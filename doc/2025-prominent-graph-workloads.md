# Prominent Graph Workloads & Technologies (2025)

When mapping **graph workloads** to the **technologies** most commonly used at scale, here’s the landscape.

---

## Knowledge Graphs & Semantic Search

- Google Knowledge Graph → internal graph infra + RDF/SPARQL; GNNs + embeddings
- Microsoft Graph → Azure Cosmos DB (Gremlin, Graph API) + semantic layers
- Amazon Product/Knowledge Graph → Amazon Neptune (property graph + RDF), Aurora/Postgres + pgvector for hybrid
- Enterprises → Neo4j (dominant), Stardog, Ontotext GraphDB, AnzoGraph
- AI + RAG → Neo4j + LangChain; Weaviate (vector + graph hybrid); TigerGraph for scale-out entity linking

---

## Social & Interaction Graphs

- Facebook/Meta Social Graph → custom TAO graph infra (planet-scale, low-latency)
- LinkedIn Economic Graph → Espresso + Venice + Pinot + in-house graph engines
- Twitter/X → Manhattan (KV + graph layers)
- Smaller-scale → Memgraph (real-time, in-memory, Cypher)

---

## Fraud Detection & Risk Graphs

- Banks & Fintechs → Neo4j (very common), TigerGraph (distributed, high performance)
- AML/KYC compliance → Oracle Property Graph, IBM Db2 Graph
- Insurance fraud → GraphDB, Stardog

---

## Supply Chain, Logistics & Routing

- UPS/Logistics → custom graph optimizers (OR-tools, CPLEX) + graph DB for metadata
- Airline route planning → Spark GraphX, Gurobi, in-memory frameworks
- Supply chain dependency graphs → Neo4j (visual), TigerGraph (scale)

---

## Search & Recommendation Systems

- Amazon, Netflix, Spotify → distributed graph-like stacks (Cassandra + embeddings + real-time graph models)
- Retailers/marketplaces → Neo4j (user–item–attribute graphs), TigerGraph
- AI search → Weaviate, Milvus + knowledge graphs for hybrid search

---

## Life Sciences & Healthcare Graphs

- Drug discovery → Neo4j (popular in pharma), AWS Neptune, TigerGraph (for GNN scale)
- Clinical knowledge graphs (FHIR/OMOP) → Neo4j + RDF stores (Virtuoso, Ontotext, Stardog)
- Patient similarity graphs → TigerGraph for ML; GNNs via PyTorch Geometric (PyG) or Deep Graph Library (DGL)

---

## Cybersecurity & IT Operations Graphs

- Identity graphs → Microsoft Entra, Okta, Ping (proprietary graph backends)
- Network/attack graphs → Neo4j, TigerGraph; Memgraph for fast detection
- Software supply chain graphs → GraphDB, Neo4j

---

## Graph Analytics & ML

- Large-scale analytics → Apache Spark GraphX, GraphFrames, Flink Gelly, Pregel-like systems
- GNN training → PyTorch Geometric, DGL, GraphBLAS (matrix-based), NVIDIA cuGraph
- Temporal/dynamic graphs → TinkerPop/JanusGraph, Kùzu, Memgraph

---

## Blockchain / Web3 Graphs

- On-chain analytics → Dune Analytics (SQL over chain), The Graph (Web3 indexing), Flipside Crypto
- Transaction graphs → Neo4j for AML investigations, TigerGraph for scale
- DeFi/NFT → The Graph (Ethereum indexing) + custom Postgres/Timescale

---

## Government & Intelligence Graphs

- Intelligence community → Palantir (custom graph/ontology stack), i2 Analyst’s Notebook, JanusGraph
- Defense analytics → Titan/JanusGraph (DoD heritage), proprietary GNNs
- Trade/customs → Oracle Property Graph, IBM Db2 Graph

---

## Summary Matrix

| Workload                 | Most Common Tech                                     |
|--------------------------|------------------------------------------------------|
| Knowledge Graphs         | Neo4j, Stardog, Ontotext, Amazon Neptune             |
| Social Graphs            | Custom infra (Meta TAO, LinkedIn Espresso), Memgraph |
| Fraud/Risk               | Neo4j, TigerGraph                                    |
| Supply Chain/Logistics   | Neo4j, TigerGraph, OR-tools                          |
| Recommendations          | Custom embeddings infra, Neo4j, Weaviate             |
| Life Sciences/Healthcare | Neo4j, Neptune, TigerGraph, RDF stores               |
| Cybersecurity            | Neo4j, TigerGraph, Memgraph                          |
| Graph Analytics/ML       | Spark GraphX, Flink Gelly, DGL, PyG, cuGraph         |
| Blockchain/Web3          | The Graph, Neo4j, TigerGraph                         |
| Government/Intel         | Palantir, JanusGraph, Oracle Graph, Neo4j            |

---

### Key Takeaways

- Neo4j → most widely adopted general-purpose graph DB in enterprises
- TigerGraph → strong in fraud, risk, and telco at large scale
- JanusGraph/Neptune → common in government and AWS ecosystems
- Custom infra → dominates at hyperscalers (Meta, LinkedIn, Google, Amazon)

---

# Cloud Providers: SoR + Vector + Graph Comparison (2025)

| Cloud      | System of Record (SoR)                                              | Vector Search Capability                                                            | Graph Capability                                                                                 | Convergence Trend                                                             |
|------------|---------------------------------------------------------------------|-------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------|
| **AWS**    | - Aurora (MySQL/Postgres)<br> - DynamoDB <br> - S3                  | - pgvector in Aurora Postgres<br> - OpenSearch ANN <br> - Kendra (semantic)         | - Neptune (Property Graph, RDF/SPARQL)<br> - OpenSearch (graph-like queries)                     | Still **separate** services; integration via Glue, Bedrock, SageMaker         |
| **Azure**  | - Cosmos DB (NoSQL/JSON, globally distributed)<br> - Azure SQL      | -**Cosmos DB native vector indexing** <br> - Cognitive Search (hybrid)              | - Cosmos DB Gremlin API (Property Graph)<br> - Microsoft Graph ecosystem                         | **Most converged**: SoR + Vector + Graph in a single Cosmos DB product        |
| **GCP**    | - Cloud Spanner<br> - AlloyDB (Postgres-compatible) <br> - Bigtable | - AlloyDB with **pgvector**  <br> - Vertex AI Matching Engine (separate, managed ANN) | - Google Cloud Graph Engine (internal; limited external exposure)<br> - Neo4j Aura (marketplace) | Moving toward convergence: AlloyDB unifies SoR + Vector, graph still separate |
| **Others** | - Oracle DB 23ai (SoR + JSON + relational)                          | - Oracle AI Vector Search (built-in to DB 23ai)                                     | - Oracle Spatial & Graph (Property + RDF)                                                        | Strong **all-in-one** push (similar to Azure Cosmos DB)                       |

---

## Observations

- **Azure**: Cosmos DB is the most **multimodel integrated** option today — one product, three workloads.
- **AWS**: Keeps workloads in **separate services** (Aurora for SoR, OpenSearch for vector, Neptune for graph). Strong
  ecosystem but more operational complexity.
- **GCP**: AlloyDB (Postgres + pgvector) is unifying **SoR + Vector**, but graph remains external/marketplace (Neo4j
  Aura).
- **Oracle**: A dark horse — Oracle Database 23ai now has **SoR + Vector + Graph** in one engine (similar philosophy to
  Azure).

---

## Big Picture Trend

- The **vector + graph + SoR convergence** is happening fast.
- Azure (Cosmos DB) and Oracle (23ai) are pushing hardest toward **all-in-one multimodel** databases.
- AWS and GCP still lean on a **multi-service model**, which is powerful but adds operational overhead.
