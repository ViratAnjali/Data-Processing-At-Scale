# Base image: ubuntu:22.04
FROM ubuntu:18.04

# ARGs
# https://docs.docker.com/engine/reference/builder/#understand-how-arg-and-from-interact
ARG TARGETPLATFORM=linux/amd64,linux/arm64
ARG DEBIAN_FRONTEND=noninteractive

# # neo4j 5.5.0 installation and some cleanup
RUN apt-get update && \
    apt-get install -y wget gnupg software-properties-common && \
    wget -O - https://debian.neo4j.com/neotechnology.gpg.key | apt-key add - && \
    echo 'deb https://debian.neo4j.com stable 5' > /etc/apt/sources.list.d/neo4j.list && \
    add-apt-repository universe && \
    apt-get update && \
    apt-get install -y nano unzip neo4j=1:5.5.0 python3-pip git && \
    apt-get autoremove -y && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*
    
# TODO: Complete the Dockerfile

# Set initial password before starting Neo4j
RUN neo4j-admin dbms set-initial-password project1phase1

# Set GitHub token inside the file (Hardcoded - Not recommended for security)
ENV GITHUB_TOKEN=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

# Clone only the specified subfolder using sparse-checkout
RUN git clone https://$GITHUB_TOKEN@github.com/SPRING-2025-CSE-511-37761/ViratAnjali_Repositories.git \
    && mv ViratAnjali_Repositories/Project_Phase_1 /cse511 \
    && rm -rf ViratAnjali_Repositories

# Set the working directory to the newly created `cse511` folder
WORKDIR /cse511 

#download the file
RUN wget -O yellow_tripdata_2022-03.parquet https://d37ci6vzurychx.cloudfront.net/trip-data/yellow_tripdata_2022-03.parquet

# Upgrade pip and install the required Python packages
RUN pip3 install --upgrade pip && \
    pip3 install neo4j pandas pyarrow

# Set the version for the GDS plugin
ENV GDS_VERSION=2.3.1

# Download the GDS plugin and move it to the correct location
RUN wget "https://github.com/neo4j/graph-data-science/releases/download/${GDS_VERSION}/neo4j-graph-data-science-${GDS_VERSION}.jar" -O /var/lib/neo4j/plugins/neo4j-graph-data-science-${GDS_VERSION}.jar

# Ensure the directory exists and set the appropriate Neo4j configuration settings
RUN echo "dbms.security.procedures.unrestricted=gds.*" >> /etc/neo4j/neo4j.conf && \
    echo "dbms.security.procedures.allowlist=gds.*,apoc.*" >> /etc/neo4j/neo4j.conf && \
    echo "dbms.connector.bolt.enabled=true" >> /etc/neo4j/neo4j.conf && \
    echo "dbms.connector.bolt.listen_address=0.0.0.0:7687" >> /etc/neo4j/neo4j.conf

# Run the data loader script
# RUN chmod +x data_loader.py && \
RUN chmod +x /cse511/data_loader.py && \
    neo4j start --verbose && \
    python3 data_loader.py && \
    neo4j stop

# Expose neo4j ports
EXPOSE 7474 7687

# Start neo4j service and show the logs on container run
CMD ["/bin/bash", "-c", "neo4j start && tail -f /dev/null"]
