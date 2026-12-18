# Stage 7.0: Network policy layer

Extend the [health probes overlay](../6.1-probes/README.md) with NetworkPolicies that restrict
the Todo List application to its required communication paths.

Define policies that:

- allow only the API Pods to reach MariaDB through `backend` on port 3306;
- allow only the web UI Pods (the Nuxt server calls the API) and the Envoy Gateway
  proxy Pods (namespace `envoy-gateway-system`, `/api/v1` from outside) to reach the API;
- allow only the Envoy Gateway proxy Pods to reach the web UI; and
- allow the API to reach only MariaDB and the cluster DNS.

This exercise requires a CNI implementation that enforces `NetworkPolicy`
resources: add Cilium to your running cluster with Helm, as in
[the helloworld 7.0-netpol README](../../../classroom-samples/helloworld/overlays/7.0-netpol/README.md#adding-cilium-to-your-cluster)
(Week 7, slide 44). The cluster and the database are kept; only the Pods are recreated, so check that
the todolist still works afterwards. Select Pods by the application tier
labels (`api`, `frontend`, `backend`).

Check that the browser and `/api/v1` still work through the Gateway, and that a
toolbox Pod in the `todolist` namespace can no longer reach the API or MariaDB.

**Question.** Run the 6.0 load test again after applying this stage:
`kubectl create -f overlays/6.0-hpa/test-api-load-job.yaml`. What happens, and why? (No need to make
it work: don't loosen your policies for it.) Do the 4.1 test Jobs still work?

Include all prior layers so the secured application can be deployed with:

```bash
kubectl apply -k .
```

## Policies in this overlay

| Policy | Selects | Allows |
| --- | --- | --- |
| `mariadb-allow-api` | MariaDB (`tier: backend`) | ingress from the API Pods on TCP 3306 |
| `todolist-api` | API (`tier: api`) | ingress from the web UI and the Envoy proxy on TCP 8080; egress to MariaDB (3306) and CoreDNS (53) |
| `todolist-nuxt-allow-gateway` | web UI (`tier: frontend`) | ingress from the Envoy proxy on TCP 3000 |

The Envoy proxy Pods are selected by namespace `envoy-gateway-system` **and** the labels
`app.kubernetes.io/name: envoy` and `gateway.envoyproxy.io/owning-gateway-name: todolist`
(check with `kubectl -n envoy-gateway-system get pods --show-labels`).

### Answer: the 6.0 load test and the 4.0 test Jobs after this stage

The load test fails: its Pods (`tier: test`) call `http://todolist-api:8080` directly, and the API
now accepts connections only from the web UI and the Envoy proxy. The connections time out, so the
Job logs report errors instead of requests, and the HPA never sees load. The 4.0 test Jobs fail for
the same reason: they are `tier: test` Pods connecting straight to MariaDB, which now accepts only
the API. Their DNS lookup still works (the policies don't restrict the test Pods' egress), but the
connection is dropped. The probes keep working: the kubelet's API probes come from the node,
which Cilium allows by default, and MariaDB's probes run inside its own container.
