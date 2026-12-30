#!/bin/bash

# отправить
echo hello-dev | kubectl -n dev exec -i kafka-controller-0 -- \
  kafka-console-producer.sh --bootstrap-server kafka:9092 --topic demo-dev

# прочитать
kubectl -n dev exec kafka-controller-0 -- \
  kafka-console-consumer.sh --bootstrap-server kafka:9092 \
  --topic demo-dev --from-beginning --max-messages 1 --timeout-ms 30000 \
&& echo 'Message readed'
