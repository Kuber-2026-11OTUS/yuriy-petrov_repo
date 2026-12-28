#!/bin/bash

PW=$(kubectl -n prod get secret kafka-user-passwords -o jsonpath='{.data.client-passwords}' | base64 -d | cut -d, -f1)
kubectl -n prod exec kafka-controller-0 -- bash -c "printf 'security.protocol=SASL_PLAINTEXT\nsasl.mechanism=PLAIN\nsasl.jaas.config=org.apache.kafka.common.security.plain.PlainLoginModule required username=\"user1\" password=\"$PW\";\n' > /tmp/client.properties"

# отправить
echo hello-prod | kubectl -n prod exec -i kafka-controller-0 -- \
  kafka-console-producer.sh --bootstrap-server kafka:9092 \
  --producer.config /tmp/client.properties --topic demo-prod

# прочитать
kubectl -n prod exec kafka-controller-0 -- \
  kafka-console-consumer.sh --bootstrap-server kafka:9092 \
  --consumer.config /tmp/client.properties \
  --topic demo-prod --from-beginning --max-messages 1 --timeout-ms 30000 \
&& echo 'Message readed'
