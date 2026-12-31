# Todo List capstone

## Install the final project (Helm chart)

The chart is in [`helm/todolist`](helm/todolist), generated from `overlays/8.1-backup`, so it has every
feature: MariaDB, API, web UI, Gateway, HTTPS, HPA, probes, NetworkPolicies, personalization and backups.
It is published as a public Helm repository from [`docs/`](docs) with GitHub Pages:

```bash
helm repo add ela https://elash131.github.io/my-capstone
helm repo update
helm install <release> ela/todolist -n <namespace> --create-namespace \
  --set database.password=<password> \
  --set registry.username=<github-user> --set registry.password=<token> \
  --set gateway.host=todolist.<name>.local \
  --set gateway.tls.enabled=true
helm test <release> -n <namespace> --logs
```

The cluster needs Envoy Gateway (GatewayClass `eg`), Metrics Server and a CNI that enforces
NetworkPolicies (Cilium). The values are listed in [`values.yaml`](helm/todolist/values.yaml) and in
the notes that `helm install` prints.

**Publishing a new version:** raise `version` in `helm/todolist/Chart.yaml`, then:

```bash
helm package helm/todolist -d docs
helm repo index docs --url https://elash131.github.io/my-capstone
```

The rest of this file is the course's description of the capstone and of how the chart is graded.

## About the capstone

This directory is the starting point for the course capstone: a three-tier,
web-based Todo List application deployed with Kustomize. Students build the
application in stages, retaining the completed data layer while adding each
subsequent layer.

`base/` defines a `todolist` ServiceAccount that carries the `regcred` image-pull Secret,
so Pods can pull private images. The data-layer overlay is complete; students make each
later overlay deployable as they add its resources.

> **Note: create the namespace and Secrets first.** Every overlay deploys to the
> `todolist` namespace, but the namespace is not part of the overlays: create it once,
> together with the pull Secret:
> `./scripts/create-ghcrio-secret -u <github-user> -p <token> -n todolist` (it creates
> the namespace if it doesn't exist; without the script, `kubectl create namespace todolist`).
> Until then `kubectl apply -k` fails with `namespaces "todolist" not found`. In return,
> `kubectl delete -k overlays/<stage>` removes the stage but keeps the namespace and your
> Secrets; `kubectl delete namespace todolist` removes everything.

> **Note: ServiceAccount and image pulls.** The provided `kustomization.yaml` files of
> 4.0, 4.1 and 4.2 include the `components/todolist-sa` component, which sets
> `serviceAccountName: todolist` on every Deployment, StatefulSet and Job. Keep that
> `components:` entry, and don't set `serviceAccountName` in your own workloads. Without it your Pods run as the namespace's `default` ServiceAccount, which has
> no pull Secret, and private images end in `ImagePullBackOff`.

The application source is included in this repository:
[`src/todolist-api`](src/todolist-api/README.md) is the Go/Fiber REST API
and [`src/todolist-nuxt`](src/todolist-nuxt/README.md) is the web UI, a Vue app rendered on the server with Nuxt (the earlier [`src/todolist-vue`](src/todolist-vue/README.md) single-page app is kept only for reference). Your YAML
refers to their images as `ghcr.io/<you>/todolist-api:1.0` and
`ghcr.io/<you>/todolist-nuxt:1.0`, where `<you>` is your GitHub user in lower case:
build and push your own images first (see each source README).

Optional desktop clients run on your laptop against the API:

- [`src/todolist-tk`](src/todolist-tk/README.md): Python with Tkinter

The main path adds the API, web UI, Gateway API routing, autoscaling, probes,
NetworkPolicies, personalization, and scheduled backups.

Overlay names are `<session>.<step>-<topic>`, the same scheme as
[`classroom-samples/helloworld`](../classroom-samples/helloworld/README.md).

| Overlay | Status and expected addition |
| --- | --- |
| [`4.0-data`](overlays/4.0-data/README.md) | Complete starting layer: MariaDB, initialization SQL, persistent storage, and database verification jobs. |
| [`4.1-api`](overlays/4.1-api/README.md) | Exercise: add a Todo List API that connects to the `backend` MariaDB Service and implements task create, read, update, and delete operations. |
| [`4.2-webui`](overlays/4.2-webui/README.md) | Exercise: add a web UI Service and Deployment that uses the Todo List API. |
| [`5.0-gateway-api`](overlays/5.0-gateway-api/README.md) | Exercise: add a Gateway and an HTTPRoute that expose the web UI at `/` and the API at `/api/v1`. |
| [`5.1-https`](overlays/5.1-https/README.md) | Exercise: serve the web UI and the API over HTTPS with a self-signed certificate and redirect HTTP to HTTPS. |
| [`6.0-hpa`](overlays/6.0-hpa/README.md) | Exercise: add API resource settings and CPU-based Horizontal Pod Autoscaling. |
| [`6.1-probes`](overlays/6.1-probes/README.md) | Exercise: add API readiness and liveness probes, and MariaDB probes with the image's `healthcheck.sh`. |
| [`7.0-netpol`](overlays/7.0-netpol/README.md) | Exercise: add NetworkPolicies that allow only the traffic the app needs. |
| [`8.0-personalize`](overlays/8.0-personalize/README.md) | Optional exercise: personalize the web UI with user name and, optionally, an image. Use a ConfigMap to do this. To include it, generate the chart from `8.1-backup`. |
| [`8.1-backup`](overlays/8.1-backup/README.md) | Optional exercise (graded as optional): back up the database on a schedule with a CronJob and a PersistentVolumeClaim for the dumps. Built on 8.0: to include it, generate the chart from `8.1-backup`. |

### Generating the final-project Helm chart from your overlays

Generating the chart from your overlays (for example with an AI assistant) is the
recommended approach. Overlays are cumulative: each one includes every overlay before it
(`6.0-hpa` includes `5.1-https`, `7.0-netpol` everything from 4.0). Generate the chart from the
last overlay of the main path, **`7.0-netpol`**, and it gets every feature up to the NetworkPolicies.

8.0 (personalize) and 8.1 (backups) are optional. To include them (backups are an optional graded
feature), generate the chart from `8.1-backup` instead: it includes 8.0 too.

Keep `values.yaml` to the minimum: only `database.password`, `registry.username` /
`registry.password`, `api.image` / `ui.image` (repository, tag), `ui.user`, `gateway.host`,
`gateway.tls.enabled` and the optional `gateway.tls.crt` / `gateway.tls.key`. Everything else stays fixed in the templates, names come from the release
name, and the namespace is the release namespace (`-n`). Tell the AI assistant exactly that, and not
to add other values (Week 8 — Package Your todolist as a Helm Chart; the same rule as the
helloworld chart, Week 8 — Generate the helloworld Chart, whose solution in
`classroom-samples/helloworld/helm/chart-min` is the reference).

MariaDB, API, web UI and the Helm chart are mandatory; the rest is optional.
If you skip a feature, take it out of the chain: point the next overlay's `resources:` past it.
For example, with no HTTPS, `6.0-hpa/kustomization.yaml` lists `../5.0-gateway-api` instead of
`../5.1-https`. If a later overlay patches something you skipped, `kubectl kustomize` fails on that
patch; drop the patch too. For example, `8.1-backup` patches the 7.0 MariaDB policy. Check what the
chart will get with `kubectl kustomize overlays/7.0-netpol` (or `8.1-backup`). Or tell the AI
assistant which features to include (no feature toggles in values.yaml). Examples: Week 8 —
Skipping a Feature in Your Chart.

#### Make the chart self-contained

The overlays rely on things you created by hand: the `todolist` namespace, the `regcred`
pull Secret (attached to the `todolist` ServiceAccount) and, from 5.1, the
`todolist-tls-secret` certificate. A chart generated from them as they are fails in a fresh
namespace: `ImagePullBackOff`, and a Gateway whose HTTPS listener has no certificate. Your
chart must create these itself, and work with this install command, the one it is graded with
(for grading, `registry.username` is the instructor's account, `bennyro-mta`, with the
instructor's token; see [Image access for grading](#image-access-for-grading)):

```bash
helm install <release> <chart> -n <namespace> --create-namespace \
  --set database.password=<password> \
  --set registry.username=<github-user> --set registry.password=<token> \
  --set gateway.host=todolist.<name-or-github-id>.local \
  --set gateway.tls.enabled=true \        # only if you implemented HTTPS
  --set-file gateway.tls.crt=tls.crt \     # optional: your certificate; not given,
  --set-file gateway.tls.key=tls.key       #   the chart generates a self-signed one
```

| Value | What your chart does with it |
| --- | --- |
| `registry.username`, `registry.password` | Creates a `kubernetes.io/dockerconfigjson` Secret from them and lists it under `imagePullSecrets` in every Pod that pulls your images (Deployments, StatefulSet, Jobs). This replaces the hand-made `regcred` on the `todolist` ServiceAccount. The token is a GitHub personal access token with `read:packages`. |
| `api.image.repository`, `api.image.tag`, `ui.image.repository`, `ui.image.tag` | The images of the API and the web UI, with yours as the defaults. They must be settable: if the instructor can't pull yours, the chart is installed with the instructor's. |
| `database.password` | The MariaDB root password: creates the database Secret. Required, no default. |
| `gateway.host` | The hostname of the Gateway listeners and the HTTPRoutes. |
| `ui.user` | The name in the page title (`NUXT_PUBLIC_USER`). |
| `gateway.tls.enabled` | Adds the HTTPS listener and the HTTP-to-HTTPS redirect. Default `false`. The certificate is always the Secret `<release>-todolist-tls-secret`: the chart generates a self-signed one for `gateway.host` (`genSelfSignedCert`, kept on upgrade with `lookup`), unless you pass your own certificate. |
| `gateway.tls.crt`, `gateway.tls.key` | Optional: your certificate for `gateway.host`, from files on the command line (`--set-file gateway.tls.crt=tls.crt --set-file gateway.tls.key=tls.key`); the chart puts it into `<release>-todolist-tls-secret` (Week 8 — Your Own Certificate in the Chart). |

That is the whole `values.yaml`.

Also: no `namespace:` in the templates (everything goes to the `-n` namespace), and object
names prefixed with the release name, so that several installs can share a cluster.

When you generate the chart with an AI assistant, say so explicitly, for example:

> Turn my Kustomize overlays into one Helm chart, from the output of `kubectl kustomize
> overlays/7.0-netpol`. Keep values.yaml to the minimum — only `database.password` (required),
> `registry.username` / `registry.password` (create the `kubernetes.io/dockerconfigjson` pull
> Secret for `ghcr.io` and list it in every Pod's `imagePullSecrets`), `api.image` / `ui.image`
> (repository, tag), `ui.user`, `gateway.host`, `gateway.tls.enabled` (HTTPS with the certificate in
> the Secret `<release>-todolist-tls-secret`) and the optional `gateway.tls.crt` / `gateway.tls.key`
> (my certificate, from `--set-file`; not given: a self-signed one from `genSelfSignedCert`, kept on
> upgrade with `lookup`).
> Everything else stays fixed in the templates. Remove every hard-coded `namespace:` and prefix
> object names with the release name. Add NOTES.txt with usage and installation instructions and
> the list of configurable values, and a `helm test` Pod. Don't add any value I didn't list.

Check it the way it will be graded: in a namespace where you created nothing by hand.

```bash
helm lint <chart> --set database.password=x --set registry.username=$GHCR_USER --set registry.password=$GHCR_TOKEN
helm template t <chart> --set database.password=x --set registry.username=u --set registry.password=p \
  | grep -B2 -A3 imagePullSecrets              # every Pod spec lists the generated Secret
helm install t <chart> -n chart-test --create-namespace --set database.password=x \
  --set registry.username=$GHCR_USER --set registry.password=$GHCR_TOKEN --set gateway.host=todolist.t.local
kubectl get pods -n chart-test                 # all Running, no ImagePullBackOff
scripts/test-final-project.sh todolist.t.local chart-test
```

#### Image access for grading

Keep your images private, and give the instructor's GitHub account, **`bennyro-mta`**, read
access to them. For each image package (`todolist-api`, `todolist-nuxt`):

1. Your GitHub profile → **Packages** → open the package.
2. **Package settings** (right-hand side).
3. **Manage access** → **Invite teams or people** → `bennyro-mta`.
4. **Role: Read.** For a package owned by your personal account there is no invitation to
   accept: the access is immediate.

If the package shows **Inherited access** (it is linked to a repository), either untick
**Inherit access from repository** and invite `bennyro-mta` as above, or add `bennyro-mta` to
that repository as a collaborator. Check that `bennyro-mta` is listed with the Read role on both
packages.

The chart is installed for grading with the instructor's token and your images as the chart's
defaults. If they can't be pulled (`ImagePullBackOff`), it is installed again with the
instructor's images (`--set api.image.repository=ghcr.io/bennyro-mta/todolist-api --set
ui.image.repository=ghcr.io/bennyro-mta/todolist-nuxt`), and that costs points in the final grade.
The chart itself is public (Session 13); only the images stay private.

