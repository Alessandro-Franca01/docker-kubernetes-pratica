# Observabilidade: Prometheus + Grafana

```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts && helm repo update
helm upgrade --install monitor prometheus-community/kube-prometheus-stack \
  -n monitoring --create-namespace -f 06-kubernetes-producao/observabilidade/values-kps.yaml

kubectl -n monitoring get pods
kubectl -n monitoring port-forward svc/monitor-grafana 3000:80
# http://localhost:3000  usuário admin, senha:
kubectl -n monitoring get secret monitor-grafana -o jsonpath='{.data.admin-password}' | base64 -d; echo
```

Dashboards para abrir primeiro: "Kubernetes / Compute Resources / Namespace (Pods)" filtrando `estoque`, e "Node Exporter / Nodes".

Para os logs, o caminho mais simples é `kubectl logs` + `stern` (`stern -n estoque .`). Se quiser centralizar, instale o Loki com o chart `grafana/loki` em modo single binary e adicione como datasource no Grafana.

Exercícios:

1. Rode a carga do módulo 05 e encontre o pico de CPU do `app` no Grafana.
2. Crie um alerta (PrometheusRule) para pod reiniciando mais de 3 vezes em 10 minutos.
3. Exponha `/metrics` do Traefik (`metrics.prometheus` no values) e crie um ServiceMonitor.
